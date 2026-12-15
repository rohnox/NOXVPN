import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../probe/probe_controller.dart';
import '../probe/probe_settings.dart' show PingMode;
import '../protocols/protocols_controller.dart';
import '../routing/net_controller.dart';
import '../settings/providers.dart';
import '../settings/settings_repository.dart';
import '../tunnel/singbox_config.dart' show autoTag, proxyTag, serverTag;
import '../tunnel/tunnel_controller.dart';
import '../tunnel/tunnel_state.dart';
import 'failover.dart' show smartRankServers, smartServerScore;
import 'health_history.dart' show healthProvider;
import 'openvpn_core.dart';
import 'server_repository.dart';
import 'server_tester.dart';
import 'share_link.dart';
import 'subscription.dart' show SubscriptionFetchException;

/// Overridden in main() (and tests) with an opened repository.
final serverRepositoryProvider = Provider<ServerRepository>((ref) => throw UnimplementedError('override in main'));

final serverTesterProvider = Provider<ServerTester>((ref) => ServerTester(ref.read(tunnelPlatformProvider)));

/// Which servers the tunnel uses: everything, one subscription, or the manually added ones.
sealed class ServerGroup {
  const ServerGroup();

  String get key;

  static ServerGroup? parse(String? s) {
    if (s == 'all') return const AllGroup();
    if (s == 'manual') return const ManualGroup();
    if (s == 'profiles') return const ProfilesGroup();
    if (s != null && s.startsWith('sub:')) {
      final id = int.tryParse(s.substring(4));
      if (id != null) return SubscriptionGroup(id);
    }
    return null;
  }
}

/// Every server: the manual ones and those of every subscription. "Automatic" here picks the
/// fastest of all of them.
class AllGroup extends ServerGroup {
  const AllGroup();

  @override
  String get key => 'all';
}

class ManualGroup extends ServerGroup {
  const ManualGroup();

  @override
  String get key => 'manual';
}

/// The WireGuard / OpenVPN profiles (own tab). Only the chosen profile is started: two OpenVPN
/// profiles with the same login would push each other out.
class ProfilesGroup extends ServerGroup {
  const ProfilesGroup();

  @override
  String get key => 'profiles';
}

class SubscriptionGroup extends ServerGroup {
  const SubscriptionGroup(this.id);

  final int id;

  @override
  String get key => 'sub:$id';

