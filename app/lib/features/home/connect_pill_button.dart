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

/// Full-width 60 dp Calm-inspired Connect / Disconnect capsule button on Home,
/// styled in NOX Deep Blue -> Sky Blue gradient when idle and emerald glass when connected.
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

    final r = BorderRadius.circular(99);
    return Semantics(
      key: const Key('primary-connect-pill'),
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          height: 60,
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: connected
                ? const LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [Color(0xFF0A2422), Color(0xFF0E3A2F)],
                  )
                : LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [t.btn1, t.btn2],
                  ),
            border: Border.all(
              color: connected ? ThemeTokens.fabOnTop.withValues(alpha: .55) : const Color(0x33FFFFFF),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: (connected ? ThemeTokens.fabOnTop : t.glow).withValues(alpha: .32),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: r,
            onTap: () => unawaited(_onTap(context, ref)),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 24, end: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: connected ? ThemeTokens.ok : t.btx,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: connected ? ThemeTokens.fabOnTop : const Color(0x2EFFFFFF),
                      border: Border.all(color: const Color(0x40FFFFFF)),
                    ),
                    child: Center(
                      child: connecting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                            )
                          : Icon(
                              locked ? Icons.lock_rounded : Icons.power_settings_new_rounded,
                              size: 24,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
