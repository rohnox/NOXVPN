import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fab/fab_logic.dart';
import '../../core/fab/fab_settings.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart' show shopEnabledProvider;
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/widgets.dart';
import '../shell/shell.dart' show serversTab, shellTabProvider, shopTab;
import '../subscriptions/subscriptions_screen.dart';

/// Docked 62 dp primary Connect / Disconnect capsule button fixed directly above the bottom
/// navigation bar on Home. Styled in NOX Deep Blue -> Luminous Sky Blue gradient when idle,
/// rich Emerald glass when connected, and luminous sky shimmer while connecting.
class PrimaryConnectPill extends ConsumerWidget {
  const PrimaryConnectPill({super.key});

  Future<void> _onTap(BuildContext context, WidgetRef ref) async {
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
    final status = ref.watch(tunnelProvider);
    final locked = ref.watch(serversProvider.select((s) => fabLocked(s, DateTime.now())));
    final connected = status.shown == TunnelState.connected;
    final connecting = status.shown == TunnelState.connecting || status.shown == TunnelState.disconnecting;

    final label = connected
        ? l.homeDisconnectLabel
        : connecting
        ? l.homeConnecting
        : locked
        ? l.fabLabelLocked
        : l.homeConnectLabel;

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

    return Semantics(
      key: const Key('primary-connect-pill'),
      button: true,
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          boxShadow: [
            BoxShadow(color: glowColor.withValues(alpha: connected ? .34 : .30), blurRadius: 24, offset: const Offset(0, 8)),
            const BoxShadow(color: Color(0x66020614), blurRadius: 16, offset: const Offset(0, 6)),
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
            child: InkWell(
              borderRadius: r,
              onTap: () => unawaited(_onTap(context, ref)),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 8, 6),
                child: Row(
                  children: [
                    // Start: subtle status indicator disc balancing the end power orb
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0x16FFFFFF),
                        border: Border.all(color: const Color(0x24FFFFFF)),
                      ),
                      child: Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: connected
                                ? const Color(0xFF6EE7A8)
                                : connecting
                                ? ThemeTokens.aqua
                                : const Color(0xCCFFFFFF),
                            boxShadow: [
                              BoxShadow(
                                color: (connected ? const Color(0xFF6EE7A8) : ThemeTokens.aqua).withValues(alpha: .75),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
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
                    const SizedBox(width: 10),
                    // End: 48 dp luminous frosted power orb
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
      ),
    );
  }
}