  @override
  bool operator ==(Object other) => other is SubscriptionGroup && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class ServersState {
  const ServersState({
    this.subscriptions = const [],
    this.manual = const [],
    this.profiles = const [],
    this.bySubscription = const {},
    this.group = const AllGroup(),
    this.selectedId,
    this.loaded = false,
    this.testing = false,
    this.updating = false,
    this.liveAutoId,
    this.selectionNotice,
  });

  final bool testing;
  final bool updating;

  final List<SubscriptionRow> subscriptions;
  final List<ServerRow> manual;

  /// WireGuard / OpenVPN profiles (not part of "All").
  final List<ServerRow> profiles;
  final Map<int, List<ServerRow>> bySubscription;
  final ServerGroup group;

  /// null = automatic (fastest server of the group).
  final int? selectedId;
  final bool loaded;

  /// While connected in automatic mode: the server the core is using right now.
  final int? liveAutoId;

  /// Name of the server picked instead of the chosen one that an update removed (shown once).
  final String? selectionNotice;

  List<ServerRow> get allServers => [...manual, for (final s in subscriptions) ...?bySubscription[s.id]];

  List<ServerRow> get groupServers => serversOf(group);

  /// Servers of any group (the servers tab can show a group other than the one in use).
  List<ServerRow> serversOf(ServerGroup g) => switch (g) {
    AllGroup() => allServers,
    ManualGroup() => manual,
    ProfilesGroup() => profiles,
    SubscriptionGroup(:final id) => bySubscription[id] ?? const [],
  };

  /// Fastest server of [g] in the last test (real delay first, then TCP ping).
  ServerRow? bestOf(ServerGroup g) {
    int score(ServerRow r) {
      final d = r.lastDelayMs, t = r.lastTcpMs;
      if (d != null && d > 0) return d;
      if (t != null && t > 0) return 100000 + t;
      return 1 << 30;
    }

    final ranked = serversOf(g).where((r) => score(r) < (1 << 30)).toList()
      ..sort((a, b) => score(a).compareTo(score(b)));
    return ranked.firstOrNull;
  }

  /// The chosen server; with a single server in the group, that one (there is nothing to pick).
  ServerRow? get selected => selectedId == null
      ? (groupServers.length == 1 ? groupServers.first : null)
      : groupServers.where((s) => s.id == selectedId).firstOrNull;

  /// True when the core picks the server (more than one server, none chosen).
  bool get isAuto => selected == null && groupServers.length > 1;

  ServerRow? get liveAuto => liveAutoId == null ? null : groupServers.where((s) => s.id == liveAutoId).firstOrNull;

  /// Fastest server of the group in the last test (real delay first, then TCP ping).
  ServerRow? get bestTested => bestOf(group);

  SubscriptionRow? get activeSubscription => switch (group) {
    SubscriptionGroup(:final id) => subscriptions.where((s) => s.id == id).firstOrNull,
    _ => null,
  };

  /// Subscriptions whose cards / announcements belong to the current group.
  List<SubscriptionRow> get groupSubscriptions => switch (group) {
    AllGroup() => subscriptions,
    ManualGroup() || ProfilesGroup() => const [],
    SubscriptionGroup(:final id) => subscriptions.where((s) => s.id == id).toList(),
  };

  /// No V2Ray-type servers at all (the WireGuard / OpenVPN tab is counted apart).
  bool get isEmpty => manual.isEmpty && subscriptions.isEmpty;

  ServersState copyWith({
    List<SubscriptionRow>? subscriptions,
    List<ServerRow>? manual,
    List<ServerRow>? profiles,
    Map<int, List<ServerRow>>? bySubscription,
    ServerGroup? group,
    int? selectedId,
    bool clearSelected = false,
    bool? loaded,
    bool? testing,
    bool? updating,
    int? liveAutoId,
    bool clearLiveAuto = false,
    String? selectionNotice,
    bool clearNotice = false,
  }) => ServersState(
    subscriptions: subscriptions ?? this.subscriptions,
    manual: manual ?? this.manual,
    profiles: profiles ?? this.profiles,
    bySubscription: bySubscription ?? this.bySubscription,
    group: group ?? this.group,
    selectedId: clearSelected ? null : (selectedId ?? this.selectedId),
    loaded: loaded ?? this.loaded,
    testing: testing ?? this.testing,
    updating: updating ?? this.updating,
    liveAutoId: clearLiveAuto ? null : (liveAutoId ?? this.liveAutoId),
    selectionNotice: clearNotice ? null : (selectionNotice ?? this.selectionNotice),
  );
}

const _kGroup = 'server.group';
const _kSelected = 'server.selected';

class ServersController extends Notifier<ServersState> {
  @override
  ServersState build() {
    Future.microtask(reload);
    return const ServersState();
  }

  ServerRepository get _repo => ref.read(serverRepositoryProvider);
  SettingsRepository get _settings => ref.read(settingsRepositoryProvider);
  bool get _connected => ref.read(tunnelProvider).state == TunnelState.connected;

  Future<void> reload() async {
    final subs = await _repo.subscriptions();
    final manual = await _repo.servers(manual: true);
    final profiles = await _repo.servers(profiles: true);
    final by = <int, List<ServerRow>>{for (final s in subs) s.id: await _repo.servers(subscriptionId: s.id)};
    final groupCount = subs.length + (manual.isEmpty ? 0 : 1);
    var group = ServerGroup.parse(_settings.get(_kGroup)) ?? const AllGroup();
    // fall back to something that exists
    if (group is SubscriptionGroup && !by.containsKey(group.id)) group = const AllGroup();
    if (group is ManualGroup && manual.isEmpty) group = const AllGroup();
    if (group is ProfilesGroup && profiles.isEmpty) group = const AllGroup();
    if (group is AllGroup && groupCount == 1) group = subs.isNotEmpty ? SubscriptionGroup(subs.first.id) : group;
    final sel = int.tryParse(_settings.get(_kSelected) ?? '');
    var next = ServersState(
      subscriptions: subs,
      manual: manual,
      profiles: profiles,
      bySubscription: by,
      group: group,
      loaded: true,
      testing: state.testing,
      updating: state.updating,
      liveAutoId: state.liveAutoId,
      selectionNotice: state.selectionNotice,
    );
    if (sel != null && next.groupServers.any((s) => s.id == sel)) next = next.copyWith(selectedId: sel);
    state = next;
  }

