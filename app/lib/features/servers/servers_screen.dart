import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fab/fab_logic.dart';
import '../../core/flags/country.dart';
import '../../core/format/formatters.dart';
import '../../core/profiles/vpn_file.dart' show vpnKindOpenVpn, vpnKindWireGuard;
import '../../core/servers/info_settings.dart';
import '../../core/servers/server_name.dart';
import '../../core/servers/server_repository.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/servers/share_link.dart' show ServerSpec;
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/widgets.dart';
import '../config/add_sheet.dart';
import '../config/texts.dart';
import '../flags/country_flag.dart';
import '../profiles/profiles_screen.dart';
import '../subscriptions/subscription_edit_screen.dart';
import '../subscriptions/subscriptions_screen.dart';
import '../subscriptions/usage_card.dart' show DeviceLimitBox;
import 'delete_subscription_sheet.dart';
import 'server_badges.dart';
import 'server_detail_screen.dart';

/// Text + color for a measurement (-1 = no answer, null = not tested).
(String, Color) measureText(AppLocalizations l, int? ms, String lang, DigitStyle digits, ThemeTokens t) {
  if (ms == null) return (l.serversNotTested, ThemeTokens.muted);
  if (ms < 0) return (l.serversNoAnswer, ThemeTokens.err);
  final color = ms < 300
      ? ThemeTokens.ok
      : ms < 800
      ? ThemeTokens.warn
      : ThemeTokens.err;
  return (l.serversMs(localizeDigits('$ms', lang, digits)), color);
}

/// Ping order for the list: favourites first inside each class; answered servers by latency, then the
/// untested ones, then the unreachable ones.
List<ServerRow> sortServersByPing(List<ServerRow> rows, {bool enabled = true}) {
  if (!enabled) return rows;
  int cls(ServerRow r) {
    final ms = r.lastDelayMs ?? r.lastTcpMs;
    return ms == null ? 1 : (ms < 0 ? 2 : 0);
  }

  final order = {for (var i = 0; i < rows.length; i++) rows[i].id: i};
  return [...rows]..sort((a, b) {
    final c = cls(a).compareTo(cls(b));
    if (c != 0) return c;
    if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
    if (cls(a) == 0) {
      final byMs = (a.lastDelayMs ?? a.lastTcpMs!).compareTo(b.lastDelayMs ?? b.lastTcpMs!);
      if (byMs != 0) return byMs;
    }
    return order[a.id]!.compareTo(order[b.id]!);
  });
}

/// The group the servers tab SHOWS. Kept for deep-links (e.g. Welcome screen -> ProfilesGroup).
class ServersView extends Notifier<String?> {
  @override
  String? build() => null;

  void show(ServerGroup g) => state = g.key;
}

final serversViewProvider = NotifierProvider<ServersView, String?>(ServersView.new);

/// Calm-inspired NOX Servers screen in Deep Blue Dark Glass:
/// 1. Header ("Servers" + search, refresh-all, add "+", menu)
/// 2. Two pill buttons in a row: "Connect fastest" (primary blue gradient) & "Test ping" (glass)
/// 3. Section label "CORES" + active count + Core cards row (All / sing-box / Xray / Files)
/// 4. ONE unified 24 dp glass panel for the selected core with collapsible Local configs (hidden
///    when empty) and Subscription accordion groups (first expanded, rest collapsed), 56 dp
///    location rows with 3-bar signal strength, and swipe-to-reveal Edit & Delete actions.
class ServersScreen extends ConsumerStatefulWidget {
  const ServersScreen({super.key});

  @override
  ConsumerState<ServersScreen> createState() => _ServersScreenState();
}

class _ServersScreenState extends ConsumerState<ServersScreen> {
  final _search = TextEditingController();

  /// null = All cores; else 'sing-box', 'Xray', 'WireGuard', 'OpenVPN', or '__files__'.
  String? _core;
  bool _sortPing = true;
  bool _favoritesOnly = false;

  /// Selected horizontal group tab (`sub:<id>` or `local`; null = auto-pick first group).
  String? _selectedGroupKey;

