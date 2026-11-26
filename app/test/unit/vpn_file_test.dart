import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/tunnel/singbox_config.dart';

// made-up keys and certificates (never real ones)
final _priv = base64.encode(List.filled(32, 1));
final _pub = base64.encode(List.filled(32, 2));
final _psk = base64.encode(List.filled(32, 3));
const _pem = '-----BEGIN CERTIFICATE-----\nMIIBfake\n-----END CERTIFICATE-----';
const _keyPem = '-----BEGIN PRIVATE KEY-----\nMIIBfake\n-----END PRIVATE KEY-----';

String wgConf({String extra = ''}) =>
    '[Interface]\r\nPrivateKey = $_priv\r\nAddress = 10.7.0.2, fd00::2/128\r\nDNS = 1.1.1.1\r\nMTU = 1380\r\n$extra\r\n'
    '[Peer]\r\nPublicKey = $_pub\r\nPresharedKey = $_psk\r\nAllowedIPs = 0.0.0.0/0, ::/0\r\n'
    'Endpoint = wg.example.com:51820\r\nPersistentKeepalive = 25\r\n';

/// What MikroTik RouterOS 6 exports: TCP, CBC cipher, SHA1, login, no remote-cert-tls.
const mikrotik =
    '# RouterOS\nclient\ndev tun\nproto tcp-client\nremote ovpn.example.com 1194\nnobind\npersist-key\n'
    'cipher AES-256-CBC\nauth SHA1\nauth-user-pass\nverb 3\n<ca>\n$_pem\n</ca>\n<cert>\n$_pem\n</cert>\n<key>\n$_keyPem\n</key>\n';

