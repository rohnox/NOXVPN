import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/flags/country.dart';
import '../../core/format/formatters.dart';
import '../../core/servers/server_name.dart';
import '../../core/servers/server_repository.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart' show tabular;
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import '../flags/country_flag.dart';
import '../servers/server_badges.dart' show protocolName;
import '../servers/servers_screen.dart' show sortServersByPing;
import 'details_screen.dart';

/// Opens a fast dark-glass bottom sheet on Home (`#0A0F1D`, Indigo/Emerald palette) so the user
/// can switch servers or groups directly without leaving the Home tab — updating the flat world
/// map pin and flat-flag hero card instantaneously.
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
    final maxH = MediaQuery.sizeOf(context).height * .76;

    return Container(
      key: const Key('quick-server-sheet'),
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0F1D),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: Color(0x26FFFFFF), width: 1.1)),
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
                margin: const EdgeInsets.only(top: 10, bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF334155),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            // Sheet header with GEO SYNC emerald badge + Details link + close button
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 0, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                fa ? 'انتخاب لوکیشن و کانفیگ' : 'Quick switch server',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0x1A10B981),
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(color: const Color(0x3310B981)),
                              ),
                              child: const Text(
                                'GEO SYNC',
                                style: TextStyle(
                                  color: Color(0xFF34D399),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          localizeDigits(
                            fa ? '${rows.length} سرور آماده · همگام با نقشه زنده' : '${rows.length} servers · synced with live map',
                            lang,
                            digits,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFeatures: tabular),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DetailsScreen())));
                    },
                    icon: const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFFA5B4FC)),
                    label: Text(fa ? 'جزئیات' : 'Details', style: const TextStyle(fontSize: 12, color: Color(0xFFA5B4FC))),
                  ),
                  InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0x0FFFFFFF),
                        border: Border.all(color: const Color(0x1AFFFFFF)),
                      ),
                      child: const Icon(Icons.close_rounded, size: 17, color: Color(0xFFCBD5E1)),
                    ),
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
              const SizedBox(height: 10),
            ],
            const Divider(height: 1, thickness: 1, color: Color(0x14FFFFFF)),
            // Scrollable server list
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
                children: [
                  if (rows.length > 1) ...[
                    _QuickAutoTile(
                      title: l.serversAuto,
                      subtitle: l.serversAutoHint,
                      selected: autoOn,
                      onTap: () => _pick(targetGroup, null),
                    ),
                    const SizedBox(height: 8),
                  ],
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) const SizedBox(height: 6),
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
    final r = BorderRadius.circular(12);
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          color: selected ? const Color(0x384F46E5) : const Color(0x0AFFFFFF),
          border: Border.all(color: selected ? const Color(0x73818CF8) : const Color(0x14FFFFFF)),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 38, minWidth: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : const Color(0xFF94A3B8),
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
    final r = BorderRadius.circular(16);
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          color: selected ? const Color(0x334F46E5) : const Color(0x0AFFFFFF),
          border: Border.all(color: selected ? const Color(0x73818CF8) : const Color(0x12FFFFFF)),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 26,
                    decoration: BoxDecoration(
                      color: const Color(0x336366F1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0x4D818CF8)),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded, size: 16, color: Color(0xFFA5B4FC)),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800),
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
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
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
    final l = context.l10n;
    final code = countryFromName(row.name);
    final ms = row.lastDelayMs ?? row.lastTcpMs;
    final pingText = ms == null || ms < 0 ? '—' : l.serversMs(localizeDigits('$ms', lang, digits));
    final pingColor = ms == null
        ? const Color(0xFF94A3B8)
        : ms < 0
        ? ThemeTokens.err
        : ms <= 150
        ? const Color(0xFF34D399)
        : ms <= 350
        ? ThemeTokens.warn
        : ThemeTokens.err;
    final r = BorderRadius.circular(16);

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          color: selected ? const Color(0x334F46E5) : const Color(0x0AFFFFFF),
          border: Border.all(color: selected ? const Color(0x73818CF8) : const Color(0x12FFFFFF)),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              child: Row(
                children: [
                  CountryFlagTile(
                    countryCode: code,
                    width: 36,
                    height: 26,
                    radius: 7,
                    borderColor: selected ? const Color(0x73818CF8) : const Color(0x26FFFFFF),
                  ),
                  const SizedBox(width: 11),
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
                                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700),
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
                        Text(
                          row.label.isNotEmpty ? row.label : protocolName(row.protocol),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0x73000000),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: pingColor.withValues(alpha: .32)),
                    ),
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
