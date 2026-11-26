import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/routing/net_settings.dart';
import 'package:vpn_app/core/routing/route_config.dart';
import 'package:vpn_app/core/routing/rule_lists.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/tunnel/singbox_config.dart';

import '../helpers.dart';

Map<String, Object?> cfg(NetSettings s, {String? dir}) =>
    tunnelConfigMap([parseShareLink(sampleRealityLink)], net: NetOptions(settings: s, rulesDir: dir));

List<M> routeRules(M c) => ((c['route'] as M)['rules'] as List).cast<M>();
List<M> dnsRules(M c) => (((c['dns'] as M)['rules'] as List?) ?? const []).cast<M>();
Map<dynamic, dynamic> tun(M c) => (c['inbounds'] as List).first as M;

typedef M = Map<dynamic, dynamic>;

Matcher has(Map<String, Object?> m) => anyElement(equals(m));

NetSettings withProfile(RoutingProfile Function(RoutingProfile) f) =>
    const NetSettings().withProfile(f(const NetSettings().profile));

RouteRule rule(RuleType t, String v, RuleAction a, {bool on = true}) =>
    RouteRule(id: '$t$v', type: t, value: v, action: a, enabled: on);

void main() {
  group('config', () {
    test('defaults: global, DoH through the VPN, LAN direct, nothing extra', () {
      final c = cfg(const NetSettings());
      final route = c['route'] as Map;
      expect(route['final'], proxyTag);
      expect(route.containsKey('rule_set'), isFalse);
      expect(routeRules(c).first, {'action': 'sniff'});
      expect(routeRules(c), has({'protocol': 'dns', 'action': 'hijack-dns'}));
      expect(routeRules(c), has({'ip_is_private': true, 'outbound': 'direct'}));
      final dns = c['dns'] as Map;
      expect((dns['servers'] as List).first, {
        'type': 'https',
        'tag': 'remote',
        'server': '1.1.1.1',
        'detour': proxyTag,
      });
      expect(dns['final'], 'remote');
      expect(dns['strategy'], 'prefer_ipv4');
      expect(tun(c)['mtu'], 9000);
      expect(tun(c)['stack'], 'mixed');
      expect(tun(c).containsKey('include_package'), isFalse);
    });

    test('smart: Iranian lists go direct, both in routing and in DNS', () {
      final c = cfg(withProfile((p) => p.copyWith(mode: RoutingMode.smart)), dir: '/data/x/rules');
      final sets = ((c['route'] as M)['rule_set'] as List).cast<M>();
      expect(sets.map((s) => s['tag']), [ruleSetIranSites, ruleSetIranIps]);
      expect(sets.first, {
        'type': 'local',
        'tag': 'geosite-ir',
        'format': 'source',
        'path': '/data/x/rules/geosite-ir.json',
      });
      expect(routeRules(c).last, {
        'rule_set': ['geosite-ir', 'geoip-ir'],
        'outbound': 'direct',
      });
      expect((c['route'] as M)['final'], proxyTag);
      expect(dnsRules(c).last, {
        'rule_set': ['geosite-ir'],
        'server': 'local',
      });
    });

    test('direct mode: final direct; a VPN rule still uses the VPN (and its DNS)', () {
      final c = cfg(
        withProfile(
          (p) => p.copyWith(mode: RoutingMode.direct, rules: [rule(RuleType.suffix, 'youtube.com', RuleAction.proxy)]),
        ),
      );
      expect((c['route'] as M)['final'], 'direct');
      expect((c['dns'] as M)['final'], 'local');
      expect(
        routeRules(c),
        has({
          'domain_suffix': ['youtube.com'],
          'outbound': proxyTag,
        }),
      );
      expect(
        dnsRules(c),
        has({
          'domain_suffix': ['youtube.com'],
          'server': 'remote',
        }),
      );
    });

    test('user rules keep their order, run before the mode, disabled ones are left out', () {
      final c = cfg(
        withProfile(
          (p) => p.copyWith(
            mode: RoutingMode.smart,
            blockAds: true,
            rules: [
              rule(RuleType.domain, 'a.ir', RuleAction.proxy),
              rule(RuleType.cidr, '10.0.0.0/8', RuleAction.block),
              rule(RuleType.keyword, 'off', RuleAction.direct, on: false),
              rule(RuleType.iran, '', RuleAction.block),
            ],
          ),
        ),
      );
      final r = routeRules(c);
      final user = r
          .where((x) => x.containsKey('domain') || x.containsKey('ip_cidr') || x.containsKey('rule_set'))
          .toList();
      expect(user, [
        {
          'domain': ['a.ir'],
          'outbound': proxyTag,
        },
        {
          'ip_cidr': ['10.0.0.0/8'],
          'action': 'reject',
        },
        {
          'rule_set': ['geosite-ir', 'geoip-ir'],
          'action': 'reject',
        },
        {
          'rule_set': ['geosite-ads'],
          'action': 'reject',
        },
        {
          'rule_set': ['geosite-ir', 'geoip-ir'],
          'outbound': 'direct',
        },
      ]);
      expect(r.indexWhere((x) => x['ip_is_private'] == true), lessThan(r.indexOf(user.first)));
      expect(r.any((x) => (x['domain_keyword'] as List?)?.contains('off') ?? false), isFalse);
      // CIDR rules have no DNS counterpart
      expect(dnsRules(c).any((x) => x.containsKey('ip_cidr')), isFalse);
      expect(dnsRules(c).first, {
        'domain': ['a.ir'],
        'server': 'remote',
      });
    });

    test('IPv6 off: blocked inside the tunnel, never removed from it', () {
      final c = cfg(const NetSettings(conn: ConnSettings(ipv6: Ipv6Mode.disable)));
      expect(routeRules(c), has({'ip_version': 6, 'action': 'reject'}));
      expect((c['dns'] as M)['strategy'], 'ipv4_only');
      expect(tun(c)['address'], contains('fdfe:dcba:9876::1/126'));
    });

    test('per-app: include or exclude list on the TUN; empty list = no split', () {
      expect(tun(cfg(const NetSettings(appMode: AppSplitMode.include, apps: ['a.b'])))['include_package'], ['a.b']);
      expect(tun(cfg(const NetSettings(appMode: AppSplitMode.exclude, apps: ['ir.x'])))['exclude_package'], ['ir.x']);
      expect(tun(cfg(const NetSettings(appMode: AppSplitMode.exclude))).containsKey('exclude_package'), isFalse);
    });

    test('FakeIP: fake answers for proxied names, resolve before IP rules', () {
      final c = cfg(const NetSettings(dns: DnsSettings(fakeIp: true)));
      expect(((c['dns'] as M)['servers'] as List).cast<M>().any((s) => s['type'] == 'fakeip'), isTrue);
      expect(dnsRules(c).last, {
        'query_type': ['A', 'AAAA'],
        'server': 'fakeip',
      });
      expect(routeRules(c), has({'action': 'resolve'}));
    });

    test('DNS addresses: presets, DoH with path, DoT, plain IP; junk refused', () {
      expect(parseDnsAddress('https://dns.example/dns-query')!.path, '/dns-query');
      expect(parseDnsAddress('tls://1.1.1.1')!.type, 'tls');
      expect(parseDnsAddress('8.8.4.4')!.type, 'udp');
      expect(parseDnsAddress('ftp://x'), isNull);
      expect(parseDnsAddress('hello'), isNull);
      final c = cfg(
        const NetSettings(
          dns: DnsSettings(remote: 'custom', customRemote: 'https://dns.example/q', customDirect: '78.157.42.100'),
        ),
      );
      final servers = ((c['dns'] as M)['servers'] as List).cast<M>();
      expect(servers[0], {
        'type': 'https',
        'tag': 'remote',
        'server': 'dns.example',
        'path': '/q',
        'detour': proxyTag,
        'domain_resolver': 'system',
      });
      expect(servers[1], {'type': 'udp', 'tag': 'local', 'server': '78.157.42.100'});
      expect(const DnsSettings(remote: 'nope').remoteServer.id, 'cloudflare-doh');
    });
  });

  group('settings', () {
    test('round trip, and broken values fall back to defaults', () {
      final s =
          withProfile(
            (p) => p.copyWith(mode: RoutingMode.smart, rules: [rule(RuleType.cidr, '1.2.3.0/24', RuleAction.direct)]),
          ).copyWith(
            appMode: AppSplitMode.exclude,
            apps: ['ir.nasim'],
            conn: const ConnSettings(killSwitch: true, mtu: 1400),
          );
      final back = NetSettings.decode(s.encode());
      expect(back.encode(), s.encode());
      expect(NetSettings.decode('{oops').profile.mode, RoutingMode.global);
      expect(NetSettings.decode('{"activeProfile":"gone","profiles":[]}').activeProfile, defaultProfileId);
      expect(NetSettings.decode('{"conn":{"mtu":50}}').conn.mtu, 1280);
    });

    test('rule values are checked and cleaned', () {
      expect(cleanRuleValue(RuleType.suffix, ' *.Example.COM '), 'example.com');
      expect(cleanRuleValue(RuleType.suffix, 'https://www.digikala.com/x'), 'www.digikala.com');
      expect(cleanRuleValue(RuleType.domain, 'bad domain'), isNull);
      expect(cleanRuleValue(RuleType.cidr, '5.160.0.0/14'), '5.160.0.0/14');
      expect(cleanRuleValue(RuleType.cidr, '8.8.8.8'), '8.8.8.8/32');
      expect(cleanRuleValue(RuleType.cidr, '2001:db8::/32'), '2001:db8::/32');
      expect(cleanRuleValue(RuleType.cidr, '300.1.1.1'), isNull);
      expect(cleanRuleValue(RuleType.cidr, '1.2.3.4/40'), isNull);
      expect(cleanRuleValue(RuleType.iran, 'whatever'), '');
    });

    test('Iranian app preset', () {
      expect(looksIranian('ir.nasim'), isTrue);
      expect(looksIranian('cab.snapp.passenger'), isTrue);
      expect(looksIranian('org.telegram.messenger'), isFalse);
    });
  });

  group('why?', () {
    final lists = RuleLists({
      ruleSetIranSites: RuleList(suffixes: {'.ir', 'digikala.com'}),
      ruleSetIranIps: RuleList(cidrs: [Cidr.tryParse('5.160.0.0/14')!]),
      ruleSetAds: RuleList(domains: {'ads.example'}),
    });
    final smart = withProfile((p) => p.copyWith(mode: RoutingMode.smart));

    test('smart mode: Iranian name, Iranian IP, everything else', () {
      var d = explainRoute('https://www.digikala.com/product', smart, lists);
      expect((d.action, d.reason, d.matched), (RuleAction.direct, RouteReason.iranSite, 'digikala.com'));
      d = explainRoute('shaparak.ir', smart, lists);
      expect((d.action, d.matched), (RuleAction.direct, '.ir'));
      d = explainRoute('example.com', smart, lists, resolved: [InternetAddress('5.161.1.1')]);
      expect((d.action, d.reason), (RuleAction.direct, RouteReason.iranIp));
      d = explainRoute('google.com', smart, lists, resolved: [InternetAddress('142.250.1.1')]);
      expect((d.action, d.reason), (RuleAction.proxy, RouteReason.modeSmart));
    });

    test('the first matching user rule wins over the mode', () {
      final s = smart.withProfile(
        smart.profile.copyWith(
          rules: [
            rule(RuleType.suffix, 'digikala.com', RuleAction.proxy),
            rule(RuleType.suffix, 'digikala.com', RuleAction.block),
          ],
        ),
      );
      final d = explainRoute('api.digikala.com', s, lists);
      expect((d.action, d.reason, d.ruleIndex), (RuleAction.proxy, RouteReason.userRule, 0));
    });

    test('LAN, IPv6 off, ads, global and direct modes', () {
      expect(explainRoute('192.168.1.1', smart, lists).reason, RouteReason.lan);
      final v6off = const NetSettings(conn: ConnSettings(ipv6: Ipv6Mode.disable));
      expect(explainRoute('2606:4700::1', v6off, lists).action, RuleAction.block);
      final ads = withProfile((p) => p.copyWith(blockAds: true));
      expect(explainRoute('ads.example', ads, lists).reason, RouteReason.ads);
      expect(explainRoute('digikala.com', const NetSettings(), lists).reason, RouteReason.modeGlobal);
      final direct = withProfile((p) => p.copyWith(mode: RoutingMode.direct));
      expect(explainRoute('google.com', direct, lists).action, RuleAction.direct);
    });

    test('the shipped lists: real Iranian sites and ranges are found, foreign ones are not', () {
      final sites = RuleList.parse(File('assets/rules/geosite-ir.json').readAsStringSync());
      final ips = RuleList.parse(File('assets/rules/geoip-ir.json').readAsStringSync());
      expect(sites.suffixes.length, greaterThan(50000));
      expect(ips.cidrs.length, greaterThan(2000));
      expect(sites.matchDomain('www.digikala.com'), isNotNull);
      expect(sites.matchDomain('anything.ir'), isNotNull);
      expect(sites.matchDomain('www.google.com'), isNull);
      final iranIp = ips.cidrs.first;
      expect(ips.matchIp(InternetAddress(iranIp.text.split('/').first)), isNotNull);
      expect(ips.matchIp(InternetAddress('8.8.8.8')), isNull);
    });
  });
}