void main() {
  group('WireGuard', () {
    test('wg-quick file -> sing-box endpoint (DNS line left to the app settings)', () {
      final f = VpnFile.parse(wgConf(), fileName: 'C:/dl/Home Router.conf');
      expect(f.kind, vpnKindWireGuard);
      expect(f.name, 'Home Router');
      final s = f.toSpec();
      expect(s.isEndpoint, isTrue);
      expect(s.protocolLabel, 'WireGuard');
      expect(s.host, 'wg.example.com');
      expect(s.port, 51820);
      final o = s.outbound;
      expect(o['type'], 'wireguard');
      expect(o['address'], ['10.7.0.2/32', 'fd00::2/128']);
      expect(o['private_key'], _priv);
      expect(o['mtu'], 1380);
      final peer = (o['peers']! as List).single as Map;
      expect(peer, containsPair('pre_shared_key', _psk));
      expect(peer, containsPair('persistent_keepalive_interval', 25));
      expect(peer['allowed_ips'], ['0.0.0.0/0', '::/0']);
      expect(o.containsKey('dns'), isFalse);
    });

    test('broken or AmneziaWG files are refused with a reason', () {
      expect(
        () => VpnFile.parse(wgConf(extra: 'Jc = 4\nJmin = 40')),
        throwsA(isA<VpnFileException>().having((e) => e.code, 'code', 'wg_amnezia')),
      );
      expect(
        () => VpnFile.parse(wgConf().replaceAll(_pub, 'short')),
        throwsA(isA<VpnFileException>().having((e) => e.detail, 'field', 'PublicKey')),
      );
      expect(
        () => VpnFile.parse(wgConf().replaceAll(RegExp(r'Endpoint.*\r\n'), '')),
        throwsA(isA<VpnFileException>().having((e) => e.detail, 'field', 'Endpoint')),
      );
    });

    test('wireguard:// links are servers too (no longer "later")', () {
      final link =
          'wireguard://${Uri.encodeComponent(_priv)}@1.2.3.4:2408?publickey=${Uri.encodeComponent(_pub)}'
          '&address=172.16.0.2/32,2606:4700::2&reserved=1,2,3&mtu=1280#WARP';
      final s = parseShareLink(link);
      expect(s.protocol, 'wireguard');
      expect(s.name, 'WARP');
      expect(s.outbound['address'], ['172.16.0.2/32', '2606:4700::2/128']);
      expect(((s.outbound['peers']! as List).single as Map)['reserved'], [1, 2, 3]);
      expect(specFromStored(link).outbound, s.outbound);
    });
  });

  group('OpenVPN', () {
    test('MikroTik export: TCP, CBC as fallback, SHA1, login asked, no forced cert purpose', () {
      final f = VpnFile.parse(mikrotik.replaceAll('\n', '\r\n'), fileName: 'office.ovpn');
      expect(f.kind, vpnKindOpenVpn);
      expect(f.name, 'office');
      expect(f.asksLogin, isTrue);
      expect(f.needsLogin, isTrue);
      final s = f.copyWith(username: 'u1', password: 'p 1').toSpec();
      expect(s.protocolLabel, 'OpenVPN · TCP');
      final o = s.outbound;
      expect(o['type'], 'openvpn-client');
      expect(o['server'], 'ovpn.example.com');
      expect(o['server_port'], 1194);
      expect(o['network'], 'tcp');
      expect(o['username'], 'u1');
      expect(o['password'], 'p 1');
      expect(o['data_ciphers'], ['AES-256-GCM', 'AES-128-GCM', 'CHACHA20-POLY1305', 'AES-256-CBC']);
      expect(o['data_ciphers_fallback'], 'AES-256-CBC');
      expect(o['auth'], 'SHA1');
      expect(o.containsKey('cipher'), isFalse); // static-key only in sing-box
      final tls = o['tls']! as Map;
      expect(tls['certificate'], _pem);
      expect(tls['client_key'], _keyPem);
      expect(tls['remote_certificate_tls'], 'none');
    });

    test('panel file: several remotes, tls-crypt, tls-auth direction, verify-x509-name', () {
      const text =
          'client\ndev tun\nproto udp\nremote a.example.com 1194\nremote b.example.com 443 tcp\nremote-random\n'
          'remote-cert-tls server\nverify-x509-name "vpn server"\nkey-direction 1\ndata-ciphers AES-128-GCM\n'
          'keepalive 10 60\nreneg-sec 0\ncomp-lzo no\n<ca>\n$_pem\n</ca>\n<tls-auth>\nKEY\n</tls-auth>\n'
          '<auth-user-pass>\nalice\nsecret\n</auth-user-pass>\n';
      final f = VpnFile.parse(text);
      expect(f.username, 'alice');
      expect(f.needsLogin, isFalse);
      final o = f.toSpec().outbound;
      expect(o['servers'], [
        {'server': 'a.example.com', 'server_port': 1194, 'network': 'udp'},
        {'server': 'b.example.com', 'server_port': 443, 'network': 'tcp'},
      ]);
      expect(o.containsKey('server'), isFalse);
      expect(o['remote_random'], isTrue);
      expect(o['data_ciphers'], ['AES-128-GCM']);
      expect(o['ping_interval'], '10s');
      expect(o['ping_restart'], '60s');
      expect(o['renegotiate_disabled'], isTrue);
      expect(o['compression_lzo'], 'no');
      final tls = o['tls']! as Map;
      expect(tls['server_name'], 'vpn server');
      expect(tls['server_name_type'], 'subject'); // OpenVPN's default type
      expect(tls['remote_certificate_tls'], 'server');
      expect(tls['control_wrap'], {'type': 'tls_auth', 'key': 'KEY', 'direction': 'client'});
    });

    test('unusable files say why', () {
      Matcher code(String c) => throwsA(isA<VpnFileException>().having((e) => e.code, 'code', c));
      expect(() => VpnFile.parse('hello world'), code('not_vpn_file'));
      expect(() => VpnFile.parse(mikrotik.replaceFirst('dev tun', 'dev tap')), code('ovpn_tap'));
      expect(() => VpnFile.parse(mikrotik.replaceFirst('remote ovpn.example.com 1194\n', '')), code('ovpn_no_remote'));
      expect(() => VpnFile.parse('client\nremote x.example.com\nca ca.crt\n'), code('ovpn_file_ref'));
      expect(() => VpnFile.parse(mikrotik.replaceFirst(RegExp(r'<ca>[\s\S]*</ca>\n'), '')), code('ovpn_no_ca'));
    });

    test('stored as the original file + login; restores and renames', () {
      final f = VpnFile.parse(mikrotik, fileName: 'a.ovpn').copyWith(username: 'u', password: 'p');
      final stored = f.encode();
      expect(VpnFile.isStored(stored), isTrue);
      final back = specFromStored(stored);
      expect(back.outbound, f.toSpec().outbound);
      final renamed = VpnFile.decode(renameStored(stored, 'Office')!);
      expect(renamed.name, 'Office');
      expect(renamed.username, 'u');
    });
  });

  test('profiles go to sing-box "endpoints" under the usual tags, other servers stay outbounds', () {
    final ovpn = VpnFile.parse(mikrotik).copyWith(username: 'u', password: 'p').toSpec();
    final wg = VpnFile.parse(wgConf()).toSpec();
    final config = tunnelConfigMap([parseShareLink('trojan://pw@tr.example.com:443#TR'), ovpn, wg]);
    final outbounds = (config['outbounds']! as List).cast<Map<String, Object?>>();
    final endpoints = (config['endpoints']! as List).cast<Map<String, Object?>>();
    expect(endpoints.map((e) => (e['tag'], e['type'])), [('s1', 'openvpn-client'), ('s2', 'wireguard')]);
    expect(outbounds.map((o) => o['tag']), isNot(contains('s1')));
    expect(outbounds.firstWhere((o) => o['tag'] == proxyTag)['outbounds'], [autoTag, 's0', 's1', 's2']);
    // a config without profiles has no "endpoints" key at all
    expect(tunnelConfigMap([parseShareLink('trojan://pw@tr.example.com:443#TR')]).containsKey('endpoints'), isFalse);
  });

  // Bug 0.12.0: WireGuard never even sent its handshake on networks without IPv6 (most of Iran):
  // sing-box's default WireGuard socket is IPv4+IPv6 and dies when the IPv6 half fails.
  test('WireGuard goes out through its own (non-empty) direct outbound; OpenVPN is left alone', () {
    final ovpn = VpnFile.parse(mikrotik).copyWith(username: 'u', password: 'p').toSpec();
    final wg = VpnFile.parse(wgConf()).toSpec();
    final config = tunnelConfigMap([ovpn, wg]);
    final endpoints = (config['endpoints']! as List).cast<Map<String, Object?>>();
    expect(endpoints[0].containsKey('detour'), isFalse);
    expect(endpoints[1]['detour'], wireGuardDirectTag);
    final outbounds = (config['outbounds']! as List).cast<Map<String, Object?>>();
    expect(outbounds.where((o) => o['tag'] == wireGuardDirectTag).single, {
      'type': 'direct',
      'tag': wireGuardDirectTag,
      'connect_timeout': '15s', // anything non-default: sing-box refuses a detour to an empty direct
    });
    // the delay test (probe) config gets the same fix
    final probe = jsonDecode(buildProbeConfig([wg])) as Map<String, dynamic>;
    expect((probe['endpoints'] as List).cast<Map<String, dynamic>>().single['detour'], wireGuardDirectTag);
    expect(
      (probe['outbounds'] as List).cast<Map<String, dynamic>>().map((o) => o['tag']),
      contains(wireGuardDirectTag),
    );
    // no WireGuard, no extra outbound
    expect(
      (tunnelConfigMap([ovpn])['outbounds']! as List).cast<Map<String, Object?>>().map((o) => o['tag']),
      isNot(contains(wireGuardDirectTag)),
    );
  });

  test('a WireGuard file with IPv4 only: IPv6 is refused at once and DNS asks for IPv4 only', () {
    final v4 = VpnFile.parse(wgConf().replaceFirst('Address = 10.7.0.2, fd00::2/128', 'Address = 10.0.0.2/32'))
        .toSpec();
    final config = tunnelConfigMap([v4]);
    expect((config['dns']! as Map)['strategy'], 'ipv4_only');
    final rules = ((config['route']! as Map)['rules']! as List).cast<Map<String, Object?>>();
    final hijack = rules.indexWhere((r) => r['action'] == 'hijack-dns');
    expect(rules[hijack + 1], {'ip_version': 6, 'action': 'reject'});
    // with an IPv6 address, or next to other servers, nothing changes
    final dual = VpnFile.parse(wgConf()).toSpec();
    expect((tunnelConfigMap([dual])['dns']! as Map)['strategy'], 'prefer_ipv4');
    expect(
      (tunnelConfigMap([v4, parseShareLink('trojan://pw@tr.example.com:443#TR')])['dns']! as Map)['strategy'],
      'prefer_ipv4',
    );
  });

  test('renaming a share link changes only its name part', () {
    expect(
      renameStored('trojan://pw@h.example.com:443?security=tls#Old', 'New Name'),
      'trojan://pw@h.example.com:443?security=tls#New%20Name',
    );
    expect(renameStored('{"type":"vless"}', 'x'), isNull);
  });
}