  /// Switching group while connected reconnects with the new group's servers.
  Future<void> selectGroup(ServerGroup g) async {
    if (g.key == state.group.key) return;
    await _settings.set(_kGroup, g.key);
    await _settings.set(_kSelected, '');
    state = state.copyWith(group: g, clearSelected: true, clearLiveAuto: true);
    if (_connected) await ref.read(tunnelProvider.notifier).reconnect();
  }

  /// null = automatic. While connected the running core switches right away (no reconnect).
  Future<void> selectServer(int? id) async {
    await _settings.set(_kSelected, id?.toString() ?? '');
    state = id == null ? state.copyWith(clearSelected: true) : state.copyWith(selectedId: id, clearLiveAuto: true);
    if (!_connected) return;
    final tag = _liveTagFor(id);
    if (tag == null) {
      // the running tunnel does not have this choice (other group, or a single-server plan)
      await ref.read(tunnelProvider.notifier).reconnect();
      return;
    }
    try {
      await ref.read(tunnelPlatformProvider).selectOutbound(group: proxyTag, tag: tag);
      if (id == null) await refreshLiveAuto();
      // the exit address shown on Home must follow the server now in use
      unawaited(ref.read(tunnelProvider.notifier).refreshExit());
    } on Object {
      await ref.read(tunnelProvider.notifier).reconnect();
    }
  }

  /// True when the running tunnel uses the current group with more than one server (then the
  /// core can test them and switch between them live).
  bool get liveMatchesGroup => liveMatches(state.group);

  /// Same for any group: the running core holds exactly [g]'s servers.
  bool liveMatches(ServerGroup g) => _liveGroupKey == g.key && _liveIds.length > 1;

  /// Picks [id] (null = automatic) in group [g], which may not be the group in use yet: the
  /// tunnel then reconnects ONCE with the new group (never twice for group + server).
  Future<void> selectIn(ServerGroup g, int? id) async {
    if (g is ProfilesGroup) {
      if (id != null) await selectProfile(id);
      return;
    }
    if (g.key == state.group.key) return selectServer(id);
    await _settings.set(_kGroup, g.key);
    await _settings.set(_kSelected, id?.toString() ?? '');
    state = id == null
        ? state.copyWith(group: g, clearSelected: true, clearLiveAuto: true)
        : state.copyWith(group: g, selectedId: id, clearLiveAuto: true);
    if (_connected) await ref.read(tunnelProvider.notifier).reconnect();
  }

  /// "Fastest": measures [g] now (when the running tunnel allows it, else the last results are
  /// used), then uses its highest-scoring server (real delay + stability + protocol resilience).
  /// Returns the chosen server, or null when none answered.
  Future<ServerRow?> pickFastest(ServerGroup g) async {
    if (!_connected || liveMatches(g)) await testGroup(group: g);
    final health = ref.read(healthProvider);
    final now = DateTime.now();
    final candidates = [
      for (final r in state.serversOf(g))
        if (smartServerScore(r, health: health[r.id], now: now) < (1 << 30)) r,
    ];
    final best = smartRankServers(candidates, health: health, now: now).firstOrNull;
    if (best != null) await selectIn(g, best.id);
    return best;
  }

  /// Outbound tag of [id] (null = automatic) in the running core, or null if it is not there.
  String? _liveTagFor(int? id) {
    if (_liveGroupKey != state.group.key || _liveIds.length < 2) return null;
    if (id == null) return autoTag;
    final i = _liveIds.indexOf(id);
    return i < 0 ? null : serverTag(i);
  }

