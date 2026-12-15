import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/fab/fab_logic.dart' show PingClass, pingClassOf;
import '../../core/fab/fab_settings.dart';
import '../../core/flags/country.dart';
import '../../core/format/formatters.dart';
import '../../core/probe/live_ping.dart';
import '../../core/routing/net_controller.dart';
import '../../core/routing/net_settings.dart' show RoutingMode;
import '../../core/servers/server_name.dart';
import '../../core/servers/server_repository.dart' show ServerRow, SubscriptionRow;
import '../../core/servers/servers_controller.dart';
import '../../core/settings/home_settings.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/nox_motion.dart';
import '../../ui/widgets.dart';
import '../config/add_sheet.dart';
import '../settings/logs_screen.dart';
import '../shell/shell.dart' show serversTab, shellTabProvider, shopTab;
import '../subscriptions/subscriptions_screen.dart';
import '../subscriptions/usage_card.dart' show daysLeft, runningOut;
import 'config_box.dart' show configBoxCountry;
import 'connect_orb_button.dart';
import 'connection_hero_card.dart';
import 'flat_world_map.dart';
import 'usage_row.dart' show quotaSubscription;

const _homeMaxWidth = 440.0;

/// The status word of the connection details page.
String tunnelStateText(AppLocalizations l, TunnelStatus s) => switch (s.state) {
  TunnelState.connected => s.verified ? l.homeConnectedWord : l.homeVerifying,
  TunnelState.connecting => l.homeConnecting,
  TunnelState.disconnecting => l.homeDisconnecting,
  TunnelState.failed => l.homeFailed,
  TunnelState.disconnected => l.homeDisconnectedWord,
};

/// [tried] = the number of servers automatic connection tried, already written in the app's digits.
String? tunnelErrorText(AppLocalizations l, String? code, {String? tried}) => switch (code) {
  TunnelErrors.failoverFailed => l.errFailoverAll(tried ?? '0'),
  TunnelErrors.noProfile => l.errNoProfile,
  TunnelErrors.permissionDenied => l.errPermission,
  TunnelErrors.startFailed => l.errStart,
  TunnelErrors.noResponse => l.errNoResponse,
  TunnelErrors.blocked => l.errBlocked,
  TunnelErrors.wgNoHandshake => l.errWgNoHandshake,
  TunnelErrors.wgNoTraffic => l.errWgNoTraffic,
  TunnelErrors.wgNeedDetail => l.errWgNeedDetail,
  TunnelErrors.ovpnAuthFailed => l.errOvpnAuth,
  TunnelErrors.ovpnNoResponse => l.errOvpnNoResponse,
  TunnelErrors.ovpnTls => l.errOvpnTls,
  TunnelErrors.ovpnTun => l.errOvpnTun,
  TunnelErrors.ovpnCipher => l.errOvpnCipher,
  TunnelErrors.ovpnConfig => l.errOvpnConfig,
  TunnelErrors.ovpnEngineMissing => l.errOvpnEngine,
  _ => null,
};

