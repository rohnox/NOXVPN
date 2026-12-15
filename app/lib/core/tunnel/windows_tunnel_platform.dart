import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'tunnel_platform.dart';

/// Native Windows Desktop tunnel implementation for NOXVPN:
/// - Runs bundled `sing-box.exe` (and optional `xray.exe`) as a managed child process
/// - Adapts Android TUN sing-box configs to a local mixed HTTP/SOCKS5 inbound (`127.0.0.1:20808`)
/// - Automatically sets & cleanly restores Windows System Proxy via HKCU Registry
/// - Streams real-time Download/Upload speed & state via sing-box Clash API (`127.0.0.1:19090`)
/// - Supports live outbound switching and V2Box-style HTTP 204 delay probing
class WindowsTunnelPlatform implements TunnelPlatform {
  static const int _proxyPort = 20808;
  static const int _clashPort = 19090;
  static const int _probeClashPort = 19091;

  final _events = StreamController<Map<String, Object?>>.broadcast();
  Process? _singBoxProc;
  Process? _xrayProc;
  Timer? _statsTimer;
  Duration? _statsEvery = const Duration(seconds: 1);

  String _state = 'disconnected';
  String? _activeName;
  int _connectedAtMs = 0;
  int _totalDown = 0;
  int _totalUp = 0;
  int _downlink = 0;
  int _uplink = 0;

  @override
  Stream<Map<String, Object?>> get events => _events.stream;

  Future<Directory> _dataDir() async {
    final appData = Platform.environment['APPDATA'] ?? Directory.systemTemp.path;
    final dir = Directory(p.join(appData, 'NOXVPN'));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _resolveBinary(String exeName) {
    final exeDir = p.dirname(Platform.resolvedExecutable);
    final candidates = [
      p.join(exeDir, 'core', exeName),
      p.join(exeDir, exeName),
      p.join(exeDir, 'data', 'flutter_assets', 'core', exeName),
    ];
    for (final c in candidates) {
      if (File(c).existsSync()) return c;
    }
    return exeName; // Fallback to PATH
  }

  /// Adapts the Android-oriented sing-box config for Windows System Proxy + Clash API.
  String _adaptConfigForWindows(String rawJson, {required int clashPort, required bool includeProxyInbound}) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) return rawJson;
    final cfg = Map<String, dynamic>.from(decoded);

    // Replace Android TUN inbounds with Windows local mixed proxy inbound
    final inbounds = <Map<String, dynamic>>[];
    if (includeProxyInbound) {
      inbounds.add({
        'type': 'mixed',
        'tag': 'mixed-in',
        'listen': '127.0.0.1',
        'listen_port': _proxyPort,
        'sniff': true,
      });
    }
    cfg['inbounds'] = inbounds;

    // Strip Android-only route flags like auto_detect_interface if needed & enable Clash API
    final exp = cfg['experimental'] is Map
        ? Map<String, dynamic>.from(cfg['experimental'] as Map)
        : <String, dynamic>{};
    exp['clash_api'] = {
      'external_controller': '127.0.0.1:$clashPort',
      'default_mode': 'rule',
    };
    cfg['experimental'] = exp;

