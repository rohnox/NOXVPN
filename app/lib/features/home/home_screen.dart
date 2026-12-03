import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/advanced/advanced_settings.dart';
import '../../core/fab/fab_settings.dart' show homeZoneProvider;
import '../../core/format/formatters.dart';
import '../../core/globe/globe_data.dart';
import '../../core/globe/globe_target.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/widgets.dart';
import '../config/add_sheet.dart';
import '../globe/globe.dart';
import '../settings/logs_screen.dart';
import '../shell/shell.dart' show serversTab, shellTabProvider, shopTab;
import 'announcement_banner.dart';
import 'config_box.dart';
import 'home_sizing.dart';
import 'usage_row.dart';

/// The status word of the connection details page. Only plain connection states; nothing about
/// being "protected" (revision 5).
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

/// Home, top to bottom: the announcement banner (only when the subscription has one), the usage pill,
/// the globe (the hero), the config box (supporting information) and, under it, the free zone of the
/// floating connect button. There is no status headline and no connect control here: the floating button
/// (in the shell) is the only way to connect. The sizes come from [homeSizing] (a pure function with unit
/// tests): globe about 250 - 270 dp and box about 165 - 180 dp at 360 x 780; the page scrolls only when
/// even the tight sizes do not fit. On tablets the column is capped at 440 dp and centred; on a phone in
/// landscape there are two columns.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// The banner's measured height (0 without a banner), updated while it animates in / out.
  double _bannerH = 0;

  /// The usage pill's measured height (it grows with big text).
  double _usageH = homeUsageHeight;

  void _setUsageH(double h) {
    if ((h - _usageH).abs() < .5) return;
    setState(() => _usageH = h);
  }

  void _setBannerH(double h) {
    if ((h - _bannerH).abs() < .5) return;
    setState(() => _bannerH = h);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = ref.watch(tunnelProvider);
    final servers = ref.watch(serversProvider);
    final hasServers = servers.groupServers.isNotEmpty;
    final shown = status.shown;
    final error = tunnelErrorText(
      l,
      status.error,
      tried: localizeDigits('${status.triedCount ?? 0}', context.lang, ref.watch(digitsProvider)),
    );
    // only a real announcement of the subscription: nothing is invented when there is none
    final announce = servers.groupSubscriptions.where((s) => (s.announce ?? '').isNotEmpty).firstOrNull;
    final globeTargetCountry = globeTarget(
      state: shown,
      verified: status.verified,
      exitCountry: status.countryAfter,
      serverName: (servers.selected ?? servers.liveAuto)?.name,
    );
    void openAdd() => unawaited(showAddSheet(context, ref));
    // the floating menu's height (the shell passes it down as bottom padding)
    final menu = MediaQuery.paddingOf(context).bottom;
    final fontScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3);

    // An update removed the chosen server: tell the user which one was picked instead (once).
    ref.listen<String?>(serversProvider.select((s) => s.selectionNotice), (_, name) {
      if (name == null) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.serverReplacedNotice(name))));
      ref.read(serversProvider.notifier).clearSelectionNotice();
    });

    final banner = _SizeReporter(
      onHeight: _setBannerH,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: announce == null
            ? const SizedBox(width: double.infinity)
            : AnnouncementBanner(text: announce.announce!, url: announce.announceUrl),
      ),
    );

    Widget globeWidget(double size) => SizedBox(
      height: size,
      child: IgnorePointer(
        child: RepaintBoundary(
          child: ExcludeSemantics(
            child: Globe(
              key: const Key('home-globe'),
              phase: switch (shown) {
                TunnelState.connecting => GlobePhase.connecting,
                TunnelState.connected => GlobePhase.connected,
                TunnelState.disconnecting => GlobePhase.disconnecting,
                _ => GlobePhase.idle,
              },
              originCountry: ref.watch(globeOriginProvider),
              targetCountry: globeTargetCountry,
              animate: decorativeMotionOn(ref, context),
            ),
          ),
        ),
      ),
    );

    Widget extras() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[const SizedBox(height: 10), _ErrorBox(text: error, detail: status.errorDetail)],
        if (status.fallbackFrom != null && shown == TunnelState.connected) ...[
          const SizedBox(height: 10),
          AppCard(
            child: Row(
              children: [
                Icon(Icons.alt_route_rounded, color: context.tokens.tx),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.homeFallback(status.fallbackFrom!, status.profileName ?? ''),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );

    Widget boxWidget(double? height) => _ZoneReporter(
      child: hasServers ? ConfigBox(height: height) : _EmptyCard(onAdd: openAdd),
    );

    return LayoutBuilder(
      builder: (context, c) {
        const top = 6.0;
        final avail = c.maxHeight - menu - top;
        final landscape = c.maxWidth > c.maxHeight && c.maxHeight < 520;

        if (landscape) {
          // two columns: the globe and the button zone on one side; banner, usage pill and config box on the other
          final colW = (math.min(c.maxWidth, 2 * homeMaxContentWidth) - 54) / 2;
          final s = homeSizing(availableHeight: avail, bannerHeight: 0, contentWidth: colW, fontScale: fontScale);
          // the globe takes the whole left column; the floating button rests on its left margin
          final globeSize = avail.clamp(120.0, math.min(300.0, colW)).toDouble();
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 2 * homeMaxContentWidth),
              child: Padding(
                padding: EdgeInsets.fromLTRB(18, top, 18, menu),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Column(children: [globeWidget(globeSize)])),
                    const SizedBox(width: 18),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            banner,
                            const SizedBox(height: homeGap),
                            const UsageRow(),
                            const SizedBox(height: homeGap),
                            boxWidget(s.box),
                            extras(),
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

        final contentW = math.min(c.maxWidth, homeMaxContentWidth) - 36;
        final s = homeSizing(
          availableHeight: avail,
          bannerHeight: _bannerH,
          contentWidth: contentW,
          usageHeight: _usageH,
          fontScale: fontScale,
        );
        final column = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            banner,
            SizedBox(height: s.gap),
            _SizeReporter(onHeight: _setUsageH, child: const UsageRow()),
            SizedBox(height: s.gap),
            globeWidget(s.globe),
            SizedBox(height: s.gap),
            boxWidget(s.box),
            extras(),
            SizedBox(height: s.gap),
            // the free zone for the floating button: button + 6 dp gap + Ping pill + 10 dp
            const SizedBox(height: homeButtonZone),
          ],
        );
        return SingleChildScrollView(
          physics: s.scrolls ? null : const NeverScrollableScrollPhysics(),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: homeMaxContentWidth, minHeight: avail + top),
              child: Padding(padding: EdgeInsets.fromLTRB(18, top, 18, menu), child: column),
            ),
          ),
        );
      },
    );
  }
}

/// Reports its child's height after every layout (banner height for the sizing function).
class _SizeReporter extends StatefulWidget {
  const _SizeReporter({required this.onHeight, required this.child});

  final ValueChanged<double> onHeight;
  final Widget child;

  @override
  State<_SizeReporter> createState() => _SizeReporterState();
}

class _SizeReporterState extends State<_SizeReporter> {
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject();
      if (box is RenderBox && box.hasSize) widget.onHeight(box.size.height);
    });
    return widget.child;
  }
}

/// Tells the floating button where the config box ends, so its default place is centred in the free
/// zone between the box and the bottom menu.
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
        color: const Color(0x29AE4F41),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x8CAE4F41)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: const TextStyle(color: ThemeTokens.err, fontSize: 13)),
          // what the core itself said: one screenshot is enough to find the cause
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
    return AppCard(
      highlighted: true,
      onTap: () => ref.read(shellTabProvider.notifier).go(serversTab),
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
                  color: t.a2.withValues(alpha: .16),
                  border: Border.all(color: t.line2),
                ),
                child: Icon(Icons.public_rounded, color: t.tx, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.cfgChooseServer, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(l.cfgChooseServerBody, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