/// NOX Home screen — Live Natural Earth I flat map + Violet/Indigo/Emerald design:
/// 1. Full-bleed offline Natural Earth I world map with smooth pan, emerald radar pin & connected arc
/// 2. Top glass header: subscription announcement pill (or active plan summary) + Sync & Add buttons
/// 3. Central 152 dp circular Connect Orb with bezel ring, live status & emerald timer
/// 4. Lower glass stack: Flat-flag config card + 3-column telemetry bar (Down / Up / Tap-to-Ping)
///    + compact quota progress bar
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _readAnnounceKey;

  Future<void> _openAnnouncementSheet(BuildContext context, {required String text, String? url, String? subName}) {
    setState(() => _readAnnounceKey = text);
    final fa = context.lang == 'fa';
    final t = context.tokens;
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (c) => Container(
        decoration: BoxDecoration(
          color: t.base2,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          border: Border(top: BorderSide(color: t.line2)),
        ),
        padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.paddingOf(c).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: t.line2, borderRadius: BorderRadius.circular(99)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: t.hi,
                    border: Border.all(color: t.line2),
                  ),
                  child: Icon(Icons.campaign_rounded, size: 20, color: t.a1),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fa ? 'اطلاعیه اشتراک' : 'Subscription notice',
                        style: const TextStyle(color: ThemeTokens.text, fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        subName ?? (fa ? 'دریافت‌شده از لینک ساب' : 'From subscription link'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: ThemeTokens.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(c).pop(),
                  icon: const Icon(Icons.close_rounded, size: 18, color: ThemeTokens.muted),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.line),
              ),
              child: Text(
                text,
                style: const TextStyle(color: ThemeTokens.text, fontSize: 13, height: 1.65),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                if (url != null && url.isNotEmpty) ...[
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: t.a1,
                        side: BorderSide(color: t.line2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.of(c).pop();
                        final uri = Uri.tryParse(url);
                        if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
                          unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
                        }
                      },
                      child: Text(fa ? 'باز کردن لینک' : 'Open link', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.btn1,
                      foregroundColor: t.btx,
                      elevation: 0,
                      side: BorderSide(color: t.line2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => Navigator.of(c).pop(),
                    child: Text(fa ? 'متوجه شدم' : 'Got it', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = ref.watch(tunnelProvider);
    final servers = ref.watch(serversProvider);
    final fab = ref.watch(fabSettingsProvider);
    final showIp = ref.watch(showExitIpProvider);
    final hasServers = servers.groupServers.isNotEmpty;
    final quotaSub = quotaSubscription(servers) ?? servers.groupSubscriptions.firstOrNull;
    final hasSub = quotaSub != null;
    final shown = status.shown;
    final connected = status.state == TunnelState.connected;
    final connecting = status.state == TunnelState.connecting || status.state == TunnelState.disconnecting;
    final checked = connected && status.verified;
    final row = servers.selected ?? servers.liveAuto;
    final country = configBoxCountry(serverName: row?.name, checked: checked, exitCountry: status.countryAfter);

    final mapBadge = [
      ?country,
      if (showIp && checked && status.ipAfter != null) status.ipAfter!,
    ].join(' • ');

    final error = tunnelErrorText(
      l,
      status.error,
      tried: localizeDigits('${status.triedCount ?? 0}', context.lang, ref.watch(digitsProvider)),
    );
    final announceSub = servers.groupSubscriptions.where((s) => (s.announce ?? '').isNotEmpty).firstOrNull;
    final topInset = MediaQuery.paddingOf(context).top;
    final menu = MediaQuery.paddingOf(context).bottom;
    void openAdd() => unawaited(showAddSheet(context, ref));

    // An update removed the chosen server: tell the user which one was picked instead (once).
    ref.listen<String?>(serversProvider.select((s) => s.selectionNotice), (_, name) {
      if (name == null) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.serverReplacedNotice(name))));
      ref.read(serversProvider.notifier).clearSelectionNotice();
    });

    final extras = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (error != null) ...[_ErrorBox(text: error, detail: status.errorDetail), const SizedBox(height: 10)],
        if (status.fallbackFrom != null && shown == TunnelState.connected) ...[
          _GlassPanel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.alt_route_rounded, size: 18, color: context.tokens.a1),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.homeFallback(status.fallbackFrom!, status.profileName ?? ''),
                    style: const TextStyle(fontSize: 12.5, color: ThemeTokens.text),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );

    final header = _HomeTopHeader(
      announceText: announceSub?.announce,
      announceUnread: announceSub?.announce != null && _readAnnounceKey != announceSub?.announce,
      onOpenAnnouncement: announceSub?.announce == null
          ? null
          : () => unawaited(
              _openAnnouncementSheet(
                context,
                text: announceSub!.announce!,
                url: announceSub.announceUrl,
                subName: announceSub.name,
              ),
            ),
      onAdd: openAdd,
    );

    final lowerStack = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        extras,
        const _HappRoutingBar(),
        const SizedBox(height: 10),
        if (hasServers) const ConnectionHeroCard() else _EmptyCard(onAdd: openAdd),
        const SizedBox(height: 10),
        const _TelemetryBar(),
        if (hasSub) ...[const SizedBox(height: 10), _CompactQuotaBar(sub: quotaSub)],
        if (hasServers) ...[const SizedBox(height: 12), const _HappQuickServersCard()],
      ],
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Subtle atmospheric Natural Earth I flat world map fading cleanly into Happ obsidian dark
        Opacity(
          opacity: 0.56,
          child: FlatWorldMap(
            countryCode: country,
            connected: connected,
            connecting: connecting,
            badgeText: mapBadge.isEmpty ? null : mapBadge,
          ),
        ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.34, 0.62, 1.0],
                colors: [
                  Colors.transparent,
                  context.tokens.base.withValues(alpha: 0.35),
                  context.tokens.base.withValues(alpha: 0.88),
                  context.tokens.base,
                ],
              ),
            ),
          ),
        ),
        // 2. Foreground interactive Happ-Style Mobile Bento UI
        LayoutBuilder(
          builder: (context, c) {
            final landscape = c.maxWidth > c.maxHeight && c.maxHeight < 520;
            if (landscape) {
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(18, topInset + 10, 18, menu + 18),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 2 * _homeMaxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        header,
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!fab.useFloating) ...[
                              const Expanded(
                                flex: 4,
                                child: Padding(
                                  padding: EdgeInsets.only(top: 18),
                                  child: Center(child: ConnectOrbButton(size: 132)),
                                ),
                              ),
                              const SizedBox(width: 16),
                            ],
                            Expanded(
                              flex: 6,
                              child: fab.useFloating ? _ZoneReporter(child: lowerStack) : lowerStack,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // Happ-Style Mobile Bento Scroll: Hero Connect Orb + Quick Routing + Telemetry + Quota + Inline Servers
            final orbSize = c.maxHeight < 640 ? 128.0 : 142.0;
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: EdgeInsets.fromLTRB(16, topInset + 10, 16, menu + 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      header,
                      Padding(
                        padding: const EdgeInsets.only(top: 18, bottom: 16),
                        child: Center(child: ConnectOrbButton(size: orbSize)),
                      ),
                      lowerStack,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Happ-Style 1-tap Routing Mode segmented pill right on the Android Home screen.
class _HappRoutingBar extends ConsumerWidget {
  const _HappRoutingBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final fa = context.lang == 'fa';
    final net = ref.watch(netSettingsProvider);
    final idx = switch (net.profile.mode) {
      RoutingMode.smart => 0,
      RoutingMode.global => 1,
      RoutingMode.direct => 2,
    };

    return NoxSlidingPillSwitch(
      labels: [
        fa ? 'هوشمند' : 'Smart',
        fa ? 'جهانی' : 'Global',
        fa ? 'مستقیم' : 'Direct',
      ],
      selectedIndex: idx,
      accentColor: t.a1,
      onChanged: (next) {
        final mode = next == 0
            ? RoutingMode.smart
            : next == 1
            ? RoutingMode.global
            : RoutingMode.direct;
        unawaited(
          ref.read(netSettingsProvider.notifier).updateProfile((p) => p.copyWith(mode: mode)),
        );
      },
    );
  }
}

/// Happ-Style inline quick server switcher on the Android Home screen:
/// 1-tap Sort-by-Ping, V2Box-style Ping All, Refresh Sub, Auto-Fastest + instant server switching.
class _HappQuickServersCard extends ConsumerStatefulWidget {
  const _HappQuickServersCard();

  @override
  ConsumerState<_HappQuickServersCard> createState() => _HappQuickServersCardState();
}

class _HappQuickServersCardState extends ConsumerState<_HappQuickServersCard> {
  bool _sortByPing = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fa = context.lang == 'fa';
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final servers = ref.watch(serversProvider);
    final status = ref.watch(tunnelProvider);
    final connected = status.state == TunnelState.connected;

    final allRows = List<ServerRow>.of(servers.groupServers);
    if (_sortByPing) {
      allRows.sort((a, b) {
        int score(ServerRow r) {
          if (r.lastDelayMs != null && r.lastDelayMs! > 0) return r.lastDelayMs!;
          if (r.lastTcpMs != null && r.lastTcpMs! > 0) return r.lastTcpMs!;
          return 999999;
        }
        return score(a).compareTo(score(b));
      });
    }
    const maxVisible = 8;
    final visibleRows = allRows.length > maxVisible ? allRows.sublist(0, maxVisible) : allRows;
    final selectedId = servers.selected?.id;
    final isAuto = servers.selected == null;

    return _GlassPanel(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row: Title + Count + Sort + Ping All + Sync
          Row(
            children: [
              Icon(Icons.dns_rounded, size: 16, color: t.a1),
              const SizedBox(width: 7),
              Text(
                fa ? 'سرورها' : 'Servers',
                style: const TextStyle(
                  color: ThemeTokens.text,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: Colors.white.withValues(alpha: 0.06),
                ),
                child: Text(
                  localizeDigits('${allRows.length}', lang, digits),
                  style: const TextStyle(
                    color: ThemeTokens.muted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: tabular,
                  ),
                ),
              ),
              const Spacer(),
              _HappMiniAction(
                icon: Icons.sort_rounded,
                active: _sortByPing,
                tooltip: fa ? 'مرتب‌سازی بر اساس پینگ' : 'Sort by ping',
                onTap: () {
                  unawaited(HapticFeedback.selectionClick());
                  setState(() => _sortByPing = !_sortByPing);
                },
              ),
              const SizedBox(width: 6),
              _HappMiniAction(
                icon: Icons.speed_rounded,
                busy: servers.testing,
                accent: const Color(0xFF34D399),
                tooltip: fa ? 'تست پینگ همه' : 'Ping all',
                onTap: servers.testing
                    ? null
                    : () {
                        unawaited(HapticFeedback.lightImpact());
                        unawaited(ref.read(serversProvider.notifier).testGroup());
                      },
              ),
              const SizedBox(width: 6),
              _HappMiniAction(
                icon: Icons.sync_rounded,
                busy: servers.updating,
                tooltip: fa ? 'بروزرسانی اشتراک' : 'Refresh',
                onTap: servers.updating
                    ? null
                    : () {
                        unawaited(HapticFeedback.lightImpact());
                        unawaited(ref.read(serversProvider.notifier).refreshGroup());
                      },
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Auto-Select Fastest Row
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              unawaited(ref.read(serversProvider.notifier).selectServer(null));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isAuto ? t.a1.withValues(alpha: 0.14) : Colors.white.withValues(alpha: 0.03),
                border: Border.all(
                  color: isAuto ? t.a1.withValues(alpha: 0.42) : Colors.white.withValues(alpha: 0.07),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      color: t.a1.withValues(alpha: 0.16),
                    ),
                    child: Icon(Icons.auto_awesome_rounded, size: 15, color: t.a1),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      fa ? 'انتخاب خودکار سریع‌ترین سرور' : 'Auto fastest server',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ThemeTokens.text,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (isAuto)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 17,
                      color: connected ? const Color(0xFF34D399) : t.a1,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 7),

          // Server Rows
          for (var i = 0; i < visibleRows.length; i++) ...[
            Builder(
              builder: (context) {
                final r = visibleRows[i];
                final selected = selectedId == r.id;
                final cc = countryFromName(r.name);
                final ms = (r.lastDelayMs != null && r.lastDelayMs! > 0)
                    ? r.lastDelayMs
                    : ((r.lastTcpMs != null && r.lastTcpMs! > 0) ? r.lastTcpMs : null);
                final pingCls = ms != null ? pingClassOf(ms) : null;
                final pingColor = switch (pingCls) {
                  PingClass.good => const Color(0xFF34D399),
                  PingClass.medium => const Color(0xFFFBBF24),
                  PingClass.bad => const Color(0xFFFB7185),
                  null => ThemeTokens.muted,
                };
                return Padding(
                  padding: EdgeInsets.only(bottom: i == visibleRows.length - 1 ? 0 : 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      unawaited(HapticFeedback.selectionClick());
                      unawaited(ref.read(serversProvider.notifier).selectServer(r.id));
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: selected
                            ? (connected ? const Color(0xFF10B981) : t.a1).withValues(alpha: 0.13)
                            : Colors.white.withValues(alpha: 0.028),
                        border: Border.all(
                          color: selected
                              ? (connected ? const Color(0xFF34D399) : t.a1).withValues(alpha: 0.45)
                              : Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: SizedBox(
                              width: 24,
                              height: 17,
                              child: cc != null
                                  ? SvgPicture.asset('assets/flags/$cc.svg', fit: BoxFit.cover)
                                  : DecoratedBox(
                                      decoration: BoxDecoration(color: t.a1.withValues(alpha: 0.16)),
                                      child: Icon(Icons.public_rounded, size: 12, color: t.a1),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cleanServerName(r.name),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: ThemeTokens.text,
                                    fontSize: 12.5,
                                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  r.protocol.toUpperCase(),
                                  style: const TextStyle(
                                    color: ThemeTokens.muted,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              color: pingColor.withValues(alpha: 0.12),
                            ),
                            child: Text(
                              ms != null ? '${localizeDigits('$ms', lang, digits)} ms' : '---',
                              style: TextStyle(
                                color: pingColor,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                fontFeatures: tabular,
                              ),
                            ),
                          ),
                          if (selected) ...[
                            const SizedBox(width: 6),
                            Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: connected ? const Color(0xFF34D399) : t.a1,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],

          // View All Servers button when > 8 servers
          if (allRows.length > maxVisible) ...[
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => ref.read(shellTabProvider.notifier).go(serversTab),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white.withValues(alpha: 0.04),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                alignment: Alignment.center,
                child: Text(
                  fa
                      ? 'مشاهده همه ${localizeDigits('${allRows.length}', lang, digits)} سرور ←'
                      : 'View all ${allRows.length} servers →',
                  style: TextStyle(
                    color: t.a1,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HappMiniAction extends StatelessWidget {
  const _HappMiniAction({
    required this.icon,
    required this.tooltip,
    this.active = false,
    this.busy = false,
    this.accent,
    this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final bool busy;
  final Color? accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = accent ?? t.a1;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: active ? c.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.05),
            border: Border.all(
              color: active ? c.withValues(alpha: 0.45) : Colors.white.withValues(alpha: 0.09),
            ),
          ),
          alignment: Alignment.center,
          child: busy
              ? SizedBox(width: 13, height: 13, child: CircularProgressIndicator(strokeWidth: 2, color: c))
              : Icon(icon, size: 15, color: active ? c : (accent ?? ThemeTokens.muted)),
        ),
      ),
    );
  }
}

/// Shared Navy Bento frosted glass surface synced to the active [ThemeTokens].
class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child, this.padding, this.radius = 24, this.borderColor, this.tintColor});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color? borderColor;
  final Color? tintColor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(radius);
    final baseSurface = Color.alphaBlend(t.card, t.base2).withValues(alpha: .86);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: tintColor == null
            ? null
            : LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  Color.alphaBlend(tintColor!.withValues(alpha: .14), baseSurface),
                  baseSurface,
                ],
              ),
        color: tintColor == null ? baseSurface : null,
        border: Border.all(color: borderColor ?? Colors.white.withValues(alpha: .09), width: 1),
        boxShadow: const [
          BoxShadow(color: Color(0x80020614), blurRadius: 22, offset: Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          children: [
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: NoxSpecularHighlight(opacity: 0.22),
            ),
            padding == null ? child : Padding(padding: padding!, child: child),
          ],
        ),
      ),
    );
  }
}

/// Top header row: frosted Announcement / Subscription pill on start + circular Sync & Add buttons.
class _HomeTopHeader extends ConsumerWidget {
  const _HomeTopHeader({
    required this.announceText,
    required this.announceUnread,
    required this.onOpenAnnouncement,
    required this.onAdd,
  });

  final String? announceText;
  final bool announceUnread;
  final VoidCallback? onOpenAnnouncement;
  final VoidCallback onAdd;

  String _relativeUpdate(DateTime? at, String lang, DigitStyle digits) {
    final fa = lang == 'fa';
    if (at == null) return fa ? 'آماده اتصال' : 'Ready to connect';
    final diff = DateTime.now().difference(at);
    if (diff.inMinutes < 1) return fa ? 'به‌روزشده هم‌اکنون' : 'Updated just now';
    if (diff.inHours < 1) {
      final m = localizeDigits('${diff.inMinutes}', lang, digits);
      return fa ? 'به‌روزشده $m دقیقه پیش' : 'Updated $m min ago';
    }
    if (diff.inDays < 1) {
      final h = localizeDigits('${diff.inHours}', lang, digits);
      return fa ? 'به‌روزشده $h ساعت پیش' : 'Updated $h hr ago';
    }
    final d = localizeDigits('${diff.inDays}', lang, digits);
    return fa ? 'به‌روزشده $d روز پیش' : 'Updated $d d ago';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.lang;
    final fa = lang == 'fa';
    final digits = ref.watch(digitsProvider);
    final s = ref.watch(serversProvider);
    final sub = quotaSubscription(s) ?? s.groupSubscriptions.firstOrNull;
    final hasAnnounce = (announceText ?? '').isNotEmpty;

    final pillTitle = hasAnnounce
        ? (fa ? 'اطلاعیه اشتراک' : 'Announcement')
        : (sub?.name ?? (fa ? 'اشتراک اصلی' : 'Main plan'));
    final pillBody = hasAnnounce
        ? announceText!
        : sub != null
        ? _relativeUpdate(sub.lastSuccessAt, lang, digits)
        : localizeDigits(
            fa ? '${s.allServers.length} سرور آماده' : '${s.allServers.length} configs ready',
            lang,
            digits,
          );

    final t = context.tokens;
    return Row(
      children: [
        Expanded(
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: Color.alphaBlend(t.card, t.base2).withValues(alpha: .84),
                border: Border.all(
                  color: hasAnnounce ? t.line2 : t.line,
                ),
                boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 18, offset: Offset(0, 6))],
              ),
              child: InkWell(
                key: hasAnnounce ? const Key('home-announcement-pill') : null,
                borderRadius: BorderRadius.circular(18),
                onTap: hasAnnounce
                    ? onOpenAnnouncement
                    : sub != null
                    ? () => Navigator.of(
                        context,
                      ).push(MaterialPageRoute<void>(builder: (_) => SubscriptionDetailScreen(subscriptionId: sub.id)))
                    : onAdd,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            margin: const EdgeInsets.only(top: 1),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: t.hi,
                              border: Border.all(color: t.line2),
                            ),
                            child: Icon(
                              hasAnnounce ? Icons.campaign_rounded : Icons.shield_outlined,
                              size: 14,
                              color: t.a1,
                            ),
                          ),
                          if (announceUnread)
                            Positioned(
                              top: -2,
                              right: -2,
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF34D399),
                                  boxShadow: [BoxShadow(color: Color(0xFF10B981), blurRadius: 6)],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    pillTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: t.a1,
                                      fontSize: 10,
                                      height: 1.15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (hasAnnounce) ...[
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: const Color(0x1A10B981),
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(color: const Color(0x3310B981)),
                                    ),
                                    child: const Text(
                                      'SUB',
                                      style: TextStyle(
                                        color: Color(0xE66EE7B7),
                                        fontSize: 8.5,
                                        height: 1.1,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              pillBody,
                              maxLines: hasAnnounce ? 2 : 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ThemeTokens.text,
                                fontSize: 10.5,
                                height: 1.35,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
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
        ),
        const SizedBox(width: 4),
        if (s.subscriptions.isNotEmpty) ...[
          _HeaderIconButton(
            icon: Icons.sync_rounded,
            tooltip: l.homeRefreshSub,
            busy: s.updating,
            onTap: s.updating ? null : () => unawaited(ref.read(serversProvider.notifier).refreshGroup()),
          ),
        ],
        _HeaderIconButton(icon: Icons.add_rounded, tooltip: l.subsAdd, accent: true, onTap: onAdd),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    this.accent = false,
    this.busy = false,
    this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool accent;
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
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent ? t.btn1 : Color.alphaBlend(t.card, t.base2).withValues(alpha: .84),
                    border: Border.all(color: accent ? t.line2 : t.line),
                    boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 14, offset: Offset(0, 4))],
                  ),
                  child: Center(
                    child: busy
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: t.a1),
                          )
                        : Icon(icon, size: 19, color: accent ? t.btx : ThemeTokens.text),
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

/// 3-column Velin Fintech glass telemetry bar: ↓ Download (with Live Sparkline) | ↑ Upload (with Live Sparkline) | Tap-to-Ping.
class _TelemetryBar extends ConsumerStatefulWidget {
  const _TelemetryBar();

  @override
  ConsumerState<_TelemetryBar> createState() => _TelemetryBarState();
}

class _TelemetryBarState extends ConsumerState<_TelemetryBar> {
  static const _maxSamples = 14;
  final List<double> _downSamples = List<double>.filled(_maxSamples, 0.0, growable: true);
  final List<double> _upSamples = List<double>.filled(_maxSamples, 0.0, growable: true);
  int _lastDown = -1;
  int _lastUp = -1;

  Future<void> _onPingTap() async {
    if (ref.read(fabSettingsProvider).haptic) unawaited(HapticFeedback.selectionClick());
    await ref.read(activePingProvider.notifier).measure();
  }

  void _recordSpeed(int down, int up, bool live) {
    if (!live) {
      if (_lastDown != 0 || _lastUp != 0) {
        _lastDown = 0;
        _lastUp = 0;
        for (var i = 0; i < _downSamples.length; i++) {
          _downSamples[i] = 0;
          _upSamples[i] = 0;
        }
      }
      return;
    }
    if (down != _lastDown || up != _lastUp) {
      _lastDown = down;
      _lastUp = up;
      _downSamples
        ..removeAt(0)
        ..add(down.toDouble());
      _upSamples
        ..removeAt(0)
        ..add(up.toDouble());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final fa = lang == 'fa';
    final digits = ref.watch(digitsProvider);
    final status = ref.watch(tunnelProvider);
    final servers = ref.watch(serversProvider);
    final activePing = ref.watch(activePingProvider);

    final connected = status.state == TunnelState.connected;
    final checked = connected && status.verified;
    final live = checked && status.trafficAvailable;
    _recordSpeed(status.downlink, status.uplink, live);

    const dash = '—';
    String rate(int v) => l.cfgPerSecond(formatBytes(v, lang: lang, digits: digits));

    final row = servers.selected ?? servers.liveAuto;
    final rowMs = (row?.lastDelayMs != null && row!.lastDelayMs! > 0)
        ? row.lastDelayMs
        : ((row?.lastTcpMs != null && row!.lastTcpMs! > 0) ? row.lastTcpMs : null);
    final validMs = activePing.failed ? null : (activePing.validMs ?? rowMs);
    final pingText = activePing.busy
        ? '…'
        : activePing.failed
        ? dash
        : validMs != null
        ? l.serversMs(localizeDigits('$validMs', lang, digits))
        : l.fabPing;
    final t = context.tokens;
    final pingColor = activePing.busy
        ? t.a2
        : activePing.failed
        ? ThemeTokens.err
        : validMs == null
        ? const Color(0xFF34D399)
        : switch (pingClassOf(validMs)) {
            PingClass.good => const Color(0xFF34D399),
            PingClass.medium => ThemeTokens.warn,
            PingClass.bad => ThemeTokens.err,
          };

    return Row(
      children: [
        Expanded(
          child: _GlassPanel(
            radius: 20,
            tintColor: const Color(0xFF10B981),
            borderColor: const Color(0x2E34D399),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TelemetryCell(
                  arrow: '↓',
                  arrowColor: const Color(0xFF34D399),
                  label: fa ? 'دانلود' : 'Down',
                  value: live ? rate(status.downlink) : (checked ? dash : rate(0)),
                  valueColor: ThemeTokens.text,
                ),
                const SizedBox(height: 3),
                NoxLiveSparkline(
                  samples: List<double>.of(_downSamples),
                  color: const Color(0xFF34D399),
                  height: 14,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _GlassPanel(
            radius: 20,
            tintColor: const Color(0xFF38BDF8),
            borderColor: const Color(0x2E38BDF8),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TelemetryCell(
                  arrow: '↑',
                  arrowColor: t.a2,
                  label: fa ? 'آپلود' : 'Up',
                  value: live ? rate(status.uplink) : (checked ? dash : rate(0)),
                  valueColor: ThemeTokens.text,
                ),
                const SizedBox(height: 3),
                NoxLiveSparkline(
                  samples: List<double>.of(_upSamples),
                  color: t.a2,
                  height: 14,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _GlassPanel(
            radius: 20,
            tintColor: const Color(0xFF8B5CF6),
            borderColor: const Color(0x2EA78BFA),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Semantics(
              key: const Key('capsule-ping-btn'),
              button: true,
              label: l.fabPing,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => unawaited(_onPingTap()),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 54),
                  child: Center(
                    child: _TelemetryCell(
                      label: fa ? 'تست پینگ' : 'Ping test',
                      value: pingText,
                      valueColor: pingColor,
                      busy: activePing.busy,
                      morph: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TelemetryCell extends StatelessWidget {
  const _TelemetryCell({
    this.arrow,
    this.arrowColor,
    required this.label,
    required this.value,
    required this.valueColor,
    this.busy = false,
    this.morph = false,
  });

  final String? arrow;
  final Color? arrowColor;
  final String label;
  final String value;
  final Color valueColor;
  final bool busy;
  final bool morph;

  @override
  Widget build(BuildContext context) {
    final valStyle = TextStyle(
      color: valueColor,
      fontSize: 12.5,
      height: 1.2,
      fontWeight: FontWeight.w700,
      fontFeatures: tabular,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (arrow != null) ...[
                Text(
                  arrow!,
                  style: TextStyle(color: arrowColor, fontSize: 10.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 3),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10.5, height: 1.2, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          if (busy)
            SizedBox(
              width: 13,
              height: 13,
              child: CircularProgressIndicator(strokeWidth: 1.9, color: context.tokens.a2),
            )
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: morph
                    ? NoxMorphText(text: value, style: valStyle)
                    : Text(value, maxLines: 1, style: valStyle),
              ),
            ),
        ],
      ),
    );
  }
}

/// Compact frosted quota & usage card matching the NOX flat-map footer layout.
/// Displays remaining data, total quota, total used traffic (from subscription-userinfo),
/// remaining days pill, and a theme-matched progress bar.
class _CompactQuotaBar extends ConsumerWidget {
  const _CompactQuotaBar({required this.sub});

  final SubscriptionRow sub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.lang;
    final fa = lang == 'fa';
    final digits = ref.watch(digitsProvider);
    final now = DateTime.now();

    final used = sub.usage.used;
    final total = sub.usage.total;
    final unlimitedData = sub.usage.unlimitedData || total == null || total <= 0;
    final remainingBytes = (!unlimitedData && used != null) ? math.max(0, total - used) : null;
    final remainingRatio = (!unlimitedData && remainingBytes != null) ? (remainingBytes / total).clamp(0.0, 1.0) : 1.0;
    final remainingPct = (remainingRatio * 100).round();
    final days = daysLeft(sub, now);
    final low = runningOut(sub, now);

    final remainingText = unlimitedData
        ? '∞'
        : remainingBytes != null
        ? formatBytesCompact(remainingBytes, lang: lang, digits: digits)
        : l.detailsUnknown;
    final totalText = unlimitedData
        ? l.subsUnlimited
        : fa
        ? 'از ${formatBytesCompact(total, lang: lang, digits: digits)}'
        : 'of ${formatBytesCompact(total, lang: lang, digits: digits)}';
    final usedText = used != null
        ? formatBytesCompact(used, lang: lang, digits: digits)
        : l.detailsUnknown;
    final daysChip = sub.usage.unlimitedTime
        ? l.subsNoExpiry
        : days == null
        ? null
        : days < 0
        ? l.subsExpired
        : l.subsDaysLeft(days);
    final pctLabel = unlimitedData
        ? l.subsUnlimited
        : fa
        ? '${localizeDigits('$remainingPct', lang, digits)}٪ باقیمانده'
        : '${localizeDigits('$remainingPct', lang, digits)}% left';

    final t = context.tokens;
    final r = BorderRadius.circular(18);
    final accentColor = low ? ThemeTokens.warn : t.a1;

    return Material(
      key: const Key('home-quota-bar'),
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              Color.alphaBlend(t.hi.withValues(alpha: .16), Color.alphaBlend(t.card, t.base2)).withValues(alpha: .88),
              Color.alphaBlend(t.card, t.base2).withValues(alpha: .84),
            ],
          ),
          border: Border.all(
            color: low ? ThemeTokens.warn.withValues(alpha: .46) : t.line2.withValues(alpha: .55),
          ),
          boxShadow: const [BoxShadow(color: Color(0x8C000000), blurRadius: 20, offset: Offset(0, 6))],
        ),
        child: InkWell(
          borderRadius: r,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => SubscriptionDetailScreen(subscriptionId: sub.id))),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 10, 13, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Row: Icon + Remaining Volume + Remaining Days Pill
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: low ? ThemeTokens.warn.withValues(alpha: .16) : t.hi,
                        border: Border.all(
                          color: low ? ThemeTokens.warn.withValues(alpha: .35) : t.line2.withValues(alpha: .5),
                        ),
                      ),
                      child: Icon(Icons.data_usage_rounded, size: 13.5, color: accentColor),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: fa ? 'باقیمانده: ' : 'Left: ',
                              style: const TextStyle(color: ThemeTokens.muted, fontSize: 11),
                            ),
                            TextSpan(
                              text: remainingText,
                              style: TextStyle(
                                color: low ? ThemeTokens.warn : ThemeTokens.text,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                fontFeatures: tabular,
                              ),
                            ),
                            TextSpan(
                              text: ' $totalText',
                              style: const TextStyle(
                                color: ThemeTokens.muted,
                                fontSize: 11,
                                fontFeatures: tabular,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (daysChip != null) ...[
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 114),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: low ? ThemeTokens.warn.withValues(alpha: .16) : t.hi,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: low ? ThemeTokens.warn.withValues(alpha: .35) : t.line2.withValues(alpha: .45),
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.schedule_rounded, size: 11.5, color: accentColor),
                                const SizedBox(width: 3.5),
                                Text(
                                  localizeDigits(daysChip, lang, digits),
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: accentColor,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: tabular,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                // Progress Track (Remaining Share)
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: Container(
                    height: 6,
                    color: t.line,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: remainingRatio.clamp(0.04, 1.0),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            gradient: LinearGradient(
                              begin: AlignmentDirectional.centerStart,
                              end: AlignmentDirectional.centerEnd,
                              colors: low
                                  ? const [ThemeTokens.warn, ThemeTokens.err]
                                  : [t.btn2, t.a2, t.a1],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                // Bottom Strip: Total Used Volume + Remaining % + Details Hint
                Row(
                  children: [
                    Icon(Icons.trending_up_rounded, size: 12.5, color: t.a2),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: fa ? 'مصرف کل: ' : 'Total used: ',
                              style: const TextStyle(color: ThemeTokens.muted, fontSize: 10.5),
                            ),
                            TextSpan(
                              text: usedText,
                              style: TextStyle(
                                color: t.tx,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                fontFeatures: tabular,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 106),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              pctLabel,
                              maxLines: 1,
                              style: TextStyle(
                                color: low ? ThemeTokens.warn : ThemeTokens.muted,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                fontFeatures: tabular,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 14,
                              color: ThemeTokens.muted.withValues(alpha: .8),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tells the floating button where the hero card ends, so when floating mode is enabled its
/// unplaced default rests cleanly below the hero card.
class _ZoneReporter extends ConsumerStatefulWidget {
  const _ZoneReporter({required this.child});

  final Widget child;

  @override
  ConsumerState<_ZoneReporter> createState() => _ZoneReporterState();
}

class _ZoneReporterState extends ConsumerState<_ZoneReporter> {
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return;
      ref.read(homeZoneProvider.notifier).set(box.localToGlobal(Offset(0, box.size.height)).dy);
    });
    return widget.child;
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.text, this.detail});

  final String text;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x38AE4F41),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x8CAE4F41)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: const TextStyle(color: ThemeTokens.err, fontSize: 13)),
          if ((detail ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            SelectableText(
              detail!,
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: ThemeTokens.muted),
            ),
          ],
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: ThemeTokens.err),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LogsScreen())),
              child: Text(l.logsTitle),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends ConsumerWidget {
  const _EmptyCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    return _GlassPanel(
      radius: 22,
      borderColor: t.line2,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: t.hi,
                  border: Border.all(color: t.line2),
                ),
                child: Icon(Icons.public_rounded, color: t.a1, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.cfgChooseServer,
                      style: const TextStyle(color: ThemeTokens.text, fontWeight: FontWeight.w800, fontSize: 14.5),
                    ),
                    const SizedBox(height: 2),
                    Text(l.cfgChooseServerBody, style: const TextStyle(color: ThemeTokens.muted, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (ref.watch(shopEnabledProvider)) ...[
                Expanded(
                  child: PrimaryButton(
                    small: true,
                    label: l.homeBuy,
                    onPressed: () => ref.read(shellTabProvider.notifier).go(shopTab),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: GhostButton(small: true, icon: Icons.add_rounded, label: l.homeAddConfig, onPressed: onAdd),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