  /// Asks the running core which server its automatic group uses now.
  Future<void> refreshLiveAuto() async {
    if (!_connected || _liveIds.length < 2 || _liveGroupKey != state.group.key || state.selectedId != null) {
      if (state.liveAutoId != null) state = state.copyWith(clearLiveAuto: true);
      return;
    }
    try {
      final tag = await ref.read(tunnelPlatformProvider).groupSelected(autoTag);
      final i = tag == null ? -1 : _indexOfTag(tag);
      final id = i >= 0 && i < _liveIds.length ? _liveIds[i] : null;
      final before = state.liveAutoId;
      state = id == null ? state.copyWith(clearLiveAuto: true) : state.copyWith(liveAutoId: id);
      if (id != null && before != null && id != before) {
        unawaited(ref.read(tunnelProvider.notifier).refreshExit()); // automatic mode moved to another server
      }
    } on Object {
      // no answer from the core: keep what is shown
    }
  }

  static int _indexOfTag(String tag) => tag.startsWith('s') ? int.tryParse(tag.substring(1)) ?? -1 : -1;

  /// Called when the tunnel stops.
  void clearLive() {
    _liveIds = const [];
    _liveGroupKey = null;
    if (state.liveAutoId != null) state = state.copyWith(clearLiveAuto: true);
  }

  Future<int> addManual(ServerSpec spec) async {
    final id = await _repo.addManual(spec);
    await _settings.set(_kGroup, const ManualGroup().key);
    await _settings.set(_kSelected, '$id');
    await reload();
    return id;
  }

  Future<int> addSubscription(String url) async {
    final id = await _repo.addSubscription(url);
    await _settings.set(_kGroup, SubscriptionGroup(id).key);
    await _settings.set(_kSelected, '');
    await reload();
    return id;
  }

  /// Imports a subscription URL if new, or refreshes the existing entry if already added (no duplicates).
  Future<int> syncSubscriptionUrl(String url) async {
    final existing = await _repo.findSubscription(url);
    if (existing != null) {
      await _repo.refresh(existing);
      await reload();
      return existing;
    }
    return addSubscription(url);
  }

  Future<RefreshResult> refresh(int id) async {
    final r = await _repo.refresh(id);
    await reload();
    return r;
  }

  /// V2Box iOS style subscription update:
  /// - Fetches all subscriptions in the group concurrently (faster multi-sub update)
  /// - Preserves current selection cleanly without interrupting an active tunnel
  /// - On manual user refresh, automatically runs a fast parallel ping test right after update
  Future<List<RefreshResult>> refreshGroup({bool automatic = false}) async {
    if (state.updating) return const [];
    state = state.copyWith(updating: true);
    var anySuccess = false;
    try {
      final before = state.selectedId == null ? null : state.selected;
      final index = before == null ? 0 : state.groupServers.indexWhere((s) => s.id == before.id);
      final subs = state.groupSubscriptions;
      final results = subs.isEmpty
          ? const <RefreshResult>[]
          : await Future.wait([for (final s in subs) _refreshOne(s.id, automatic: automatic)]);
      anySuccess = results.any((r) => r.ok);
      await reload();
      await _keepSelection(before, index);
      return results;
    } finally {
      state = state.copyWith(updating: false);
      // V2Box iOS behavior: auto-ping refreshed servers immediately after manual update
      if (!automatic && anySuccess && state.groupServers.isNotEmpty) {
        unawaited(testGroup());
      }
    }
  }

  /// How long an automatic update leaves a "device limit reached" subscription alone.
  static const deviceLimitBackoff = Duration(minutes: 30);

  /// One subscription; when the direct download fails while the tunnel is up and verified, it is
  /// tried once more (the app's own traffic then leaves through the tunnel's path). A device-limit
  /// answer is final: asking again, directly or through the tunnel, would only hammer the panel.
  Future<RefreshResult> _refreshOne(int id, {bool automatic = false}) async {
    final sub = state.subscriptions.where((s) => s.id == id).firstOrNull;
    if (automatic && sub != null && sub.deviceLimit) {
      final at = sub.lastAttemptAt;
      if (at != null && DateTime.now().difference(at) < deviceLimitBackoff) {
        return const RefreshResult.failed(SubscriptionFetchException('device_limit'));
      }
    }
    var r = await _repo.refresh(id);
    final t = ref.read(tunnelProvider);
    if (!r.ok && r.error?.code != 'device_limit' && t.state == TunnelState.connected && t.verified) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      r = await _repo.refresh(id);
    }
    return r;
  }