  /// Currently revealed swipe-action key (only one row open at a time).
  String? _openSwipeKey;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _push(Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

  void _snack(String text, {SnackBarAction? action}) => ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), action: action));

  void _select(ServerGroup group, ServerRow row) {
    setState(() => _openSwipeKey = null);
    unawaited(ref.read(serversProvider.notifier).selectIn(group, row.id));
    _snack(context.l10n.serversSelectedHint(cleanServerName(row.name)));
  }

  String _relativeUpdate(DateTime? at, String lang, DigitStyle digits) {
    final fa = lang == 'fa';
    if (at == null) return '';
    final diff = DateTime.now().difference(at);
    if (diff.inMinutes < 1) return fa ? 'هم‌اکنون' : 'just now';
    if (diff.inHours < 1) {
      final m = localizeDigits('${diff.inMinutes}', lang, digits);
      return fa ? '$m دقیقه پیش' : '${m}m ago';
    }
    if (diff.inDays < 1) {
      final h = localizeDigits('${diff.inHours}', lang, digits);
      return fa ? '$h ساعت پیش' : '${h}h ago';
    }
    final d = localizeDigits('${diff.inDays}', lang, digits);
    return fa ? '$d روز پیش' : '${d}d ago';
  }

  Future<void> _deleteSingleServer(ServerRow row) async {
    setState(() => _openSwipeKey = null);
    final ctl = ref.read(serversProvider.notifier);
    final repo = ref.read(serverRepositoryProvider);
    ServerSpec? backup;
    try {
      backup = await repo.spec(row.id);
    } on Object {
      backup = null;
    }
    await ctl.deleteServer(row.id);
    if (!mounted) return;
    final fa = context.lang == 'fa';
    final name = cleanServerName(row.name);
    _snack(
      fa ? '«$name» حذف شد.' : 'Deleted “$name”.',
      action: backup == null
          ? null
          : SnackBarAction(
              label: fa ? 'بازگردانی' : 'Undo',
              onPressed: () => unawaited(ctl.addManual(backup!)),
            ),
    );
  }

  Future<void> _deleteSubscription(SubscriptionRow sub, int locationCount, DigitStyle digits) async {
    setState(() => _openSwipeKey = null);
    final ok = await showDeleteSubscriptionSheet(
      context,
      name: sub.name,
      locationCount: locationCount,
      digits: digits,
    );
    if (!ok || !mounted) return;
    await ref.read(serversProvider.notifier).deleteSubscription(sub.id);
    if (!mounted) return;
    final fa = context.lang == 'fa';
    _snack(fa ? 'اشتراک «${sub.name}» حذف شد.' : 'Deleted “${sub.name}”.');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final fa = lang == 'fa';
    final digits = ref.watch(digitsProvider);
    final s = ref.watch(serversProvider);
    final ctl = ref.read(serversProvider.notifier);
    final tunnel = ref.watch(tunnelProvider);
    final showInfo = ref.watch(showInfoEntriesProvider);
    String num(int v) => localizeDigits('$v', lang, digits);

    // Honor deep-link to ProfilesGroup (e.g. from Welcome screen)
    final viewOverride = ref.watch(serversViewProvider);
    final forceFiles = viewOverride == const ProfilesGroup().key;
    final activeCore = forceFiles && _core == null ? '__files__' : _core;
    final isFiles = activeCore == '__files__' || activeCore == 'WireGuard' || activeCore == 'OpenVPN';

    // Compute counts across all servers per engine
    final coreCounts = <String, int>{};
    for (final r in s.allServers) {
      final c = coreChipFor(r);
      coreCounts[c] = (coreCounts[c] ?? 0) + 1;
    }
    final wgCount = s.profiles.where((p) => coreChipFor(p) == 'WireGuard').length;
    final ovpnCount = s.profiles.where((p) => coreChipFor(p) == 'OpenVPN').length;
    final engineCores = [
      for (final c in coreCounts.keys.toList()..sort()) (c, c, coreCounts[c]!),
      if (wgCount > 0) ('WireGuard', 'WireGuard', wgCount),
      if (ovpnCount > 0) ('OpenVPN', 'OpenVPN', ovpnCount),
    ];

    final coreCards = <(String?, String, int)>[
      (null, l.serversAllProtocols, s.allServers.length),
      ...engineCores,
      if (wgCount == 0 && ovpnCount == 0) ('__files__', l.serversFilesGroup, s.profiles.length),
    ];

    bool matchesCore(ServerRow r) =>
        (activeCore == null || coreChipFor(r) == activeCore) && (!_favoritesOnly || r.favorite);

    // Live health summary for the Happ Pro header pill
    var healthyCount = 0;
    int? bestMs;
    for (final r in s.allServers) {
      final ms = r.lastDelayMs ?? r.lastTcpMs;
      if (ms != null && ms > 0) {
        healthyCount++;
        if (bestMs == null || ms < bestMs) bestMs = ms;
      }
    }

    final query = _search.text;
    final manualRows = sortServersByPing(
      [
        for (final r in searchServers(s.manual, query))
          if (matchesCore(r)) r,
      ],
      enabled: _sortPing,
    );
    final subEntries = <(SubscriptionRow, List<ServerRow>)>[
      for (final sub in s.subscriptions)
        (
          sub,
          sortServersByPing(
            [
              for (final r in searchServers(s.serversOf(SubscriptionGroup(sub.id)), query))
                if (matchesCore(r)) r,
            ],
            enabled: _sortPing,
          ),
        ),
    ];
    final visibleSubs = query.trim().isEmpty
        ? subEntries
        : [
            for (final e in subEntries)
              if (e.$2.isNotEmpty) e,
          ];
    final groupCount = (manualRows.isNotEmpty ? 1 : 0) + visibleSubs.length;

    final connected = tunnel.state == TunnelState.connected;
    final testGroupTarget = s.group is ProfilesGroup ? const AllGroup() : s.group;
    final cantTest = tunnel.state == TunnelState.connecting || (connected && !ctl.liveMatches(testGroupTarget));
    final failoverSubs = s.subscriptions;
    final failoverOn = failoverSubs.isNotEmpty && failoverSubs.every((x) => x.failover);
    final best = s.bestOf(const AllGroup());
    final liveAuto = s.liveAuto;
    final autoSubtitle = liveAuto != null
        ? l.serversAutoNow(cleanServerName(liveAuto.name))
        : (!connected && best != null ? l.serversAutoBest(cleanServerName(best.name)) : l.serversAutoHint);
    final autoOn = s.selectedId == null && s.group is! ProfilesGroup;

    Future<void> updateSubs(List<SubscriptionRow> subs) async {
      final results = <RefreshResult>[for (final sub in subs) await ctl.refresh(sub.id)];
      if (!mounted || results.isEmpty) return;
      final failed = results.where((r) => !r.ok).toList();
      _snack(
        failed.isEmpty
            ? l.serversUpdated(results.fold<int>(0, (n, r) => n + r.servers))
            : fetchExceptionText(l, failed.first.error!),
      );
    }

    Future<void> connectFastest() async {
      final target = s.subscriptions.length == 1 && s.manual.isEmpty
          ? SubscriptionGroup(s.subscriptions.first.id)
          : const AllGroup();
      final picked = await ctl.pickFastest(target);
      if (!mounted) return;
      if (picked == null) return _snack(l.serversFastestNone);
      _snack(l.serversFastestPicked(cleanServerName(picked.name)));
      final st = ref.read(tunnelProvider).state;
      if (st == TunnelState.disconnected || st == TunnelState.failed) {
        if (fabLocked(ref.read(serversProvider), DateTime.now())) return;
        await ref.read(tunnelProvider.notifier).connect();
      }
    }

    void pickCore(String? c) {
      setState(() {
        _core = c;
        _openSwipeKey = null;
      });
      if (c == '__files__' || c == 'WireGuard' || c == 'OpenVPN') {
        ref.read(serversViewProvider.notifier).show(const ProfilesGroup());
      } else if (forceFiles) {
        ref.read(serversViewProvider.notifier).show(const AllGroup());
      }
    }

    final moreMenu = PopupMenuButton<String>(
      key: const Key('servers-menu'),
      tooltip: l.serversMenu,
      onSelected: (v) {
        switch (v) {
          case 'subs':
            _push(const SubscriptionsScreen());
          case 'files':
            pickCore('__files__');
          case 'failover':
            for (final sub in failoverSubs) {
              unawaited(ctl.setFailover(sub.id, enabled: !failoverOn));
            }
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'subs', child: Text(l.subsTitle)),
        PopupMenuItem(value: 'files', child: Text(l.serversFilesGroup)),
        if (failoverSubs.isNotEmpty)
          CheckedPopupMenuItem(
            key: const Key('failover-toggle'),
            value: 'failover',
            checked: failoverOn,
            child: Text(l.serversAutoConnect),
          ),
      ],
      child: const _CircleBtn(icon: Icons.more_vert_rounded),
    );

    final selectedCoreTitle =
        coreCards.where((c) => c.$1 == activeCore).firstOrNull?.$2 ?? l.serversAllProtocols;
    final groupsLabel = fa ? '· ${num(groupCount)} گروه' : '· ${num(groupCount)} groups';

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 118 + MediaQuery.paddingOf(context).bottom),
      children: [
        // 1. Happ Pro Header: Title + live server health summary + Refresh, Add "+", More
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.navServers,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, height: 1.1),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    [
                      fa ? '${num(s.allServers.length)} سرور' : '${num(s.allServers.length)} servers',
                      if (healthyCount > 0) (fa ? '${num(healthyCount)} سالم' : '${num(healthyCount)} online'),
                      if (bestMs != null) (fa ? 'بهترین ${num(bestMs)} ms' : 'best ${num(bestMs)} ms'),
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: bestMs != null ? const Color(0xFF6EE7B7) : ThemeTokens.muted,
                      fontFeatures: tabular,
                    ),
                  ),
                ],
              ),
            ),
            if (s.subscriptions.isNotEmpty)
              _CircleTap(
                icon: Icons.sync_rounded,
                tooltip: l.serversUpdate,
                busy: s.updating,
                onTap: s.updating ? null : () => unawaited(updateSubs(s.subscriptions)),
              ),
            _CircleTap(
              icon: Icons.add_rounded,
              tooltip: l.subsAdd,
              primary: true,
              onTap: () => unawaited(showAddSheet(context, ref)),
            ),
            moreMenu,
          ],
        ),
        const SizedBox(height: 12),

        // 2. Happ Always-Visible Search + Sort-by-Ping + Favorites Filter Strip
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 40,
                child: TextField(
                  key: const Key('servers-search'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: ThemeTokens.text, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: fa ? 'جستجوی سرور یا کشور...' : l.serversSearch,
                    hintStyle: const TextStyle(color: ThemeTokens.muted, fontSize: 12.5),
                    prefixIcon: const Icon(Icons.search_rounded, size: 18, color: ThemeTokens.muted),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l.commonClear,
                            icon: const Icon(Icons.close_rounded, size: 16),
                            onPressed: () => setState(_search.clear),
                          ),
                    filled: true,
                    fillColor: t.card.withValues(alpha: 0.85),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: t.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: t.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: t.a1.withValues(alpha: 0.65)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: fa ? 'مرتب‌سازی بر اساس پینگ' : 'Sort by ping',
              child: InkWell(
                borderRadius: BorderRadius.circular(13),
                onTap: () => setState(() => _sortPing = !_sortPing),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: _sortPing ? t.a1.withValues(alpha: 0.16) : t.card.withValues(alpha: 0.85),
                    border: Border.all(color: _sortPing ? t.a1.withValues(alpha: 0.5) : t.line),
                  ),
                  child: Icon(
                    Icons.sort_rounded,
                    size: 18,
                    color: _sortPing ? t.a1 : ThemeTokens.muted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Tooltip(
              message: fa ? 'فقط علاقه‌مندی‌ها' : 'Favorites only',
              child: InkWell(
                borderRadius: BorderRadius.circular(13),
                onTap: () => setState(() => _favoritesOnly = !_favoritesOnly),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: _favoritesOnly
                        ? const Color(0xFFFBBF24).withValues(alpha: 0.16)
                        : t.card.withValues(alpha: 0.85),
                    border: Border.all(
                      color: _favoritesOnly ? const Color(0xFFFBBF24).withValues(alpha: 0.55) : t.line,
                    ),
                  ),
                  child: Icon(
                    _favoritesOnly ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 18,
                    color: _favoritesOnly ? const Color(0xFFFBBF24) : ThemeTokens.muted,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 3. Two Happ Action Pills: Connect Fastest + Test All Ping
        Row(
          children: [
            Expanded(
              flex: 14,
              child: _ActionPill(
                key: const Key('connect-fastest'),
                icon: Icons.bolt_rounded,
                label: l.serversConnectFastest,
                primary: true,
                onTap: isFiles || s.allServers.isEmpty || s.testing || tunnel.state == TunnelState.connecting
                    ? null
                    : () => unawaited(connectFastest()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 10,
              child: _ActionPill(
                key: const Key('test-all'),
                icon: Icons.speed_rounded,
                label: s.testing ? l.serversTesting : l.serversTestAll,
                onTap: isFiles || s.allServers.isEmpty || s.testing || cantTest
                    ? null
                    : () => unawaited(ctl.testGroup(group: const AllGroup())),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 4. Compact Happ Core Filter Pills (34dp single-line chips)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < coreCards.length; i++) ...[
                if (i > 0) const SizedBox(width: 7),
                _CoreCard(
                  key: Key('core-${coreCards[i].$1 ?? 'all'}'),
                  name: coreCards[i].$2,
                  countText: num(coreCards[i].$3),
                  selected: activeCore == coreCards[i].$1,
                  onTap: () => pickCore(coreCards[i].$1),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Device-limit warnings if any
        for (final limited in s.subscriptions.where((x) => x.deviceLimit)) ...[
          DeviceLimitBox(sub: limited),
          const SizedBox(height: 10),
        ],
        // 5. Horizontal subscription & local group tabs side-by-side; tap any tab to view its configs below
        if (!isFiles && (visibleSubs.isNotEmpty || manualRows.isNotEmpty)) ...[
          _buildGroupTabs(
            visibleSubs: visibleSubs,
            manualRows: manualRows,
            num: num,
            l: l,
          ),
          const SizedBox(height: 10),
        ],
        // 6. Unified selected-group panel (ONE 24 dp glass card, clipped, hairline dividers)
        if (isFiles)
          ProfilesScreen(
            embedded: true,
            only: activeCore == 'WireGuard' ? vpnKindWireGuard : (activeCore == 'OpenVPN' ? vpnKindOpenVpn : null),
          )
        else if (s.allServers.isEmpty && s.loaded)
          AppCard(
            highlighted: true,
            child: Row(
              children: [
                Icon(Icons.public_off_rounded, color: t.tx2),
                const SizedBox(width: 12),
                Expanded(child: Text(l.serversEmpty)),
              ],
            ),
          )
        else
          _buildSelectedGroupPanel(
            s: s,
            ctl: ctl,
            visibleSubs: visibleSubs,
            manualRows: manualRows,
            selectedCoreTitle: selectedCoreTitle,
            groupsLabel: groupsLabel,
            cantTest: cantTest,
            autoSubtitle: autoSubtitle,
            autoOn: autoOn,
            query: query,
            showInfo: showInfo,
            lang: lang,
            digits: digits,
            num: num,
            onRefreshSub: (sub) => unawaited(updateSubs([sub])),
          ),
      ],
    );
  }

  String? _resolveActiveGroupKey(
    List<(SubscriptionRow, List<ServerRow>)> visibleSubs,
    List<ServerRow> manualRows,
  ) {
    final available = <String>[
      for (final e in visibleSubs) 'sub:${e.$1.id}',
      if (manualRows.isNotEmpty) 'local',
    ];
    if (available.isEmpty) return null;
    if (_selectedGroupKey != null && available.contains(_selectedGroupKey)) return _selectedGroupKey;
    return available.first;
  }

  Widget _buildGroupTabs({
    required List<(SubscriptionRow, List<ServerRow>)> visibleSubs,
    required List<ServerRow> manualRows,
    required String Function(int) num,
    required AppLocalizations l,
  }) {
    final activeKey = _resolveActiveGroupKey(visibleSubs, manualRows);
    final tabs = <(String, Key, IconData, String, int)>[
      for (final e in visibleSubs)
        ('sub:${e.$1.id}', Key('group-sub:${e.$1.id}'), Icons.link_rounded, e.$1.name, e.$2.length),
      if (manualRows.isNotEmpty)
        ('local', const Key('group-manual'), Icons.smartphone_rounded, l.serversManualGroup, manualRows.length),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _SubGroupTab(
              key: tabs[i].$2,
              icon: tabs[i].$3,
              label: tabs[i].$4,
              countText: num(tabs[i].$5),
              selected: activeKey == tabs[i].$1,
              onTap: () => setState(() {
                _selectedGroupKey = tabs[i].$1;
                _openSwipeKey = null;
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSelectedGroupPanel({
    required ServersState s,
    required ServersController ctl,
    required List<(SubscriptionRow, List<ServerRow>)> visibleSubs,
    required List<ServerRow> manualRows,
    required String selectedCoreTitle,
    required String groupsLabel,
    required bool cantTest,
    required String autoSubtitle,
    required bool autoOn,
    required String query,
    required bool showInfo,
    required String lang,
    required DigitStyle digits,
    required String Function(int) num,
    required ValueChanged<SubscriptionRow> onRefreshSub,
  }) {
    final l = context.l10n;
    final t = context.tokens;
    final fa = lang == 'fa';
    final activeKey = _resolveActiveGroupKey(visibleSubs, manualRows);
    final activeSubEntry = activeKey != null && activeKey.startsWith('sub:')
        ? visibleSubs.where((e) => 'sub:${e.$1.id}' == activeKey).firstOrNull
        : null;
    final activeSub = activeSubEntry?.$1;
    final activeRows = activeSubEntry != null
        ? activeSubEntry.$2
        : (activeKey == 'local' ? manualRows : const <ServerRow>[]);
    final activeServerGroup = activeSub != null ? SubscriptionGroup(activeSub.id) : const ManualGroup();
    final selectedId = s.group is ProfilesGroup ? null : s.selectedId;

    final updated = activeSub != null ? _relativeUpdate(activeSub.lastSuccessAt, lang, digits) : '';
    final countText = num(activeRows.length);
    final subMeta = activeSub != null
        ? [
            fa ? '$countText سرور' : '$countText locations',
            if (updated.isNotEmpty) (fa ? 'به‌روزشده $updated' : 'updated $updated'),
          ].join(' · ')
        : (fa ? '$countText کانفیگ · روی این دستگاه' : '$countText configs · on this device');

    return Container(
      key: const Key('selected-core-panel'),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.line),
        boxShadow: const [BoxShadow(color: Color(0x70000000), blurRadius: 24, offset: Offset(0, 8))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Panel header: core title + count & sort toggle
          Padding(
            key: const Key('list-header'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          activeSub?.name ?? (activeKey == 'local' ? l.serversManualGroup : selectedCoreTitle),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          activeKey != null ? '· $countText' : groupsLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: ThemeTokens.muted, fontFeatures: tabular),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    widthFactor: 1,
                    child: InkWell(
                      key: const Key('sort-toggle'),
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _sortPing = !_sortPing),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.swap_vert_rounded, size: 17, color: t.tx),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  _sortPing ? l.serversSortPing : l.serversSortList,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.tx2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Active subscription quick bar (updated info + Refresh / Edit / Delete)
          if (activeSub != null) ...[
            Divider(height: 1, thickness: 1, color: t.line),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 2, 6, 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      subMeta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: ThemeTokens.muted, fontFeatures: tabular),
                    ),
                  ),
                  IconButton(
                    tooltip: l.serversUpdate,
                    icon: Icon(Icons.sync_rounded, size: 18, color: t.tx2),
                    onPressed: s.updating ? null : () => onRefreshSub(activeSub),
                  ),
                  IconButton(
                    tooltip: fa ? 'ویرایش' : 'Edit',
                    icon: Icon(Icons.edit_outlined, size: 18, color: t.tx2),
                    onPressed: () => _push(SubscriptionEditScreen(sub: activeSub)),
                  ),
                  IconButton(
                    tooltip: l.commonDelete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: ThemeTokens.err),
                    onPressed: () => unawaited(_deleteSubscription(activeSub, activeRows.length, digits)),
                  ),
                ],
              ),
            ),
          ],
          if (cantTest)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: Text(l.serversNeedDisconnect, style: Theme.of(context).textTheme.bodySmall),
            ),
          // Automatic fastest row (when > 1 server)
          if (activeRows.length > 1 && query.trim().isEmpty) ...[
            Divider(height: 1, thickness: 1, color: t.line),
            _AutoRow(
              title: l.serversAuto,
              subtitle: autoSubtitle,
              selected: autoOn,
              onTap: () => unawaited(ctl.selectIn(activeServerGroup, null)),
            ),
          ],
          if (activeRows.isNotEmpty) ...[
            Divider(height: 1, thickness: 1, color: t.line),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showInfo && activeSub != null)
                    for (final info in activeSub.infoEntries)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                        child: Text(info, style: const TextStyle(fontSize: 11.5, color: ThemeTokens.muted)),
                      ),
                  for (var i = 0; i < activeRows.length; i++) ...[
                    if (i > 0) Divider(height: 1, thickness: 1, indent: 10, endIndent: 10, color: t.line),
                    _buildLocationRow(
                      group: activeServerGroup,
                      row: activeRows[i],
                      selected: selectedId == activeRows[i].id,
                      lang: lang,
                      digits: digits,
                    ),
                  ],
                ],
              ),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                l.serversNoMatch,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLocationRow({
    required ServerGroup group,
    required ServerRow row,
    required bool selected,
    required String lang,
    required DigitStyle digits,
  }) {
    final fa = lang == 'fa';
    final swipeKey = 'srv:${row.id}';
    return _SwipeRevealTile(
      key: ValueKey('server-${row.id}'),
      open: _openSwipeKey == swipeKey,
      onOpenChanged: (v) =>
          setState(() => _openSwipeKey = v ? swipeKey : (_openSwipeKey == swipeKey ? null : _openSwipeKey)),
      editLabel: fa ? 'ویرایش' : 'Edit',
      deleteLabel: context.l10n.commonDelete,
      onEdit: () {
        setState(() => _openSwipeKey = null);
        _push(ServerDetailScreen(serverId: row.id));
      },
      onDelete: () => unawaited(_deleteSingleServer(row)),
      child: _LocationRow(
        row: row,
        selected: selected,
        lang: lang,
        digits: digits,
        onTap: () => _select(group, row),
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SizedBox(
      width: 48,
      height: 48,
      child: Center(
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: t.card,
            border: Border.all(color: t.line),
            boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 4))],
          ),
          child: Icon(icon, size: 20, color: ThemeTokens.text),
        ),
      ),
    );
  }
}

