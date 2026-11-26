import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/probe/probe_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

/// The exit-IP check asks every address at once. An address that only sends the bare IP must not hide
/// the country another address knows (that was the "exit IP shown, flag missing" bug).
void main() {
  Future<IpInfo?> after(int ms, IpInfo? v) => Future<IpInfo?>.delayed(Duration(milliseconds: ms), () => v);

  test('a bare-IP answer first, the country a moment later: the answer has the country', () async {
    final c = UrlIpChecker(
      () => ['bare', 'geo'],
      countryGrace: const Duration(milliseconds: 400),
      fetch: (u, _) => u == 'bare' ? after(5, const IpInfo('1.2.3.4', null)) : after(60, const IpInfo('1.2.3.4', 'NL')),
    );
    final r = await c.lookup();
    expect(r?.ip, '1.2.3.4');
    expect(r?.country, 'NL');
  });

  test('the country answer first wins at once', () async {
    final c = UrlIpChecker(
      () => ['geo', 'bare'],
      fetch: (u, _) => u == 'geo' ? after(5, const IpInfo('1.2.3.4', 'DE')) : after(500, const IpInfo('1.2.3.4', null)),
    );
    final sw = Stopwatch()..start();
    final r = await c.lookup();
    expect(r?.country, 'DE');
    expect(sw.elapsedMilliseconds, lessThan(300));
  });

  test('nobody knows the country: the bare IP goes out after the grace, not later', () async {
    final c = UrlIpChecker(
      () => ['a', 'b'],
      countryGrace: const Duration(milliseconds: 80),
      fetch: (u, _) => u == 'a' ? after(5, const IpInfo('9.9.9.9', null)) : after(2000, null),
    );
    final sw = Stopwatch()..start();
    final r = await c.lookup();
    expect(r?.ip, '9.9.9.9');
    expect(r?.country, isNull);
    expect(sw.elapsedMilliseconds, lessThan(600));
  });

  test('every address fails: null; no addresses: null', () async {
    expect(await UrlIpChecker(() => ['a', 'b'], fetch: (_, _) => after(5, null)).lookup(), isNull);
    expect(await UrlIpChecker(() => <String>[], fetch: (_, _) => after(5, null)).lookup(), isNull);
  });
}
