import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';
import 'health_history.dart';
import 'server_repository.dart';

/// A server that failed is not tried again for this long (other servers are tried first).
const failoverSkipFor = Duration(minutes: 2);

/// Automatic connection (failover) numbers, set in Settings > Connection.
class FailoverSettings {
  const FailoverSettings({this.maxAttempts = defaultAttempts, this.attemptSeconds = defaultSeconds});

  static const defaultAttempts = 5;
  static const defaultSeconds = 6;
  static const attemptChoices = [2, 3, 4, 5, 6, 8, 10];
  static const secondChoices = [4, 6, 8, 10, 15];

  /// Servers tried in total, the chosen one included.
  final int maxAttempts;

  /// How long one attempt may take (the real check through the tunnel).
  final int attemptSeconds;

  Duration get attemptTimeout => Duration(seconds: attemptSeconds);

  FailoverSettings copyWith({int? maxAttempts, int? attemptSeconds}) => FailoverSettings(
    maxAttempts: maxAttempts ?? this.maxAttempts,
    attemptSeconds: attemptSeconds ?? this.attemptSeconds,
  );
}

const _kAttempts = 'failover.attempts', _kSeconds = 'failover.seconds';

class FailoverController extends Notifier<FailoverSettings> {
  @override
  FailoverSettings build() {
    final s = ref.read(settingsRepositoryProvider);
    int pick(String key, List<int> allowed, int fallback) {
      final v = int.tryParse(s.get(key) ?? '');
      return v != null && allowed.contains(v) ? v : fallback;
    }

    return FailoverSettings(
      maxAttempts: pick(_kAttempts, FailoverSettings.attemptChoices, FailoverSettings.defaultAttempts),
      attemptSeconds: pick(_kSeconds, FailoverSettings.secondChoices, FailoverSettings.defaultSeconds),
    );
  }

  Future<void> setAttempts(int n) async {
    if (!FailoverSettings.attemptChoices.contains(n)) return;
    state = state.copyWith(maxAttempts: n);
    await ref.read(settingsRepositoryProvider).set(_kAttempts, '$n');
  }

  Future<void> setSeconds(int n) async {
    if (!FailoverSettings.secondChoices.contains(n)) return;
    state = state.copyWith(attemptSeconds: n);
    await ref.read(settingsRepositoryProvider).set(_kSeconds, '$n');
  }
}

final failoverSettingsProvider = NotifierProvider<FailoverController, FailoverSettings>(FailoverController.new);

/// Which servers failed a moment ago (this session only; nothing is stored).
class FailureMemory {
  final _at = <int, DateTime>{};

  void fail(int id, DateTime now) => _at[id] = now;

  void ok(int id) => _at.remove(id);

  bool skipped(int id, DateTime now) {
    final t = _at[id];
    return t != null && now.difference(t) < failoverSkipFor;
  }
}

/// Order in which servers are tried: the chosen one first (the user picked it), then the other
/// servers of the same subscription - skipping those that failed in the last 2 minutes - ordered by
/// what real connections taught us (worked recently first, fewer failures) and then by measured
/// latency (unmeasured last). At most [maxAttempts] in total.
List<int> planFailover({
  required int chosenId,
  required List<ServerRow> others,
  required Map<int, ServerHealth> health,
  required FailureMemory failures,
  required DateTime now,
  required int maxAttempts,
}) {
  int latency(ServerRow r) {
    final d = r.lastDelayMs, t = r.lastTcpMs;
    if (d != null && d > 0) return d;
    if (t != null && t > 0) return 100000 + t;
    return 1 << 30;
  }

  // 0 = worked, nothing failed since; 1 = nothing known; 2 = failed since it last worked
  int bucket(ServerRow r) {
    final h = health[r.id];
    if (h == null) return 1;
    if (h.fails > 0) return 2;
    return h.okAt == null ? 1 : 0;
  }

  final pos = {for (var i = 0; i < others.length; i++) others[i].id: i};
  final ranked =
      [
        for (final r in others)
          if (r.id != chosenId && !failures.skipped(r.id, now)) r,
      ]..sort((a, b) {
        final ba = bucket(a), bb = bucket(b);
        if (ba != bb) return ba.compareTo(bb);
        final ha = health[a.id]?.okAt?.millisecondsSinceEpoch ?? 0,
            hb = health[b.id]?.okAt?.millisecondsSinceEpoch ?? 0;
        if (ba == 0 && ha != hb) return hb.compareTo(ha);
        final la = latency(a), lb = latency(b);
        if (la != lb) return la.compareTo(lb);
        return pos[a.id]!.compareTo(pos[b.id]!);
      });
  return [chosenId, ...ranked.map((r) => r.id)].take(maxAttempts < 1 ? 1 : maxAttempts).toList();
}

/// Multi-factor smart server score (lower is better; `>= 1 << 29` = unreachable/unmeasured).
/// Combines real end-to-end delay, historical reliability ([ServerHealth]), modern anti-censorship
/// protocol resilience, and user favorite preference so Smart Auto & Connect Fastest always pick
/// the genuinely strongest working node across all supported protocols.
int smartServerScore(ServerRow r, {ServerHealth? health, DateTime? now}) {
  final d = r.lastDelayMs;
  final t = r.lastTcpMs;

  int base;
  if (d != null && d > 0) {
    base = d;
  } else if (t != null && t > 0) {
    // Real HTTP 204 delay always ranks ahead of raw TCP handshake.
    base = 100000 + t;
  } else if ((d != null && d < 0) || (t != null && t < 0)) {
    // Explicitly timed out / unreachable: demote behind everything else.
    return (1 << 30) + 1000;
  } else {
    // Not yet measured.
    return 1 << 30;
  }

  // Stability penalty/bonus from real past connections.
  if (health != null) {
    if (health.fails > 0) {
      base += health.fails * 140;
    } else if (health.okAt != null) {
      final ageHours = (now ?? DateTime.now()).difference(health.okAt!).inHours;
      if (ageHours < 48) base -= 25;
    }
  }

  // Subtle tie-break preference for modern low-overhead / censorship-resilient protocols.
  const resilientProtocols = {'vless', 'hysteria2', 'tuic', 'trojan', 'wireguard'};
  if (resilientProtocols.contains(r.protocol.toLowerCase())) {
    base -= 10;
  }

  // Gentle favorite preference when latency is neck-and-neck.
  if (r.favorite) base -= 15;

  return base < 1 ? 1 : base;
}

/// Ranks [rows] using [smartServerScore] while preserving original order on ties.
List<ServerRow> smartRankServers(
  List<ServerRow> rows, {
  Map<int, ServerHealth> health = const {},
  DateTime? now,
}) {
  if (rows.length <= 1) return [...rows];
  final ts = now ?? DateTime.now();
  final pos = {for (var i = 0; i < rows.length; i++) rows[i].id: i};
  return [...rows]..sort((a, b) {
    final sa = smartServerScore(a, health: health[a.id], now: ts);
    final sb = smartServerScore(b, health: health[b.id], now: ts);
    if (sa != sb) return sa.compareTo(sb);
    return pos[a.id]!.compareTo(pos[b.id]!);
  });
}
