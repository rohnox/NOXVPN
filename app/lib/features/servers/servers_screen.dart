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
  bool _searchOpen = false;
  bool _sortPing = true;

  /// Expanded state per accordion group key (`local`, `sub:<id>`).
  final Map<String, bool> _expanded = {};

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

  bool _isExpanded(String key, {required bool defaultOpen}) => _expanded[key] ?? defaultOpen;

  void _toggleGroup(String key, {required bool defaultOpen}) =>
      setState(() => _expanded[key] = !(_expanded[key] ?? defaultOpen));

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

    bool matchesCore(ServerRow r) => activeCore == null || coreChipFor(r) == activeCore;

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
    final totalShown = manualRows.length + visibleSubs.fold<int>(0, (n, e) => n + e.$2.length);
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
      padding: EdgeInsets.fromLTRB(20, 10, 20, 118 + MediaQuery.paddingOf(context).bottom),
      children: [
        // 1. Header: title + search, refresh-all, add "+", more
        Row(
          children: [
            Expanded(
              child: Text(
                l.navServers,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
            ),
            _CircleTap(
              icon: _searchOpen ? Icons.search_off_rounded : Icons.search_rounded,
              tooltip: l.serversSearch,
              onTap: () => setState(() {
                _searchOpen = !_searchOpen;
                if (!_searchOpen) _search.clear();
              }),
            ),
            if (s.subscriptions.isNotEmpty) ...[
              const SizedBox(width: 4),
              _CircleTap(
                icon: Icons.sync_rounded,
                tooltip: l.serversUpdate,
                busy: s.updating,
                onTap: s.updating ? null : () => unawaited(updateSubs(s.subscriptions)),
              ),
            ],
            const SizedBox(width: 4),
            _CircleTap(
              icon: Icons.add_rounded,
              tooltip: l.subsAdd,
              primary: true,
              onTap: () => unawaited(showAddSheet(context, ref)),
            ),
            const SizedBox(width: 4),
            moreMenu,
          ],
        ),
        if (_searchOpen) ...[
          const SizedBox(height: 12),
          TextField(
            key: const Key('servers-search'),
            controller: _search,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l.serversSearch,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l.commonClear,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(_search.clear),
                    ),
              isDense: true,
            ),
          ),
        ],
        const SizedBox(height: 14),
        // 2. Two action pills in a row (48 dp): Connect fastest (1.4) + Test ping (1.0)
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
                icon: Icons.monitor_heart_outlined,
                label: s.testing ? l.serversTesting : l.serversTestAll,
                onTap: isFiles || s.allServers.isEmpty || s.testing || cantTest
                    ? null
                    : () => unawaited(ctl.testGroup(group: const AllGroup())),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // 3. Section label "CORES" + active count
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                fa ? 'هسته‌ها' : 'CORES',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .8,
                  color: ThemeTokens.muted,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                fa ? '${num(engineCores.length)} فعال' : '${num(engineCores.length)} ACTIVE',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: t.tx, fontFeatures: tabular),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // 4. Core cards row (62 dp, 18 dp radius)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < coreCards.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _CoreCard(
                  key: Key('core-${coreCards[i].$1 ?? 'all'}'),
                  name: coreCards[i].$2,
                  countText: fa ? '${num(coreCards[i].$3)} کانفیگ' : '${num(coreCards[i].$3)} configs',
                  selected: activeCore == coreCards[i].$1,
                  onTap: () => pickCore(coreCards[i].$1),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Device-limit warnings if any
        for (final limited in s.subscriptions.where((x) => x.deviceLimit)) ...[
          DeviceLimitBox(sub: limited),
          const SizedBox(height: 10),
        ],
        // 5. Unified selected-core panel (ONE 24 dp glass card, clipped, hairline dividers)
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
          Container(
            key: const Key('selected-core-panel'),
            decoration: BoxDecoration(
              color: t.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: t.line),
              boxShadow: const [BoxShadow(color: Color(0x47020614), blurRadius: 18, offset: Offset(0, 8))],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 5a) Panel header (52 dp)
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
                                selectedCoreTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                groupsLabel,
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
                if (cantTest)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                    child: Text(l.serversNeedDisconnect, style: Theme.of(context).textTheme.bodySmall),
                  ),
                // Automatic fastest row (when > 1 server)
                if (totalShown > 1 && query.trim().isEmpty) ...[
                  Divider(height: 1, thickness: 1, color: t.line),
                  _AutoRow(
                    title: l.serversAuto,
                    subtitle: autoSubtitle,
                    selected: autoOn,
                    onTap: () => unawaited(ctl.selectIn(const AllGroup(), null)),
                  ),
                ],
                // 5b) Local / manual configs group — RENDERED ONLY IF count > 0
                if (manualRows.isNotEmpty) ...[
                  Divider(height: 1, thickness: 1, color: t.line),
                  _GroupAccordion(
                    key: const Key('group-manual'),
                    icon: Icons.smartphone_rounded,
                    title: l.serversManualGroup,
                    subtitle: fa
                        ? '${num(manualRows.length)} کانفیگ · روی این دستگاه'
                        : '${num(manualRows.length)} configs · on this device',
                    expanded: _isExpanded('local', defaultOpen: visibleSubs.isEmpty),
                    onToggle: () => _toggleGroup('local', defaultOpen: visibleSubs.isEmpty),
                    children: [
                      for (var i = 0; i < manualRows.length; i++) ...[
                        if (i > 0) Divider(height: 1, thickness: 1, indent: 10, endIndent: 10, color: t.line),
                        _buildLocationRow(
                          group: const ManualGroup(),
                          row: manualRows[i],
                          selected: s.selectedId == manualRows[i].id && s.group is! ProfilesGroup,
                          lang: lang,
                          digits: digits,
                        ),
                      ],
                    ],
                  ),
                ],
                // 5c) Subscription accordion groups (first starts expanded, rest collapsed)
                for (var idx = 0; idx < visibleSubs.length; idx++) ...[
                  Divider(height: 1, thickness: 1, color: t.line),
                  _buildSubAccordion(
                    sub: visibleSubs[idx].$1,
                    rows: visibleSubs[idx].$2,
                    defaultOpen: idx == 0 || query.trim().isNotEmpty,
                    selectedId: s.group is ProfilesGroup ? null : s.selectedId,
                    updating: s.updating,
                    showInfo: showInfo,
                    lang: lang,
                    digits: digits,
                    onRefresh: () => unawaited(updateSubs([visibleSubs[idx].$1])),
                  ),
                ],
                if (totalShown == 0)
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
          ),
      ],
    );
  }

  Widget _buildSubAccordion({
    required SubscriptionRow sub,
    required List<ServerRow> rows,
    required bool defaultOpen,
    required int? selectedId,
    required bool updating,
    required bool showInfo,
    required String lang,
    required DigitStyle digits,
    required VoidCallback onRefresh,
  }) {
    final l = context.l10n;
    final t = context.tokens;
    final fa = lang == 'fa';
    final key = 'sub:${sub.id}';
    final expanded = _isExpanded(key, defaultOpen: defaultOpen);
    final updated = _relativeUpdate(sub.lastSuccessAt, lang, digits);
    final countText = localizeDigits('${rows.length}', lang, digits);
    final subLine = [
      fa ? '$countText سرور' : '$countText locations',
      if (updated.isNotEmpty) (fa ? 'به‌روزشده $updated' : 'updated $updated'),
    ].join(' · ');

    return Column(
      key: Key('group-sub:${sub.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SwipeRevealTile(
          open: _openSwipeKey == key,
          onOpenChanged: (v) => setState(() => _openSwipeKey = v ? key : (_openSwipeKey == key ? null : _openSwipeKey)),
          editLabel: fa ? 'ویرایش' : 'Edit',
          deleteLabel: l.commonDelete,
          onEdit: () {
            setState(() => _openSwipeKey = null);
            _push(SubscriptionEditScreen(sub: sub));
          },
          onDelete: () => unawaited(_deleteSubscription(sub, rows.length, digits)),
          child: _GroupHeader(
            icon: Icons.link_rounded,
            title: sub.name,
            subtitle: subLine,
            expanded: expanded,
            onToggle: () => _toggleGroup(key, defaultOpen: defaultOpen),
            trailing: IconButton(
              tooltip: l.serversUpdate,
              icon: Icon(Icons.sync_rounded, size: 18, color: t.tx2),
              onPressed: updating ? null : onRefresh,
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: expanded
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showInfo)
                        for (final info in sub.infoEntries)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                            child: Text(info, style: const TextStyle(fontSize: 11.5, color: ThemeTokens.muted)),
                          ),
                      for (var i = 0; i < rows.length; i++) ...[
                        if (i > 0) Divider(height: 1, thickness: 1, indent: 10, endIndent: 10, color: t.line),
                        _buildLocationRow(
                          group: SubscriptionGroup(sub.id),
                          row: rows[i],
                          selected: selectedId == rows[i].id,
                          lang: lang,
                          digits: digits,
                        ),
                      ],
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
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
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: t.card,
        border: Border.all(color: t.line2.withValues(alpha: .72)),
      ),
      child: Icon(icon, size: 22, color: t.tx2),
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
          child: Ink(
            width: 48,
            height: 48,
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
              border: Border.all(color: primary ? const Color(0x33FFFFFF) : t.line2.withValues(alpha: .72)),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Center(
                child: busy
                    ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: t.tx))
                    : Icon(icon, size: 22, color: primary ? t.btx : t.tx2),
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
    final r = BorderRadius.circular(99);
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
              border: Border.all(color: primary ? const Color(0x30FFFFFF) : t.line2.withValues(alpha: .72)),
              boxShadow: primary
                  ? [BoxShadow(color: t.glow.withValues(alpha: .28), blurRadius: 16, offset: const Offset(0, 6))]
                  : null,
            ),
            child: InkWell(
              borderRadius: r,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 18, color: primary ? t.btx : t.tx),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: primary ? t.btx : t.tx2),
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
    final r = BorderRadius.circular(18);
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
            border: Border.all(color: selected ? ThemeTokens.aqua.withValues(alpha: .65) : t.line),
            boxShadow: selected
                ? [BoxShadow(color: t.glow.withValues(alpha: .3), blurRadius: 16, offset: const Offset(0, 5))]
                : null,
          ),
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 88, minHeight: 62),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected ? const Color(0xFF6EE7A8) : t.tx.withValues(alpha: .55),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          name,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: selected ? t.btx : ThemeTokens.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      countText,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: selected ? const Color(0xD9FFFFFF) : ThemeTokens.muted,
                        fontFeatures: tabular,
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

