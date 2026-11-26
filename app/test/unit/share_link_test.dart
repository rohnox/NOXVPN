import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/servers/share_link.dart';

import '../helpers.dart';

const _uuid = '0b8a1f2c-1111-4a2b-9c3d-123456789abc';

void main() {
  void rejects(String link, String code) =>
      expect(() => parseShareLink(link), throwsA(isA<ShareLinkException>().having((e) => e.code, 'code', code)));

  test('VLESS goes through the phase-1 parser', () {
    final s = parseShareLink(sampleRealityLink);
    expect(s.protocol, 'vless');
    expect(s.protocolLabel, 'VLESS · REALITY');
    expect((s.outbound['tls'] as Map)['reality'], isNotNull);
    expect(s.outbound.containsKey('tag'), isFalse);
  });

  test('VMess (base64 JSON) with WebSocket + TLS', () {
    final j = {
      'v': '2',
      'ps': 'Iran-VMess',
      'add': 'vm.example.com',
      'port': '443',
      'id': _uuid,
      'aid': '0',
      'scy': 'auto',
      'net': 'ws',
      'path': '/ray',
      'host': 'cdn.example.com',
      'tls': 'tls',
      'sni': 'cdn.example.com',
    };
    final s = parseShareLink('vmess://${base64.encode(utf8.encode(jsonEncode(j)))}');
    expect(s.protocol, 'vmess');
    expect(s.name, 'Iran-VMess');
    expect(s.outbound['uuid'], _uuid);
    expect((s.outbound['transport'] as Map)['path'], '/ray');
    expect((s.outbound['tls'] as Map)['server_name'], 'cdn.example.com');
  });

  test('VMess over mKCP is refused (no such transport in sing-box)', () {
    final j = {'add': 'a.b', 'port': 1, 'id': _uuid, 'net': 'kcp'};
    rejects('vmess://${base64.encode(utf8.encode(jsonEncode(j)))}', 'unsupported_transport');
  });

  test('Trojan with gRPC', () {
    final s = parseShareLink(
      'trojan://p%40ss@tr.example.com:443?security=tls&type=grpc&serviceName=gun&sni=tr.example.com#TR',
    );
    expect(s.protocol, 'trojan');
    expect(s.outbound['password'], 'p@ss');
    expect((s.outbound['transport'] as Map)['service_name'], 'gun');
    expect(s.name, 'TR');
  });

  test('Shadowsocks SIP002 and legacy formats', () {
    final userinfo = base64Url.encode(utf8.encode('chacha20-ietf-poly1305:secret')).replaceAll('=', '');
    final a = parseShareLink('ss://$userinfo@ss.example.com:8388#SS1');
    expect(a.outbound['method'], 'chacha20-ietf-poly1305');
    expect(a.outbound['password'], 'secret');
    expect(a.port, 8388);
    final legacy = base64.encode(utf8.encode('aes-256-gcm:pw@1.2.3.4:443'));
    final b = parseShareLink('ss://$legacy#Old');
    expect(b.host, '1.2.3.4');
    expect(b.outbound['method'], 'aes-256-gcm');
    rejects('ss://${base64.encode(utf8.encode('rc5-nope:pw'))}@a.b:1', 'unsupported_method');
  });

  test('Hysteria2 with salamander obfuscation', () {
    final s = parseShareLink(
      'hysteria2://authpw@hy.example.com:8443?sni=hy.example.com&obfs=salamander&obfs-password=x&insecure=1#HY',
    );
    expect(s.protocol, 'hysteria2');
    expect(s.outbound['password'], 'authpw');
    expect((s.outbound['obfs'] as Map)['type'], 'salamander');
    expect((s.outbound['tls'] as Map)['insecure'], isTrue);
    expect(parseShareLink('hy2://a@b.example.com:1').protocol, 'hysteria2');
  });

  test('TUIC v5', () {
    final s = parseShareLink(
      'tuic://$_uuid:pw@tu.example.com:443?congestion_control=bbr&alpn=h3&sni=tu.example.com#TU',
    );
    expect(s.protocol, 'tuic');
    expect(s.outbound['uuid'], _uuid);
    expect(s.outbound['password'], 'pw');
    expect(s.outbound['congestion_control'], 'bbr');
  });

  group('VLESS Encryption (Xray only)', () {
    final base = 'vless://$_uuid@ve.example.com:443?type=tcp&security=none&flow=xtls-rprx-vision';
    final mlkemKey = 'A' * 1579; // ML-KEM-768 client key size (base64)
    final x25519Key = 'B' * 43;

    test('ML-KEM-768 goes to Xray with the key unchanged', () {
      final s = parseShareLink('$base&encryption=mlkem768x25519plus.native.0rtt.$mlkemKey#PQ');
      expect(s.engine, engineXray);
      expect(s.badge, 'ML-KEM-768');
      expect(s.protocolLabel, 'VLESS · ML-KEM-768');
      final user = (((s.outbound['settings'] as Map)['vnext'] as List).single as Map)['users'] as List;
      expect((user.single as Map)['encryption'], 'mlkem768x25519plus.native.0rtt.$mlkemKey');
      expect((user.single as Map)['flow'], 'xtls-rprx-vision');
      expect((s.outbound['streamSettings'] as Map)['network'], 'raw');
    });

    test('X25519 is labelled as such; "none" stays on sing-box', () {
      expect(parseShareLink('$base&encryption=mlkem768x25519plus.xorpub.1rtt.$x25519Key').badge, 'X25519');
      final plain = parseShareLink('$base&encryption=none');
      expect(plain.engine, engineSingBox);
      expect(plain.badge, isEmpty);
    });

    test('unknown encryption schemes are refused', () {
      rejects('$base&encryption=aes-128-gcm', 'unsupported_encryption');
      rejects('$base&encryption=mlkem768x25519plus.native', 'unsupported_encryption');
    });
  });

  test('VLESS XHTTP + REALITY goes to Xray with mode, extra and pqv', () {
    final extra = Uri.encodeQueryComponent('{"xPaddingBytes":"100-1000"}');
    final s = parseShareLink(
      'vless://$_uuid@xh.example.com:443?type=xhttp&path=%2Fxh&host=cdn.example.com&mode=packet-up&extra=$extra'
      '&security=reality&pbk=PUBKEY&sid=ab12&sni=www.example.com&fp=firefox&pqv=PQVKEY&spx=%2F#XH',
    );
    expect(s.engine, engineXray);
    expect(s.protocolLabel, 'VLESS · REALITY · XHTTP');
    final st = s.outbound['streamSettings'] as Map;
    expect(st['network'], 'xhttp');
    expect(st['xhttpSettings'], {
      'path': '/xh',
      'host': 'cdn.example.com',
      'mode': 'packet-up',
      'extra': {'xPaddingBytes': '100-1000'},
    });
    final r = st['realitySettings'] as Map;
    expect(r['publicKey'], 'PUBKEY');
    expect(r['mldsa65Verify'], 'PQVKEY');
    expect(r['fingerprint'], 'firefox');
    expect(r['serverName'], 'www.example.com');
  });

  test('later protocols are named, unknown ones refused', () {
    rejects('socks://abc@1.2.3.4:1080', 'later_protocol');
    // WireGuard is supported since 0.11; a link with a broken key is refused as a bad link
    rejects('wireguard://abc@1.2.3.4:51820', 'bad_link');
    rejects('foo://bar', 'unknown_scheme');
  });

  test('duplicates share a key, different servers do not', () {
    expect(parseShareLink(sampleRealityLink).dedupKey, parseShareLink(sampleRealityLink).dedupKey);
    expect(
      parseShareLink(sampleRealityLink).dedupKey,
      isNot(parseShareLink(sampleRealityLink.replaceFirst(':443', ':8443')).dedupKey),
    );
  });
}