class _CircleTap extends StatelessWidget {
  const _CircleTap({required this.icon, required this.tooltip, this.primary = false, this.busy = false, this.onTap});

  final IconData icon;
  final String tooltip;
  final bool primary;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: SizedBox(
            width: 48,
            height: 48,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Center(
                child: Ink(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: primary ? null : t.card,
                    gradient: primary
                        ? LinearGradient(
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                            colors: [t.btn1, t.btn2],
                          )
                        : null,
                    border: Border.all(color: primary ? t.line2 : t.line),
                    boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 4))],
                  ),
                  child: Center(
                    child: busy
                        ? SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(strokeWidth: 2, color: t.a1),
                          )
                        : Icon(icon, size: 20, color: primary ? t.btx : ThemeTokens.text),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({super.key, required this.icon, required this.label, this.primary = false, this.onTap});

  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(18);
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : .48,
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            height: 48,
            decoration: BoxDecoration(
              borderRadius: r,
              color: primary ? null : t.card,
              gradient: primary
                  ? LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [t.btn1, t.btn2],
                    )
                  : null,
              border: Border.all(color: primary ? t.line2 : t.line),
              boxShadow: primary
                  ? [BoxShadow(color: t.glow2, blurRadius: 18, offset: const Offset(0, 6))]
                  : const [BoxShadow(color: Color(0x66000000), blurRadius: 14, offset: Offset(0, 4))],
            ),
            child: InkWell(
              borderRadius: r,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 18, color: primary ? t.btx : const Color(0xFF34D399)),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: primary ? t.btx : ThemeTokens.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CoreCard extends StatelessWidget {
  const _CoreCard({
    super.key,
    required this.name,
    required this.countText,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String countText;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(14);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: r,
            color: selected ? null : t.card,
            gradient: selected
                ? LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [t.btn1, t.btn2],
                  )
                : null,
            border: Border.all(color: selected ? t.line2 : t.line),
            boxShadow: selected ? [BoxShadow(color: t.glow2, blurRadius: 14, offset: const Offset(0, 4))] : null,
          ),
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? const Color(0xFF34D399) : t.a2.withValues(alpha: .65),
                      boxShadow: selected
                          ? const [BoxShadow(color: Color(0xFF10B981), blurRadius: 5)]
                          : null,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    name,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: selected ? t.btx : ThemeTokens.text,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      color: selected
                          ? Colors.black.withValues(alpha: 0.22)
                          : Colors.white.withValues(alpha: 0.06),
                    ),
                    child: Text(
                      countText,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        color: selected ? t.btx.withValues(alpha: .9) : ThemeTokens.muted,
                        fontFeatures: tabular,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SubGroupTab extends StatelessWidget {
  const _SubGroupTab({
    super.key,
    required this.icon,
    required this.label,
    required this.countText,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String countText;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(14);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: r,
            color: selected ? t.hi : t.card,
            border: Border.all(
              color: selected ? t.line2 : t.line,
              width: selected ? 1.2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 72, minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 16, color: selected ? t.a1 : ThemeTokens.muted),
                    const SizedBox(width: 7),
                    Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: selected ? ThemeTokens.text : ThemeTokens.muted,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: selected ? const Color(0x2610B981) : t.line,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        countText,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected ? const Color(0xFF34D399) : ThemeTokens.muted,
                          fontFeatures: tabular,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AutoRow extends StatelessWidget {
  const _AutoRow({required this.title, required this.subtitle, required this.selected, required this.onTap});

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkWell(
      onTap: onTap,
      child: Container(
        color: selected ? t.hi : null,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: t.hi,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: t.line2),
              ),
              child: Icon(Icons.auto_awesome_rounded, size: 18, color: t.a1),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, maxLines: 1, style: const TextStyle(color: ThemeTokens.text, fontSize: 14, fontWeight: FontWeight.w800)),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: ThemeTokens.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _SelectionDot(selected: selected),
          ],
        ),
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({
    required this.row,
    required this.selected,
    required this.lang,
    required this.digits,
    required this.onTap,
  });

  final ServerRow row;
  final bool selected;
  final String lang;
  final DigitStyle digits;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final code = countryFromName(row.name);
    final ms = row.lastDelayMs ?? row.lastTcpMs;
    final pingText = ms == null || ms < 0 ? '—' : l.serversMs(localizeDigits('$ms', lang, digits));
    final pingColor = ms == null
        ? ThemeTokens.muted
        : ms < 0
        ? ThemeTokens.err
        : ms <= 150
        ? const Color(0xFF34D399)
        : ms <= 350
        ? ThemeTokens.warn
        : ThemeTokens.err;
    final unreachable = ms != null && ms < 0;

    return Opacity(
      opacity: unreachable ? .58 : 1,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? t.hi : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
            border: selected ? Border.all(color: t.line2) : null,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    // Real bundled SVG country flag tile (38x28)
                    CountryFlagTile(
                      countryCode: code,
                      width: 38,
                      height: 28,
                      radius: 8,
                      borderColor: selected ? t.line2 : t.line,
                    ),
                    const SizedBox(width: 11),
                    // Name + compact country code & protocol/transport subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  cleanServerName(row.name),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: ThemeTokens.text, fontSize: 14, fontWeight: FontWeight.w700),
                                ),
                              ),
                              if (selected) ...[
                                const SizedBox(width: 6),
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFF34D399),
                                    boxShadow: [BoxShadow(color: Color(0xFF10B981), blurRadius: 6)],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              if (code != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: t.hi,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    code,
                                    style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: t.a1),
                                  ),
                                ),
                                const SizedBox(width: 5),
                              ],
                              Expanded(
                                child: Text(
                                  row.label.isNotEmpty ? row.label : protocolName(row.protocol),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11, color: ThemeTokens.muted),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 3-bar signal strength indicator
                    _SignalBars(ms: ms),
                    const SizedBox(width: 6),
                    // Frosted dark-glass ping pill (clamped maxWidth so long localized units like "میلی‌ثانیه" scale cleanly)
                    Container(
                      constraints: const BoxConstraints(minWidth: 46, maxWidth: 68),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0x73000000),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: pingColor.withValues(alpha: .30)),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            pingText,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: pingColor,
                              fontFeatures: tabular,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    _SelectionDot(selected: selected),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectionDot extends StatelessWidget {
  const _SelectionDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    if (!selected) {
      return SizedBox(
        width: 22,
        height: 22,
        child: Center(
          child: Container(
            width: 17,
            height: 17,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0x33FFFFFF), width: 1.4)),
          ),
        ),
      );
    }
    return Container(
      width: 22,
      height: 22,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF10B981),
        boxShadow: [BoxShadow(color: Color(0x6610B981), blurRadius: 8)],
      ),
      child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
    );
  }
}

