import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fab/fab_logic.dart';
import '../../core/flags/country.dart';
import '../../core/format/formatters.dart';
import '../../core/profiles/vpn_file.dart' show vpnKindOpenVpn, vpnKindWireGuard;
import '../../core/servers/info_settings.dart';
import '../../core/servers/openvpn_core.dart';
import '../../core/servers/server_name.dart';
import '../../core/servers/server_repository.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/widgets.dart';
import '../config/add_sheet.dart';
import '../config/texts.dart';
import '../flags/dot_flag.dart';
import '../profiles/profiles_screen.dart';
import '../subscriptions/subscriptions_screen.dart';
import '../subscriptions/usage_card.dart' show DeviceLimitBox;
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
/// untested ones, then the unreachable ones (the card dims them). The input order breaks every tie, so
/// with nothing measured the list keeps the order of the panel. [enabled] false = the order as given.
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

/// The group the servers tab SHOWS. It can differ from the group in use: looking at another
/// group never reconnects; picking a server in it does (once).
class ServersView extends Notifier<String?> {
  @override
  String? build() => null;

  void show(ServerGroup g) => state = g.key;
}

final serversViewProvider = NotifierProvider<ServersView, String?>(ServersView.new);

/// Servers tab. Header (title, add) and search; row A = cores (All + each engine that exists, with
/// counts); row B = groups (each subscription); the list header names the group and counts its
/// servers (latency test, "Connect fastest", and the automatic-connection toggle of a
/// subscription); then the server cards on their country's flag. A card only selects (radio);
/// the floating button is the only main connect control.
class ServersScreen extends ConsumerStatefulWidget {
  const ServersScreen({super.key});

  @override
  ConsumerState<ServersScreen> createState() => _ServersScreenState();
}

class _ServersScreenState extends ConsumerState<ServersScreen> {
  final _search = TextEditingController();

  /// null = every core; else the engine name as in [coreLabel] ("sing-box", "Xray").
  String? _core;

  /// The search field is hidden until the magnifier is tapped (it never costs space otherwise).
  bool _searchOpen = false;

