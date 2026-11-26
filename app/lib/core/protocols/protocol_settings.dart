import 'dart:convert';

import '../servers/share_link.dart';

/// Settings > Protocol settings: per-protocol options that override what the file / link says.
/// null always means "as the file / link says" (nothing is changed).
class ProtocolSettings {
  const ProtocolSettings({
    this.wgMtu,
    this.wgKeepalive,
    this.ovpnTlsMin,
    this.ovpnLegacyCerts = false,
    this.hy2Up,
    this.hy2Down,
    this.tuicCongestion,
    this.tuicUdpRelay,
  });

  factory ProtocolSettings.decode(String? s) {
    if (s == null || s.isEmpty) return const ProtocolSettings();
    try {
      final j = jsonDecode(s) as Map<String, dynamic>;
      String? str(String k, List<String> allowed) => allowed.contains(j[k]) ? j[k] as String : null;
      int? num(String k, int min, int max) {
        final v = j[k];
        return v is int && v >= min && v <= max ? v : null;
      }

      return ProtocolSettings(
        wgMtu: num('wgMtu', 576, 9000),
        wgKeepalive: num('wgKeepalive', 0, 600),
        ovpnTlsMin: str('ovpnTlsMin', const ['1.0', '1.1', '1.2', '1.3']),
        ovpnLegacyCerts: j['ovpnLegacyCerts'] == true,
        hy2Up: num('hy2Up', 1, 10000),
        hy2Down: num('hy2Down', 1, 10000),
        tuicCongestion: str('tuicCongestion', tuicCongestions),
        tuicUdpRelay: str('tuicUdpRelay', const ['native', 'quic']),
      );
    } on Object {
      return const ProtocolSettings();
    }
  }

  static const tuicCongestions = ['bbr', 'cubic', 'new_reno'];

  /// WireGuard tunnel MTU (smaller helps on mobile / PPPoE paths).
  final int? wgMtu;

  /// WireGuard keepalive in seconds (keeps NAT mappings open); 0 = off.
  final int? wgKeepalive;

  /// OpenVPN: lowest TLS version accepted (old servers may need 1.0).
  final String? ovpnTlsMin;

  /// OpenVPN: accept old certificates (SHA-1 / MD5 / small keys) of routers that cannot be updated.
  final bool ovpnLegacyCerts;

  /// Hysteria2 bandwidth in Mbit/s (Brutal congestion); null = automatic (BBR).
  final int? hy2Up, hy2Down;

  final String? tuicCongestion;
  final String? tuicUdpRelay;

  bool get isDefault => encode() == const ProtocolSettings().encode();

  String encode() => jsonEncode({
    'wgMtu': ?wgMtu,
    'wgKeepalive': ?wgKeepalive,
    'ovpnTlsMin': ?ovpnTlsMin,
    if (ovpnLegacyCerts) 'ovpnLegacyCerts': true,
    'hy2Up': ?hy2Up,
    'hy2Down': ?hy2Down,
    'tuicCongestion': ?tuicCongestion,
    'tuicUdpRelay': ?tuicUdpRelay,
  });

  /// Copy with some fields changed; pass [unset] to go back to "as the file says".
  ProtocolSettings change({
    Object? wgMtu = _keep,
    Object? wgKeepalive = _keep,
    Object? ovpnTlsMin = _keep,
    bool? ovpnLegacyCerts,
    Object? hy2Up = _keep,
    Object? hy2Down = _keep,
    Object? tuicCongestion = _keep,
    Object? tuicUdpRelay = _keep,
  }) {
    T? pick<T>(Object? v, T? old) => identical(v, _keep) ? old : v as T?;
    return ProtocolSettings(
      wgMtu: pick(wgMtu, this.wgMtu),
      wgKeepalive: pick(wgKeepalive, this.wgKeepalive),
      ovpnTlsMin: pick(ovpnTlsMin, this.ovpnTlsMin),
      ovpnLegacyCerts: ovpnLegacyCerts ?? this.ovpnLegacyCerts,
      hy2Up: pick(hy2Up, this.hy2Up),
      hy2Down: pick(hy2Down, this.hy2Down),
      tuicCongestion: pick(tuicCongestion, this.tuicCongestion),
      tuicUdpRelay: pick(tuicUdpRelay, this.tuicUdpRelay),
    );
  }
}

const Object _keep = Object();

/// The server's outbound / endpoint with the user's protocol settings applied. Other protocols
/// (VLESS, VMess, Trojan, Shadowsocks) are returned unchanged: their TLS fingerprint, fragment
/// and mux live in Settings > Connection.
Map<String, Object?> applyProtocolSettings(ServerSpec s, Map<String, Object?> out, ProtocolSettings p) {
  if (p.isDefault) return out;
  final o = Map<String, Object?>.of(out);
  switch (s.protocol) {
    case 'wireguard':
      if (p.wgMtu != null) o['mtu'] = p.wgMtu;
      if (p.wgKeepalive != null && o['peers'] is List) {
        o['peers'] = [
          for (final peer in o['peers']! as List)
            {...(peer as Map).cast<String, Object?>(), 'persistent_keepalive_interval': p.wgKeepalive}
              ..removeWhere((k, v) => k == 'persistent_keepalive_interval' && v == 0),
        ];
      }
    case 'openvpn':
      if ((p.ovpnTlsMin != null || p.ovpnLegacyCerts) && o['tls'] is Map) {
        o['tls'] = {
          ...(o['tls']! as Map).cast<String, Object?>(),
          'version_min': ?p.ovpnTlsMin,
          if (p.ovpnLegacyCerts) 'certificate_profile': 'insecure',
        };
      }
    case 'hysteria2':
      if (p.hy2Up != null) o['up_mbps'] = p.hy2Up;
      if (p.hy2Down != null) o['down_mbps'] = p.hy2Down;
    case 'tuic':
      if (p.tuicCongestion != null) o['congestion_control'] = p.tuicCongestion;
      if (p.tuicUdpRelay != null) o['udp_relay_mode'] = p.tuicUdpRelay;
  }
  return o;
}
