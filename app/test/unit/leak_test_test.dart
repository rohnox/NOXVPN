import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/routing/leak_test.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

import '../fakes.dart';

void main() {
  LeakTester tester(Map<String, String?> answers, {List<String>? asked}) => LeakTester(
    ip: FakeIpChecker(const [IpInfo('185.113.10.60', 'DE')]),
    get: (url, _) async => answers[url.toString()],
    lookup: (host) async => asked?.add(host),
  );

  const id = '12345678';
  String dns(List<String> countries) => jsonEncode([
    {'ip': '185.113.10.60', 'country': 'DE', 'asn': 'AS1', 'type': 'ip'},
    for (final c in countries) {'ip': '1.1.1.1', 'country': c, 'asn': 'AS13335 Cloudflare', 'type': 'dns'},
    {'type': 'conclusion', 'ip': 'x'},
  ]);
  const v6 = 'https://[2606:4700:4700::1111]/cdn-cgi/trace';

  test('DNS only from abroad and IPv6 through the VPN: no leak', () async {
    final asked = <String>[];
    final r = await tester({
      'https://bash.ws/id': id,
      'https://bash.ws/dnsleak/test/$id?json': dns(['DE', 'NL']),
      v6: 'ip=2a01:4f8::1\nloc=DE\n',
    }, asked: asked).run();
    expect(r.ip!.ip, '185.113.10.60');
    expect(r.dns, LeakVerdict.ok);
    expect(r.dnsServers.map((s) => s.country), ['DE', 'NL']);
    expect(r.ipv6, LeakVerdict.ok);
    expect(asked, hasLength(6));
    expect(asked.first, '1.$id.bash.ws');
  });

  test('a DNS server or an IPv6 address in Iran is a leak', () async {
    final r = await tester({
      'https://bash.ws/id': id,
      'https://bash.ws/dnsleak/test/$id?json': dns(['DE', 'IR']),
      v6: 'ip=2a0e:1234::5\nloc=IR\n',
    }).run();
    expect(r.dns, LeakVerdict.leak);
    expect(r.ipv6, LeakVerdict.leak);
    expect(r.ipv6Address, '2a0e:1234::5');
  });

  test('test service down = unknown (never "ok"); no IPv6 route = none', () async {
    final r = await tester({}).run();
    expect(r.dns, LeakVerdict.unknown);
    expect(r.ipv6, LeakVerdict.none);
    final r2 = await tester({'https://bash.ws/id': id, 'https://bash.ws/dnsleak/test/$id?json': '[]'}).run();
    expect(r2.dns, LeakVerdict.unknown);
  });
}