  /// Sort by ping: answered servers fast to slow, untested next, unreachable last (dimmed).
  bool _sortPing = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _push(Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

  void _snack(String text) => ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text)));

  /// A server card only SELECTS (radio) and shows a short toast. Connecting is the floating button.
  void _select(ServerGroup view, ServerRow row) {
    unawaited(ref.read(serversProvider.notifier).selectIn(view, row.id));
    _snack(context.l10n.serversSelectedHint(cleanServerName(row.name)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final s = ref.watch(serversProvider);
    final ctl = ref.read(serversProvider.notifier);
    final tunnel = ref.watch(tunnelProvider);
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final showInfo = ref.watch(showInfoEntriesProvider);
    final ovpnCore = ref.watch(openVpnCoreVisibleProvider);
    String num(int v) => localizeDigits('$v', lang, digits);

    final tabs = <(ServerGroup, String, int)>[
      for (final sub in s.subscriptions)
        (SubscriptionGroup(sub.id), sub.name, s.serversOf(SubscriptionGroup(sub.id)).length),
      if (s.manual.isNotEmpty || s.subscriptions.isEmpty) (const ManualGroup(), l.serversManualGroup, s.manual.length),
      (const ProfilesGroup(), l.serversFilesGroup, s.profiles.length),
    ];
    if (s.subscriptions.length + (s.manual.isEmpty ? 0 : 1) > 1) {
      tabs.insert(0, (const AllGroup(), l.serversAllGroup, s.allServers.length));
    }
    final viewKey = ref.watch(serversViewProvider) ?? s.group.key;
    final viewTab = tabs.where((g) => g.$1.key == viewKey).firstOrNull ?? tabs.first;
    final view = viewTab.$1;
    final isFiles = view is ProfilesGroup;
    final inUse = view.key == s.group.key;
    final rows = s.serversOf(view);

    // Row A (the CORE): sing-box / Xray as counted in the group the list shows (when the WireGuard / OpenVPN
    // files are shown, in the group in use, else the first real group), then WireGuard and OpenVPN as soon
    // as such a file exists in the app. Tapping a chip of the other side moves the list there.
    final backView = !isFiles
        ? view
        : (tabs.map((g) => g.$1).where((g) => g is! ProfilesGroup && g.key == s.group.key).firstOrNull ??
              tabs.map((g) => g.$1).firstWhere((g) => g is! ProfilesGroup, orElse: () => view));
    final coreCounts = <String, int>{};
    for (final r in s.serversOf(backView)) {
      final c = coreChipFor(r);
      coreCounts[c] = (coreCounts[c] ?? 0) + 1;
    }
    final cores = [
      ...(coreCounts.keys.toList()..sort()),
      for (final k in const ['WireGuard', 'OpenVPN'])
        if (s.profiles.any((p) => coreChipFor(p) == k)) k,
    ];
    for (final k in const ['WireGuard', 'OpenVPN']) {
      final n = s.profiles.where((p) => coreChipFor(p) == k).length;
      if (n > 0) coreCounts[k] = n;
    }
    bool isFileCore(String? c) => c == 'WireGuard' || c == 'OpenVPN';
    // a remembered chip counts only on the side it belongs to
    final core = cores.contains(_core) && isFileCore(_core) == isFiles ? _core : null;
    void pickCore(String? c) {
      setState(() => _core = c);
      if (c == null) return;
      final notifier = ref.read(serversViewProvider.notifier);
      if (isFileCore(c) && !isFiles) notifier.show(const ProfilesGroup());
      if (!isFileCore(c) && isFiles) notifier.show(backView);
    }

    final shownRows = sortServersByPing([
      for (final r in searchServers(rows, _search.text))
        if (core == null || coreChipFor(r) == core) r,
    ], enabled: _sortPing);

    final viewSubs = switch (view) {
      AllGroup() => s.subscriptions,
      SubscriptionGroup(:final id) => s.subscriptions.where((x) => x.id == id).toList(),
      _ => const <SubscriptionRow>[],
    };
    // the panel's information entries: listed (read-only) only when the setting is on
    final infos = showInfo ? [for (final sub in viewSubs) ...sub.infoEntries] : const <String>[];
    final connected = tunnel.state == TunnelState.connected;
    final cantTest = tunnel.state == TunnelState.connecting || (connected && !ctl.liveMatches(view));
    final best = s.bestOf(view);
    final liveAuto = inUse ? s.liveAuto : null;
    final autoSubtitle = liveAuto != null
        ? l.serversAutoNow(cleanServerName(liveAuto.name))
        : (!connected && best != null ? l.serversAutoBest(cleanServerName(best.name)) : l.serversAutoHint);
    final autoOn = inUse && s.selectedId == null;
    final skipped = viewSubs.fold<int>(0, (n, sub) => n + sub.skipped);
    // automatic connection belongs to ONE subscription (never to custom configs or files)
    // (in the "All" view the switch covers every subscription at once)
    final failoverSubs = (view is SubscriptionGroup || view is AllGroup) ? viewSubs : const <SubscriptionRow>[];
    final failoverOn = failoverSubs.isNotEmpty && failoverSubs.every((x) => x.failover);

    Future<void> update(List<SubscriptionRow> subs) async {
      final results = <RefreshResult>[for (final sub in subs) await ctl.refresh(sub.id)];
      if (!mounted || results.isEmpty) return;
      final failed = results.where((r) => !r.ok).toList();
      _snack(
        failed.isEmpty
            ? l.serversUpdated(results.fold<int>(0, (n, r) => n + r.servers))
            : fetchExceptionText(l, failed.first.error!),
      );
    }

    // "Connect fastest": test the group, select the best working server, then connect it (the floating
    // button shows the progress). When the tunnel is already up the pick is switched in the running core.
    Future<void> connectFastest() async {
      final picked = await ctl.pickFastest(view);
      if (!mounted) return;
      if (picked == null) return _snack(l.serversFastestNone);
      _snack(l.serversFastestPicked(cleanServerName(picked.name)));
      final st = ref.read(tunnelProvider).state;
      if (st == TunnelState.disconnected || st == TunnelState.failed) {
        if (fabLocked(ref.read(serversProvider), DateTime.now())) return;
        await ref.read(tunnelProvider.notifier).connect();
      }
    }

    Widget chipRow(List<Widget> chips) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [for (final c in chips) Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: c)],
      ),
    );

    Widget countLabel(String text, int n) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text),
        const SizedBox(width: 6),
        Text(num(n), style: Theme.of(context).textTheme.bodySmall?.copyWith(fontFeatures: tabular)),
      ],
    );

    final moreMenu = PopupMenuButton<String>(
      key: const Key('servers-menu'),
      tooltip: l.serversMenu,
      onSelected: (v) {
        switch (v) {
          case 'fastest':
            unawaited(connectFastest());
          case 'test':
            unawaited(ctl.testGroup(group: view));
          case 'update':
            unawaited(update(viewSubs));
          case 'manage':
            _push(
              viewSubs.length == 1
                  ? SubscriptionDetailScreen(subscriptionId: viewSubs.first.id)
                  : const SubscriptionsScreen(),
            );
          case 'subs':
            _push(const SubscriptionsScreen());
          case 'failover':
            for (final sub in failoverSubs) {
              unawaited(ctl.setFailover(sub.id, enabled: !failoverOn));
            }
        }
      },
      itemBuilder: (_) => [
        if (!isFiles)
          PopupMenuItem(
            value: 'fastest',
            enabled: !(s.testing || tunnel.state == TunnelState.connecting),
            child: Text(l.serversConnectFastest),
          ),
        if (!isFiles)
          PopupMenuItem(
            value: 'test',
            enabled: !(s.testing || cantTest),
            child: Text(s.testing ? l.serversTesting : l.serversTestAll),
          ),
        if (viewSubs.isNotEmpty)
          PopupMenuItem(
            value: 'update',
            enabled: !s.updating,
            child: Text(s.updating ? l.serversUpdating : l.serversUpdate),
          ),
        if (viewSubs.isNotEmpty) PopupMenuItem(value: 'manage', child: Text(l.serversManage)),
        PopupMenuItem(value: 'subs', child: Text(l.subsTitle)),
        if (failoverSubs.isNotEmpty)
          CheckedPopupMenuItem(
            key: const Key('failover-toggle'),
            value: 'failover',
            checked: failoverOn,
            child: Text(l.serversAutoConnect),
          ),
      ],
      child: const _HeaderBox(icon: Icons.more_vert_rounded),
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(18, 8, 18, 128 + MediaQuery.paddingOf(context).bottom),
      children: [
        // ── header: title + search, add, menu
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.navServers, style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    localizeDigits(
                      l.serversSubtitle(
                        s.allServers.length + s.profiles.length,
                        tabs.where((g) => g.$1 is! AllGroup).length,
                      ),
                      lang,
                      digits,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconBox(
              icon: _searchOpen ? Icons.search_off_rounded : Icons.search_rounded,
              tooltip: l.serversSearch,
              onTap: () => setState(() {
                _searchOpen = !_searchOpen;
                if (!_searchOpen) _search.clear();
              }),
            ),
            const SizedBox(width: 8),
            IconBox(icon: Icons.add, tooltip: l.subsAdd, onTap: () => showAddSheet(context, ref)),
            const SizedBox(width: 8),
            moreMenu,
          ],
        ),
        const SizedBox(height: 12),
        if (_searchOpen) ...[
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
              filled: true,
              fillColor: t.card,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 10),
        ],
        // ── 1. subscriptions & groups FIRST for effortless browsing (looking never reconnects)
        chipRow([
          for (final (g, name, n) in tabs)
            GestureDetector(
              onLongPress: g is SubscriptionGroup ? () => _push(SubscriptionDetailScreen(subscriptionId: g.id)) : null,
              child: ChoiceChip(
                key: Key('group-${g.key}'),
                showCheckmark: false,
                avatar: g.key == s.group.key
                    ? Semantics(
                        label: l.serverInUse,
                        child: const Icon(Icons.circle, size: 10, color: ThemeTokens.ok),
                      )
                    : null,
                label: countLabel(name, n),
                selected: g.key == view.key,
                onSelected: (_) => setState(() {
                  ref.read(serversViewProvider.notifier).show(g);
                  _core = null;
                }),
              ),
            ),
        ]),
        // ── 2. one-tap quick actions (test ping, fastest, update subscription)
        if (!isFiles && rows.isNotEmpty) ...[
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _QuickPill(
                  key: const Key('test-all'),
                  icon: Icons.bolt_rounded,
                  label: s.testing ? l.serversTesting : l.serversTestAll,
                  accent: true,
                  onTap: s.testing || cantTest ? null : () => unawaited(ctl.testGroup(group: view)),
                ),
                const SizedBox(width: 8),
                _QuickPill(
                  key: const Key('connect-fastest'),
                  icon: Icons.flash_on_rounded,
                  label: l.serversConnectFastest,
                  onTap: s.testing || tunnel.state == TunnelState.connecting ? null : () => unawaited(connectFastest()),
                ),
                if (viewSubs.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  _QuickPill(
                    icon: Icons.sync_rounded,
                    label: s.updating ? l.serversUpdating : l.serversUpdate,
                    onTap: s.updating ? null : () => unawaited(update(viewSubs)),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        // ── 3. compact core filter strip (kept subtle so everyday users are never overwhelmed)
        chipRow([
          ChoiceChip(
            key: const Key('core-all'),
            showCheckmark: false,
            label: countLabel(l.serversAllProtocols, isFiles ? s.profiles.length : rows.length),
            selected: core == null,
            onSelected: (_) => pickCore(null),
          ),
          for (final c in cores)
            ChoiceChip(
              key: Key('core-$c'),
              showCheckmark: false,
              label: countLabel(c, coreCounts[c]!),
              selected: core == c,
              onSelected: (_) => pickCore(c),
            ),
        ]),
        const SizedBox(height: 10),
        // a panel that refused this device: its own state at the head of the list, the old servers stay below
        for (final limited in viewSubs.where((x) => x.deviceLimit)) ...[
          DeviceLimitBox(sub: limited),
          const SizedBox(height: 8),
        ],
        if (isFiles)
          ProfilesScreen(
            embedded: true,
            only: core == 'WireGuard' ? vpnKindWireGuard : (core == 'OpenVPN' ? vpnKindOpenVpn : null),
          )
        else if (rows.isEmpty && s.loaded)
          AppCard(
            child: Row(
              children: [
                Icon(Icons.public_off_rounded, color: t.tx2),
                const SizedBox(width: 12),
                Expanded(child: Text(l.serversEmpty)),
              ],
            ),
          )
        else ...[
          // ── list header: active group name + server count + sort toggle
          Row(
            key: const Key('list-header'),
            children: [
              Flexible(
                child: Text(
                  viewTab.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                localizeDigits(l.serversHeaderCount(shownRows.length), lang, digits),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontFeatures: tabular),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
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
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: t.tx2),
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
          if (cantTest)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(l.serversNeedDisconnect, style: Theme.of(context).textTheme.bodySmall),
            ),
          if (skipped > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(l.serversSkipped(skipped), style: const TextStyle(color: ThemeTokens.warn, fontSize: 12)),
            ),
          const SizedBox(height: 4),
          // ── the cards
          if (rows.length > 1 && _search.text.isEmpty && core == null)
            _AutoCard(
              title: l.serversAuto,
              subtitle: autoSubtitle,
              selected: autoOn,
              onTap: () => unawaited(ctl.selectIn(view, null)),
            ),
          for (final text in infos) _InfoCard(text: text),
          for (final r in shownRows)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ServerCard(
                key: ValueKey('server-${r.id}'),
                row: r,
                selected: inUse && r.id == s.selectedId,
                lang: lang,
                digits: digits,
                openvpnCore: ovpnCore,
                onTap: () => _select(view, r),
                onDetails: () => _push(ServerDetailScreen(serverId: r.id)),
                onFavorite: () => unawaited(ctl.setFavorite(r.id, !r.favorite)),
              ),
            ),
          if (shownRows.isEmpty) AppCard(child: Text(l.serversNoMatch)),
        ],
      ],
    );
  }
}

