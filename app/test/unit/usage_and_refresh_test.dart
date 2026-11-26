import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/servers/usage_view.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

import '../fakes.dart';
import '../helpers.dart';

const _tr = 'trojan://pw@tr.example.com:443?security=tls#TR';
const _tr2 = 'trojan://pw@tr2.example.com:443?security=tls#TR2';
const _hy = 'hysteria2://pw@hy.example.com:8443?sni=hy.example.com#HY';

SubscriptionRow _row(SubscriptionUsage u) => SubscriptionRow(id: 1, name: 'x', serverCount: 0, usage: u);

Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 10));

FetchedSubscription _fetched(String body, {SubscriptionUsage? usage}) =>
    FetchedSubscription(decoded: decodeSubscription(body), title: 'Panel', usage: usage);

void main() {
  group('usage view: what the box shows', () {
    final now = DateTime.utc(2026, 11, 21, 12);
    const gb = 1 << 30;
    UsageView view({int? up, int? down, int? total, DateTime? expire}) =>
        UsageView.of(_row(SubscriptionUsage(upload: up, download: down, total: total, expire: expire)), now);

    test('remaining days = ceil((expire - now) / 86400)', () {
      expect(view(expire: now.add(const Duration(days: 10))).days!.value, 10);
      expect(view(expire: now.add(const Duration(days: 10, seconds: 1))).days!.value, 11);
      expect(view(expire: now.add(const Duration(hours: 1))).days!.value, 1);
      expect(view(expire: now.add(const Duration(days: 4))).days!.level, UsageLevel.normal);
    });

    test('low at 3 days or less, finished when over', () {
      expect(view(expire: now.add(const Duration(days: 3))).days!.level, UsageLevel.low);
      expect(view(expire: now.add(const Duration(days: 2, hours: 5))).days!.level, UsageLevel.low);
      final over = view(expire: now.subtract(const Duration(minutes: 1))).days!;
      expect(over.value, 0);
      expect(over.level, UsageLevel.finished);
    });

    test('remaining traffic = total - upload - download; low under 10 percent; finished at zero', () {
      final ok = view(up: 1 * gb, down: 4 * gb, total: 20 * gb).data!;
      expect(ok.value, 15 * gb);
      expect(ok.level, UsageLevel.normal);
      expect(view(up: 0, down: 19 * gb, total: 20 * gb).data!.level, UsageLevel.low);
      expect(view(up: 0, down: 18 * gb + (gb ~/ 2), total: 20 * gb).data!.level, UsageLevel.low);
      expect(view(up: 0, down: 17 * gb, total: 20 * gb).data!.level, UsageLevel.normal);
      final done = view(up: 10 * gb, down: 15 * gb, total: 20 * gb).data!;
      expect(done.value, 0);
      expect(done.level, UsageLevel.finished);
    });

    test('total 0 = unlimited traffic, expire 0 = unlimited time, both = one unlimited box', () {
      final t = view(up: 5, down: 5, total: 0, expire: now.add(const Duration(days: 9)));
      expect(t.data!.unlimited, isTrue);
      expect(t.days!.value, 9);
      expect(t.fullyUnlimited, isFalse);

      final e = view(up: 5, down: 5, total: 20 * gb, expire: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true));
      expect(e.days!.unlimited, isTrue);
      expect(e.fullyUnlimited, isFalse);

      final both = view(up: 5, down: 5, total: 0, expire: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true));
      expect(both.fullyUnlimited, isTrue);
      expect(both.worst, UsageLevel.normal);
    });

    test('a figure the panel did not send is absent, not zero', () {
      expect(view().isEmpty, isTrue);
      expect(view(total: 5 * gb, up: 0, down: 0).days, isNull);
      expect(view(expire: now.add(const Duration(days: 5))).data, isNull);
    });
  });

  group('subscription refresh on app open', () {
    late FakeTunnelPlatform platform;
    late FakeFetcher fetcher;
    late ServerRepository repo;
    late ProviderContainer c;

    ServersController ctl() => c.read(serversProvider.notifier);
    ServersState st() => c.read(serversProvider);

    Future<void> start(List<Object> responses) async {
      platform = FakeTunnelPlatform();
      fetcher = FakeFetcher(responses);
      repo = await memoryRepo(fetcher: fetcher);
      await repo.addSubscription('https://sub.example.com/sub/x');
      c = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(await memorySettings()),
          serverRepositoryProvider.overrideWithValue(repo),
          tunnelPlatformProvider.overrideWithValue(platform),
          ipCheckerProvider.overrideWithValue(FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('9.9.9.9', 'NL')])),
        ],
      );
      addTearDown(c.dispose);
      c.read(tunnelProvider);
      await ctl().reload();
      await pump();
    }

    test('refreshes the active subscription, then at most once per 60 seconds', () async {
      await start([_fetched('$_tr\n$_hy'), _fetched('$_tr\n$_hy')]);
      expect(fetcher.calls, 1); // the first download when it was added
      final t0 = DateTime.utc(2026, 11, 21, 8);
      await ctl().refreshOnOpen(now: t0);
      expect(fetcher.calls, 2);
      await ctl().refreshOnOpen(now: t0.add(const Duration(seconds: 59)));
      expect(fetcher.calls, 2, reason: 'debounced');
      await ctl().refreshOnOpen(now: t0.add(const Duration(seconds: 61)));
      expect(fetcher.calls, 3);
    });

    test('a failed update keeps the old servers and usage, and records the error', () async {
      const usage = SubscriptionUsage(upload: 1, download: 2, total: 100, expire: null);
      await start([_fetched('$_tr\n$_hy', usage: usage), const SubscriptionFetchException('timeout')]);
      await ctl().reload();
      expect(st().groupServers, hasLength(2));
      await ctl().refreshOnOpen();
      expect(st().groupServers, hasLength(2));
      final sub = st().subscriptions.single;
      expect(sub.lastError, 'timeout');
      expect(sub.usage.total, 100);
    });

    test('direct download fails while the tunnel is up: one more try', () async {
      await start([_fetched('$_tr\n$_hy'), const SubscriptionFetchException('network'), _fetched('$_tr\n$_tr2')]);
      await c.read(tunnelProvider.notifier).connect();
      platform.emit('connected');
      await pump();
      expect(c.read(tunnelProvider).verified, isTrue);
      final before = fetcher.calls;
      await ctl().refreshOnOpen();
      expect(fetcher.calls - before, 2);
      expect(st().subscriptions.single.lastError, isNull);
    });

    test('tunnel down: no second try', () async {
      await start([_fetched('$_tr\n$_hy'), const SubscriptionFetchException('network')]);
      final before = fetcher.calls;
      await ctl().refreshOnOpen();
      expect(fetcher.calls - before, 1);
    });

    test('the chosen server survives an update (same id)', () async {
      await start([_fetched('$_tr\n$_hy'), _fetched('$_tr\n$_hy')]);
      final hy = st().groupServers.firstWhere((s) => s.protocol == 'hysteria2');
      await ctl().selectServer(hy.id);
      await ctl().refreshGroup();
      expect(st().selectedId, hy.id);
      expect(st().selectionNotice, isNull);
    });

    test('the chosen server was removed: the nearest one is picked and the user is told once', () async {
      await start([_fetched('$_tr\n$_hy'), _fetched('$_tr\n$_tr2')]);
      final hy = st().groupServers.firstWhere((s) => s.protocol == 'hysteria2');
      await ctl().selectServer(hy.id);
      await ctl().refreshGroup();
      expect(st().groupServers.map((s) => s.name), ['TR', 'TR2']);
      expect(st().selected!.name, 'TR2');
      expect(st().selectionNotice, 'TR2');
      ctl().clearSelectionNotice();
      expect(st().selectionNotice, isNull);
    });
  });
}
