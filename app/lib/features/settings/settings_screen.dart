import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/probe/probe_controller.dart';
import '../../core/probe/probe_settings.dart' show PingMode;
import '../../core/routing/net_controller.dart';
import '../../core/routing/net_settings.dart' show RoutingMode;
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/update/app_updater.dart';
import '../../ui/nox_motion.dart';
import '../../ui/widgets.dart';
import 'about_screen.dart' show packageInfoProvider;
import 'group_page.dart';
import 'settings_registry.dart';

/// Completely rebuilt iOS-Grouped Fintech Bento Settings Screen:
/// - Floating Button section permanently removed
/// - 2×2 Interactive Engine Control Bento Grid (Routing, V2Box HTTP 204 Ping, Anti-DPI, Core Engines)
/// - Crisp iOS-Grouped sections with color-coded Two-Tone icon badges & 1px Specular highlights
/// - Instant search across all active settings + App & Core update card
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
    unawaited(HapticFeedback.selectionClick());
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
                  ? 'امکان بررسی بروزرسانی وجود ندارد؛ اتصال اینترنت را بررسی کنید.'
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
                ? 'شما از آخرین نسخه NOX استفاده می‌کنید (v${info.currentVersion})'
                : 'You are on the latest version (v${info.currentVersion})',
          ),
        ),
      );
  }

  Color _accentFor(SettingGroup g, ThemeTokens t) => switch (g) {
    SettingGroup.account => const Color(0xFF38BDF8),
    SettingGroup.connection => const Color(0xFF34D399),
    SettingGroup.routing => const Color(0xFF60A5FA),
    SettingGroup.cores => const Color(0xFFA78BFA),
    SettingGroup.appearance => const Color(0xFFF472B6),
    SettingGroup.notifications => const Color(0xFFFBBF24),
    SettingGroup.security => const Color(0xFF34D399),
    SettingGroup.data => const Color(0xFF22D3EE),
    SettingGroup.support => const Color(0xFF94A3B8),
    SettingGroup.floating => t.a1,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fa = context.lang == 'fa';
    final t = context.tokens;
    final q = _search.text.trim();
    final entries = searchEntries(l, q, available: (r) => r.available?.call(ref) ?? true);
    final groups = searchGroups(l, q);
    final searching = q.isNotEmpty;

    final net = ref.watch(netSettingsProvider);
    final probe = ref.watch(probeSettingsProvider);

    final routingBadge = switch (net.profile.mode) {
      RoutingMode.smart => fa ? 'هوشمند (دور زدن ایران)' : 'Smart',
      RoutingMode.direct => fa ? 'مستقیم' : 'Direct',
      RoutingMode.global => fa ? 'همه ترافیک' : 'Global',
    };
    final routingShort = switch (net.profile.mode) {
      RoutingMode.smart => fa ? 'هوشمند' : 'Smart',
      RoutingMode.direct => fa ? 'مستقیم' : 'Direct',
      RoutingMode.global => fa ? 'جهانی' : 'Global',
    };
    final antiActive = !net.anti.isAuto;
    final antiBadge = antiActive ? (fa ? 'فعال' : 'Active') : (fa ? 'خودکار' : 'Auto');
    final pingBadge = switch (probe.pingMode) {
      PingMode.realDelay => 'HTTP 204',
      PingMode.tcp => 'TCPing',
      PingMode.both => fa ? 'ترکیبی' : 'Hybrid',
    };

    String? badgeFor(SettingGroup g) => switch (g) {
      SettingGroup.routing => routingShort,
      SettingGroup.connection => pingBadge,
      SettingGroup.cores => 'sing-box · Xray',
      _ => null,
    };

    // Clean 3-section iOS grouped hierarchy (Floating Button permanently removed)
    final sections = <(String, List<SettingGroup>)>[
      (
        fa ? 'حساب، اتصال و شبکه' : 'Account & Network',
        [SettingGroup.account, SettingGroup.connection, SettingGroup.routing, SettingGroup.cores],
      ),
      (
        fa ? 'ظاهر و اعلان‌ها' : 'Appearance & Alerts',
        [SettingGroup.appearance, SettingGroup.notifications],
      ),
      (
        fa ? 'امنیت، داده‌ها و پشتیبانی' : 'Security & System',
        [SettingGroup.security, SettingGroup.data, SettingGroup.support],
      ),
    ];

    Widget groupTile(SettingGroup g) {
      final badge = badgeFor(g);
      final accent = _accentFor(g, t);
      return ListRow(
        customLeading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [accent.withValues(alpha: .24), accent.withValues(alpha: .08)],
            ),
            border: Border.all(color: accent.withValues(alpha: .32)),
          ),
          child: Icon(groupIcon(g), color: accent, size: 19),
        ),
        title: groupTitle(l, g),
        subtitle: groupSummary(l, g),
        trailing: badge == null
            ? null
            : Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: accent.withValues(alpha: .32)),
                ),
                child: Text(
                  badge,
                  maxLines: 1,
                  style: TextStyle(color: accent, fontSize: 10.5, fontWeight: FontWeight.w800),
                ),
              ),
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          openSettingsGroup(context, g);
        },
      );
    }

    Widget bentoGroupCard(List<Widget> children) => Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: .085)),
        boxShadow: const [BoxShadow(color: Color(0x66020614), blurRadius: 22, offset: Offset(0, 8))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, child: NoxSpecularHighlight(opacity: 0.2)),
          Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 0.7,
                    thickness: 0.7,
                    indent: 62,
                    endIndent: 16,
                    color: Colors.white.withValues(alpha: .06),
                  ),
                children[i],
              ],
            ],
          ),
        ],
      ),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
          child: Column(
            children: [
              TopBar(title: l.settingsTitle, showBack: false),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [BoxShadow(color: Color(0x45020614), blurRadius: 14, offset: Offset(0, 6))],
                ),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l.settingsSearch,
                    prefixIcon: const Icon(Icons.search_rounded, color: ThemeTokens.muted, size: 20),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l.commonClear,
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () => setState(_search.clear),
                          ),
                    isDense: true,
                    filled: true,
                    fillColor: t.card,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: .09)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: t.a1.withValues(alpha: .55), width: 1.2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!searching) ...[
                  // 2×2 Interactive Engine Control Bento Grid
                  Row(
                    children: [
                      Expanded(
                        child: _EngineBentoTile(
                          icon: Icons.alt_route_rounded,
                          label: fa ? 'مسیریابی' : 'Routing',
                          value: routingBadge,
                          accent: const Color(0xFF34D399),
                          onTap: () => openSettingsGroup(context, SettingGroup.routing),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _EngineBentoTile(
                          icon: Icons.speed_rounded,
                          label: fa ? 'موتور پینگ' : 'Ping Engine',
                          value: pingBadge,
                          accent: const Color(0xFF38BDF8),
                          onTap: () => openSettingsGroup(context, SettingGroup.connection),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _EngineBentoTile(
                          icon: Icons.shield_outlined,
                          label: fa ? 'ضدفیلتر (DPI)' : 'Anti-DPI',
                          value: antiBadge,
                          accent: antiActive ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
                          onTap: () => openSettingsGroup(context, SettingGroup.cores),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _EngineBentoTile(
                          icon: Icons.memory_rounded,
                          label: fa ? 'هسته اتصال' : 'Core Engine',
                          value: 'sing-box · Xray',
                          accent: const Color(0xFFA78BFA),
                          onTap: () => openSettingsGroup(context, SettingGroup.cores),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  for (var i = 0; i < sections.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(8, 0, 8, 8),
                      child: Text(
                        sections[i].$1,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                          color: ThemeTokens.muted,
                        ),
                      ),
                    ),
                    bentoGroupCard([for (final g in sections[i].$2) groupTile(g)]),
                  ],
                  const SizedBox(height: 16),
                  _CheckUpdateCard(
                    checking: _checkingUpdate,
                    version: ref.watch(packageInfoProvider).value?.version,
                    onTap: () => unawaited(_checkUpdateManual()),
                  ),
                ] else if (entries.isEmpty && groups.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: Text(
                      l.settingsNoMatch,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                else ...[
                  if (groups.isNotEmpty) bentoGroupCard([for (final g in groups) groupTile(g)]),
                  if (groups.isNotEmpty && entries.isNotEmpty) const SizedBox(height: 12),
                  if (entries.isNotEmpty)
                    bentoGroupCard([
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
    );
  }
}

class _EngineBentoTile extends StatelessWidget {
  const _EngineBentoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(22);
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [Color.alphaBlend(accent.withValues(alpha: .14), t.card), t.card],
          ),
          border: Border.all(color: accent.withValues(alpha: .26)),
          boxShadow: const [BoxShadow(color: Color(0x55020614), blurRadius: 16, offset: Offset(0, 6))],
        ),
        child: ClipRRect(
          borderRadius: r,
          child: Stack(
            children: [
              const Positioned(top: 0, left: 0, right: 0, child: NoxSpecularHighlight(opacity: 0.22)),
              InkWell(
                borderRadius: r,
                onTap: () {
                  unawaited(HapticFeedback.selectionClick());
                  onTap();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              color: accent.withValues(alpha: .18),
                              border: Border.all(color: accent.withValues(alpha: .32)),
                            ),
                            child: Icon(icon, size: 15, color: accent),
                          ),
                          const Spacer(),
                          Icon(Icons.chevron_left_rounded, size: 16, color: Colors.white.withValues(alpha: .35)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ThemeTokens.muted),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: ThemeTokens.text,
                          fontFeatures: tabular,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
    final t = context.tokens;
    final verLabel = version == null || version!.isEmpty ? '' : 'v$version · ';
    final r = BorderRadius.circular(24);
    return Material(
      key: const Key('settings-check-update'),
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [Color.alphaBlend(t.a2.withValues(alpha: .14), t.card), t.card],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: .11)),
          boxShadow: const [BoxShadow(color: Color(0x66020614), blurRadius: 22, offset: Offset(0, 8))],
        ),
        child: ClipRRect(
          borderRadius: r,
          child: Stack(
            children: [
              const Positioned(top: 0, left: 0, right: 0, child: NoxSpecularHighlight(opacity: 0.24)),
              InkWell(
                borderRadius: r,
                onTap: checking ? null : onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          color: t.hi,
                          border: Border.all(color: Colors.white.withValues(alpha: .14)),
                        ),
                        child: checking
                            ? Center(
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: t.a1),
                                ),
                              )
                            : Icon(Icons.system_update_rounded, color: t.a1, size: 19),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fa ? 'بررسی بروزرسانی برنامه و هسته‌ها' : 'Check for app & core updates',
                              style: const TextStyle(color: ThemeTokens.text, fontSize: 13.5, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$verLabel$bundledCoresLabel',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ThemeTokens.muted,
                                fontSize: 11,
                                fontFeatures: tabular,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          checking ? '…' : (fa ? 'بررسی' : 'Check'),
                          style: const TextStyle(color: Color(0xFF0B0F1E), fontSize: 11.5, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