  /// The chosen server vanished in an update: keep the choice by stable id when the row survived
  /// (updates keep ids), otherwise take the nearest match (same name, same host + protocol, same
  /// protocol, same position) and tell the user once through [ServersState.selectionNotice].
  Future<void> _keepSelection(ServerRow? before, int index) async {
    if (before == null) return;
    final rows = state.groupServers;
    if (rows.any((r) => r.id == before.id)) {
      if (state.selectedId == null) await selectServer(before.id);
      return;
    }
    if (rows.isEmpty) {
      await selectServer(null);
      return;
    }
    final pick =
        rows.where((r) => r.name == before.name).firstOrNull ??
        rows.where((r) => r.hostHint == before.hostHint && r.protocol == before.protocol).firstOrNull ??
        rows.where((r) => r.protocol == before.protocol).firstOrNull ??
        rows[index.clamp(0, rows.length - 1)];
    await selectServer(pick.id);
    state = state.copyWith(selectionNotice: pick.name);
  }

  void clearSelectionNotice() => state = state.copyWith(clearNotice: true);

  DateTime? _lastOpenRefresh;

  /// Automatic update on app open (cold start, or back from the background after 5 minutes or
  /// more): the active group's subscriptions, never blocking the UI, at most once per 60 seconds.
  /// No timer, no background work: nothing runs while the app is closed.
  Future<void> refreshOnOpen({DateTime? now}) async {
    final t = now ?? DateTime.now();
    final last = _lastOpenRefresh;
    if (last != null && t.difference(last) < const Duration(seconds: 60)) return;
    if (state.updating || state.groupSubscriptions.isEmpty) return;
    _lastOpenRefresh = t;
    await refreshGroup(automatic: true);
  }

  /// Automatic update: every subscription with auto update on whose interval has passed
  /// (failures keep the old list). Called on start, on resume and every few minutes.
  Future<void> refreshDue({DateTime? now}) async {
    if (state.updating) return;
    final t = now ?? DateTime.now();
    var any = false;
    for (final s in state.subscriptions) {
      if (!s.autoUpdate || s.deviceLimit) continue; // a refused device is asked again only on open / by hand
      final next = s.nextUpdateAt;
      if (next == null || !t.isBefore(next)) {
        any = true;
        await _repo.refresh(s.id);
      }
    }
    if (any) await reload();
  }

  Future<void> setAutoUpdate(int subscriptionId, {required bool enabled, int? hours}) async {
    await _repo.setAutoUpdate(subscriptionId, enabled: enabled, hours: hours);
    await reload();
  }

  /// Automatic connection (failover) on / off for one subscription.
  Future<void> setFailover(int subscriptionId, {required bool enabled}) async {
    await _repo.setFailover(subscriptionId, enabled: enabled);
    await reload();
  }

  Future<void> setFavorite(int id, bool fav) async {
    await _repo.setFavorite(id, fav);
    await reload();
  }

  Future<void> deleteServer(int id) async {
    await _repo.deleteServer(id);
    await reload();
  }

  Future<void> deleteSubscription(int id) async {
    await _repo.deleteSubscription(id);
    if (state.group == SubscriptionGroup(id)) await _settings.set(_kGroup, const AllGroup().key);
    await reload();
  }

  /// The user's own name; empty = the panel's again.
  Future<void> renameSubscription(int id, String? name) async {
    await _repo.renameSubscription(id, name);
    await reload();
  }

  /// New link for a subscription; it is downloaded first, nothing changes if that fails
  /// (throws SubscriptionFetchException). Reconnects when the tunnel uses its servers.
  Future<RefreshResult> changeSubscriptionUrl(int id, String url) async {
    final r = await _repo.changeSubscriptionUrl(id, url);
    await reload();
    if (_connected && (state.group == SubscriptionGroup(id) || state.group is AllGroup)) {
      await ref.read(tunnelProvider.notifier).reconnect();
    }
    return r;
  }

  Future<void> renameServer(int id, String name) async {
    await _repo.renameServer(id, name);
    await reload();
  }