/// One-tap frosted glass action pill on the Servers screen (test ping, fastest, update subscription).
class _QuickPill extends StatelessWidget {
  const _QuickPill({super.key, required this.icon, required this.label, this.accent = false, this.onTap});

  final IconData icon;
  final String label;
  final bool accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(14);
    final enabled = onTap != null;
    final fg = accent ? t.btx : t.tx;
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
            decoration: BoxDecoration(
              borderRadius: r,
              color: accent ? null : t.card,
              gradient: accent
                  ? LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [t.btn1, t.btn2],
                    )
                  : null,
              border: Border.all(color: accent ? const Color(0x2EFFFFFF) : t.line2.withValues(alpha: .72)),
              boxShadow: accent
                  ? [BoxShadow(color: t.glow.withValues(alpha: .26), blurRadius: 14, offset: const Offset(0, 4))]
                  : null,
            ),
            child: InkWell(
              borderRadius: r,
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 18, color: fg),
                      const SizedBox(width: 7),
                      Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: accent ? t.btx : t.tx2),
                      ),
                    ],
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

/// A header button that looks like [IconBox] but opens a menu (the menu button wraps it).
class _HeaderBox extends StatelessWidget {
  const _HeaderBox({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: t.card,
        border: Border.all(color: t.line2),
      ),
      child: Icon(icon, color: t.tx),
    );
  }
}

