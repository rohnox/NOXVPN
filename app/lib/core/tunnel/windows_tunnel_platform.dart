import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../settings/providers.dart';
import 'tunnel_platform.dart';

/// Windows desktop connection engine mode:
/// - [systemProxy]: Zero-admin instant HTTP/SOCKS5 mixed proxy (`127.0.0.1:20808`) + HKCU System Proxy.
/// - [tun]: Full Windows Wintun virtual adapter (`sing-box` TUN) routing ALL apps, games & Telegram Desktop.
enum WindowsVpnMode { systemProxy, tun }

const _winModeKey = 'win.v1.vpnMode';

class WindowsVpnModeNotifier extends Notifier<WindowsVpnMode> {
  @override
  WindowsVpnMode build() {
    final raw = ref.watch(settingsRepositoryProvider).get(_winModeKey);
    return raw == 'tun' ? WindowsVpnMode.tun : WindowsVpnMode.systemProxy;
  }

  Future<void> setMode(WindowsVpnMode mode) async {
    state = mode;
    await ref.read(settingsRepositoryProvider).set(_winModeKey, mode == WindowsVpnMode.tun ? 'tun' : 'system_proxy');
  }
}

final windowsVpnModeProvider = NotifierProvider<WindowsVpnModeNotifier, WindowsVpnMode>(WindowsVpnModeNotifier.new);

/// Checks whether the current Windows process has Administrator privileges (required for Wintun TUN).
Future<bool> isWindowsProcessAdmin() async {
  if (!Platform.isWindows) return false;
  try {
    final res = await Process.run('net', const ['session'], runInShell: false);
    return res.exitCode == 0;
  } on Object {
    return false;
  }
}

/// Cached provider for whether the current Windows process has Administrator privileges.
final windowsIsAdminProvider = FutureProvider<bool>((ref) => isWindowsProcessAdmin());

/// Relaunches NOXVPN elevated with Windows UAC so Wintun TUN mode can create the virtual adapter.
Future<void> relaunchWindowsAsAdmin() async {
  if (!Platform.isWindows) return;
  final exe = Platform.resolvedExecutable;
  try {
    await Process.start(
      'powershell',
      ['-NoProfile', '-WindowStyle', 'Hidden', '-Command', 'Start-Process -FilePath "$exe" -Verb RunAs'],
      runInShell: false,
    );
    exit(0);
  } on Object {
    // User cancelled UAC prompt
  }
}

const _winRunRegKey = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';

/// Checks whether NOXVPN is registered to start automatically with Windows.
Future<bool> isWindowsAutoStartEnabled() async {
  if (!Platform.isWindows) return false;
  try {
    final res = await Process.run('reg', const ['query', _winRunRegKey, '/v', 'NOXVPN'], runInShell: false);
    return res.exitCode == 0;
  } on Object {
    return false;
  }
}

/// Enables or disables automatic launch of NOXVPN on Windows login via HKCU Run registry key.
Future<bool> setWindowsAutoStart({required bool enabled}) async {
  if (!Platform.isWindows) return false;
  try {
    if (enabled) {
      final exe = Platform.resolvedExecutable;
      final res = await Process.run(
        'reg',
        ['add', _winRunRegKey, '/v', 'NOXVPN', '/t', 'REG_SZ', '/d', '"$exe"', '/f'],
        runInShell: false,
      );
      return res.exitCode == 0;
    } else {
      final res = await Process.run('reg', const ['delete', _winRunRegKey, '/v', 'NOXVPN', '/f'], runInShell: false);
      return res.exitCode == 0;
    }
  } on Object {
    return false;
  }
}

final windowsAutoStartProvider = FutureProvider<bool>((ref) => isWindowsAutoStartEnabled());

/// Native Windows Desktop tunnel implementation for NOXVPN:
/// - Supports BOTH System Proxy mode (zero-admin) and Full Windows TUN mode (Wintun)
/// - Runs bundled `sing-box.exe` (and optional `xray.exe`) as a managed child process
/// - Streams real-time Download/Upload speed & state via sing-box Clash API (`127.0.0.1:19090`)
/// - Supports live outbound switching without disconnecting and V2Box/Happ HTTP 204 delay probing
class WindowsTunnelPlatform implements TunnelPlatform {
  WindowsTunnelPlatform({this.readMode});

