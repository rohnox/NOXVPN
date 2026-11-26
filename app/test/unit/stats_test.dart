import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/stats/stats_controller.dart';
import 'package:vpn_app/core/stats/stats_repository.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

import '../fakes.dart';
import '../helpers.dart';

void main() {
  final start = DateTime(2026, 11, 17, 23, 50);

  test('session totals become daily increments; nothing counted twice', () async {
    final s = StatsRepository(await memoryDb());
    await s.record(startedAt: start, up: 100, down: 1000, now: DateTime(2026, 11, 17, 23, 55));
    await s.record(startedAt: start, up: 150, down: 3000, now: DateTime(2026, 11, 17, 23, 58));
    // past midnight: only the new bytes land on the new day
    await s.record(startedAt: start, up: 200, down: 3500, now: DateTime(2026, 11, 18, 0, 5));
    await s.record(startedAt: start, up: 200, down: 3500, now: DateTime(2026, 11, 18, 0, 6)); // no change
    final days = await s.daily(2, now: DateTime(2026, 11, 18, 9));
    expect(days.map((d) => (d.day, d.up, d.down)), [('2026-11-17', 150, 3000), ('2026-11-18', 50, 500)]);
    final sess = await s.sessions();
    expect((sess.single.up, sess.single.down, sess.single.endedAt), (200, 3500, null));
    await s.endOpen(now: DateTime(2026, 11, 18, 0, 50));
    expect((await s.sessions()).single.duration, const Duration(hours: 1));
  });

  test('a counter that starts again (core restarted) is taken as new traffic', () async {
    final s = StatsRepository(await memoryDb());
    await s.record(startedAt: start, up: 500, down: 500, now: start);
    await s.record(startedAt: start, up: 20, down: 30, now: start);
    expect((await s.total()).total, 1050);
  });

  test('per server, totals for ranges, reset keeps the running session', () async {
    final s = StatsRepository(await memoryDb());
    final repo = await repoWithSample();
    // the stats tables live in the same database as the servers in the app; here only ids matter
    final day = DateTime(2026, 11, 18, 10);
    await s.record(startedAt: day, up: 10, down: 90, now: day);
    await s.record(startedAt: day.add(const Duration(hours: 1)), up: 5, down: 5, now: day);
    final per = await s.perServer();
    expect(per.single.serverId, 0); // automatic, server not known
    expect(per.single.total, 110);
    expect((await s.total(from: day)).total, 110);
    await s.reset();
    expect((await s.total()).total, 0);
    expect((await s.sessions()).length, 2); // both still open: kept
    expect(repo, isNotNull);
  });

  test('the tunnel controller saves what the core counts, and closes the session', () async {
    final platform = FakeTunnelPlatform();
    final stats = StatsRepository(await memoryDb());
    final c = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(await memorySettings()),
        serverRepositoryProvider.overrideWithValue(await memoryRepo()),
        tunnelPlatformProvider.overrideWithValue(platform),
        ipCheckerProvider.overrideWithValue(FakeIpChecker(const [IpInfo('1.2.3.4', 'DE')])),
        statsRepositoryProvider.overrideWithValue(stats),
      ],
    );
    addTearDown(c.dispose);
    c.read(tunnelProvider);
    platform.emit('connected', up: 1000, down: 50000);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((await stats.total()).total, 51000);
    platform.emit('disconnecting');
    platform.emit('disconnected');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((await stats.sessions()).single.endedAt, isNotNull);
    final data = await c.read(statsProvider.future);
    expect(data.today.total, 51000);
    expect(data.days, hasLength(14));
  });
}
