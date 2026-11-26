import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// The native tunnel (Android VpnService + sing-box). Abstract so tests can fake it.
abstract interface class TunnelPlatform {
  /// Shows the system VPN permission dialog if needed. True when the app may start a VPN.
  Future<bool> prepare();

  /// [xray]: Xray-core config for servers sing-box cannot speak (started first), or null.
  /// [engine]: omitted / `sing-box` = [config] is a sing-box config; `openvpn3` = [config] is the OpenVPN 3
  /// engine's request JSON (openvpn_engine.dart).
  Future<void> start({required String config, required String name, String? xray, String? engine});

  /// Which optional engines this build contains, e.g. `{'openvpn3': true}`. Empty when unknown (no native side).
  Future<Map<String, bool>> engines();
  Future<void> stop();
  Future<Map<String, Object?>> snapshot();

  /// Real delay through each server with the core's urltest. [config] (+ [xray]) is the test-mode
  /// config (ignored while the tunnel runs; then [group] of the running core is tested).
  /// Returns outbound tag -> delay in ms (0 = no answer).
  Future<Map<String, int>> probe({String? config, String? xray, required String group, int timeoutMs});

  /// Switches a selector group of the running core (e.g. "proxy" -> "s2" or "auto").
  Future<void> selectOutbound({required String group, required String tag});

  /// The outbound a group of the running core is using now (e.g. "auto" -> "s1"), or null.
  Future<String?> groupSelected(String group);

  /// One map per real state / traffic change from the service.
  Stream<Map<String, Object?>> get events;

  /// The app's private files folder (rule lists for the core live under it).
  Future<String?> filesDir();

  /// Apps with a launcher icon, for the per-app split tunnel.
  Future<List<AppInfo>> listApps();

  /// Opens Android's VPN settings (Always-on / block connections without VPN). False if it could not.
  Future<bool> openVpnSettings();

  /// How often the core reports traffic: 1 s while the numbers are on screen, slower otherwise, null =
  /// not at all (app in the background). The counters are cumulative, so pausing loses nothing.
  Future<void> setStatsInterval(Duration? every);
}

class AppInfo {
  const AppInfo({required this.package, required this.label, this.system = false, this.icon});

  final String package;
  final String label;
  final bool system;

  /// PNG bytes of the launcher icon.
  final Uint8List? icon;
}

class ChannelTunnelPlatform implements TunnelPlatform {
  static const _methods = MethodChannel('app.vpnclient/tunnel');
  static const _events = EventChannel('app.vpnclient/tunnel/events');

  late final Stream<Map<String, Object?>> _stream = _events
      .receiveBroadcastStream()
      .map((e) => Map<String, Object?>.from(e as Map))
      .asBroadcastStream();

  @override
  Future<bool> prepare() async => (await _methods.invokeMethod<bool>('prepare')) ?? false;

  @override
  Future<void> start({required String config, required String name, String? xray, String? engine}) =>
      _methods.invokeMethod<void>('start', {'config': config, 'name': name, 'xray': xray, 'engine': ?engine});

  @override
  Future<Map<String, bool>> engines() async {
    try {
      final r = await _methods.invokeMethod<Map<Object?, Object?>>('engines');
      return {for (final e in (r ?? const {}).entries) e.key! as String: e.value == true};
    } on Object {
      return const {};
    }
  }

  @override
  Future<void> stop() => _methods.invokeMethod<void>('stop');

  @override
  Future<Map<String, Object?>> snapshot() async =>
      Map<String, Object?>.from((await _methods.invokeMethod<Map<Object?, Object?>>('snapshot')) ?? const {});

  @override
  Future<Map<String, int>> probe({String? config, String? xray, required String group, int timeoutMs = 15000}) async {
    final r = await _methods.invokeMethod<Map<Object?, Object?>>('probe', {
      'config': config,
      'xray': xray,
      'group': group,
      'timeoutMs': timeoutMs,
    });
    return {for (final e in (r ?? const {}).entries) e.key! as String: (e.value as num?)?.toInt() ?? 0};
  }

  @override
  Future<void> selectOutbound({required String group, required String tag}) =>
      _methods.invokeMethod<void>('selectOutbound', {'group': group, 'tag': tag});

  @override
  Future<String?> groupSelected(String group) => _methods.invokeMethod<String>('groupSelected', {'group': group});

  @override
  Stream<Map<String, Object?>> get events => _stream;

  @override
  Future<String?> filesDir() => _methods.invokeMethod<String>('filesDir');

  @override
  Future<List<AppInfo>> listApps() async {
    final r = await _methods.invokeMethod<List<Object?>>('listApps') ?? const [];
    return [
      for (final e in r.cast<Map<Object?, Object?>>())
        AppInfo(
          package: e['package']! as String,
          label: e['label'] as String? ?? e['package']! as String,
          system: e['system'] as bool? ?? false,
          icon: e['icon'] as Uint8List?,
        ),
    ];
  }

  @override
  Future<bool> openVpnSettings() async => (await _methods.invokeMethod<bool>('openVpnSettings')) ?? false;

  @override
  Future<void> setStatsInterval(Duration? every) =>
      _methods.invokeMethod<void>('setStatsInterval', {'ms': every?.inMilliseconds ?? 0});
}

/// Public IP as seen from the internet, with the source of the answer.
class IpInfo {
  const IpInfo(this.ip, this.country);

  final String ip;
  final String? country;
}

abstract interface class IpChecker {
  /// Null when the check could not complete (reported honestly as "unknown").
  Future<IpInfo?> lookup({Duration timeout});
}

/// Uses Cloudflare's public trace endpoint (no account, no tracking id).
/// Source shown in the UI: "1.1.1.1/cdn-cgi/trace".
class CloudflareIpChecker implements IpChecker {
  static const source = '1.1.1.1/cdn-cgi/trace';

  @override
  Future<IpInfo?> lookup({Duration timeout = const Duration(seconds: 8)}) async {
    final client = HttpClient()
      ..connectionTimeout = timeout
      ..findProxy = (_) => 'DIRECT';
    try {
      final req = await client.getUrl(Uri.parse('https://1.1.1.1/cdn-cgi/trace')).timeout(timeout);
      final res = await req.close().timeout(timeout);
      if (res.statusCode != 200) return null;
      final body = await res.transform(utf8.decoder).join().timeout(timeout);
      return parseTrace(body);
    } on Object {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}

/// Parses "key=value" lines of the Cloudflare trace response.
IpInfo? parseTrace(String body) {
  String? ip, loc;
  for (final line in const LineSplitter().convert(body)) {
    final i = line.indexOf('=');
    if (i <= 0) continue;
    final k = line.substring(0, i), v = line.substring(i + 1).trim();
    if (k == 'ip') ip = v;
    if (k == 'loc') loc = v;
  }
  return ip == null || ip.isEmpty ? null : IpInfo(ip, loc);
}
