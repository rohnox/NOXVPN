import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/advanced/advanced_settings.dart';
import '../../core/fab/fab_logic.dart';
import '../../core/fab/fab_settings.dart';
import '../../core/format/formatters.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart' show clockProvider, digitsProvider, shopEnabledProvider;
import '../../core/stats/stats_policy.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/nox_motion.dart';
import '../../ui/widgets.dart';
import '../shell/shell.dart' show serversTab, shellTabProvider, shopTab;
import '../subscriptions/subscriptions_screen.dart';
import 'config_box.dart' show LiveDuration, formatDuration;

enum _OrbState { disconnected, connecting, connected, disconnecting, updating, failed, locked }

/// Central 152 dp circular NOX Connect Orb (Violet / Indigo + Emerald palette):
/// - 11 dp metallic / glowing bezel ring with spinning conic gradient during connecting & updating
/// - Concave dark core disk (`#1A163A -> #0D0B1F -> #05050F`) with subtle top-left sheen
/// - Modular center emblem ([_ConnectEmblem], ready to swap for a custom logo later)
/// - Crisp status label + live emerald tabular timer when connected
class ConnectOrbButton extends ConsumerStatefulWidget {
  const ConnectOrbButton({super.key, this.size = 152});

  final double size;

  @override
  ConsumerState<ConnectOrbButton> createState() => _ConnectOrbButtonState();
}