/// "Automatic (fastest)": picks no server, the core chooses (a neutral card, no flag).
class _AutoCard extends StatelessWidget {
  const _AutoCard({required this.title, required this.subtitle, required this.selected, required this.onTap});

  final String title, subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(20);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        selected: selected,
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
                      colors: [t.hi, t.card],
                    )
                  : null,
              border: Border.all(color: selected ? ThemeTokens.aqua : t.line, width: selected ? 2 : 1),
              boxShadow: selected ? [BoxShadow(color: ThemeTokens.aqua.withValues(alpha: .16), blurRadius: 14)] : null,
            ),
            child: InkWell(
              borderRadius: r,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                child: Row(
                  children: [
                    Icon(
                      selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                      color: selected ? ThemeTokens.aqua : ThemeTokens.muted,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(11),
                        color: (selected ? ThemeTokens.aqua : t.a2).withValues(alpha: .16),
                      ),
                      child: Icon(Icons.auto_awesome_rounded, color: selected ? ThemeTokens.aqua : t.tx, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                        ],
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

/// A panel information entry shown read-only (setting "Show info entries"): never selectable.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: t.card.withValues(alpha: .6),
          border: Border.all(color: t.line),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 20, color: t.tx2),
            const SizedBox(width: 10),
            Expanded(
              child: SelectableText(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: t.tx2)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A server card on the shared flag card (the same component as Home's config box): radio, flag emoji
/// and "code - name", core badge, latency in colour, protocol and transport line, overflow menu.
/// Text sits on the dark, faint side of the flag; the flag is at full strength on the opposite side.
/// A tap only selects (radio): there is no connect button on a card.
class _ServerCard extends StatelessWidget {
  const _ServerCard({
    super.key,
    required this.row,
    required this.selected,
    required this.lang,
    required this.digits,
    required this.openvpnCore,
    required this.onTap,
    required this.onDetails,
    required this.onFavorite,
  });

  final ServerRow row;
  final bool selected;
  final String lang;
  final DigitStyle digits;
  final bool openvpnCore;
  final VoidCallback onTap, onDetails, onFavorite;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final ms = row.lastDelayMs ?? row.lastTcpMs;
    // UDP-only servers cannot be TCP-pinged: until a real test they are honestly just "ready"
    final (delayText, delayColor) = ms == null && isUdpOnly(row)
        ? (l.serversUdpReady, t.tx2)
        : measureText(l, ms, lang, digits, t);
    final country = countryFromName(row.name);
    final unreachable = ms != null && ms < 0;
    return Semantics(
      selected: selected,
      button: true,
      label: cleanServerName(row.name),
      child: Opacity(
        // unreachable servers sink to the bottom of the list and are dimmed (still selectable)
        opacity: unreachable ? .5 : 1,
        child: GestureDetector(
          onLongPress: onDetails,
          child: FlagCard(
            country: country,
            selected: selected,
            radius: 20,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 76),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 4, 10),
                child: Row(
                  children: [
                    Icon(
                      selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                      color: selected ? ThemeTokens.aqua : t.tx2,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    // spacious text block: full cleaned server name + crisp protocol & core metadata
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              if (row.favorite) ...[
                                const Icon(Icons.star_rounded, size: 15, color: ThemeTokens.warn),
                                const SizedBox(width: 4),
                              ],
                              Flexible(
                                child: Text(
                                  cleanServerName(row.name),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Flexible(
                                flex: 3,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: AppBadge(coreLabelFor(row, openvpnCore: openvpnCore)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                flex: 5,
                                child: Text(
                                  row.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textDirection: TextDirection.ltr,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: t.tx2, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // clear color-coded latency badge + menu on the flag side
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 88),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          key: const Key('latency-pill'),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: t.base.withValues(alpha: flagPillAlpha),
                            border: Border.all(color: delayColor.withValues(alpha: .4)),
                          ),
                          child: Text(
                            delayText,
                            maxLines: 1,
                            style: TextStyle(
                              color: delayColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              fontFeatures: tabular,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _CardMenu(row: row, onDetails: onDetails, onFavorite: onFavorite),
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

/// The flag emoji of an ISO country code (two regional indicators), or null.
String? flagEmoji(String? code) {
  if (code == null || code.length != 2) return null;
  final up = code.toUpperCase();
  if (!RegExp(r'^[A-Z]{2}$').hasMatch(up)) return null;
  return String.fromCharCodes([for (final c in up.codeUnits) 0x1F1E6 + (c - 0x41)]);
}

/// Overflow menu of a server card: details, favorite.
class _CardMenu extends StatelessWidget {
  const _CardMenu({required this.row, required this.onDetails, required this.onFavorite});

  final ServerRow row;
  final VoidCallback onDetails, onFavorite;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return PopupMenuButton<String>(
      tooltip: l.serversMenu,
      icon: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: t.base.withValues(alpha: flagPillAlpha),
        ),
        child: Icon(Icons.more_vert_rounded, size: 18, color: t.tx),
      ),
      onSelected: (v) => v == 'details' ? onDetails() : onFavorite(),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'details', child: Text(l.serverDetailsTitle)),
        PopupMenuItem(value: 'favorite', child: Text(row.favorite ? l.serversUnfavorite : l.serverFavorite)),
      ],
    );
  }
}