  // ── WireGuard / OpenVPN profiles ───────────────────────────────────────────

  /// Adds a profile and makes it the one in use (switching to the profiles group).
  Future<int> addProfile(ServerSpec spec) async {
    final id = await _repo.addProfile(spec);
    await reload();
    await selectProfile(id);
    return id;
  }

  /// Uses this profile. While connected the tunnel reconnects with it.
  Future<void> selectProfile(int id) async {
    final changed = state.group is! ProfilesGroup || state.selectedId != id;
    await _settings.set(_kGroup, const ProfilesGroup().key);
    await _settings.set(_kSelected, '$id');
    state = state.copyWith(group: const ProfilesGroup(), selectedId: id, clearLiveAuto: true);
    if (changed && _connected) await ref.read(tunnelProvider.notifier).reconnect();
  }

  /// New content for a profile (e.g. OpenVPN username / password). Reconnects if it is in use.
  Future<void> replaceProfile(int id, ServerSpec spec) async {
    await _repo.replaceProfile(id, spec);
    await reload();
    if (_connected && state.group is ProfilesGroup && state.selectedId == id) {
      await ref.read(tunnelProvider.notifier).reconnect();
    }
  }

  /// The running tunnel: its group and its server ids in outbound order (s0, s1, …).
  String? _liveGroupKey;
  List<int> _liveIds = const [];

  /// Server ids of the running tunnel, in outbound order (tag s0 = first).
  List<int> get liveIds => _liveIds;

  /// The fallback chain moved the running core to [id]: remember it as the chosen server
  /// (no reconnect: the core already uses it).
  Future<void> adoptFallback(int id) async {
    await _settings.set(_kSelected, '$id');
    state = state.copyWith(selectedId: id, clearLiveAuto: true);
  }

  /// Persists a single-server ping result (from Home capsule / hero card / floating ping)
  /// and refreshes the server rows so the config box and server list show the new latency immediately.
  Future<void> recordSinglePing(int id, {int? tcpMs, int? delayMs, bool clearDelay = false}) async {
    try {
      await _repo.recordTest(id, tcpMs: tcpMs, delayMs: delayMs, clearDelay: clearDelay);
      await reload();
    } on Object {
      // ignore if the row was deleted while the probe was in flight
    }
  }