    return jsonEncode(cfg);
  }

  Future<void> _setWindowsSystemProxy({required bool enable}) async {
    const key = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings';
    try {
      if (enable) {
        await Process.run('reg', ['add', key, '/v', 'ProxyEnable', '/t', 'REG_DWORD', '/d', '1', '/f']);
        await Process.run(
          'reg',
          ['add', key, '/v', 'ProxyServer', '/t', 'REG_SZ', '/d', '127.0.0.1:$_proxyPort', '/f'],
        );
        await Process.run(
          'reg',
          [
            'add',
            key,
            '/v',
            'ProxyOverride',
            '/t',
            'REG_SZ',
            '/d',
            'localhost;127.*;10.*;172.16.*;192.168.*;<local>',
            '/f',
          ],
        );
      } else {
        await Process.run('reg', ['add', key, '/v', 'ProxyEnable', '/t', 'REG_DWORD', '/d', '0', '/f']);
      }
    } on Object {
      // Ignore if registry access is restricted
    }
  }

  void _emitState() {
    if (_events.isClosed) return;
    _events.add({
      'state': _state,
      'profileName': _activeName,
      'connectedAt': _connectedAtMs > 0 ? _connectedAtMs : null,
      'downlink': _downlink,
      'uplink': _uplink,
      'totalDown': _totalDown,
      'totalUp': _totalUp,
      'trafficAvailable': _state == 'connected',
    });
  }

  @override
  Future<bool> prepare() async => true;

  @override
  Future<void> start({required String config, required String name, String? xray, String? engine}) async {
    await stop();
    _state = 'connecting';
    _activeName = name;
    _downlink = 0;
    _uplink = 0;
    _totalDown = 0;
    _totalUp = 0;
    _emitState();

    final dir = await _dataDir();
    final logsDir = Directory(p.join(dir.path, 'logs'));
    if (!logsDir.existsSync()) await logsDir.create(recursive: true);

    try {
      if (xray != null && xray.trim().isNotEmpty) {
        final xrayFile = File(p.join(dir.path, 'xray-runtime.json'));
        await xrayFile.writeAsString(xray);
        final xrayBin = _resolveBinary('xray.exe');
        if (File(xrayBin).existsSync()) {
          _xrayProc = await Process.start(xrayBin, ['run', '-c', xrayFile.path], runInShell: false);
        }
      }

      final winConfig = _adaptConfigForWindows(config, clashPort: _clashPort, includeProxyInbound: true);
      final cfgFile = File(p.join(dir.path, 'singbox-runtime.json'));
      await cfgFile.writeAsString(winConfig);

      final singBoxBin = _resolveBinary('sing-box.exe');
      _singBoxProc = await Process.start(singBoxBin, ['run', '-c', cfgFile.path], runInShell: false);

      final logSink = File(p.join(logsDir.path, 'core.log')).openWrite(mode: FileMode.writeOnly);
      _singBoxProc!.stdout.transform(utf8.decoder).listen(logSink.write);
      _singBoxProc!.stderr.transform(utf8.decoder).listen(logSink.write);

      unawaited(
        _singBoxProc!.exitCode.then((_) async {
          await logSink.close();
          if (_state == 'connected' || _state == 'connecting') {
            await _setWindowsSystemProxy(enable: false);
            _state = 'disconnected';
            _connectedAtMs = 0;
            _downlink = 0;
            _uplink = 0;
            _stopStatsLoop();
            _emitState();
          }
        }),
      );

      // Give sing-box a brief moment to bind local proxy & Clash API
      await Future<void>.delayed(const Duration(milliseconds: 550));
      await _setWindowsSystemProxy(enable: true);

      _state = 'connected';
      _connectedAtMs = DateTime.now().millisecondsSinceEpoch;
      _emitState();
      _startStatsLoop();
    } on Object catch (e) {
      await stop();
      _state = 'failed';
      _events.add({'state': 'failed', 'error': 'start_failed', 'errorDetail': e.toString()});
      rethrow;
    }
  }

  @override
  Future<void> stop() async {
    _stopStatsLoop();
    await _setWindowsSystemProxy(enable: false);
    final sb = _singBoxProc;
    _singBoxProc = null;
    if (sb != null) {
      try {
        sb.kill(ProcessSignal.sigterm);
      } on Object {
        // already exited
      }
    }
    final xr = _xrayProc;
    _xrayProc = null;
    if (xr != null) {
      try {
        xr.kill(ProcessSignal.sigterm);
      } on Object {
        // already exited
      }
    }
    _state = 'disconnected';
    _connectedAtMs = 0;
    _downlink = 0;
    _uplink = 0;
    _emitState();
  }

  void _startStatsLoop() {
    _stopStatsLoop();
    final every = _statsEvery;
    if (every == null || _state != 'connected') return;
    _statsTimer = Timer.periodic(every, (_) => unawaited(_pollConnectionsStats()));
  }

  void _stopStatsLoop() {
    _statsTimer?.cancel();
    _statsTimer = null;
  }

  Future<void> _pollConnectionsStats() async {
    if (_state != 'connected') return;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
    try {
      final req = await client.getUrl(Uri.parse('http://127.0.0.1:$_clashPort/connections'));
      final res = await req.close().timeout(const Duration(seconds: 2));
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final json = jsonDecode(body);
        if (json is Map<String, dynamic>) {
          final dl = (json['downloadTotal'] as num?)?.toInt() ?? _totalDown;
          final ul = (json['uploadTotal'] as num?)?.toInt() ?? _totalUp;
          final secs = (_statsEvery?.inMilliseconds ?? 1000) / 1000.0;
          _downlink = dl >= _totalDown ? ((dl - _totalDown) / secs).round() : 0;
          _uplink = ul >= _totalUp ? ((ul - _totalUp) / secs).round() : 0;
          _totalDown = dl;
          _totalUp = ul;
          _emitState();
        }
      }
    } on Object {
      // Transient poll miss
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<Map<String, bool>> engines() async => const {'sing-box': true};

  @override
  Future<Map<String, Object?>> snapshot() async => {
    'state': _state,
    'profileName': _activeName,
    'connectedAt': _connectedAtMs > 0 ? _connectedAtMs : null,
    'downlink': _downlink,
    'uplink': _uplink,
    'totalDown': _totalDown,
    'totalUp': _totalUp,
    'trafficAvailable': _state == 'connected',
  };

  @override
  Future<Map<String, int>> probe({String? config, String? xray, required String group, int timeoutMs = 6000}) async {
    if (_state == 'connected' && config == null) {
      return _clashGroupDelay(_clashPort, group, timeoutMs: timeoutMs);
    }
    if (config == null || config.trim().isEmpty) return const {};
    final dir = await _dataDir();
    Process? tempProc;
    try {
      final probeCfg = _adaptConfigForWindows(config, clashPort: _probeClashPort, includeProxyInbound: false);
      final probeFile = File(p.join(dir.path, 'singbox-probe.json'));
      await probeFile.writeAsString(probeCfg);
      final singBoxBin = _resolveBinary('sing-box.exe');
      tempProc = await Process.start(singBoxBin, ['run', '-c', probeFile.path], runInShell: false);
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return await _clashGroupDelay(_probeClashPort, group, timeoutMs: timeoutMs);
    } on Object {
      return const {};
    } finally {
      try {
        tempProc?.kill(ProcessSignal.sigterm);
      } on Object {
        // ignore
      }
    }
  }

  Future<Map<String, int>> _clashGroupDelay(int port, String group, {required int timeoutMs}) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
    try {
      final uri = Uri.parse(
        'http://127.0.0.1:$port/group/${Uri.encodeComponent(group)}/delay?url=${Uri.encodeQueryComponent('https://www.gstatic.com/generate_204')}&timeout=$timeoutMs',
      );
      final req = await client.getUrl(uri);
      final res = await req.close().timeout(Duration(milliseconds: timeoutMs + 1500));
      if (res.statusCode != 200) return const {};
      final body = await res.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map) return const {};
      return {
        for (final entry in decoded.entries)
          if (entry.value is num) entry.key.toString(): (entry.value as num).toInt(),
      };
    } on Object {
      return const {};
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<void> selectOutbound({required String group, required String tag}) async {
    if (_state != 'connected') return;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
    try {
      final req = await client.putUrl(Uri.parse('http://127.0.0.1:$_clashPort/proxies/${Uri.encodeComponent(group)}'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({'name': tag}));
      await req.close().timeout(const Duration(seconds: 2));
    } on Object {
      // ignore
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<String?> groupSelected(String group) async {
    if (_state != 'connected') return null;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
    try {
      final req = await client.getUrl(Uri.parse('http://127.0.0.1:$_clashPort/proxies/${Uri.encodeComponent(group)}'));
      final res = await req.close().timeout(const Duration(seconds: 2));
      if (res.statusCode != 200) return null;
      final body = await res.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['now'] is String) {
        return decoded['now'] as String;
      }
      return null;
    } on Object {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<String?> filesDir() async => (await _dataDir()).path;

  @override
  Future<List<AppInfo>> listApps() async => const [];

  @override
  Future<bool> openVpnSettings() async {
    try {
      await Process.start('cmd', ['/c', 'start', 'ms-settings:network-proxy'], runInShell: false);
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> setStatsInterval(Duration? every) async {
    _statsEvery = every;
    if (_state == 'connected') {
      _startStatsLoop();
    }
  }
}
