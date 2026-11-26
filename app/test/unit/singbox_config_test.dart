import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/tunnel/singbox_config.dart';

import '../helpers.dart';

Map<String, dynamic> _out(Map<String, dynamic> c, String tag) =>
    (c['outbounds'] as List).cast<Map<String, dynamic>>().firstWhere((o) => o['tag'] == tag);

void main() {
  final vless = parseShareLink(sampleRealityLink);
  final trojan = parseShareLink('trojan://pw@tr.example.com:443?security=tls#TR');
  final ws = parseShareLink(
    'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@1.2.3.4:443?security=tls&type=ws&path=%2Fws&host=cdn.example.com&flow=xtls-rprx-vision&sni=cdn.example.com',
  );
  Map<String, dynamic> cfg(List<ServerSpec> s, {int? sel}) =>
      jsonDecode(buildTunnelConfig(s, selectedIndex: sel)) as Map<String, dynamic>;

  test('single REALITY server: tun inbound, selector -> s0', () {
    final c = cfg([vless]);
    final tun = (c['inbounds'] as List).single as Map;
    expect(tun['type'], 'tun');
    expect(tun['auto_route'], isTrue);
    expect(tun['strict_route'], isTrue);
    final proxy = _out(c, proxyTag);
    expect(proxy['type'], 'selector');
    expect(proxy['default'], 's0');
    final out = _out(c, 's0');
    expect(out['type'], 'vless');
    expect(out['flow'], 'xtls-rprx-vision');
    final tls = out['tls'] as Map;
    expect((tls['utls'] as Map)['fingerprint'], 'chrome');
    expect((tls['reality'] as Map)['short_id'], '0123abcd');
  });

  test('several servers, automatic: urltest group with tolerance (anti-flapping)', () {
    final c = cfg([vless, trojan]);
    expect(_out(c, proxyTag)['default'], autoTag);
    final auto = _out(c, autoTag);
    expect(auto['type'], 'urltest');
    expect(auto['outbounds'], ['s0', 's1']);
    expect(auto['tolerance'], urlTestToleranceMs);
    expect(auto['url'], urlTestUrl);
  });

  test('several servers, one chosen: selector default is that server', () {
    expect(_out(cfg([vless, trojan], sel: 1), proxyTag)['default'], 's1');
  });

  test('DNS through the proxy; server names resolved locally; private IPs direct', () {
    final c = cfg([vless]);
    final remote = ((c['dns'] as Map)['servers'] as List).first as Map;
    expect(remote['detour'], proxyTag);
    final route = c['route'] as Map;
    expect(route['default_domain_resolver'], 'system');
    expect(route['final'], proxyTag);
    expect((route['rules'] as List).any((r) => (r as Map)['ip_is_private'] == true), isTrue);
  });

  test('WebSocket keeps path + Host; vision dropped on non-TCP', () {
    final out = _out(cfg([ws]), 's0');
    expect(out.containsKey('flow'), isFalse);
    final tr = out['transport'] as Map;
    expect(tr['path'], '/ws');
    expect((tr['headers'] as Map)['Host'], 'cdn.example.com');
  });

  test('test-mode config has NO tunnel and one urltest group over all servers', () {
    final c = jsonDecode(buildProbeConfig([vless, trojan])) as Map<String, dynamic>;
    expect(c.containsKey('inbounds'), isFalse);
    expect(_out(c, probeTag)['outbounds'], ['s0', 's1']);
  });
}