class _GroupAccordion extends StatelessWidget {
  const _GroupAccordion({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _GroupHeader(icon: icon, title: title, subtitle: subtitle, expanded: expanded, onToggle: onToggle),
      AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: expanded
            ? Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
              )
            : const SizedBox.shrink(),
      ),
    ],
  );
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.expanded,
    required this.onToggle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkWell(
      onTap: onToggle,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 10, 8),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: t.hi.withValues(alpha: .72),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: t.line2.withValues(alpha: .55)),
                ),
                child: Icon(icon, size: 18, color: t.tx),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: ThemeTokens.muted, fontFeatures: tabular),
                    ),
                  ],
                ),
              ),
              ?trailing,
              Icon(
                expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                size: 22,
                color: ThemeTokens.muted,
              ),
            ],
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
        color: selected ? t.hi.withValues(alpha: .42) : null,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: (selected ? ThemeTokens.aqua : t.a2).withValues(alpha: .16),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(Icons.auto_awesome_rounded, size: 18, color: selected ? ThemeTokens.aqua : t.tx),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, maxLines: 1, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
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
    final t = context.tokens;
    final l = context.l10n;
    final code = countryFromName(row.name);
    final ms = row.lastDelayMs ?? row.lastTcpMs;
    final pingText = ms == null || ms < 0 ? '—' : l.serversMs(localizeDigits('$ms', lang, digits));
    final pingColor = ms == null
        ? ThemeTokens.muted
        : ms < 0
        ? ThemeTokens.err
        : ms <= 150
        ? ThemeTokens.ok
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
            color: selected ? t.hi.withValues(alpha: .55) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: selected ? Border.all(color: ThemeTokens.aqua.withValues(alpha: .42)) : null,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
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
                      borderColor: selected ? ThemeTokens.aqua.withValues(alpha: .65) : t.line2,
                    ),
                    const SizedBox(width: 11),
                    // Name + compact country code & protocol/transport subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            cleanServerName(row.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              if (code != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: t.hi.withValues(alpha: .72),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    code,
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: t.tx),
                                  ),
                                ),
                                const SizedBox(width: 5),
                              ],
                              Expanded(
                                child: Text(
                                  row.label.isNotEmpty ? row.label : protocolName(row.protocol),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11.5, color: ThemeTokens.muted),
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
                    // Tabular ping (50 dp wide, end-aligned)
                    SizedBox(
                      width: 50,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          pingText,
                          maxLines: 1,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: pingColor,
                            fontFeatures: tabular,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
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
    final t = context.tokens;
    if (!selected) {
      return SizedBox(
        width: 24,
        height: 24,
        child: Center(
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.line2, width: 1.4)),
          ),
        ),
      );
    }
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: ThemeTokens.fabOnTop),
      child: const Icon(Icons.check_rounded, size: 15, color: Colors.white),
    );
  }
}

/// 3-bar signal meter based on real measured latency (green <= 150ms, amber <= 350ms, rose > 350ms).
class _SignalBars extends StatelessWidget {
  const _SignalBars({required this.ms});

  final int? ms;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (int bars, Color color) = switch (ms) {
      null || < 0 => (0, t.line2),
      <= 150 => (3, ThemeTokens.ok),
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
                color: i < bars ? color : t.line2.withValues(alpha: .45),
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
