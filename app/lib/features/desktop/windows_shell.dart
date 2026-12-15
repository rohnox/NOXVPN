import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand/brand_config.g.dart';
import '../../core/fab/fab_logic.dart' show PingClass, pingClassOf;
import '../../core/flags/country.dart';
import '../../core/format/formatters.dart';
import '../../core/probe/live_ping.dart';
import '../../core/routing/net_controller.dart';
import '../../core/routing/net_settings.dart' show RoutingMode;
import '../../core/servers/server_name.dart';
import '../../core/servers/server_repository.dart' show ServerRow;
import '../../core/servers/servers_controller.dart';
import '../../core/servers/usage_view.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../core/tunnel/windows_tunnel_platform.dart';
import '../../core/update/app_updater.dart';
import '../../ui/nox_motion.dart';
import '../../ui/widgets.dart';
import '../config/add_sheet.dart';
import '../home/connect_orb_button.dart';
import '../home/usage_row.dart' show quotaSubscription;
import '../servers/servers_screen.dart';
import '../settings/settings_screen.dart';
import '../shell/shell.dart' show homeTab, serversTab, settingsTab, shellTabProvider, shopTab;
import '../store/shop_tab.dart';

/// Happ-inspired Windows Desktop Split Workspace for NOXVPN:
/// - 244px Frosted Navy Sidebar with brand status, navigation, TUN/Proxy switcher & quick add
/// - Happ-style 2-column Desktop Dashboard: Connect Orb + Live Sparkline Telemetry + Live Server List
/// - Full support for System Proxy (zero-admin) AND Windows Wintun TUN mode with 1-click UAC elevation
class WindowsShell extends ConsumerStatefulWidget {
  const WindowsShell({super.key});

  @override
  ConsumerState<WindowsShell> createState() => _WindowsShellState();
}

