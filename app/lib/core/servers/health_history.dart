import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';

/// What real connections taught us about one server.
class ServerHealth {
  const ServerHealth({this.okAt, this.fails = 0});

  factory ServerHealth.fromJson(Map<String, dynamic> j) => ServerHealth(
    okAt: j['ok'] == null ? null : DateTime.fromMillisecondsSinceEpoch(j['ok'] as int),
    fails: j['f'] as int? ?? 0,
  );

  /// Last time traffic really went through it.
  final DateTime? okAt;

  /// Failures since then.
  final int fails;

  Map<String, dynamic> toJson() => {if (okAt != null) 'ok': okAt!.millisecondsSinceEpoch, 'f': fails};
}

const _kHealth = 'health.v1';

/// Config health history: which servers worked recently. The fallback chain (and nothing else)
/// prefers them; it never invents a measurement.
class HealthHistory extends Notifier<Map<int, ServerHealth>> {
  @override
  Map<int, ServerHealth> build() {
    try {
      final raw = jsonDecode(ref.read(settingsRepositoryProvider).get(_kHealth) ?? '{}') as Map<String, dynamic>;
      return {
        for (final e in raw.entries)
          if (int.tryParse(e.key) != null) int.parse(e.key): ServerHealth.fromJson(e.value as Map<String, dynamic>),
      };
    } on Object {
      return const {};
    }
  }

  Future<void> _save() => ref
      .read(settingsRepositoryProvider)
      .set(_kHealth, jsonEncode({for (final e in state.entries) '${e.key}': e.value.toJson()}));

  Future<void> recordOk(int id, {DateTime? at}) async {
    state = {...state, id: ServerHealth(okAt: at ?? DateTime.now())};
    await _save();
  }

  Future<void> recordFail(int id) async {
    final h = state[id];
    state = {...state, id: ServerHealth(okAt: h?.okAt, fails: (h?.fails ?? 0) + 1)};
    await _save();
  }

  /// [ids] ordered for a fallback: recently working first, then fewer failures, then as given.
  List<int> rank(Iterable<int> ids) {
    final list = ids.toList();
    final pos = {for (var i = 0; i < list.length; i++) list[i]: i};
    list.sort((a, b) {
      final ha = state[a], hb = state[b];
      final oa = ha?.okAt?.millisecondsSinceEpoch ?? 0, ob = hb?.okAt?.millisecondsSinceEpoch ?? 0;
      if (oa != ob) return ob.compareTo(oa);
      final fa = ha?.fails ?? 0, fb = hb?.fails ?? 0;
      if (fa != fb) return fa.compareTo(fb);
      return pos[a]!.compareTo(pos[b]!);
    });
    return list;
  }
}

final healthProvider = NotifierProvider<HealthHistory, Map<int, ServerHealth>>(HealthHistory.new);