/// 3-bar signal meter based on real measured latency (emerald <= 150ms, amber <= 350ms, rose > 350ms).
class _SignalBars extends StatelessWidget {
  const _SignalBars({required this.ms});

  final int? ms;

  @override
  Widget build(BuildContext context) {
    final (int bars, Color color) = switch (ms) {
      null || < 0 => (0, const Color(0x33FFFFFF)),
      <= 150 => (3, const Color(0xFF34D399)),
      <= 350 => (2, ThemeTokens.warn),
      _ => (1, ThemeTokens.err),
    };
    const heights = [6.0, 10.0, 14.0];
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: 3,
              height: heights[i],
              margin: EdgeInsets.only(left: i == 0 ? 0 : 2),
              decoration: BoxDecoration(
                color: i < bars ? color : const Color(0x26FFFFFF),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

/// RTL-aware swipe-to-reveal row exposing flush Edit (58 dp) and Delete (58 dp) actions at the end.
class _SwipeRevealTile extends StatelessWidget {
  const _SwipeRevealTile({
    super.key,
    required this.open,
    required this.onOpenChanged,
    required this.editLabel,
    required this.deleteLabel,
    required this.onEdit,
    required this.onDelete,
    required this.child,
  });

  final bool open;
  final ValueChanged<bool> onOpenChanged;
  final String editLabel;
  final String deleteLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Widget child;

  static const _actionW = 58.0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const totalW = _actionW * 2;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        // Swiping toward start reveals the actions at the end (left in LTR, right in RTL).
        final reveal = rtl ? v > 140 : v < -140;
        final hide = rtl ? v < -140 : v > 140;
        if (reveal && !open) onOpenChanged(true);
        if (hide && open) onOpenChanged(false);
      },
      child: Stack(
        children: [
          if (open)
            Positioned.fill(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SizedBox(
                  width: totalW,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _SwipeActionBtn(
                          bg: t.hi,
                          fg: t.a1,
                          icon: Icons.edit_outlined,
                          label: editLabel,
                          onTap: onEdit,
                        ),
                      ),
                      Expanded(
                        child: _SwipeActionBtn(
                          bg: const Color(0xFFDC2626),
                          fg: Colors.white,
                          icon: Icons.delete_outline_rounded,
                          label: deleteLabel,
                          onTap: onDelete,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          AnimatedSlide(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            offset: open ? Offset(rtl ? .32 : -.32, 0) : Offset.zero,
            child: child,
          ),
        ],
      ),
    );
  }
}

class _SwipeActionBtn extends StatelessWidget {
  const _SwipeActionBtn({
    required this.bg,
    required this.fg,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Color bg;
  final Color fg;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: bg,
    child: InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(height: 2),
          Text(label, maxLines: 1, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: fg)),
        ],
      ),
    ),
  );
}