class _WindowsShellState extends ConsumerState<WindowsShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(serversProvider.notifier).reload();
      unawaited(
        ref.read(serversProvider.notifier).refreshOnOpen().then((_) {
          final st = ref.read(tunnelProvider).state;
          final sv = ref.read(serversProvider);
          if (st == TunnelState.disconnected && !sv.testing && sv.groupServers.isNotEmpty) {
            unawaited(ref.read(serversProvider.notifier).testGroup());
          }
        }),
      );
      final info = await checkForAppUpdate(ref, manual: false);
      if (mounted && info != null && info.hasUpdate) {
        await showAppUpdateSheet(context, info);
      }
    });
  }

  Future<void> _switchVpnMode(WindowsVpnMode nextMode) async {
    final cur = ref.read(windowsVpnModeProvider);
    if (cur == nextMode) return;
    await ref.read(windowsVpnModeProvider.notifier).setMode(nextMode);
    final status = ref.read(tunnelProvider);
    if (status.state == TunnelState.connected) {
      await ref.read(tunnelProvider.notifier).disconnect();
      await ref.read(tunnelProvider.notifier).connect();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(shellTabProvider);
    final t = context.tokens;
    final fa = context.lang == 'fa';
    final status = ref.watch(tunnelProvider);
    final vpnMode = ref.watch(windowsVpnModeProvider);
    final isAdmin = ref.watch(windowsIsAdminProvider).value ?? false;
    final autoStart = ref.watch(windowsAutoStartProvider).value ?? false;
    final connected = status.shown == TunnelState.connected;
    final connecting = status.shown == TunnelState.connecting;

    final navItems = <(int, IconData, String)>[
      (homeTab, Icons.bolt_rounded, fa ? 'اتصال و سرورها' : 'Dashboard'),
      (serversTab, Icons.dns_rounded, fa ? 'مدیریت اشتراک‌ها' : 'Subscriptions'),
      (shopTab, Icons.shopping_bag_rounded, fa ? 'فروشگاه و تمدید' : 'Store'),
      (settingsTab, Icons.tune_rounded, fa ? 'تنظیمات' : 'Settings'),
    ];

    const pages = <Widget>[
      _HappDesktopHome(),
      ServersScreen(),
      ShopTab(),
      SettingsScreen(),
    ];

    return Scaffold(
      body: ThemedBackground(
        child: Row(
          children: [
            // Sidebar Rail (RTL: right side, LTR: left side)
            Container(
              width: 244,
              decoration: BoxDecoration(
                color: t.base2.withValues(alpha: 0.92),
                border: BorderDirectional(
                  end: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Brand Header + Live Status Dot
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: t.card.withValues(alpha: 0.85),
                      border: Border.all(
                        color: connected
                            ? const Color(0x5510B981)
                            : Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            gradient: LinearGradient(
                              colors: [t.btn1, t.btn2],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: const Icon(Icons.shield_rounded, color: Colors.white, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                BrandConfig.appName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: ThemeTokens.text,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: connected
                                          ? const Color(0xFF34D399)
                                          : connecting
                                          ? const Color(0xFFFBBF24)
                                          : ThemeTokens.muted,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    connected
                                        ? (fa ? 'متصل · ایمن' : 'Connected')
                                        : connecting
                                        ? (fa ? 'در حال اتصال...' : 'Connecting...')
                                        : (fa ? 'آماده اتصال' : 'Disconnected'),
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: connected ? const Color(0xFF6EE7B7) : ThemeTokens.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Navigation Pills
                  for (final item in navItems) ...[
                    _SidebarNavTile(
                      icon: item.$2,
                      label: item.$3,
                      active: tab == item.$1,
                      onTap: () => ref.read(shellTabProvider.notifier).go(item.$1),
                    ),
                    const SizedBox(height: 6),
                  ],

                  const Spacer(),

                  // Quick Add Subscription Button
                  SizedBox(
                    height: 42,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.05),
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => unawaited(showAddSheet(context, ref)),
                      icon: const Icon(Icons.add_link_rounded, size: 18),
                      label: Text(
                        fa ? 'افزودن لینک اشتراک' : 'Add subscription',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Windows TUN Mode Switch (Enable / Disable TUN) + System Proxy Fallback
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: t.card.withValues(alpha: 0.9),
                      border: Border.all(
                        color: vpnMode == WindowsVpnMode.tun
                            ? const Color(0x5510B981)
                            : Colors.white.withValues(alpha: 0.09),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    fa ? 'حالت TUN (تونل کامل)' : 'TUN Mode',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    vpnMode == WindowsVpnMode.tun
                                        ? (fa ? 'فعال · Wintun تمام سیستم' : 'Enabled · Full Wintun')
                                        : (fa ? 'غیرفعال · پروکسی سیستم :20808' : 'Disabled · Proxy :20808'),
                                    style: TextStyle(
                                      color: vpnMode == WindowsVpnMode.tun
                                          ? const Color(0xFF34D399)
                                          : ThemeTokens.muted,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: tabular,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch.adaptive(
                              value: vpnMode == WindowsVpnMode.tun,
                              activeThumbColor: const Color(0xFF34D399),
                              activeTrackColor: const Color(0x4410B981),
                              onChanged: (enabled) => unawaited(
                                _switchVpnMode(enabled ? WindowsVpnMode.tun : WindowsVpnMode.systemProxy),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        NoxSlidingPillSwitch(
                          labels: [fa ? 'پروکسی (TUN خاموش)' : 'Proxy (TUN Off)', fa ? 'TUN فعال' : 'TUN On'],
                          selectedIndex: vpnMode == WindowsVpnMode.tun ? 1 : 0,
                          accentColor: vpnMode == WindowsVpnMode.tun ? const Color(0xFF10B981) : t.a1,
                          haptic: false,
                          onChanged: (idx) =>
                              unawaited(_switchVpnMode(idx == 1 ? WindowsVpnMode.tun : WindowsVpnMode.systemProxy)),
                        ),
                        if (vpnMode == WindowsVpnMode.tun && !isAdmin) ...[
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 34,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0x33F59E0B),
                                foregroundColor: const Color(0xFFFCD34D),
                                elevation: 0,
                                side: const BorderSide(color: Color(0x66F59E0B)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              onPressed: () => unawaited(relaunchWindowsAsAdmin()),
                              icon: const Icon(Icons.admin_panel_settings_rounded, size: 15),
                              label: Text(
                                fa ? 'اجرا با دسترسی مدیر (TUN)' : 'Run as Admin (TUN)',
                                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Divider(height: 1, color: Colors.white.withValues(alpha: 0.08)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                fa ? 'شروع خودکار با ویندوز' : 'Start with Windows',
                                style: const TextStyle(
                                  color: ThemeTokens.muted,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 26,
                              child: Switch.adaptive(
                                value: autoStart,
                                activeThumbColor: t.a1,
                                onChanged: (val) async {
                                  await setWindowsAutoStart(enabled: val);
                                  ref.invalidate(windowsAutoStartProvider);
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Main Workspace Content
            Expanded(
              child: IndexedStack(
                index: tab.clamp(0, pages.length - 1),
                children: pages,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: active ? t.a1.withValues(alpha: 0.16) : Colors.transparent,
            border: Border.all(
              color: active ? t.a1.withValues(alpha: 0.4) : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: active ? t.a1 : ThemeTokens.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    color: active ? Colors.white : ThemeTokens.muted,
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

/// Happ-Style 2-Column Desktop Home:
/// - Side A (350px): Connect Orb + Active Server/Mode + Live Speed Sparklines + Routing Switch + Subscription Quota
/// - Side B (Expanded): Searchable Live Server List with V2Box/Happ Ping All, Refresh & 1-Click Switch
class _HappDesktopHome extends ConsumerStatefulWidget {
  const _HappDesktopHome();

  @override
  ConsumerState<_HappDesktopHome> createState() => _HappDesktopHomeState();
}

class _HappDesktopHomeState extends ConsumerState<_HappDesktopHome> {
  final _search = TextEditingController();
  bool _sortByPing = true;
  bool _hideTimeout = false;
  final List<double> _downSamples = List<double>.filled(16, 0.0, growable: true);
  final List<double> _upSamples = List<double>.filled(16, 0.0, growable: true);
  int _lastDown = -1;
  int _lastUp = -1;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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
    final t = context.tokens;
    final l = context.l10n;
    final lang = context.lang;
    final fa = lang == 'fa';
    final digits = ref.watch(digitsProvider);
    final status = ref.watch(tunnelProvider);
    final servers = ref.watch(serversProvider);
    final net = ref.watch(netSettingsProvider);
    final activePing = ref.watch(activePingProvider);
    final vpnMode = ref.watch(windowsVpnModeProvider);

    final connected = status.shown == TunnelState.connected;
    final live = connected && status.trafficAvailable;
    _recordSpeed(status.downlink, status.uplink, live);

    String rate(int v) => l.cfgPerSecond(formatBytes(v, lang: lang, digits: digits));

    final activeSub = quotaSubscription(servers) ?? servers.groupSubscriptions.firstOrNull;
    final selectedRow = servers.selected ?? servers.liveAuto;

    final query = _search.text.trim().toLowerCase();
    final rows = servers.groupServers.where((r) {
      if (_hideTimeout) {
        final dead = (r.lastDelayMs == -1) || ((r.lastDelayMs == null || r.lastDelayMs! <= 0) && r.lastTcpMs == -1);
        if (dead) return false;
      }
      if (query.isEmpty) return true;
      return r.name.toLowerCase().contains(query) || r.protocol.toLowerCase().contains(query);
    }).toList();

    if (_sortByPing) {
      rows.sort((a, b) {
        int score(ServerRow r) {
          final ms = (r.lastDelayMs != null && r.lastDelayMs! > 0)
              ? r.lastDelayMs!
              : ((r.lastTcpMs != null && r.lastTcpMs! > 0) ? r.lastTcpMs! : 999999);
          return ms;
        }
        return score(a).compareTo(score(b));
      });
    }

    final routingIdx = switch (net.profile.mode) {
      RoutingMode.smart => 0,
      RoutingMode.global => 1,
      RoutingMode.direct => 2,
    };

    return Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Column 1: Connect Orb + Live Speed + Routing + Quota (346px)
          SizedBox(
            width: 346,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Connect Bento Card
                  _DesktopBentoCard(
                    accent: connected ? const Color(0xFF10B981) : t.a1,
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                color: (vpnMode == WindowsVpnMode.tun ? const Color(0xFF10B981) : t.a1)
                                    .withValues(alpha: 0.16),
                                border: Border.all(
                                  color: (vpnMode == WindowsVpnMode.tun ? const Color(0xFF10B981) : t.a1)
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                vpnMode == WindowsVpnMode.tun
                                    ? (fa ? 'حالت TUN (تمام سیستم)' : 'TUN Mode')
                                    : (fa ? 'پروکسی سیستم' : 'System Proxy'),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: vpnMode == WindowsVpnMode.tun ? const Color(0xFF6EE7B7) : t.a1,
                                ),
                              ),
                            ),
                            if (connected && status.ipAfter != null)
                              GestureDetector(
                                onTap: () {
                                  unawaited(Clipboard.setData(ClipboardData(text: status.ipAfter!)));
                                  ScaffoldMessenger.maybeOf(context)
                                    ?..hideCurrentSnackBar()
                                    ..showSnackBar(SnackBar(content: Text(l.cfgCopied)));
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(99),
                                    color: Colors.white.withValues(alpha: 0.06),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                                  ),
                                  child: Text(
                                    status.ipAfter!,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF6EE7B7),
                                      fontFeatures: tabular,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const ConnectOrbButton(size: 148),
                        const SizedBox(height: 14),
                        Text(
                          selectedRow != null
                              ? cleanServerName(selectedRow.name)
                              : (fa ? 'انتخاب خودکار سریع‌ترین سرور' : 'Auto fastest server'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        NoxSlidingPillSwitch(
                          labels: [
                            fa ? 'هوشمند' : 'Smart',
                            fa ? 'جهانی' : 'Global',
                            fa ? 'مستقیم' : 'Direct',
                          ],
                          selectedIndex: routingIdx,
                          accentColor: t.a1,
                          haptic: false,
                          onChanged: (idx) {
                            final mode = idx == 0
                                ? RoutingMode.smart
                                : idx == 1
                                ? RoutingMode.global
                                : RoutingMode.direct;
                            unawaited(
                              ref.read(netSettingsProvider.notifier).updateProfile((p) => p.copyWith(mode: mode)),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Live Telemetry Row (Download + Upload Sparklines + Ping)
                  Row(
                    children: [
                      Expanded(
                        child: _DesktopBentoCard(
                          accent: const Color(0xFF10B981),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fa ? '↓ دانلود' : '↓ Down',
                                style: const TextStyle(fontSize: 10.5, color: Color(0xFF6EE7B7), fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                live ? rate(status.downlink) : rate(0),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  fontFeatures: tabular,
                                ),
                              ),
                              const SizedBox(height: 6),
                              NoxLiveSparkline(
                                samples: List<double>.of(_downSamples),
                                color: const Color(0xFF34D399),
                                height: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DesktopBentoCard(
                          accent: const Color(0xFF38BDF8),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fa ? '↑ آپلود' : '↑ Up',
                                style: const TextStyle(fontSize: 10.5, color: Color(0xFF7DD3FC), fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                live ? rate(status.uplink) : rate(0),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  fontFeatures: tabular,
                                ),
                              ),
                              const SizedBox(height: 6),
                              NoxLiveSparkline(
                                samples: List<double>.of(_upSamples),
                                color: const Color(0xFF38BDF8),
                                height: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Active Subscription Quota Card
                  if (activeSub != null)
                    Builder(
                      builder: (context) {
                        final view = UsageView.of(activeSub, DateTime.now());
                        final used = activeSub.usage.used ?? 0;
                        final total = activeSub.usage.total;
                        final pct = (total != null && total > 0) ? (used / total).clamp(0.0, 1.0) : 0.0;
                        final daysVal = view.days?.value;
                        return _DesktopBentoCard(
                          accent: const Color(0xFFA78BFA),
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      activeSub.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: fa ? 'بروزرسانی اشتراک' : 'Refresh subscription',
                                    icon: servers.updating
                                        ? SizedBox(
                                            width: 15,
                                            height: 15,
                                            child: CircularProgressIndicator(strokeWidth: 2, color: t.a1),
                                          )
                                        : Icon(Icons.sync_rounded, size: 18, color: t.a1),
                                    onPressed: servers.updating
                                        ? null
                                        : () => unawaited(ref.read(serversProvider.notifier).refreshGroup()),
                                  ),
                                ],
                              ),
                              if (total != null && total > 0) ...[
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    value: pct,
                                    minHeight: 6,
                                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      pct > 0.85 ? ThemeTokens.warn : const Color(0xFF38BDF8),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${formatBytes(used, lang: lang, digits: digits)} / ${formatBytes(total, lang: lang, digits: digits)}',
                                      style: const TextStyle(
                                        color: ThemeTokens.muted,
                                        fontSize: 11,
                                        fontFeatures: tabular,
                                      ),
                                    ),
                                    if (daysVal != null)
                                      Text(
                                        fa ? '${localizeDigits('$daysVal', lang, digits)} روز' : '${daysVal}d',
                                        style: const TextStyle(
                                          color: Color(0xFF6EE7B7),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: tabular,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Column 2: Happ-Style Live Interactive Server List (Expanded)
          Expanded(
            child: _DesktopBentoCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Toolbar: Search + Update + Ping All + Sort by Ping
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 240,
                        height: 38,
                        child: TextField(
                          controller: _search,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(fontSize: 12.5, color: Colors.white),
                          decoration: InputDecoration(
                            hintText: fa ? 'جستجوی سرور یا پروتکل...' : 'Search servers...',
                            prefixIcon: const Icon(Icons.search_rounded, size: 17, color: ThemeTokens.muted),
                            isDense: true,
                            filled: true,
                            fillColor: t.base.withValues(alpha: 0.7),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.09)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: t.a1.withValues(alpha: 0.55)),
                            ),
                          ),
                        ),
                      ),
                      _ToolbarChip(
                        icon: Icons.sync_rounded,
                        label: fa ? 'بروزرسانی' : 'Update',
                        busy: servers.updating,
                        onTap: servers.updating
                            ? null
                            : () => unawaited(ref.read(serversProvider.notifier).refreshGroup()),
                      ),
                      _ToolbarChip(
                        icon: Icons.speed_rounded,
                        label: fa ? 'پینگ همه' : 'Ping All',
                        busy: servers.testing || activePing.busy,
                        accent: const Color(0xFF34D399),
                        onTap: servers.testing
                            ? null
                            : () => unawaited(ref.read(serversProvider.notifier).testGroup()),
                      ),
                      _ToolbarChip(
                        icon: Icons.sort_rounded,
                        label: fa ? 'سریع‌ترین‌ها' : 'Sort Ping',
                        active: _sortByPing,
                        onTap: () => setState(() => _sortByPing = !_sortByPing),
                      ),
                      _ToolbarChip(
                        icon: Icons.filter_alt_outlined,
                        label: fa ? 'فقط سالم‌ها' : 'Healthy Only',
                        active: _hideTimeout,
                        accent: const Color(0xFF34D399),
                        onTap: () => setState(() => _hideTimeout = !_hideTimeout),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Server List
                  Expanded(
                    child: rows.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.public_off_rounded, size: 42, color: ThemeTokens.muted.withValues(alpha: 0.5)),
                                const SizedBox(height: 10),
                                Text(
                                  fa ? 'هنوز سروری اضافه نشده است' : 'No servers yet',
                                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  fa
                                      ? 'روی «افزودن لینک اشتراک» بزنید تا کانفیگ‌های شما بارگذاری شوند.'
                                      : 'Click Add subscription to import your servers.',
                                  style: const TextStyle(color: ThemeTokens.muted, fontSize: 12),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: rows.length + (rows.length > 1 && query.isEmpty ? 1 : 0),
                            separatorBuilder: (_, _) => const SizedBox(height: 8),
                            itemBuilder: (context, idx) {
                              final hasAutoRow = rows.length > 1 && query.isEmpty;
                              if (hasAutoRow && idx == 0) {
                                final autoSelected = servers.selectedId == null;
                                return Material(
                                  type: MaterialType.transparency,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () => unawaited(ref.read(serversProvider.notifier).selectServer(null)),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        color: autoSelected
                                            ? t.a1.withValues(alpha: 0.16)
                                            : t.base.withValues(alpha: 0.58),
                                        border: Border.all(
                                          color: autoSelected
                                              ? t.a1.withValues(alpha: 0.58)
                                              : Colors.white.withValues(alpha: 0.08),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 30,
                                            height: 22,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(6),
                                              color: t.a1.withValues(alpha: 0.18),
                                            ),
                                            child: Icon(Icons.auto_awesome_rounded, size: 15, color: t.a1),
                                          ),
                                          const SizedBox(width: 11),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  fa ? 'خودکار (بهترین سرور)' : 'Auto (Best Server)',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12.8,
                                                    fontWeight: autoSelected ? FontWeight.w800 : FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  servers.liveAuto != null
                                                      ? cleanServerName(servers.liveAuto!.name)
                                                      : (fa
                                                            ? 'انتخاب خودکار سریع‌ترین سرور سالم'
                                                            : 'Automatically picks the fastest healthy server'),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(color: ThemeTokens.muted, fontSize: 10),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (autoSelected)
                                            Icon(
                                              Icons.check_circle_rounded,
                                              size: 18,
                                              color: connected ? const Color(0xFF34D399) : t.a1,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }
                              final row = rows[hasAutoRow ? idx - 1 : idx];
                              final selected = servers.selectedId == row.id || (servers.selectedId == null && servers.liveAutoId == row.id);
                              final cc = flagCode(countryFromName(row.name));
                              final ms = (row.lastDelayMs != null && row.lastDelayMs! > 0)
                                  ? row.lastDelayMs
                                  : ((row.lastTcpMs != null && row.lastTcpMs! > 0) ? row.lastTcpMs : null);
                              final failed = (row.lastDelayMs == -1) || (ms == null && row.lastTcpMs == -1);
                              final pingColor = failed
                                  ? ThemeTokens.err
                                  : ms == null
                                  ? ThemeTokens.muted
                                  : switch (pingClassOf(ms)) {
                                      PingClass.good => const Color(0xFF34D399),
                                      PingClass.medium => ThemeTokens.warn,
                                      PingClass.bad => ThemeTokens.err,
                                    };
                              final pingStr = failed
                                  ? 'Timeout'
                                  : ms != null
                                  ? '${localizeDigits('$ms', lang, digits)} ms'
                                  : '—';

                              return Material(
                                type: MaterialType.transparency,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => unawaited(ref.read(serversProvider.notifier).selectServer(row.id)),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      color: selected
                                          ? t.a1.withValues(alpha: 0.14)
                                          : t.base.withValues(alpha: 0.52),
                                      border: Border.all(
                                        color: selected
                                            ? t.a1.withValues(alpha: 0.55)
                                            : Colors.white.withValues(alpha: 0.07),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(6),
                                          child: SizedBox(
                                            width: 30,
                                            height: 22,
                                            child: cc != null
                                                ? SvgPicture.asset('assets/flags/$cc.svg', fit: BoxFit.cover)
                                                : Container(
                                                    color: Colors.white.withValues(alpha: 0.08),
                                                    child: Icon(Icons.public_rounded, size: 14, color: t.a1),
                                                  ),
                                          ),
                                        ),
                                        const SizedBox(width: 11),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                cleanServerName(row.name),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12.8,
                                                  fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                row.protocol.toUpperCase(),
                                                style: const TextStyle(
                                                  color: ThemeTokens.muted,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(99),
                                            color: pingColor.withValues(alpha: 0.14),
                                            border: Border.all(color: pingColor.withValues(alpha: 0.35)),
                                          ),
                                          child: Directionality(
                                            textDirection: TextDirection.ltr,
                                            child: NoxMorphText(
                                              text: pingStr,
                                              style: TextStyle(
                                                color: pingColor,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                fontFeatures: tabular,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopBentoCard extends StatelessWidget {
  const _DesktopBentoCard({required this.child, this.accent, this.padding});

  final Widget child;
  final Color? accent;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(24);
    return Container(
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: accent == null
            ? null
            : LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [Color.alphaBlend(accent!.withValues(alpha: 0.11), t.card), t.card],
              ),
        color: accent == null ? t.card.withValues(alpha: 0.92) : null,
        border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
        boxShadow: const [BoxShadow(color: Color(0x66020614), blurRadius: 22, offset: Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          children: [
            const Positioned(top: 0, left: 0, right: 0, child: NoxSpecularHighlight(opacity: 0.22)),
            Padding(padding: padding ?? const EdgeInsets.all(16), child: child),
          ],
        ),
      ),
    );
  }
}

class _ToolbarChip extends StatelessWidget {
  const _ToolbarChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.busy = false,
    this.active = false,
    this.accent,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool busy;
  final bool active;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final c = accent ?? context.tokens.a1;
    return SizedBox(
      height: 38,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: active ? c : Colors.white,
          backgroundColor: active ? c.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.05),
          side: BorderSide(color: active ? c.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.11)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        onPressed: onTap,
        icon: busy
            ? SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: c))
            : Icon(icon, size: 16, color: accent ?? (active ? c : ThemeTokens.muted)),
        label: Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
