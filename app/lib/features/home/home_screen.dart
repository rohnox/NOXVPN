import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fab/fab_settings.dart';
import '../../core/format/formatters.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/widgets.dart';
import '../config/add_sheet.dart';
import '../settings/logs_screen.dart';
import '../shell/shell.dart' show serversTab, shellTabProvider, shopTab;
import 'announcement_banner.dart';
import 'connect_pill_button.dart';
import 'connection_hero_card.dart';
import 'data_ring_card.dart';
import 'usage_row.dart' show quotaSubscription;

const _homeMaxWidth = 440.0;
const _floatingZoneHeight = 116.0;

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

/// NOX Home screen in Deep Blue Dark Glass:
/// 1. Announcement banner (when active subscription has one)
/// 2. Plan header row (name + last updated + circular refresh & add buttons)
/// 3. Connection hero card (252 dp real blurred flag + scrim + live status/timer/city/IP + 3-col telemetry)
/// 4. Data ring gauge card (96 dp circular remaining-share ring + remaining GB + progress + expiry chip)
/// 5. Primary 62 dp connect/disconnect capsule pill pinned directly above the bottom menu
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final status = ref.watch(tunnelProvider);
    final servers = ref.watch(serversProvider);
    final fab = ref.watch(fabSettingsProvider);
    final hasServers = servers.groupServers.isNotEmpty;
    final hasSub = (quotaSubscription(servers) ?? servers.groupSubscriptions.firstOrNull) != null;
    final shown = status.shown;
    final error = tunnelErrorText(
      l,
      status.error,
      tried: localizeDigits('${status.triedCount ?? 0}', context.lang, ref.watch(digitsProvider)),
    );
    final announce = servers.groupSubscriptions.where((s) => (s.announce ?? '').isNotEmpty).firstOrNull;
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
      children: [
        if (error != null) ...[const SizedBox(height: 12), _ErrorBox(text: error, detail: status.errorDetail)],
        if (status.fallbackFrom != null && shown == TunnelState.connected) ...[
          const SizedBox(height: 12),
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

    return LayoutBuilder(
      builder: (context, c) {
        final landscape = c.maxWidth > c.maxHeight && c.maxHeight < 520;
        if (landscape) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 2 * _homeMaxWidth),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 10, 20, menu + 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (announce != null) ...[
                      AnnouncementBanner(text: announce.announce!, url: announce.announceUrl),
                      const SizedBox(height: 12),
                    ],
                    _PlanHeaderRow(onAdd: openAdd),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: hasServers
                              ? const _ZoneReporter(child: ConnectionHeroCard())
                              : _EmptyCard(onAdd: openAdd),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (hasSub) ...[DataRingCard(onAdd: openAdd), const SizedBox(height: 12)],
                              if (!fab.useFloating) const PrimaryConnectPill(),
                              extras,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(18, 10, 18, fab.useFloating ? menu + 18 : 12),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (announce != null) ...[
                          AnnouncementBanner(text: announce.announce!, url: announce.announceUrl),
                          const SizedBox(height: 12),
                        ],
                        _PlanHeaderRow(onAdd: openAdd),
                        const SizedBox(height: 12),
                        if (hasServers)
                          const _ZoneReporter(child: ConnectionHeroCard())
                        else
                          _ZoneReporter(child: _EmptyCard(onAdd: openAdd)),
                        if (hasSub) ...[const SizedBox(height: 12), DataRingCard(onAdd: openAdd)],
                        extras,
                        if (fab.useFloating) const SizedBox(height: _floatingZoneHeight),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (!fab.useFloating)
              Padding(
                padding: EdgeInsets.fromLTRB(18, 6, 18, menu + 10),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: const PrimaryConnectPill(),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Plan title + last updated subtitle on start, refresh + add circular buttons on end.
class _PlanHeaderRow extends ConsumerWidget {
  const _PlanHeaderRow({required this.onAdd});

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

    final planTitle = sub?.name ?? (fa ? 'اشتراک اصلی' : 'Main plan');
    final subtitle = sub != null
        ? _relativeUpdate(sub.lastSuccessAt, lang, digits)
        : localizeDigits(
            fa ? '${s.allServers.length} سرور آماده' : '${s.allServers.length} configs ready',
            lang,
            digits,
          );

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                planTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: ThemeTokens.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (s.subscriptions.isNotEmpty) ...[
          _CircleAction(
            icon: Icons.sync_rounded,
            tooltip: l.homeRefreshSub,
            busy: s.updating,
            onTap: s.updating ? null : () => unawaited(ref.read(serversProvider.notifier).refreshGroup()),
          ),
          const SizedBox(width: 8),
        ],
        _CircleAction(icon: Icons.add_rounded, tooltip: l.subsAdd, primary: true, onTap: onAdd),
      ],
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.icon, required this.tooltip, this.primary = false, this.busy = false, this.onTap});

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
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: t.tx),
                      )
                    : Icon(icon, size: 22, color: primary ? t.btx : t.tx2),
              ),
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
        color: const Color(0x29AE4F41),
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
    return AppCard(
      highlighted: true,
      onTap: () => ref.read(shellTabProvider.notifier).go(serversTab),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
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
                    Text(l.cfgChooseServer, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                    const SizedBox(height: 2),
                    Text(l.cfgChooseServerBody, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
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