  /// Tests every server of the active group sequentially (one-by-one, v2rayNG style):
  /// TCP ping + real HTTP 204 delay (`gstatic.com/generate_204`) through each server, updating
  /// the UI after each server completes so results stream in cleanly without saturating sockets.
  /// While connected, the running core measures its own live group without interrupting the tunnel.
  Future<void> testGroup({ServerGroup? group}) async {
    if (state.testing) return;
    final g = group ?? state.group;
    state = state.copyWith(testing: true);
    try {
      final connected = _connected;
      final live = connected && liveMatches(g);
      // In the running core the tags follow the live plan's order, so test in that order.
      final order = live ? _liveIds : [for (final r in state.serversOf(g)) r.id];
      final ids = <int>[];
      final specs = <ServerSpec>[];
      for (final id in order) {
        try {
          specs.add(await _repo.spec(id));
          ids.add(id);
        } on Object {
          if (live) return; // positions would no longer match the core's tags
        }
      }
      if (specs.isEmpty) return;
      // Clear previous ping measurements immediately so stale values disappear before fresh results stream in.
      await _repo.clearTests(ids);
      await reload();
      final tester = ref.read(serverTesterProvider);
      final anti = ref.read(netSettingsProvider).anti;
      final protocols = ref.read(protocolSettingsProvider);
      final probe = ref.read(probeSettingsProvider);
      final delayUrl = probe.delayUrl;
      final mode = probe.pingMode;
      final skipOpenVpn = ref.read(openVpnFlagProvider);

      if (mode == PingMode.tcp) {
        // V2Box iOS style fast parallel TCPing: 10 concurrent sockets per batch with instant UI stream.
        const tcpBatch = 10;
        for (var start = 0; start < ids.length; start += tcpBatch) {
          final end = (start + tcpBatch).clamp(0, ids.length);
          final results = await Future.wait([for (var i = start; i < end; i++) tester.tcpPing(specs[i])]);
          for (var k = 0; k < results.length; k++) {
            await _repo.recordTest(ids[start + k], tcpMs: results[k] ?? -1, clearDelay: true);
          }
          await reload();
        }
      } else if (!connected) {
        // V2Box iOS style fast parallel HTTP 204 Real Delay: 8 servers per core boot with 3.8s timeout.
        const batchSize = 8;
        for (var start = 0; start < ids.length; start += batchSize) {
          final end = (start + batchSize).clamp(0, ids.length);
          final batchSpecs = specs.sublist(start, end);
          final tcpFuture = mode == PingMode.both
              ? Future.wait([for (final spec in batchSpecs) tester.tcpPing(spec)])
              : null;
          List<int> delays;
          try {
            delays = await tester.realDelaysBatch(
              batchSpecs,
              tagOffset: start,
              anti: anti,
              protocols: protocols,
              delayUrl: delayUrl,
              skipOpenVpn: skipOpenVpn,
            );
          } on Object {
            delays = List<int>.filled(batchSpecs.length, -1);
          }
          final tcp = tcpFuture == null ? null : await tcpFuture;
          for (var k = 0; k < batchSpecs.length; k++) {
            await _repo.recordTest(ids[start + k], tcpMs: tcp?[k], delayMs: delays[k]);
          }
          await reload();
        }
      } else {
        // Connected: probe the live tunnel's urltest group cleanly without interrupting the VPN,
        // and run optional TCP pings concurrently in parallel batches.
        List<int?>? tcp;
        if (mode == PingMode.both) {
          tcp = List<int?>.filled(specs.length, null);
          const tcpBatch = 10;
          for (var start = 0; start < specs.length; start += tcpBatch) {
            final end = (start + tcpBatch).clamp(0, specs.length);
            final part = await Future.wait([for (var i = start; i < end; i++) tester.tcpPing(specs[i])]);
            for (var k = 0; k < part.length; k++) {
              tcp[start + k] = part[k];
            }
          }
        }
        List<int?> delays = List.filled(specs.length, null);
        if (live) {
          try {
            delays = await tester.realDelays(
              specs,
              connected: true,
              anti: anti,
              protocols: protocols,
              delayUrl: delayUrl,
              skipOpenVpn: skipOpenVpn,
            );
          } on Object {
            delays = List.filled(specs.length, -1);
          }
        }
        for (var i = 0; i < ids.length; i++) {
          await _repo.recordTest(ids[i], tcpMs: tcp?[i], delayMs: delays[i]);
        }
        await reload();
        if (live) await refreshLiveAuto();
      }
    } finally {
      state = state.copyWith(testing: false);
    }
  }

  /// Specs for the tunnel: all usable servers of the active group, and the index of the
  /// selected one (null = automatic). In automatic mode the fastest server of the last test
  /// comes first, so the very first connections already use a good one while the core is
  /// still measuring.
  Future<({List<ServerSpec> specs, int? selectedIndex, String name})?> tunnelPlan() async {
    // WireGuard / OpenVPN: only the chosen profile (each one is a live connection of its own)
    var rows = state.group is ProfilesGroup && state.selected != null ? [state.selected!] : [...state.groupServers];
    if (state.selected == null) {
      final health = ref.read(healthProvider);
      rows = smartRankServers(rows, health: health);
    }
    final specs = <ServerSpec>[];
    final ids = <int>[];
    int? index;
    for (final r in rows) {
      try {
        final s = await _repo.spec(r.id);
        if (r.id == state.selectedId) index = specs.length;
        specs.add(s);
        ids.add(r.id);
      } on Object {
        // a stored entry that no longer parses is skipped, never sent half-broken to the core
      }
    }
    if (specs.isEmpty) return null;
    _liveGroupKey = state.group.key;
    _liveIds = ids;
    final name = index != null
        ? specs[index].name
        : (specs.length == 1 ? specs.first.name : (state.activeSubscription?.name ?? specs.first.name));
    return (specs: specs, selectedIndex: index, name: name);
  }
}

final serversProvider = NotifierProvider<ServersController, ServersState>(ServersController.new);
