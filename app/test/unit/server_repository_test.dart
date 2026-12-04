import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';

import '../fakes.dart';
import '../helpers.dart';

FetchedSubscription fetched(String body, {SubscriptionUsage? usage}) =>
    FetchedSubscription(decoded: decodeSubscription(body), usage: usage, title: 'Panel', updateHours: 12);

void main() {
  const usage = SubscriptionUsage(upload: 10, download: 90, total: 1000, expire: null);
  final two = '$sampleRealityLink\ntrojan://pw@tr.example.com:443#TR';

  test('adding a subscription stores servers and the panel usage', () async {
    final repo = await memoryRepo(fetcher: FakeFetcher([fetched(two, usage: usage)]));
    final id = await repo.addSubscription('https://sub.example.com/sub/x');
    final sub = (await repo.subscriptions()).single;
    expect(sub.id, id);
    expect(sub.name, 'Panel');
    expect(sub.usage.used, 100);
    expect(sub.usage.total, 1000);
    expect(sub.serverCount, 2);
    expect((await repo.history(id)).single.ok, isTrue);
  });

  test('a failed refresh keeps the previous server list and records the error', () async {
    final repo = await memoryRepo(fetcher: FakeFetcher([fetched(two), const SubscriptionFetchException('timeout')]));
    final id = await repo.addSubscription('https://sub.example.com/sub/x');
    final r = await repo.refresh(id);
    expect(r.ok, isFalse);
    expect(r.error!.code, 'timeout');
    expect(await repo.servers(subscriptionId: id), hasLength(2));
    expect((await repo.subscriptions()).single.lastError, 'timeout');
    final h = await repo.history(id);
    expect(h.first.ok, isFalse);
    expect(h.last.ok, isTrue);
  });

  test('refresh replaces servers but keeps favorites', () async {
    final repo = await memoryRepo(fetcher: FakeFetcher([fetched(two), fetched(two)]));
    final id = await repo.addSubscription('https://sub.example.com/sub/x');
    final first = (await repo.servers(subscriptionId: id)).firstWhere((s) => s.protocol == 'trojan');
    await repo.setFavorite(first.id, true);
    expect((await repo.refresh(id)).ok, isTrue);
    final again = await repo.servers(subscriptionId: id);
    expect(again.firstWhere((s) => s.protocol == 'trojan').favorite, isTrue);
  });

  test('refresh keeps the same server rows, adds new ones, removes vanished ones', () async {
    const hy2 = 'hysteria2://pw@hy.example.com:8443#HY';
    final repo = await memoryRepo(
      fetcher: FakeFetcher([
        fetched(two),
        FetchedSubscription(
          decoded: decodeSubscription('trojan://pw@tr.example.com:443#TR\n$hy2'),
          announce: 'renew now',
        ),
        fetched(two),
      ]),
    );
    final id = await repo.addSubscription('https://sub.example.com/sub/x');
    final before = {for (final s in await repo.servers(subscriptionId: id)) s.protocol: s.id};
    await repo.recordTest(before['trojan']!, tcpMs: 10, delayMs: 55);
    await repo.refresh(id);
    final after = {for (final s in await repo.servers(subscriptionId: id)) s.protocol: s};
    expect(after.keys, unorderedEquals(['trojan', 'hysteria2']));
    expect(after['trojan']!.id, before['trojan']);
    expect(after['trojan']!.lastDelayMs, 55);
    expect((await repo.subscriptions()).single.announce, 'renew now');
    // the panel took the announcement back
    await repo.refresh(id);
    expect((await repo.subscriptions()).single.announce, isNull);
  });

  test('automatic update settings and the interval actually used', () async {
    final repo = await memoryRepo(fetcher: FakeFetcher([fetched(two)]));
    final id = await repo.addSubscription('https://sub.example.com/sub/x');
    var s = (await repo.subscriptions()).single;
    expect(s.autoUpdate, isTrue);
    expect(s.effectiveHours, 12); // the panel's
    expect(s.nextUpdateAt, s.lastSuccessAt!.add(const Duration(hours: 12)));
    await repo.setAutoUpdate(id, enabled: true, hours: 3);
    s = (await repo.subscriptions()).single;
    expect(s.effectiveHours, 3);
    await repo.setAutoUpdate(id, enabled: false);
    s = (await repo.subscriptions()).single;
    expect(s.autoUpdate, isFalse);
    expect(s.nextUpdateAt, isNull);
  });

  test('nothing is stored when the first download fails', () async {
    final repo = await memoryRepo(fetcher: FakeFetcher([const SubscriptionFetchException('http_status', '404')]));
    await expectLater(repo.addSubscription('https://sub.example.com/x'), throwsA(isA<SubscriptionFetchException>()));
    expect(await repo.subscriptions(), isEmpty);
  });

  test('duplicate subscription links are rejected (including trailing slash / case / fragment variants)', () async {
    final repo = await memoryRepo(fetcher: FakeFetcher([fetched(two), fetched(two)]));
    await repo.addSubscription('https://Sub.Example.com/sub/x/');
    for (final dup in [
      'https://sub.example.com/sub/x',
      'https://sub.example.com/sub/x/',
      'https://SUB.EXAMPLE.COM/sub/x#profile',
    ]) {
      await expectLater(
        repo.addSubscription(dup),
        throwsA(isA<SubscriptionFetchException>().having((e) => e.code, 'code', 'duplicate')),
      );
    }
    expect(await repo.subscriptions(), hasLength(1));
  });

  test('server configs are stored encrypted and come back intact', () async {
    final repo = await memoryRepo();
    final id = await repo.addManual(parseShareLink(sampleRealityLink));
    final raw = await repo.debugRawConfig(id);
    expect(raw, startsWith('v1:'));
    expect(raw, isNot(contains('0b8a1f2c')));
    expect((await repo.spec(id)).outbound['uuid'], '0b8a1f2c-1111-4a2b-9c3d-123456789abc');
    // adding the same link again does not duplicate it
    expect(await repo.addManual(parseShareLink(sampleRealityLink)), id);
  });

  test('test results are recorded (-1 = no answer)', () async {
    final repo = await memoryRepo();
    final id = await repo.addManual(parseShareLink(sampleRealityLink));
    await repo.recordTest(id, tcpMs: 120, delayMs: -1);
    final row = (await repo.servers(manual: true)).single;
    expect(row.lastTcpMs, 120);
    expect(row.lastDelayMs, -1);
  });
}
