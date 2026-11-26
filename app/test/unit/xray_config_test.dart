import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/tunnel/singbox_config.dart';
import 'package:vpn_app/core/tunnel/xray_config.dart';

import '../helpers.dart';

const _uuid = '0b8a1f2c-1111-4a2b-9c3d-123456789abc';

Map<String, dynamic> _out(Map<String, dynamic> c, String tag) =>
    (c['outbounds'] as List).cast<Map<String, dynamic>>().firstWhere((o) => o['tag'] == tag);

void main() {
  final normal = parseShareLink(sampleRealityLink);
  final pq = parseShareLink(
    'vless://$_uuid@pq.example.com:443?type=tcp&security=none&encryption=mlkem768x25519plus.native.0rtt.${'A' * 1579}#PQ',
  );
  final pqIp = parseShareLink('vless://$_uuid@5.6.7.8:8443?type=xhttp&path=%2F&security=tls&sni=x.example.com#XH');
  const bridge = XrayBridge(ports: {1: 20001, 2: 20002}, user: 'u', password: 'p');

  test('no Xray server -> no Xray config, no ports', () async {
    final b = await XrayBridge.allocate([normal]);
    expect(b.isEmpty, isTrue);
    expect(buildXrayConfig([normal], b), isNull);
  });

  test('ports are picked only for Xray servers, all different, on this machine', () async {
    final b = await XrayBridge.allocate([normal, pq, pqIp]);
    expect(b.ports.keys, [1, 2]);
    expect(b.ports[1], isNot(b.ports[2]));
    expect(b.user.length, 12);
    expect(b.password.length, 24);
  });

  test('sing-box reaches Xray servers through authenticated local SOCKS', () {
    final c = tunnelConfigMap([normal, pq, pqIp], xray: bridge);
    expect(_out(c, 's0')['type'], 'vless');
    expect(_out(c, 's1'), {
      'type': 'socks',
      'server': '127.0.0.1',
      'server_port': 20001,
      'version': '5',
      'username': 'u',
      'password': 'p',
      'tag': 's1',
    });
    expect(_out(c, 's2')['server_port'], 20002);
    // the auto group still covers every server
    expect(_out(c, autoTag)['outbounds'], ['s0', 's1', 's2']);
  });

  test("Xray server names go to the phone's DNS (no loop); IPs need no rule", () {
    final c = tunnelConfigMap([normal, pq, pqIp], xray: bridge);
    final rules = (c['dns'] as Map)['rules'] as List;
    expect(rules.single, {
      'domain': ['pq.example.com'],
      'server': 'system',
    });
    expect((tunnelConfigMap([normal]))['dns'] as Map, isNot(contains('rules')));
  });

  test('an Xray server without a bridge is a programming error, not a silent leak', () {
    expect(() => tunnelConfigMap([pq]), throwsArgumentError);
  });

  test('Xray config: one password-protected SOCKS inbound per server, unmatched traffic dropped', () {
    final x = jsonDecode(buildXrayConfig([normal, pq, pqIp], bridge)!) as Map<String, dynamic>;
    final inbounds = (x['inbounds'] as List).cast<Map<String, dynamic>>();
    expect(inbounds.map((i) => i['port']), [20001, 20002]);
    for (final i in inbounds) {
      expect(i['listen'], '127.0.0.1');
      expect(i['protocol'], 'socks');
      expect((i['settings'] as Map)['auth'], 'password');
    }
    final outs = (x['outbounds'] as List).cast<Map<String, dynamic>>();
    expect(outs.first['protocol'], 'blackhole');
    expect(outs.map((o) => o['tag']), ['block', 'out-1', 'out-2']);
    final rules = ((x['routing'] as Map)['rules'] as List).cast<Map<String, dynamic>>();
    expect(rules.map((r) => [r['inboundTag'], r['outboundTag']]), [
      [
        ['in-1'],
        'out-1',
      ],
      [
        ['in-2'],
        'out-2',
      ],
    ]);
  });

  test('test-mode config uses the bridges too', () {
    final c = jsonDecode(buildProbeConfig([normal, pq], xray: bridge)) as Map<String, dynamic>;
    expect(_out(c, 's1')['type'], 'socks');
  });
}
