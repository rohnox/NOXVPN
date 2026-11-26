import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/protocols/protocol_settings.dart';
import 'package:vpn_app/core/routing/route_config.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/share/proxy_share.dart';
import 'package:vpn_app/core/tunnel/singbox_config.dart';

final _wg =
    '[Interface]\nPrivateKey = ${base64.encode(List.filled(32, 1))}\nAddress = 10.0.0.2/32\nMTU = 1420\n'
    '[Peer]\nPublicKey = ${base64.encode(List.filled(32, 2))}\nEndpoint = wg.example.com:51820\nPersistentKeepalive = 25\n';
const _ovpn = 'client\ndev tun\nproto tcp-client\nremote o.example.com 1194\n<ca>\nCA\n</ca>\n';

void main() {
  test('"as the file" changes nothing; settings survive encode / decode; junk falls back', () {
    final wg = VpnFile.parse(_wg).toSpec();
    expect(applyProtocolSettings(wg, wg.outbound, const ProtocolSettings()), wg.outbound);
    const p = ProtocolSettings(wgMtu: 1280, ovpnTlsMin: '1.0', ovpnLegacyCerts: true, hy2Down: 50);
    final back = ProtocolSettings.decode(p.encode());
    expect(back.encode(), p.encode());
    expect(ProtocolSettings.decode('{"wgMtu": 5, "ovpnTlsMin": "9.9"}').isDefault, isTrue);
    expect(ProtocolSettings.decode('not json').isDefault, isTrue);
    // back to "as the file" for one field
    expect(p.change(wgMtu: null).wgMtu, isNull);
    expect(p.change(wgMtu: null).ovpnTlsMin, '1.0');
  });

  test('each protocol gets only its own overrides', () {
    const p = ProtocolSettings(
      wgMtu: 1280,
      wgKeepalive: 0,
      ovpnTlsMin: '1.0',
      ovpnLegacyCerts: true,
      hy2Up: 20,
      hy2Down: 50,
      tuicCongestion: 'cubic',
      tuicUdpRelay: 'quic',
    );
    final wg = VpnFile.parse(_wg).toSpec();
    final w = applyProtocolSettings(wg, wg.outbound, p);
    expect(w['mtu'], 1280);
    expect(((w['peers']! as List).single as Map).containsKey('persistent_keepalive_interval'), isFalse); // 0 = off
    final ov = VpnFile.parse(_ovpn).toSpec();
    final tls = applyProtocolSettings(ov, ov.outbound, p)['tls']! as Map;
    expect(tls['version_min'], '1.0');
    expect(tls['certificate_profile'], 'insecure');
    expect(tls['remote_certificate_tls'], 'none'); // the file's own values stay
    final hy = parseShareLink('hysteria2://pw@hy.example.com:443?sni=hy.example.com#H');
    final h = applyProtocolSettings(hy, hy.outbound, p);
    expect((h['up_mbps'], h['down_mbps']), (20, 50));
    final tu = parseShareLink('tuic://0b8a1f2c-1111-4a2b-9c3d-123456789abc:pw@t.example.com:443#T');
    final u = applyProtocolSettings(tu, tu.outbound, p);
    expect((u['congestion_control'], u['udp_relay_mode']), ('cubic', 'quic'));
    final tr = parseShareLink('trojan://pw@tr.example.com:443#TR');
    expect(applyProtocolSettings(tr, tr.outbound, p), tr.outbound);
  });

  test('protocol settings reach both the tunnel and the delay-test config', () {
    final wg = VpnFile.parse(_wg).toSpec();
    const p = ProtocolSettings(wgMtu: 1280);
    final tunnel = tunnelConfigMap([wg], net: const NetOptions(protocols: p));
    expect(((tunnel['endpoints']! as List).single as Map)['mtu'], 1280);
    final probe = jsonDecode(buildProbeConfig([wg], protocols: p)) as Map<String, dynamic>;
    expect(((probe['endpoints'] as List).single as Map<String, dynamic>)['mtu'], 1280);
  });

  test('sharing adds one SOCKS5+HTTP port with a login, and keeps the LAN out of the tunnel', () {
    final tr = parseShareLink('trojan://pw@tr.example.com:443#TR');
    const share = ShareSettings(enabled: true, port: 10808, user: 'uabcd', pass: 'secret1234');
    final config = tunnelConfigMap([tr], net: const NetOptions(share: share));
    final inbounds = (config['inbounds']! as List).cast<Map<String, Object?>>();
    expect(inbounds.map((i) => i['type']), ['tun', 'mixed']);
    expect(inbounds[1], {
      'type': 'mixed',
      'tag': shareInboundTag,
      'listen': '0.0.0.0',
      'listen_port': 10808,
      'users': [
        {'username': 'uabcd', 'password': 'secret1234'},
      ],
    });
    expect(inbounds[0]['route_exclude_address'], ShareSettings.lanRanges);
    // off (the default): no extra inbound, the tunnel is untouched
    final off = tunnelConfigMap([tr]);
    expect((off['inbounds']! as List).length, 1);
    expect(((off['inbounds']! as List).single as Map).containsKey('route_exclude_address'), isFalse);
    // without a password: no users list
    final open = const ShareSettings(enabled: true, auth: false).inbound();
    expect(open.containsKey('users'), isFalse);
  });

  test('share settings survive encode / decode; a bad port falls back; logins are easy to type', () {
    const s = ShareSettings(enabled: true, port: 20000, auth: true, user: 'u1', pass: 'p1');
    expect(ShareSettings.decode(s.encode()).encode(), s.encode());
    expect(ShareSettings.decode('{"port": 80}').port, ShareSettings.defaultPort);
    final token = randomToken(10, random: Random(1));
    expect(token, hasLength(10));
    expect(token, matches(RegExp(r'^[a-z2-9]+$')));
    expect(token, isNot(matches(RegExp('[01ilo]'))));
  });
}