  static const int _proxyPort = 20808;
  static const int localProxyPort = _proxyPort;
  static bool isLocalProxyActive = false;
  static const int _clashPort = 19090;
  static const int _probeClashPort = 19091;

  final WindowsVpnMode Function()? readMode;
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
  bool _proxyWasEnabled = false;

  WindowsVpnMode get currentMode => readMode?.call() ?? WindowsVpnMode.systemProxy;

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
    return exeName;
  }

  /// Adapts the sing-box JSON config for Windows (System Proxy OR Wintun TUN + Clash API).
  String _adaptConfigForWindows(
    String rawJson, {
    required int clashPort,
    required bool includeInbounds,
    required WindowsVpnMode mode,
  }) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) return rawJson;
    final cfg = Map<String, dynamic>.from(decoded);

    final inbounds = <Map<String, dynamic>>[];
    if (includeInbounds) {
      inbounds.add({
        'type': 'mixed',
        'tag': 'mixed-in',
        'listen': '127.0.0.1',
        'listen_port': _proxyPort,
      });
      if (mode == WindowsVpnMode.tun) {
        inbounds.add({
          'type': 'tun',
          'tag': 'tun-in',
          'interface_name': 'NOXVPN',
          'address': ['172.19.0.1/30'],
          'mtu': 9000,
          'auto_route': true,
          'strict_route': true,
          'stack': 'system',
        });
      }
    }
    cfg['inbounds'] = inbounds;

    if (cfg['route'] is Map) {
      final route = Map<String, dynamic>.from(cfg['route'] as Map);
      route['auto_detect_interface'] = true;
      cfg['route'] = route;
    }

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
        _proxyWasEnabled = true;
      } else {
        await Process.run('reg', ['add', key, '/v', 'ProxyEnable', '/t', 'REG_DWORD', '/d', '0', '/f']);
        _proxyWasEnabled = false;
      }
      // Broadcast WinINet INTERNET_OPTION_SETTINGS_CHANGED (39) + INTERNET_OPTION_REFRESH (37)
      // so Chrome, Edge, Telegram & all Windows apps immediately route through 127.0.0.1:20808!
      await Process.run(
        'powershell',
        [
          '-NoProfile',
          '-WindowStyle',
          'Hidden',
          '-Command',
          r'Add-Type -Name WinInet -Namespace Nox -MemberDefinition "[DllImport(\"wininet.dll\",SetLastError=true)] public static extern bool InternetSetOption(IntPtr h,int o,IntPtr b,int l);"; [Nox.WinInet]::InternetSetOption([IntPtr]::Zero,39,[IntPtr]::Zero,0)|Out-Null; [Nox.WinInet]::InternetSetOption([IntPtr]::Zero,37,[IntPtr]::Zero,0)|Out-Null',
        ],
        runInShell: false,
      );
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
    var mode = currentMode;
    // Creating a Wintun TUN adapter on Windows requires Administrator privileges.
    // If TUN is selected while not elevated, fall back seamlessly to System Proxy
    // instead of failing with "configure tun interface: Access is denied."
    if (mode == WindowsVpnMode.tun && !(await isWindowsProcessAdmin())) {
      mode = WindowsVpnMode.systemProxy;
    }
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
          final xrayDir = p.dirname(xrayBin);
          _xrayProc = await Process.start(
            xrayBin,
            ['run', '-c', xrayFile.path],
            workingDirectory: Directory(xrayDir).existsSync() ? xrayDir : null,
            runInShell: false,
          );
          // Drain stdout/stderr so Xray never blocks on full OS pipe buffers
          unawaited(_xrayProc!.stdout.drain<void>());
          unawaited(_xrayProc!.stderr.drain<void>());
          // Give Xray's local SOCKS bridge a brief moment to bind before sing-box connects
          await Future<void>.delayed(const Duration(milliseconds: 250));
        }
      }

      final winConfig = _adaptConfigForWindows(
        config,
        clashPort: _clashPort,
        includeInbounds: true,
        mode: mode,
      );
      final cfgFile = File(p.join(dir.path, 'singbox-runtime.json'));
      await cfgFile.writeAsString(winConfig);

      final singBoxBin = _resolveBinary('sing-box.exe');
      final coreDir = p.dirname(singBoxBin);
      _singBoxProc = await Process.start(
        singBoxBin,
        ['run', '-c', cfgFile.path],
        workingDirectory: Directory(coreDir).existsSync() ? coreDir : null,
        runInShell: false,
      );

      final logSink = File(p.join(logsDir.path, 'core.log')).openWrite(mode: FileMode.writeOnly);
      _singBoxProc!.stdout.transform(utf8.decoder).listen(logSink.write);
      _singBoxProc!.stderr.transform(utf8.decoder).listen(logSink.write);

      var exitedEarly = false;
      unawaited(
        _singBoxProc!.exitCode.then((_) async {
          exitedEarly = true;
          await logSink.close();
          if (_state == 'connected' || _state == 'connecting') {
            if (_proxyWasEnabled) await _setWindowsSystemProxy(enable: false);
            _state = 'disconnected';
            _connectedAtMs = 0;
            _downlink = 0;
            _uplink = 0;
            _stopStatsLoop();
            _emitState();
          }
        }),
      );

      final ready = await _waitForClashApi(_clashPort, exited: () => exitedEarly);
      if (!ready) {
        String logSnippet = '';
        try {
          final logFile = File(p.join(logsDir.path, 'core.log'));
          if (logFile.existsSync()) {
            logSnippet = (await logFile.readAsString()).trim();
            if (logSnippet.length > 260) {
              logSnippet = logSnippet.substring(logSnippet.length - 260);
            }
          }
        } on Object {
          // ignore
        }
        throw StateError(logSnippet.isNotEmpty ? logSnippet : 'sing-box core failed to start on Windows');
      }

      if (mode == WindowsVpnMode.systemProxy) {
        await _setWindowsSystemProxy(enable: true);
      } else {
        await _setWindowsSystemProxy(enable: false);
      }

      isLocalProxyActive = true;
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
    isLocalProxyActive = false;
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
  Future<Map<String, bool>> engines() async => {
    'sing-box': true,
    'xray': File(_resolveBinary('xray.exe')).existsSync(),
  };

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
  Future<Map<String, int>> probe({String? config, String? xray, required String group, int timeoutMs = 4500}) async {
    if (_state == 'connected' && config == null) {
      return _clashGroupDelay(_clashPort, group, timeoutMs: timeoutMs);
    }
    if (config == null || config.trim().isEmpty) return const {};
    final dir = await _dataDir();
    Process? tempProc;
    Process? tempXrayProc;
    try {
      // Start temporary Xray bridge FIRST when probing Xray-core servers (VLESS/Reality/XHTTP)
      if (xray != null && xray.trim().isNotEmpty) {
        final xrayProbeFile = File(p.join(dir.path, 'xray-probe.json'));
        await xrayProbeFile.writeAsString(xray);
        final xrayBin = _resolveBinary('xray.exe');
        if (File(xrayBin).existsSync()) {
          final xrayDir = p.dirname(xrayBin);
          tempXrayProc = await Process.start(
            xrayBin,
            ['run', '-c', xrayProbeFile.path],
            workingDirectory: Directory(xrayDir).existsSync() ? xrayDir : null,
            runInShell: false,
          );
          unawaited(tempXrayProc.stdout.drain<void>());
          unawaited(tempXrayProc.stderr.drain<void>());
          await Future<void>.delayed(const Duration(milliseconds: 280));
        }
      }

      final probeCfg = _adaptConfigForWindows(
        config,
        clashPort: _probeClashPort,
        includeInbounds: false,
        mode: WindowsVpnMode.systemProxy,
      );
      final probeFile = File(p.join(dir.path, 'singbox-probe.json'));
      await probeFile.writeAsString(probeCfg);
      final singBoxBin = _resolveBinary('sing-box.exe');
      final coreDir = p.dirname(singBoxBin);
      var probeExited = false;
      tempProc = await Process.start(
        singBoxBin,
        ['run', '-c', probeFile.path],
        workingDirectory: Directory(coreDir).existsSync() ? coreDir : null,
        runInShell: false,
      );
      unawaited(tempProc.stdout.drain<void>());
      unawaited(tempProc.stderr.drain<void>());
      unawaited(tempProc.exitCode.then((_) => probeExited = true));
      final ready = await _waitForClashApi(_probeClashPort, exited: () => probeExited);
      if (!ready) return const {};
      return await _clashGroupDelay(_probeClashPort, group, timeoutMs: timeoutMs);
    } on Object {
      return const {};
    } finally {
      try {
        tempProc?.kill(ProcessSignal.sigterm);
      } on Object {
        // ignore
      }
      try {
        tempXrayProc?.kill(ProcessSignal.sigterm);
      } on Object {
        // ignore
      }
    }
  }

  Future<bool> _waitForClashApi(int port, {required bool Function() exited}) async {
    for (var i = 0; i < 24; i++) {
      if (exited()) return false;
      final client = HttpClient()..connectionTimeout = const Duration(milliseconds: 250);
      try {
        final req = await client.getUrl(Uri.parse('http://127.0.0.1:$port/version'));
        final res = await req.close().timeout(const Duration(milliseconds: 300));
        await res.drain<void>();
        if (res.statusCode == 200) return true;
      } on Object {
        // Not bound yet
      } finally {
        client.close(force: true);
      }
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
    return false;
  }

  Future<Map<String, int>> _clashGroupDelay(int port, String group, {required int timeoutMs}) async {
    // In sing-box 1.14.4, /group/<group>/delay can return empty `{}` while the urltest group's
    // startup check is still in flight. Querying /proxies/<group> for its member tags and probing
    // each tag concurrently via /proxies/<tag>/delay gives reliable real HTTP 204 latency every time.
    final members = await _clashGroupMembers(port, group);
    if (members.isEmpty) {
      return _clashLegacyGroupDelay(port, group, timeoutMs: timeoutMs);
    }

    final results = <String, int>{};
    await Future.wait([
      for (final tag in members)
        _clashSingleProxyDelay(port, tag, timeoutMs: timeoutMs).then((ms) {
          if (ms != null && ms > 0) results[tag] = ms;
        }),
    ]);
    return results;
  }

  Future<List<String>> _clashGroupMembers(int port, String group) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
    try {
      final req = await client.getUrl(Uri.parse('http://127.0.0.1:$port/proxies/${Uri.encodeComponent(group)}'));
      final res = await req.close().timeout(const Duration(seconds: 2));
      if (res.statusCode != 200) return const [];
      final body = await res.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['all'] is List) {
        return [
          for (final item in decoded['all'] as List)
            if (item is String && item.isNotEmpty && item != 'auto' && item != 'direct') item,
        ];
      }
      return const [];
    } on Object {
      return const [];
    } finally {
      client.close(force: true);
    }
  }

  Future<int?> _clashSingleProxyDelay(int port, String tag, {required int timeoutMs}) async {
    // Plain HTTP 204 endpoints match V2Box/v2rayNG latency (avoids +150-300ms double-TLS overhead)
    const testUrls = [
      'http://www.gstatic.com/generate_204',
      'http://cp.cloudflare.com/generate_204',
    ];
    for (final testUrl in testUrls) {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
      try {
        final uri = Uri.parse(
          'http://127.0.0.1:$port/proxies/${Uri.encodeComponent(tag)}/delay'
          '?url=${Uri.encodeQueryComponent(testUrl)}&timeout=$timeoutMs',
        );
        final req = await client.getUrl(uri);
        final res = await req.close().timeout(Duration(milliseconds: timeoutMs + 1500));
        final body = await res.transform(utf8.decoder).join();
        if (res.statusCode == 200) {
          final decoded = jsonDecode(body);
          if (decoded is Map && decoded['delay'] is num) {
            final ms = (decoded['delay'] as num).toInt();
            if (ms > 0) return ms;
          }
        }
      } on Object {
        // Try fallback URL
      } finally {
        client.close(force: true);
      }
    }
    return null;
  }

  Future<Map<String, int>> _clashLegacyGroupDelay(int port, String group, {required int timeoutMs}) async {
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
