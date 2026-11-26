// Writes the tunnel config for several routing / DNS settings, so they can be checked with the
// official sing-box binary on a computer:
//   dart run tool/routing_configs.dart <out dir>
//   for each file: sing-box check -c <file>
import 'dart:convert';
import 'dart:io';

import 'package:vpn_app/core/routing/net_settings.dart';
import 'package:vpn_app/core/routing/route_config.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/tunnel/singbox_config.dart';

const _link =
    'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@vl.example.com:443'
    '?encryption=none&security=reality&sni=www.microsoft.com&fp=chrome'
    '&pbk=jNXHt1yRo0vDuchQlIP6Z0ZvjT3KtzVI-T4E7RoLJS0&sid=0123abcd&type=tcp&flow=xtls-rprx-vision#test';

void main(List<String> args) {
  final out = Directory(args.isEmpty ? 'build/routing-configs' : args.first)..createSync(recursive: true);
  final rules = Directory('assets/rules').absolute.path.replaceAll(r'\', '/');
  NetSettings p(RoutingProfile Function(RoutingProfile) f) =>
      const NetSettings().withProfile(f(const NetSettings().profile));
  RouteRule r(RuleType t, String v, RuleAction a) => RouteRule(id: '$t$v', type: t, value: v, action: a);
  final cases = <String, NetSettings>{
    'global': const NetSettings(),
    'smart-ads-rules': p(
      (x) => x.copyWith(
        mode: RoutingMode.smart,
        blockAds: true,
        rules: [
          r(RuleType.suffix, 'youtube.com', RuleAction.proxy),
          r(RuleType.domain, 'example.ir', RuleAction.block),
          r(RuleType.keyword, 'bank', RuleAction.direct),
          r(RuleType.cidr, '2001:db8::/32', RuleAction.direct),
          r(RuleType.ads, '', RuleAction.block),
        ],
      ),
    ),
    'direct-iran-rule': p((x) => x.copyWith(mode: RoutingMode.direct, rules: [r(RuleType.iran, '', RuleAction.proxy)])),
    'fakeip-dot-v6off-apps': const NetSettings(
      dns: DnsSettings(remote: 'quad9-dot', fakeIp: true, customDirect: 'https://dns.example/dns-query'),
      conn: ConnSettings(ipv6: Ipv6Mode.disable, mtu: 1400, stack: TunStack.gvisor, sniff: false, lanDirect: false),
      appMode: AppSplitMode.exclude,
      apps: ['ir.nasim', 'com.digikala'],
    ),
    'custom-udp-prefer6-system': const NetSettings(
      dns: DnsSettings(remote: 'custom', customRemote: '8.8.4.4'),
      conn: ConnSettings(ipv6: Ipv6Mode.prefer, stack: TunStack.system),
      appMode: AppSplitMode.include,
      apps: ['org.telegram.messenger'],
    ),
    'anti-fragment-mux-safari': const NetSettings(anti: AntiCensor(fragment: true, mux: true, fingerprint: 'safari')),
  };
  final servers = [
    parseShareLink(_link),
    parseShareLink('trojan://pw@tr.example.com:443?security=tls&sni=tr.example.com#tr'),
    parseShareLink(
      'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@cdn.example.com:443?type=ws&security=tls'
      '&sni=cdn.example.com&path=%2Fws&host=cdn.example.com#ws',
    ),
  ];
  for (final e in cases.entries) {
    final cfg = tunnelConfigMap(
      servers,
      net: NetOptions(settings: e.value, rulesDir: rules),
    );
    File('${out.path}/${e.key}.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert(cfg));
    stdout.writeln('wrote ${e.key}.json');
  }
}
