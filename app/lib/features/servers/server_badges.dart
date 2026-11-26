import '../../core/servers/server_repository.dart';

/// The core that runs a server: Xray-core only for what sing-box lacks (VLESS Encryption,
/// XHTTP); everything else (WireGuard and OpenVPN too) runs inside sing-box.
String coreLabel(ServerRow r) =>
    r.protocol == 'vless' && RegExp('XHTTP|ML-KEM|X25519', caseSensitive: false).hasMatch(r.label)
    ? 'Xray'
    : 'sing-box';

/// [coreLabel], with the OpenVPN core for OpenVPN files once it is visible (see
/// [openVpnCoreVisibleProvider]: flag on and a real tunnel verified). Otherwise an OpenVPN file is
/// honestly a sing-box one.
String coreLabelFor(ServerRow r, {required bool openvpnCore}) =>
    openvpnCore && r.protocol == 'openvpn' ? 'OpenVPN' : coreLabel(r);

/// The chip a server belongs to in the Servers screen's CORE row: the two proxy cores (sing-box, Xray),
/// and WireGuard / OpenVPN as soon as such a file exists in the app (whatever engine finally runs it).
String coreChipFor(ServerRow r) => switch (r.protocol) {
  'wireguard' => 'WireGuard',
  'openvpn' => 'OpenVPN',
  _ => coreLabel(r),
};

/// Short protocol name for filter pills (one per protocol, never a transport).
String protocolName(String protocol) => switch (protocol) {
  'vless' => 'VLESS',
  'vmess' => 'VMess',
  'trojan' => 'Trojan',
  'shadowsocks' => 'Shadowsocks',
  'hysteria2' => 'Hysteria2',
  'tuic' => 'TUIC',
  'wireguard' => 'WireGuard',
  'openvpn' => 'OpenVPN',
  _ => protocol.toUpperCase(),
};

/// Servers without a TCP port to ping (their delay is only known after a real test).
bool isUdpOnly(ServerRow r) =>
    const {'hysteria2', 'tuic', 'wireguard'}.contains(r.protocol) ||
    (r.protocol == 'openvpn' && r.label.toUpperCase().contains('UDP'));

/// Rows whose name, address hint or protocol label contain [query] (case-insensitive).
List<ServerRow> searchServers(List<ServerRow> rows, String query, {String? protocol}) {
  final q = query.trim().toLowerCase();
  return [
    for (final r in rows)
      if ((protocol == null || r.protocol == protocol) &&
          (q.isEmpty ||
              r.name.toLowerCase().contains(q) ||
              r.label.toLowerCase().contains(q) ||
              r.hostHint.toLowerCase().contains(q)))
        r,
  ];
}
