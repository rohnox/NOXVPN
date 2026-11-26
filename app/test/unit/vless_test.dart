import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/tunnel/vless.dart';

import '../helpers.dart';

void main() {
  test('REALITY + vision link', () {
    final p = parseVless(sampleRealityLink);
    expect(p.uuid, '0b8a1f2c-1111-4a2b-9c3d-123456789abc');
    expect(p.host, 'vl.example.com');
    expect(p.port, 443);
    expect(p.security, 'reality');
    expect(p.sni, 'www.microsoft.com');
    expect(p.fingerprint, 'chrome');
    expect(p.publicKey, 'jNXHt1yRo0vDuchQlIP6Z0ZvjT3KtzVI-T4E7RoLJS0');
    expect(p.shortId, '0123abcd');
    expect(p.flow, 'xtls-rprx-vision');
    expect(p.transport, 'tcp');
    expect(p.name, 'Germany · 1');
    expect(p.protocolLabel, 'VLESS · REALITY');
  });

  test('TLS + WebSocket link with host header and path', () {
    final p = parseVless(
      'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@1.2.3.4:8443?security=tls&type=ws&path=%2Fws&host=cdn.example.com&alpn=h2,http/1.1&allowInsecure=1#ws',
    );
    expect(p.transport, 'ws');
    expect(p.path, '/ws');
    expect(p.hostHeader, 'cdn.example.com');
    expect(p.alpn, ['h2', 'http/1.1']);
    expect(p.allowInsecure, isTrue);
    expect(p.hostHint, '1.2.•.•');
  });

  test('gRPC, IPv6 host, no name -> host is the name', () {
    final p = parseVless(
      'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@[2001:db8::1]:443?security=tls&type=grpc&serviceName=gun',
    );
    expect(p.host, '2001:db8::1');
    expect(p.transport, 'grpc');
    expect(p.serviceName, 'gun');
    expect(p.name, '2001:db8::1');
  });

  test('plain link without params defaults to tcp / none', () {
    final p = parseVless('vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@a.example.org:2096');
    expect(p.transport, 'tcp');
    expect(p.security, 'none');
  });

  group('rejected links', () {
    void bad(String link, String code) =>
        expect(() => parseVless(link), throwsA(isA<VlessParseException>().having((e) => e.code, 'code', code)));

    test('not vless', () => bad('vmess://abc', 'not_vless'));
    test('bad uuid', () => bad('vless://nope@a.b:443', 'bad_uuid'));
    test('no port', () => bad('vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@a.b', 'bad_port'));
    test(
      'unknown transport',
      () => bad('vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@a.b:443?type=kcp', 'unsupported_transport'),
    );
    test(
      'HTTP/2 cannot be combined with VLESS Encryption (removed from Xray)',
      () => bad(
        'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@a.b:443?type=h2&encryption=mlkem768x25519plus.native.0rtt.k',
        'unsupported_transport',
      ),
    );
    test(
      'REALITY without public key',
      () => bad('vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@a.b:443?security=reality&sni=x', 'missing_reality_key'),
    );
  });
}
