import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fab/fab_logic.dart';
import '../../core/fab/fab_settings.dart';
import '../../core/format/formatters.dart';
import '../../core/probe/live_ping.dart';
import '../../core/probe/probe_controller.dart';
import '../../core/probe/probe_settings.dart' show PingMode;
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart' show digitsProvider, shopEnabledProvider;
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/widgets.dart';
import '../shell/shell.dart' show serversTab, shellTabProvider, shopTab;
import '../subscriptions/subscriptions_screen.dart';

/// Docked 62 dp primary Connect / Disconnect capsule button fixed directly above the bottom
/// navigation bar on Home:
/// - Start side (opposite the power orb): interactive tap-to-ping chip showing live latency
///   with each tap without toggling the VPN.
/// - Center + End side: bold action label + 48 dp frosted power orb.
class PrimaryConnectPill extends ConsumerStatefulWidget {
  const PrimaryConnectPill({super.key});

  @override
  ConsumerState<PrimaryConnectPill> createState() => _PrimaryConnectPillState();
}

class _PrimaryConnectPillState extends ConsumerState<PrimaryConnectPill> {
  int? _pingMs;
  bool _pingBusy = false;
  bool _pingFailed = false;

  Future<void> _runPing() async {
    if (_pingBusy) return;
    final cfg = ref.read(fabSettingsProvider);
    if (cfg.haptic) unawaited(HapticFeedback.selectionClick());
    setState(() {
      _pingBusy = true;
      _pingFailed = false;
    });

    int? ms;
    final status = ref.read(tunnelProvider);
    final probe = ref.read(probeSettingsProvider);
    if (status.state == TunnelState.connected) {
      ms = await ref.read(delayProbeProvider)(probe.delayUrl);
    } else {
      final s = ref.read(serversProvider);
      final target = s.selected ?? s.bestTested ?? s.groupServers.firstOrNull;
      if (target != null) {
        try {
          final repo = ref.read(serverRepositoryProvider);
          final spec = await repo.spec(target.id);
          final tester = ref.read(serverTesterProvider);
          if (probe.pingMode == PingMode.tcp) {
            final t = await tester.tcpPing(spec);
            ms = (t != null && t > 0) ? t : null;
          } else {
            final d = await tester.realDelayOne(spec, delayUrl: probe.delayUrl);
            ms = d > 0 ? d : null;
          }
        } on Object {
          ms = null;
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _pingBusy = false;
      _pingMs = ms;
      _pingFailed = ms == null;
    });
  }

  Future<void> _onConnectTap() async {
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
        if (id != null && mounted) {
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
      if (ok != true || !mounted) return;
    } else if (cfg.haptic) {
      unawaited(HapticFeedback.mediumImpact());
    }
    await ctl.toggle();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TunnelState>(tunnelProvider.select((s) => s.state), (was, now) {
      if (was != now && mounted) {
        setState(() {
          _pingMs = null;
          _pingFailed = false;
        });
      }
    });

    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final status = ref.watch(tunnelProvider);
    final servers = ref.watch(serversProvider);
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

    final shownRow = servers.selected ?? servers.liveAuto;
    final fallbackMs = _pingFailed ? null : (_pingMs ?? shownRow?.lastDelayMs ?? shownRow?.lastTcpMs);
    final validMs = fallbackMs != null && fallbackMs > 0 ? fallbackMs : null;
    final pingLabel = _pingBusy
        ? '…'
        : _pingFailed
        ? '—'
        : validMs != null
        ? l.serversMs(localizeDigits('$validMs', lang, digits))
        : l.fabPing;
    final pingColor = _pingBusy
        ? ThemeTokens.aqua
        : _pingFailed
        ? ThemeTokens.err
        : validMs == null
        ? const Color(0xE6FFFFFF)
        : switch (pingClassOf(validMs)) {
            PingClass.good => ThemeTokens.ok,
            PingClass.medium => ThemeTokens.warn,
            PingClass.bad => ThemeTokens.err,
          };

    final r = BorderRadius.circular(31);
    final gradColors = connected
        ? const [Color(0xFF064E3B), Color(0xFF059669)]
        : connecting
        ? const [Color(0xFF1D4ED8), Color(0xFF0EA5E9)]
        : [t.btn1, t.btn2];
    final borderColor = connected
        ? const Color(0x806EE7A8)
        : connecting
        ? const Color(0x8C7DD3FC)
        : const Color(0x477DD3FC);
    final glowColor = connected ? ThemeTokens.fabOnTop : (connecting ? const Color(0xFF0EA5E9) : t.glow);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: connected ? .34 : .30),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          const BoxShadow(color: Color(0x66020614), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          height: 62,
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: gradColors,
            ),
            border: Border.all(color: borderColor, width: 1.25),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(7, 6, 7, 6),
            child: Row(
              children: [
                // Start side (opposite the power button): interactive tap-to-ping pill
                Semantics(
                  key: const Key('capsule-ping-btn'),
                  button: true,
                  label: l.fabPing,
                  excludeSemantics: true,
                  child: Material(
                    type: MaterialType.transparency,
                    child: Ink(
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        color: const Color(0x22040A18),
                        border: Border.all(
                          color: validMs != null ? pingColor.withValues(alpha: .55) : const Color(0x33FFFFFF),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => unawaited(_runPing()),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 72, maxWidth: 96, minHeight: 48),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_pingBusy)
                                  const SizedBox(
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                else
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: pingColor,
                                      boxShadow: validMs != null
                                          ? [BoxShadow(color: pingColor.withValues(alpha: .75), blurRadius: 6)]
                                          : null,
                                    ),
                                  ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      pingLabel,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 12.5,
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
                ),
                const SizedBox(width: 8),
                // Center + End: primary Connect / Disconnect tap region with 48 dp power orb
                Expanded(
                  child: Semantics(
                    key: const Key('primary-connect-pill'),
                    button: true,
                    label: label,
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => unawaited(_onConnectTap()),
                      child: SizedBox(
                        height: 48,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.1,
                                  color: connected ? Colors.white : t.btx,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: connected ? const Color(0x36FFFFFF) : const Color(0x29FFFFFF),
                                border: Border.all(color: const Color(0x52FFFFFF), width: 1.1),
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
                                        size: 24,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
