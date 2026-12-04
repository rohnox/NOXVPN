import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/flags/country.dart';
import '../../core/format/formatters.dart';
import '../../core/servers/server_name.dart';
import '../../core/servers/server_repository.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import '../flags/country_flag.dart';
import '../servers/server_badges.dart' show protocolName;
import '../servers/servers_screen.dart' show sortServersByPing;
import 'details_screen.dart';

/// Opens a fast dark-glass bottom sheet on Home so the user can switch servers or groups
/// directly without leaving the Home tab.
Future<void> showQuickServerSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => const _QuickServerSheet(),
);

class _QuickServerSheet extends ConsumerStatefulWidget {
  const _QuickServerSheet();

  @override
  ConsumerState<_QuickServerSheet> createState() => _QuickServerSheetState();
}

class _QuickServerSheetState extends ConsumerState<_QuickServerSheet> {
  /// Active filter tab key: `all`, `local`, or `sub:<id>`.
  String _tabKey = 'all';

  @override
  void initState() {
    super.initState();
    final g = ref.read(serversProvider).group;
    _tabKey = switch (g) {
      SubscriptionGroup(:final id) => 'sub:$id',
      ManualGroup() => 'local',
      _ => 'all',
    };
  }

  void _pick(ServerGroup group, ServerRow? row) {
    unawaited(ref.read(serversProvider.notifier).selectIn(group, row?.id));
    Navigator.of(context).pop();
    if (row != null) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.serversSelectedHint(cleanServerName(row.name)))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final fa = lang == 'fa';
    final digits = ref.watch(digitsProvider);
    final s = ref.watch(serversProvider);

    final tabs = <(String, String)>[
      ('all', l.serversAllGroup),
      for (final sub in s.subscriptions) ('sub:${sub.id}', sub.name),
      if (s.manual.isNotEmpty) ('local', l.serversManualGroup),
    ];
    final activeTab = tabs.any((e) => e.$1 == _tabKey) ? _tabKey : 'all';

    final ServerGroup targetGroup;
    final List<ServerRow> rawRows;
    if (activeTab == 'local') {
      targetGroup = const ManualGroup();
      rawRows = s.manual;
    } else if (activeTab.startsWith('sub:')) {
      final id = int.tryParse(activeTab.substring(4));
      targetGroup = id != null ? SubscriptionGroup(id) : const AllGroup();
      rawRows = s.serversOf(targetGroup);
    } else {
      targetGroup = const AllGroup();
      rawRows = s.allServers;
    }

    final rows = sortServersByPing(rawRows);
    final selectedId = s.group is ProfilesGroup ? null : s.selectedId;
    final autoOn = selectedId == null && s.group == targetGroup;
    final maxH = MediaQuery.sizeOf(context).height * .72;

    return Container(
      key: const Key('quick-server-sheet'),
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: BoxDecoration(
        color: Color.alphaBlend(t.card, t.base2),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: t.line2.withValues(alpha: .72), width: 1.1)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Grabber bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 8),
                decoration: BoxDecoration(
                  color: t.line2.withValues(alpha: .85),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            // Sheet header
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 2, 10, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          fa ? 'انتخاب سریع سرور' : 'Quick switch server',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          localizeDigits(
                            fa ? '${rows.length} سرور آماده' : '${rows.length} servers available',
                            lang,
                            digits,
                          ),
                          style: const TextStyle(fontSize: 11.5, color: ThemeTokens.muted, fontFeatures: tabular),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DetailsScreen())));
                    },
                    icon: Icon(Icons.info_outline_rounded, size: 17, color: t.tx),
                    label: Text(fa ? 'جزئیات' : 'Details', style: TextStyle(fontSize: 12.5, color: t.tx)),
                  ),
                  IconButton(
                    tooltip: l.commonCancel,
                    icon: const Icon(Icons.close_rounded, size: 21),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            // Horizontal group filter tabs (when > 1 group exists)
            if (tabs.length > 2) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (var i = 0; i < tabs.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      _TabChip(
                        label: tabs[i].$2,
                        selected: activeTab == tabs[i].$1,
                        onTap: () => setState(() => _tabKey = tabs[i].$1),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            Divider(height: 1, thickness: 1, color: t.line),
            // Scrollable server list
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                children: [
                  if (rows.length > 1) ...[
                    _QuickAutoTile(
                      title: l.serversAuto,
                      subtitle: l.serversAutoHint,
                      selected: autoOn,
                      onTap: () => _pick(targetGroup, null),
                    ),
                    const SizedBox(height: 6),
                  ],
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) const SizedBox(height: 4),
                    _QuickServerTile(
                      row: rows[i],
                      selected: selectedId == rows[i].id,
                      lang: lang,
                      digits: digits,
                      onTap: () => _pick(targetGroup, rows[i]),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(12);
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          color: selected ? t.hi.withValues(alpha: .88) : t.base2.withValues(alpha: .72),
          border: Border.all(color: selected ? ThemeTokens.aqua.withValues(alpha: .7) : t.line),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40, minWidth: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? t.a1 : ThemeTokens.muted,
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

class _QuickAutoTile extends StatelessWidget {
  const _QuickAutoTile({required this.title, required this.subtitle, required this.selected, required this.onTap});

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(14);
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          color: selected ? t.hi.withValues(alpha: .65) : t.card.withValues(alpha: .6),
          border: Border.all(color: selected ? ThemeTokens.aqua.withValues(alpha: .55) : t.line),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 26,
                    decoration: BoxDecoration(
                      color: (selected ? ThemeTokens.aqua : t.a2).withValues(alpha: .16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.auto_awesome_rounded, size: 17, color: selected ? ThemeTokens.aqua : t.tx),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, maxLines: 1, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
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
                  _CheckDot(selected: selected),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickServerTile extends StatelessWidget {
  const _QuickServerTile({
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
    final r = BorderRadius.circular(14);

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          color: selected ? t.hi.withValues(alpha: .65) : Colors.transparent,
          border: Border.all(color: selected ? ThemeTokens.aqua.withValues(alpha: .55) : Colors.transparent),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  CountryFlagTile(
                    countryCode: code,
                    width: 36,
                    height: 26,
                    radius: 7,
                    borderColor: selected ? ThemeTokens.aqua.withValues(alpha: .65) : t.line2,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          cleanServerName(row.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          row.label.isNotEmpty ? row.label : protocolName(row.protocol),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11.5, color: ThemeTokens.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 50,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        pingText,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: pingColor,
                          fontFeatures: tabular,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _CheckDot(selected: selected),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckDot extends StatelessWidget {
  const _CheckDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (!selected) {
      return SizedBox(
        width: 22,
        height: 22,
        child: Center(
          child: Container(
            width: 17,
            height: 17,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.line2, width: 1.4)),
          ),
        ),
      );
    }
    return Container(
      width: 22,
      height: 22,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: ThemeTokens.fabOnTop),
      child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
    );
  }
}
