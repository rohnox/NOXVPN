import 'dart:async';
import 'dart:io';

import '../protocols/protocol_settings.dart';
import '../routing/net_settings.dart' show AntiCensor;
import '../tunnel/singbox_config.dart';
import '../tunnel/tunnel_platform.dart';
import '../tunnel/xray_config.dart';
import 'share_link.dart';

/// Real measurements only. -1 = no answer.
class ServerTester {
  ServerTester(this._platform);

  final TunnelPlatform _platform;

  /// TCP connect time to the server itself (direct, outside the tunnel when disconnected).
  /// UDP-only servers (Hysteria2 / TUIC / WireGuard / OpenVPN over UDP) have no TCP port:
  /// returns null (not measurable this way; the real delay test still works).
  Future<int?> tcpPing(ServerSpec s, {Duration timeout = const Duration(milliseconds: 2200)}) async {
    if (s.protocol == 'hysteria2' || s.protocol == 'tuic' || s.protocol == 'wireguard') return null;
    if (s.protocol == 'openvpn' && s.transport == 'udp') return null;
    final sw = Stopwatch()..start();
    try {
      final socket = await Socket.connect(s.host, s.port, timeout: timeout);
      sw.stop();
      socket.destroy();
      return sw.elapsedMilliseconds;
    } on Object {
      return -1;
    }
  }

  /// Real HTTP delay (v2rayNG `generate_204`) through a SINGLE server when disconnected.
  /// Returns ms (> 0) or -1 on timeout/error.
  Future<int> realDelayOne(
    ServerSpec spec, {
    int index = 0,
    AntiCensor anti = const AntiCensor(),
    ProtocolSettings protocols = const ProtocolSettings(),
    String delayUrl = urlTestUrl,
    bool skipOpenVpn = false,
  }) async {
    if (skipOpenVpn && spec.protocol == 'openvpn') return -1;
    final bridge = await XrayBridge.allocate([spec]);
    final r = await _platform.probe(
      config: buildProbeConfig(
        [spec],
        xray: bridge,
        anti: anti,
        protocols: protocols,
        delayUrl: delayUrl,
        tagOffset: index,
      ),
      xray: buildXrayConfig([spec], bridge),
      group: probeTag,
      timeoutMs: 6000,
    );
    final d = r[serverTag(index)];
    return (d != null && d > 0) ? d : -1;
  }

  /// Real HTTP 204 delay for a small concurrent batch of servers when disconnected (v2rayNG
  /// `testAllRealPing` style): boots the test core ONCE per batch instead of once per server.
  Future<List<int>> realDelaysBatch(
    List<ServerSpec> specs, {
    int tagOffset = 0,
    AntiCensor anti = const AntiCensor(),
    ProtocolSettings protocols = const ProtocolSettings(),
    String delayUrl = urlTestUrl,
    bool skipOpenVpn = false,
  }) async {
    if (specs.isEmpty) return const [];
    final keep = <int>[
      for (var i = 0; i < specs.length; i++)
        if (!(skipOpenVpn && specs[i].protocol == 'openvpn')) i,
    ];
    if (keep.isEmpty) return List<int>.filled(specs.length, -1);
    final active = [for (final i in keep) specs[i]];
    final bridge = await XrayBridge.allocate(active);
    final r = await _platform.probe(
      config: buildProbeConfig(
        active,
        xray: bridge,
        anti: anti,
        protocols: protocols,
        delayUrl: delayUrl,
        tagOffset: tagOffset,
      ),
      xray: buildXrayConfig(active, bridge),
      group: probeTag,
      timeoutMs: 3800,
    );
    final out = List<int>.filled(specs.length, -1);
    for (var k = 0; k < keep.length; k++) {
      final d = r[serverTag(tagOffset + k)];
      out[keep[k]] = (d != null && d > 0) ? d : -1;
    }
    return out;
  }

  /// Real HTTP delay through each server, measured by sing-box (urltest).
  /// Returns one value per spec, in order (-1 = no answer).
  Future<List<int>> realDelays(
    List<ServerSpec> specs, {
    required bool connected,
    AntiCensor anti = const AntiCensor(),
    ProtocolSettings protocols = const ProtocolSettings(),
    String delayUrl = urlTestUrl,
    bool skipOpenVpn = false,
  }) async {
    if (specs.isEmpty) return const [];
    // With the OpenVPN 3 engine switched on, sing-box is not the core that will carry an OpenVPN file, so its
    // delay would describe the wrong engine: those entries are reported as "no measurement" (-1).
    if (skipOpenVpn && specs.any((s) => s.protocol == 'openvpn')) {
      final keep = [
        for (var i = 0; i < specs.length; i++)
          if (specs[i].protocol != 'openvpn') i,
      ];
      final sub = keep.isEmpty
          ? const <int>[]
          : await realDelays(
              [for (final i in keep) specs[i]],
              connected: connected,
              anti: anti,
              protocols: protocols,
              delayUrl: delayUrl,
            );
      final out = List<int>.filled(specs.length, -1);
      for (var k = 0; k < keep.length; k++) {
        out[keep[k]] = sub[k];
      }
      return out;
    }
    final bridge = connected ? null : await XrayBridge.allocate(specs);
    final r = await _platform.probe(
      config: connected
          ? null
          : buildProbeConfig(specs, xray: bridge, anti: anti, protocols: protocols, delayUrl: delayUrl),
      xray: bridge == null ? null : buildXrayConfig(specs, bridge),
      group: connected ? autoTag : probeTag,
      timeoutMs: 8000 + specs.length * 300,
    );
    return [
      for (var i = 0; i < specs.length; i++)
        switch (r[serverTag(i)]) {
          final int d when d > 0 => d,
          _ => -1,
        },
    ];
  }
}

/// Download / upload speed through the current connection (Cloudflare speed test endpoints).
class SpeedResult {
  const SpeedResult({this.downloadBps, this.uploadBps});

  /// bits per second; null = failed.
  final double? downloadBps, uploadBps;
}

Future<SpeedResult> runSpeedTest({int downloadBytes = 10000000, int uploadBytes = 2000000}) async {
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 10)
    ..findProxy = (_) => 'DIRECT';
  double? down, up;
  try {
    final sw = Stopwatch()..start();
    final req = await client.getUrl(Uri.parse('https://speed.cloudflare.com/__down?bytes=$downloadBytes'));
    final res = await req.close().timeout(const Duration(seconds: 15));
    var got = 0;
    await for (final chunk in res.timeout(const Duration(seconds: 30))) {
      got += chunk.length;
    }
    sw.stop();
    if (got > 0 && sw.elapsedMicroseconds > 0) down = got * 8 / (sw.elapsedMicroseconds / 1e6);
  } on Object {
    down = null;
  }
  try {
    final sw = Stopwatch()..start();
    final req = await client.postUrl(Uri.parse('https://speed.cloudflare.com/__up'));
    req.contentLength = uploadBytes;
    req.add(List<int>.filled(uploadBytes, 0x61));
    final res = await req.close().timeout(const Duration(seconds: 30));
    await res.drain<void>();
    sw.stop();
    if (res.statusCode == 200) up = uploadBytes * 8 / (sw.elapsedMicroseconds / 1e6);
  } on Object {
    up = null;
  } finally {
    client.close(force: true);
  }
  return SpeedResult(downloadBps: down, uploadBps: up);
}