class _ConnectOrbButtonState extends ConsumerState<ConnectOrbButton> with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1450),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final AnimationController _ripple = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 780),
  );

  bool _pressed = false;
  bool _failedFlash = false;
  Timer? _failedTimer;

  @override
  void dispose() {
    _failedTimer?.cancel();
    _spin.dispose();
    _pulse.dispose();
    _ripple.dispose();
    super.dispose();
  }

  void _syncAnimations({required bool spin, required bool pulse}) {
    if (spin && !_spin.isAnimating) {
      unawaited(_spin.repeat());
    } else if (!spin && _spin.isAnimating) {
      _spin.stop();
    }
    if (pulse && !_pulse.isAnimating) {
      unawaited(_pulse.repeat(reverse: true));
    } else if (!pulse && _pulse.isAnimating) {
      _pulse.stop();
    }
  }

  Future<void> _onTap() async {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!still) unawaited(_ripple.forward(from: 0));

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
      if (now == TunnelState.connected && was != TunnelState.connected && mounted) {
        if (ref.read(fabSettingsProvider).haptic) {
          unawaited(HapticFeedback.lightImpact());
        }
      }
      if (now == TunnelState.failed && was != TunnelState.failed && mounted) {
        _failedTimer?.cancel();
        setState(() => _failedFlash = true);
        _failedTimer = Timer(const Duration(seconds: 3), () {
          if (mounted) setState(() => _failedFlash = false);
        });
      }
    });

    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final fa = lang == 'fa';
    final digits = ref.watch(digitsProvider);
    final status = ref.watch(tunnelProvider);
    final servers = ref.watch(serversProvider);
    final foreground = ref.watch(appForegroundProvider);
    final motion = ref.watch(advancedProvider).motion;
    final systemStill = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final locked = fabLocked(servers, DateTime.now());

    final orbState = switch (status.shown) {
      TunnelState.connected => _OrbState.connected,
      TunnelState.connecting => _OrbState.connecting,
      TunnelState.disconnecting => _OrbState.disconnecting,
      TunnelState.failed when _failedFlash => _OrbState.failed,
      _ when servers.updating => _OrbState.updating,
      _ when locked => _OrbState.locked,
      _ => _OrbState.disconnected,
    };

    final canAnimate = foreground && motion != MotionLevel.off && !systemStill;
    _syncAnimations(
      spin: canAnimate && (orbState == _OrbState.connecting || orbState == _OrbState.updating),
      pulse:
          canAnimate &&
          (orbState == _OrbState.connecting ||
              orbState == _OrbState.disconnecting ||
              orbState == _OrbState.updating),
    );

    final statusText = switch (orbState) {
      _OrbState.connected => l.homeConnectedWord,
      _OrbState.connecting => l.homeConnecting,
      _OrbState.disconnecting => l.homeDisconnecting,
      _OrbState.updating => fa ? 'در حال بروزرسانی…' : 'Updating…',
      _OrbState.failed => l.homeFailed,
      _OrbState.locked => fa ? 'نیاز به تمدید' : 'Plan ended',
      _OrbState.disconnected => l.homeDisconnectedWord,
    };

    final semanticsLabel = switch (orbState) {
      _OrbState.connected => l.homeDisconnectLabel,
      _OrbState.connecting => l.homeConnecting,
      _OrbState.disconnecting => l.homeDisconnecting,
      _OrbState.locked => l.fabLabelLocked,
      _ => l.homeConnectLabel,
    };

    final statusColor = switch (orbState) {
      _OrbState.connected => ThemeTokens.text,
      _OrbState.connecting => t.a1,
      _OrbState.updating => t.a2,
      _OrbState.failed => ThemeTokens.err,
      _OrbState.disconnecting => ThemeTokens.muted,
      _ => t.tx2,
    };

    final size = widget.size;
    final bezelThickness = (size * 11 / 152).clamp(9.0, 12.0);
    final innerSize = size - bezelThickness * 2;
    final connected = orbState == _OrbState.connected;

    return Semantics(
      key: const Key('primary-connect-pill'),
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: () => unawaited(_onTap()),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () => unawaited(_onTap()),
        child: AnimatedScale(
          duration: systemStill ? Duration.zero : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          scale: _pressed ? 0.95 : 1.0,
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Expanding theme-accent click ripple
                AnimatedBuilder(
                  animation: _ripple,
                  builder: (context, _) {
                    if (!_ripple.isAnimating) return const SizedBox.shrink();
                    final v = Curves.easeOutCubic.transform(_ripple.value);
                    return Transform.scale(
                      scale: 0.96 + v * 0.44,
                      child: Opacity(
                        opacity: (1 - v) * 0.85,
                        child: Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: t.a2.withValues(alpha: .72), width: 2),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                // Outer 11 dp metallic / glowing bezel ring + optional conic spinner
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_spin, _pulse]),
                    builder: (context, _) {
                      final pulseT = _pulse.isAnimating ? _pulse.value : 0.45;
                      final shadows = _bezelShadows(orbState, pulseT, t);
                      final showSpinner = orbState == _OrbState.connecting || orbState == _OrbState.updating;
                      return Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: _bezelGradient(orbState, t),
                          boxShadow: shadows,
                          border: Border.all(
                            color: connected
                                ? t.a1.withValues(alpha: .55)
                                : orbState == _OrbState.failed
                                ? const Color(0x99E8935A)
                                : t.line2,
                            width: 1.2,
                          ),
                        ),
                        child: ClipOval(
                          child: showSpinner
                              ? Transform.rotate(
                                  angle: _spin.value * math.pi * 2,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: SweepGradient(
                                        colors: orbState == _OrbState.updating
                                            ? [t.a2, t.btn1, t.a1, t.a3, t.a2]
                                            : [t.btn2, t.btn1, t.a2, const Color(0xFF10B981), t.btn2],
                                        stops: const [0.0, 0.28, 0.55, 0.80, 1.0],
                                      ),
                                    ),
                                  ),
                                )
                              : const SizedBox.expand(),
                        ),
                      );
                    },
                  ),
                ),
                // Concave dark inner disk (130 x 130 dp at default 152 dp size)
                Container(
                  width: innerSize,
                  height: innerSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.24, -0.44),
                      radius: 0.92,
                      colors: [
                        Color.lerp(t.base2, t.a3, 0.26)!,
                        t.base2,
                        t.base,
                      ],
                      stops: const [0.0, 0.58, 1.0],
                    ),
                    border: Border.all(color: const Color(0xB3000000), width: 1),
                    boxShadow: const [
                      BoxShadow(color: Color(0xB3000000), blurRadius: 8, spreadRadius: -2),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Top-left subtle specular highlight
                      const Positioned.fill(
                        child: Padding(
                          padding: EdgeInsets.all(2),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0x1AFFFFFF), Colors.transparent],
                                stops: [0.0, 0.45],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Center emblem + status word + live emerald timer when connected
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedBuilder(
                              animation: _pulse,
                              builder: (context, child) {
                                final op = _pulse.isAnimating ? 0.55 + 0.45 * (1 - _pulse.value) : 1.0;
                                return Opacity(opacity: orbState == _OrbState.locked ? 0.55 : op, child: child);
                              },
                              child: _ConnectEmblem(locked: orbState == _OrbState.locked),
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: NoxMorphText(
                                text: statusText,
                                style: TextStyle(
                                  fontSize: connected ? 14 : 12.5,
                                  height: 1.15,
                                  fontWeight: connected ? FontWeight.w800 : FontWeight.w700,
                                  color: statusColor,
                                ),
                              ),
                            ),
                            AnimatedSize(
                              duration: systemStill ? Duration.zero : const Duration(milliseconds: 260),
                              curve: Curves.easeOutCubic,
                              child: connected
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: DefaultTextStyle.merge(
                                          style: const TextStyle(
                                            color: Color(0xFF34D399),
                                            fontSize: 10.5,
                                            height: 1.15,
                                            fontWeight: FontWeight.w600,
                                            fontFeatures: tabular,
                                          ),
                                          child: LiveDuration(
                                            since: status.connectedAt,
                                            now: ref.watch(clockProvider),
                                            format: (d) => localizeDigits(formatDuration(d), lang, digits),
                                            placeholder: localizeDigits('00:00:00', lang, digits),
                                          ),
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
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
    );
  }

  LinearGradient _bezelGradient(_OrbState state, ThemeTokens t) => switch (state) {
    _OrbState.connected => LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [t.a2, t.btn1, t.btn2],
      stops: const [0.0, 0.55, 1.0],
    ),
    _OrbState.disconnecting => LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [t.btn1, t.a3, t.base2],
      stops: const [0.0, 0.60, 1.0],
    ),
    _OrbState.failed => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFE8935A), Color(0xFFB45309), Color(0xFF451A03)],
      stops: [0.0, 0.55, 1.0],
    ),
    _ => LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(t.base2, t.a3, 0.48)!,
        Color.lerp(t.base, t.base2, 0.72)!,
        t.base,
      ],
      stops: const [0.0, 0.48, 1.0],
    ),
  };

  List<BoxShadow> _bezelShadows(_OrbState state, double pulseT, ThemeTokens t) => switch (state) {
    _OrbState.connected => [
      BoxShadow(color: t.glow.withValues(alpha: .58), blurRadius: 28, spreadRadius: 5),
      const BoxShadow(color: Color(0x3D10B981), blurRadius: 54, spreadRadius: 10),
    ],
    _OrbState.connecting => [
      BoxShadow(
        color: Color.lerp(t.glow2, t.glow, pulseT)!,
        blurRadius: 22 + 14 * pulseT,
        spreadRadius: 4 + 5 * pulseT,
      ),
      BoxShadow(
        color: Color.lerp(t.glow2, const Color(0x4210B981), pulseT)!,
        blurRadius: 46 + 20 * pulseT,
        spreadRadius: 8 + 6 * pulseT,
      ),
    ],
    _OrbState.updating => [
      BoxShadow(color: t.glow.withValues(alpha: .52), blurRadius: 28, spreadRadius: 5),
      BoxShadow(color: t.glow2, blurRadius: 52, spreadRadius: 9),
    ],
    _OrbState.disconnecting => [
      BoxShadow(
        color: t.a2.withValues(alpha: 0.15 + 0.30 * (1 - pulseT)),
        blurRadius: 12 + 12 * (1 - pulseT),
        spreadRadius: 2 + 2 * (1 - pulseT),
      ),
    ],
    _OrbState.failed => const [
      BoxShadow(color: Color(0x80E8935A), blurRadius: 26, spreadRadius: 4),
    ],
    _ => [
      const BoxShadow(color: Color(0xEB000000), blurRadius: 36, offset: Offset(0, 16)),
      BoxShadow(color: t.glow2, blurRadius: 24, spreadRadius: 1),
    ],
  };
}

/// Modular center emblem inside the connect orb — currently renders the crisp white upward
/// chevron from the NOX prototype, ready to swap for a custom logo asset later in one place.
class _ConnectEmblem extends StatelessWidget {
  const _ConnectEmblem({required this.locked});

  final bool locked;

  @override
  Widget build(BuildContext context) {
    if (locked) {
      return const Icon(Icons.lock_outline_rounded, size: 28, color: Color(0xFFE2E8F0));
    }
    return CustomPaint(size: const Size(30, 24), painter: _ChevronPainter());
  }
}

class _ChevronPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.82)
      ..lineTo(size.width * 0.50, size.height * 0.18)
      ..lineTo(size.width * 0.82, size.height * 0.82);

    // Subtle white glow behind the chevron
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0x59FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFCBD5E1)],
        ).createShader(Offset.zero & size)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
