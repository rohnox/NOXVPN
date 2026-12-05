import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/probe/probe_controller.dart';
import '../../core/probe/probe_settings.dart' show PingMode;
import '../../core/routing/net_controller.dart';
import '../../core/routing/net_settings.dart' show RoutingMode;
import '../../core/theme/app_theme.dart';
import '../../core/update/app_updater.dart';
import '../../ui/widgets.dart';
import 'about_screen.dart' show packageInfoProvider;
import 'group_page.dart';
import 'settings_registry.dart';

/// The Settings tab — unified NOX Obsidian (`#060A12`) + Frosted Glass (`#0B111E`) + Indigo/Emerald UI:
/// - Frosted search field scanning every setting title & description
/// - Compact 3-chip live engine status strip (Routing · Anti-Censor · Ping Engine) with 1-tap shortcuts
/// - Four glass section cards with indigo icon tiles and live status badges
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _search = TextEditingController();
  bool _checkingUpdate = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _checkUpdateManual() async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    final info = await checkForAppUpdate(ref, manual: true);
    if (!mounted) return;
    setState(() => _checkingUpdate = false);
    final fa = context.lang == 'fa';
    if (info == null) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              fa
                  ? 'امکان بررسی بروزرسانی نبود؛ اتصال اینترنت را بررسی کنید.'
                  : 'Could not check for updates right now.',
            ),
          ),
        );
      return;
    }
    if (info.hasUpdate) {
      await showAppUpdateSheet(context, info);
      return;
    }
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            fa
                ? 'شما از آخرین نسخه برنامه استفاده می‌کنید (v${info.currentVersion})'
                : 'You are on the latest version (v${info.currentVersion})',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fa = context.lang == 'fa';
    final q = _search.text.trim();
    final entries = searchEntries(l, q, available: (r) => r.available?.call(ref) ?? true);
    final groups = searchGroups(l, q);
    final searching = q.isNotEmpty;

    final net = ref.watch(netSettingsProvider);
    final probe = ref.watch(probeSettingsProvider);

    final routingBadge = switch (net.profile.mode) {
      RoutingMode.smart => fa ? 'هوشمند' : 'Smart',
      RoutingMode.direct => fa ? 'مستقیم' : 'Direct',
      RoutingMode.global => fa ? 'جهانی' : 'Global',
    };
    final antiActive = !net.anti.isAuto;
    final antiBadge = antiActive ? (fa ? 'ضدفیلتر فعال' : 'Anti-DPI On') : (fa ? 'خودکار' : 'Auto');
    final pingBadge = switch (probe.pingMode) {
      PingMode.realDelay => 'HTTP 204',
      PingMode.tcp => 'TCPing',
      PingMode.both => fa ? 'ترکیبی' : 'Hybrid',
    };

    String? badgeFor(SettingGroup g) => switch (g) {
      SettingGroup.routing => routingBadge,
      SettingGroup.connection => pingBadge,
      SettingGroup.cores => 'sing-box · Xray',
      _ => null,
    };

    final sections = <(String, List<SettingGroup>)>[
      (fa ? 'حساب و اتصال' : 'Essentials', [SettingGroup.account, SettingGroup.connection]),
      (fa ? 'شبکه و هسته‌ها' : 'Network & Engines', [SettingGroup.routing, SettingGroup.cores]),
      (
        fa ? 'شخصی‌سازی' : 'Personalization',
        [SettingGroup.floating, SettingGroup.appearance, SettingGroup.notifications],
      ),
      (fa ? 'امنیت و سیستم' : 'Security & System', [SettingGroup.security, SettingGroup.data, SettingGroup.support]),
    ];

    Widget groupTile(SettingGroup g) {
      final badge = badgeFor(g);
      return ListRow(
        customLeading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0x386366F1), Color(0x1F7C3AED)],
            ),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: const Color(0x4D818CF8)),
          ),
          child: Icon(groupIcon(g), color: const Color(0xFFA5B4FC), size: 20),
        ),
        title: groupTitle(l, g),
        subtitle: groupSummary(l, g),
        trailing: badge == null
            ? null
            : Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0x246366F1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0x40818CF8)),
                ),
                child: Text(
                  badge,
                  maxLines: 1,
                  style: const TextStyle(color: Color(0xFFC7D2FE), fontSize: 10.5, fontWeight: FontWeight.w700),
                ),
              ),
        onTap: () => openSettingsGroup(context, g),
      );
    }

    Widget glassCard(List<Widget> children) => Container(
      decoration: BoxDecoration(
        color: const Color(0xBA0B111E),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0x17FFFFFF)),
        boxShadow: const [BoxShadow(color: Color(0x8C000000), blurRadius: 20, offset: Offset(0, 6))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1, indent: 64, endIndent: 14, color: Color(0x12FFFFFF)),
            children[i],
          ],
        ],
      ),
    );

    return ColoredBox(
      color: const Color(0xFF060A12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
            child: Column(
              children: [
                TopBar(title: l.settingsTitle, showBack: false),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l.settingsSearch,
                    prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF94A3B8)),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l.commonClear,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(_search.clear),
                          ),
                    isDense: true,
                    filled: true,
                    fillColor: const Color(0xBA0B111E),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0x1AFFFFFF)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0x73818CF8)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!searching) ...[
                    // Compact 3-chip live engine status strip
                    Row(
                      children: [
                        Expanded(
                          child: _QuickStatChip(
                            icon: Icons.alt_route_rounded,
                            label: fa ? 'مسیریابی' : 'Routing',
                            value: routingBadge,
                            emerald: net.profile.mode == RoutingMode.smart,
                            onTap: () => openSettingsGroup(context, SettingGroup.routing),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _QuickStatChip(
                            icon: Icons.shield_outlined,
                            label: fa ? 'ضدفیلتر' : 'Anti-DPI',
                            value: antiBadge,
                            emerald: antiActive,
                            onTap: () => openSettingsGroup(context, SettingGroup.connection),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _QuickStatChip(
                            icon: Icons.speed_rounded,
                            label: fa ? 'پینگ' : 'Ping',
                            value: pingBadge,
                            emerald: false,
                            onTap: () => openSettingsGroup(context, SettingGroup.connection),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < sections.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(6, 0, 6, 7),
                        child: Text(
                          sections[i].$1,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                      glassCard([for (final g in sections[i].$2) groupTile(g)]),
                    ],
                    const SizedBox(height: 14),
                    _CheckUpdateCard(
                      checking: _checkingUpdate,
                      version: ref.watch(packageInfoProvider).value?.version,
                      onTap: () => unawaited(_checkUpdateManual()),
                    ),
                  ] else if (entries.isEmpty && groups.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Text(
                        l.settingsNoMatch,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    )
                  else ...[
                    if (groups.isNotEmpty) glassCard([for (final g in groups) groupTile(g)]),
                    if (groups.isNotEmpty && entries.isNotEmpty) const SizedBox(height: 12),
                    if (entries.isNotEmpty)
                      glassCard([
                        for (final e in entries)
                          ListRow(
                            title: e.title(l),
                            subtitle: [groupTitle(l, rowById(e.row).group), ?e.body?.call(l)].join(' · '),
                            onTap: () => openSettingsGroup(context, rowById(e.row).group, focusRow: e.row),
                          ),
                      ]),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }
}

class _QuickStatChip extends StatelessWidget {
  const _QuickStatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.emerald,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool emerald;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = emerald ? const Color(0xFF34D399) : const Color(0xFFA5B4FC);
    final r = BorderRadius.circular(16);
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          color: const Color(0xBA0B111E),
          border: Border.all(color: emerald ? const Color(0x4710B981) : const Color(0x2E818CF8)),
          boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 14, offset: Offset(0, 4))],
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 13.5, color: accent),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF94A3B8)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: emerald ? const Color(0xFF6EE7B7) : Colors.white,
                      fontFeatures: tabular,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckUpdateCard extends StatelessWidget {
  const _CheckUpdateCard({required this.checking, required this.version, required this.onTap});

  final bool checking;
  final String? version;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fa = context.lang == 'fa';
    final verLabel = version == null || version!.isEmpty ? '' : 'v$version · ';
    final r = BorderRadius.circular(22);
    return Material(
      key: const Key('settings-check-update'),
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          color: const Color(0xBA0B111E),
          border: Border.all(color: const Color(0x3310B981)),
          boxShadow: const [BoxShadow(color: Color(0x8C000000), blurRadius: 20, offset: Offset(0, 6))],
        ),
        child: InkWell(
          borderRadius: r,
          onTap: checking ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: const Color(0x1F10B981),
                    border: Border.all(color: const Color(0x4D34D399)),
                  ),
                  child: checking
                      ? const Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF34D399)),
                          ),
                        )
                      : const Icon(Icons.system_update_rounded, color: Color(0xFF34D399), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fa ? 'بررسی بروزرسانی برنامه و هسته‌ها' : 'Check for app & core updates',
                        style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$verLabel$bundledCoresLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 11,
                          fontFeatures: tabular,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0x1F10B981),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0x4034D399)),
                  ),
                  child: Text(
                    checking ? '…' : (fa ? 'بررسی' : 'Check'),
                    style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
