import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fab/fab_logic.dart';
import '../../core/fab/fab_settings.dart';
import '../../core/format/formatters.dart';
import '../../core/probe/live_ping.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart' show digitsProvider, shopEnabledProvider;
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/widgets.dart';
import '../shell/shell.dart' show serversTab, shellTabProvider, shopTab;
import '../subscriptions/subscriptions_screen.dart';

/// Refined NOX Glass Control Dock fixed directly above the bottom navigation bar on Home:
/// - Outer frosted midnight-navy glass housing (70 dp tall, 24 dp radius)
/// - Start module: dedicated glass Ping tile that measures latency on tap and syncs immediately
///   with the config hero card (never toggles the VPN)
/// - Main module: luminous gradient Connect / Disconnect action bar with crisp status subtitle
///   and an elevated circular power orb on the end edge
class PrimaryConnectPill extends ConsumerWidget {
  const PrimaryConnectPill({super.key});

  Future<void> _onPingTap(WidgetRef ref) async {
    if (ref.read(fabSettingsProvider).haptic) unawaited(HapticFeedback.selectionClick());
    await ref.read(activePingProvider.notifier).measure();
  }

  Future<void> _onConnectTap(BuildContext context, WidgetRef ref) async {
    final cfg = ref.read(fabSettingsProvider);
    final s = ref.read(serversProvider);
    final status = ref.read(tunnelProvider);
    final ctl = ref.read(tunnelProvider.notifier);
    final up = status.state == TunnelState.connected;
    final busy = status.state == TunnelState.connecting || status.state == TunnelState.disconnecting;

    if (!up && !busy) {
      if (fabLocked(s, DateTime.now())) {
        if (ref.read(shopEnabledProvider)) {
          ref.read(shellTabProvider.notifier).go(shopTab);
          return;
        }
        final id = fabLockedSubscriptionId(s, DateTime.now());
        if (id != null && context.mounted) {
          await Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => SubscriptionDetailScreen(subscriptionId: id)));
        }
        return;
      }
      if (s.groupServers.isEmpty) {
        ref.read(shellTabProvider.notifier).go(serversTab);
        ScaffoldMessenger.maybeOf(context)
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(context.l10n.fabNoServerHint)));
        return;
      }
      if (cfg.haptic) unawaited(HapticFeedback.mediumImpact());
    } else if (up && cfg.confirmDisconnect) {
      final l = context.l10n;
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(l.fabConfirmDisconnectQ),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.commonCancel)),
            TextButton(onPressed: () => Navigator.of(c).pop(true), child: Text(l.homeDisconnectLabel)),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
    } else if (cfg.haptic) {
      unawaited(HapticFeedback.mediumImpact());
    }
    await ctl.toggle();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final fa = lang == 'fa';
    final digits = ref.watch(digitsProvider);
    final status = ref.watch(tunnelProvider);
    final servers = ref.watch(serversProvider);
    final activePing = ref.watch(activePingProvider);
    final locked = fabLocked(servers, DateTime.now());
    final connected = status.shown == TunnelState.connected;
    final connecting = status.shown == TunnelState.connecting || status.shown == TunnelState.disconnecting;

    final label = connected
        ? l.homeDisconnectLabel
        : connecting
        ? l.homeConnecting
        : locked
        ? l.fabLabelLocked
        : l.homeConnectLabel;

    final subLabel = connected
        ? (fa ? 'متصل و ایمن' : 'Protected & active')
        : connecting
        ? (fa ? 'در حال برقراری تونل…' : 'Establishing tunnel…')
        : locked
        ? (fa ? 'تمدید اشتراک' : 'Renew plan')
        : (fa ? 'برای اتصال ضربه بزنید' : 'Tap to connect');

    final shownRow = servers.selected ?? servers.liveAuto;
    final rowMs = (shownRow?.lastDelayMs != null && shownRow!.lastDelayMs! > 0)
        ? shownRow.lastDelayMs
        : ((shownRow?.lastTcpMs != null && shownRow!.lastTcpMs! > 0) ? shownRow.lastTcpMs : null);
    final validMs = activePing.failed ? null : (activePing.validMs ?? rowMs);
    final pingValue = activePing.failed
        ? '—'
        : validMs != null
        ? l.serversMs(localizeDigits('$validMs', lang, digits))
        : (fa ? 'تست' : 'Test');
    final pingColor = activePing.busy
        ? ThemeTokens.aqua
        : activePing.failed
        ? ThemeTokens.err
        : validMs == null
        ? const Color(0xFFE2E8F0)
        : switch (pingClassOf(validMs)) {
            PingClass.good => ThemeTokens.ok,
            PingClass.medium => ThemeTokens.warn,
            PingClass.bad => ThemeTokens.err,
          };

    final dockRadius = BorderRadius.circular(24);
    final tileRadius = BorderRadius.circular(18);

    final btnColors = connected
        ? const [Color(0xFF047857), Color(0xFF059669), Color(0xFF10B981)]
        : connecting
        ? const [Color(0xFF1D4ED8), Color(0xFF0284C7), Color(0xFF38BDF8)]
        : [t.btn1, Color.lerp(t.btn1, t.btn2, 0.55) ?? t.btn2, t.btn2];
    final glowColor = connected ? const Color(0xFF10B981) : (connecting ? const Color(0xFF38BDF8) : t.glow);
    final dockBorderColor = connected
        ? const Color(0x5934D399)
        : connecting
        ? const Color(0x6638BDF8)
        : t.line2.withValues(alpha: .72);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: dockRadius,
        color: Color.alphaBlend(t.card.withValues(alpha: .88), const Color(0xF0070E20)),
        border: Border.all(color: dockBorderColor, width: 1.15),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: connected ? .22 : .18),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          const BoxShadow(color: Color(0x73020614), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              // Start module (opposite the power orb): dedicated frosted glass Ping tile
              Semantics(
                key: const Key('capsule-ping-btn'),
                button: true,
                label: l.fabPing,
                excludeSemantics: true,
                child: Material(
                  type: MaterialType.transparency,
                  child: Ink(
                    width: 86,
                    height: 58,
                    decoration: BoxDecoration(
                      borderRadius: tileRadius,
                      color: validMs != null
                          ? Color.alphaBlend(pingColor.withValues(alpha: .11), const Color(0xFF0D1A34))
                          : activePing.failed
                          ? Color.alphaBlend(ThemeTokens.err.withValues(alpha: .12), const Color(0xFF0D1A34))
                          : const Color(0xFF0D1A34),
                      border: Border.all(
                        color: activePing.busy
                            ? ThemeTokens.aqua.withValues(alpha: .65)
                            : activePing.failed
                            ? ThemeTokens.err.withValues(alpha: .55)
                            : validMs != null
                            ? pingColor.withValues(alpha: .48)
                            : t.line2.withValues(alpha: .55),
                      ),
                    ),
                    child: InkWell(
                      borderRadius: tileRadius,
                      onTap: () => unawaited(_onPingTap(ref)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: pingColor,
                                    boxShadow: validMs != null || activePing.busy
                                        ? [BoxShadow(color: pingColor.withValues(alpha: .8), blurRadius: 6)]
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      l.fabPing,
                                      maxLines: 1,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        height: 1.1,
                                        fontWeight: FontWeight.w600,
                                        color: ThemeTokens.muted,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            if (activePing.busy)
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2, color: ThemeTokens.aqua),
                              )
                            else
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    pingValue,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      height: 1.1,
                                      fontWeight: FontWeight.w800,
                                      color: pingColor,
                                      fontFeatures: tabular,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Main module: luminous gradient Connect / Disconnect action bar + elevated power orb
              Expanded(
                child: Semantics(
                  key: const Key('primary-connect-pill'),
                  button: true,
                  label: label,
                  excludeSemantics: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: tileRadius,
                      boxShadow: [
                        BoxShadow(
                          color: glowColor.withValues(alpha: connected ? .34 : .28),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: Ink(
                        height: 58,
                        decoration: BoxDecoration(
                          borderRadius: tileRadius,
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                            colors: btnColors,
                          ),
                          border: Border.all(
                            color: connected
                                ? const Color(0x806EE7A8)
                                : connecting
                                ? const Color(0x8C7DD3FC)
                                : const Color(0x4DFFFFFF),
                            width: 1.1,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: tileRadius,
                          onTap: () => unawaited(_onConnectTap(context, ref)),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 7, 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Flexible(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: AlignmentDirectional.centerStart,
                                          child: Text(
                                            label,
                                            maxLines: 1,
                                            style: TextStyle(
                                              fontSize: 15.5,
                                              height: 1.15,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.1,
                                              color: connected ? Colors.white : t.btx,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Flexible(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: AlignmentDirectional.centerStart,
                                          child: Text(
                                            subLabel,
                                            maxLines: 1,
                                            style: TextStyle(
                                              fontSize: 11,
                                              height: 1.15,
                                              fontWeight: FontWeight.w500,
                                              color: (connected ? Colors.white : t.btx).withValues(alpha: .78),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.white.withValues(alpha: connected ? .34 : .28),
                                        Colors.white.withValues(alpha: connected ? .14 : .10),
                                      ],
                                    ),
                                    border: Border.all(color: const Color(0x66FFFFFF), width: 1.15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: .18),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: connecting
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(strokeWidth: 2.3, color: Colors.white),
                                          )
                                        : Icon(
                                            locked ? Icons.lock_outline_rounded : Icons.power_settings_new_rounded,
                                            size: 23,
                                            color: connected ? Colors.white : t.btx,
                                          ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
