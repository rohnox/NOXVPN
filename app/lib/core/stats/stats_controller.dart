import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../store/store_controller.dart' show clockProvider;
import 'stats_repository.dart';

/// Overridden in main() with the app database; null = statistics are not kept (tests, previews).
final statsRepositoryProvider = Provider<StatsRepository?>((ref) => null);

class StatsData {
  const StatsData({
    required this.today,
    required this.week,
    required this.month,
    required this.days,
    required this.servers,
    required this.sessions,
  });

  final DayTraffic today, week, month;

  /// The last 14 days, oldest first.
  final List<DayTraffic> days;
  final List<ServerTraffic> servers;
  final List<SessionRow> sessions;
}

const _empty = DayTraffic('', 0, 0);

final statsProvider = FutureProvider.autoDispose<StatsData>((ref) async {
  final repo = ref.read(statsRepositoryProvider);
  if (repo == null) {
    return const StatsData(today: _empty, week: _empty, month: _empty, days: [], servers: [], sessions: []);
  }
  final now = ref.read(clockProvider)();
  DateTime daysAgo(int n) => DateTime(now.year, now.month, now.day - n);
  return StatsData(
    today: await repo.total(from: daysAgo(0)),
    week: await repo.total(from: daysAgo(6)),
    month: await repo.total(from: daysAgo(29)),
    days: await repo.daily(14, now: now),
    servers: await repo.perServer(from: daysAgo(29)),
    sessions: await repo.sessions(),
  );
});
