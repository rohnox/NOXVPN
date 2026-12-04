import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart' show VelocityTracker;
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/advanced/advanced_settings.dart';
import '../../core/fab/fab_logic.dart';
import '../../core/fab/fab_settings.dart';
import '../../core/format/formatters.dart';
import '../../core/probe/live_ping.dart';
import '../../core/probe/probe_controller.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../core/stats/stats_policy.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/widgets.dart';
import '../home/home_screen.dart' show tunnelErrorText;

/// What the button looks like (see the revision 5 patch, step 3).
enum FabLook { off, connecting, on, failed, locked }

/// How the button looks for a connection state: [failedFlash] is true during the short moment after a
/// failure, [locked] when the subscription has run out (only while not connected / connecting).
FabLook fabLookFor(TunnelState shown, {required bool failedFlash, required bool locked}) => switch (shown) {
  TunnelState.connected => FabLook.on,
  TunnelState.connecting || TunnelState.disconnecting => FabLook.connecting,
  TunnelState.failed when failedFlash => FabLook.failed,
  _ => locked ? FabLook.locked : FabLook.off,
};

/// The one main connect control of the app: a floating, draggable glass-free power button that
/// lives in the shell above every tab. Tap = connect / disconnect (a touch that moves less than
/// 6 dp is a tap), drag = move, release = spring to the nearest left / right edge.
class FloatingConnectButton extends ConsumerStatefulWidget {
  const FloatingConnectButton({
    super.key,
    required this.area,
    required this.onNeedServer,
    required this.onLocked,
    this.centerDefault = true,
  });

  /// The room the button may move in (inside the safe area, above the bottom menu).
  final Rect area;

  /// Tapped while there is no server at all: the shell opens the Servers tab with a hint.
  final VoidCallback onNeedServer;

  /// Tapped while the subscription has run out: the shell opens the usage details or the shop page.
  final VoidCallback onLocked;

  /// True on Home: the unplaced default rests centred under the config box. On scrolling tabs
  /// (Servers, Shop, Settings) it parks at the side margin so it never covers list rows.
  final bool centerDefault;

  @override
  ConsumerState<FloatingConnectButton> createState() => _FloatingConnectButtonState();
}

class _FloatingConnectButtonState extends ConsumerState<FloatingConnectButton> with TickerProviderStateMixin {
  static const _failedFor = Duration(seconds: 3);
  static const _spring = SpringDescription(mass: 1, stiffness: 280, damping: 24);

  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  late final AnimationController _settle = AnimationController.unbounded(vsync: this);

  /// Top-left corner while a drag or the settle spring is running; null = from the saved fractions.
  Offset? _pos;
  Offset? _downAt;
  Offset _downPos = Offset.zero;
  bool _dragging = false;
  bool _tapCancelled = false;
  bool _settling = false;
  VelocityTracker? _velocity;

  Timer? _dimTimer;
  bool _dim = false;
  Timer? _failedTimer;
  bool _failedFlash = false;

  @override
  void initState() {
    super.initState();
    _settle.addListener(() {
      final p = _pos;
      if (!_settling || p == null) return;
      final g = _geometry();
      setState(() => _pos = Offset(_settle.value.clamp(widget.area.left, widget.area.right - g.size), p.dy));
    });
    _armDim();
  }

  @override
  void dispose() {
    _dimTimer?.cancel();
    _failedTimer?.cancel();
    _spin.dispose();
    _breath.dispose();
    _settle.dispose();
    super.dispose();
  }

  /// The Ping pill: 6 dp under the button, 34 dp tall, centred on the button's own centre line.
  static const _pillGap = 6.0, _pillH = 34.0, _pillRoom = _pillGap + _pillH + 4;

  FabGeometry _geometry() {
    final cfg = ref.read(fabSettingsProvider);
    return FabGeometry(
      area: widget.area,
      size: math.max(cfg.size.dp, 48),
      margin: cfg.snapMargin.toDouble(),
      reserveBelow: cfg.showPing ? _pillRoom : 0,
    );
  }

  /// Where the button rests when it is not being dragged: where the user left it, else centred in
  /// the free zone under the config box on Home (or parked on the side edge on other tabs).
  Offset _restingPos(FabGeometry g, FabSettings cfg) {
    if (cfg.placed) return g.positionFor(cfg.fx, cfg.fy);
    final top = ref.read(homeZoneProvider);
    final defaultX = widget.centerDefault ? widget.area.left + (widget.area.width - g.size) / 2 : g.minX;
    if (top == null) return g.clamp(Offset(defaultX, g.positionFor(cfg.fx, cfg.fy).dy));
    final group = g.size + (cfg.showPing ? _pillGap + _pillH : 0);
    final y = top + (widget.area.bottom - top - group) / 2;
    return g.clamp(Offset(defaultX, y));
  }

  // ── idle dimming ───────────────────────────────────────────────────────────────────────────
  void _armDim() {
    _dimTimer?.cancel();
    if (_dim) setState(() => _dim = false);
    final secs = ref.read(fabSettingsProvider).autoDimSeconds;
    if (secs <= 0) return;
    _dimTimer = Timer(Duration(seconds: secs), () {
      if (mounted) setState(() => _dim = true);
    });
  }

  void _haptic(bool heavy) {
    if (!ref.read(fabSettingsProvider).haptic) return;
    unawaited(heavy ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick());
  }

  // ── tunnel events ──────────────────────────────────────────────────────────────────────────
  void _onState(TunnelState? was, TunnelState now) {
    _armDim();
    if (now == TunnelState.connected && was != TunnelState.connected) _haptic(true);
    if (now == TunnelState.disconnected && was == TunnelState.connected) _haptic(true);
    if (now == TunnelState.failed && was != TunnelState.failed) {
      _failedTimer?.cancel();
      setState(() => _failedFlash = true);
      _failedTimer = Timer(_failedFor, () {
        if (mounted) setState(() => _failedFlash = false);
      });
      final s = ref.read(tunnelProvider);
      final l = context.l10n;
      final text =
          tunnelErrorText(
            l,
            s.error,
            tried: localizeDigits('${s.triedCount ?? 0}', context.lang, ref.read(digitsProvider)),
          ) ??
          l.homeFailed;
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  // ── taps ───────────────────────────────────────────────────────────────────────────────────
  Future<void> _onTap() async {
    _armDim();
    final s = ref.read(serversProvider);
    final status = ref.read(tunnelProvider);
    final ctl = ref.read(tunnelProvider.notifier);
    final up = status.state == TunnelState.connected;
    final busy = status.state == TunnelState.connecting || status.state == TunnelState.disconnecting;
    if (!up && !busy) {
      if (fabLocked(s, DateTime.now())) return widget.onLocked();
      if (s.groupServers.isEmpty) return widget.onNeedServer();
      _haptic(true);
    } else if (up && ref.read(fabSettingsProvider).confirmDisconnect) {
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
    }
    await ctl.toggle();
  }

  // ── dragging ───────────────────────────────────────────────────────────────────────────────
  void _down(PointerDownEvent e, Offset current) {
    _armDim();
    _settle.stop();
    _settling = false;
    _downAt = e.position;
    _downPos = current;
    _dragging = false;
    _tapCancelled = false;
    _velocity = VelocityTracker.withKind(e.kind)..addPosition(e.timeStamp, e.position);
  }

  void _move(PointerMoveEvent e) {
    final start = _downAt;
    if (start == null) return;
    _velocity?.addPosition(e.timeStamp, e.position);
    if (!_dragging && isFabDrag(start, e.position)) {
      if (ref.read(fabSettingsProvider).fixed) {
        _tapCancelled = true; // a fixed button ignores the drag, but the touch is no tap either
      } else {
        _dragging = true;
      }
    }
    if (_dragging) setState(() => _pos = _geometry().clamp(_downPos + (e.position - start)));
  }

  void _up() {
    final wasDrag = _dragging;
    final cancelled = _tapCancelled;
    final v = _velocity?.getVelocity().pixelsPerSecond ?? Offset.zero;
    _downAt = null;
    _dragging = false;
    _velocity = null;
    if (wasDrag) {
      _release(v);
    } else if (!cancelled) {
      unawaited(_onTap());
    }
  }

  void _cancel() {
    final wasDrag = _dragging;
    _downAt = null;
    _dragging = false;
    _velocity = null;
    if (wasDrag) _release(Offset.zero);
  }

  /// Finger lifted after a drag: spring to the nearest edge (when snapping is on) and remember.
  void _release(Offset velocity) {
    final p = _pos;
    if (p == null) return;
    final g = _geometry();
    if (!ref.read(fabSettingsProvider).snap) return _finish(p);
    final target = g.snapX(p.dx, velocity.dx);
    _haptic(false);
    _settling = true;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce || (p.dx - target).abs() < .5) return _finish(Offset(target, p.dy));
    _settle.value = p.dx;
    unawaited(
      _settle.animateWith(SpringSimulation(_spring, p.dx, target, velocity.dx)).whenComplete(() {
        if (!mounted || !_settling) return;
        _finish(Offset(target, _pos?.dy ?? p.dy));
      }),
    );
  }

  void _finish(Offset p) {
    _settling = false;
    final (fx, fy) = _geometry().fractionsOf(p);
    setState(() => _pos = null);
    unawaited(ref.read(fabSettingsProvider.notifier).moved(fx, fy));
  }

  void _moveToEdge({required bool left}) {
    _armDim();
    final g = _geometry();
    final (_, fy) = g.fractionsOf(_restingPos(g, ref.read(fabSettingsProvider)));
    unawaited(ref.read(fabSettingsProvider.notifier).moved(left ? 0 : 1, fy));
  }

  void _syncAnimations({required bool spin, required bool breathe}) {
    if (spin && !_spin.isAnimating) {
      unawaited(_spin.repeat());
    } else if (!spin && _spin.isAnimating) {
      _spin.stop();
    }
    if (breathe && !_breath.isAnimating) {
      unawaited(_breath.repeat(reverse: true));
    } else if (!breathe && _breath.isAnimating) {
      _breath.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen<FabSettings>(fabSettingsProvider, (a, b) {
        if (a?.autoDimSeconds != b.autoDimSeconds) _armDim();
      })
      ..listen<TunnelState>(tunnelProvider.select((s) => s.state), _onState);
    final l = context.l10n;
    final cfg = ref.watch(fabSettingsProvider);
    final shown = ref.watch(tunnelProvider.select((s) => s.shown));
    final locked = ref.watch(serversProvider.select((s) => fabLocked(s, DateTime.now())));
    final foreground = ref.watch(appForegroundProvider);
    final motion = ref.watch(advancedProvider).motion;
    final systemStill = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final look = fabLookFor(shown, failedFlash: _failedFlash, locked: locked);

    // the arc turns while connecting (even in battery saver, it is progress); the glow breathes only
    // on the full profile; nothing moves when the app is in the background or motion is off
    _syncAnimations(
      spin: foreground && look == FabLook.connecting && motion != MotionLevel.off && !systemStill,
      breathe: foreground && look == FabLook.on && decorativeMotionOn(ref, context),
    );

    final s = cfg.size.dp;
    final box = math.max(s, 48.0);
    ref.watch(homeZoneProvider); // the default place follows the config box
    final g = _geometry();
    final pos = _pos ?? _restingPos(g, cfg);

    // The pill is never wider than the button + 12 dp and is centred on the button's centre line (its
    // slot is exactly that wide, so even at a screen edge it stays inside the margin); it never flips.
    final pillW = box + 12;
    final pillLeft = pos.dx + box / 2 - pillW / 2;
    final pillTop = pos.dy + box + _pillGap;

    final label = switch (look) {
      FabLook.off => l.homeConnectLabel,
      FabLook.connecting => l.fabLabelConnecting,
      FabLook.on => l.homeDisconnectLabel,
      FabLook.failed => l.homeFailed,
      FabLook.locked => l.fabLabelLocked,
    };

    final face = Semantics(
      key: const Key('floating-connect'),
      container: true,
      button: true,
      label: label,
      onTap: () => unawaited(_onTap()),
      customSemanticsActions: {
        CustomSemanticsAction(label: l.fabMoveLeft): () => _moveToEdge(left: true),
        CustomSemanticsAction(label: l.fabMoveRight): () => _moveToEdge(left: false),
      },
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => _down(e, pos),
        onPointerMove: _move,
        onPointerUp: (_) => _up(),
        onPointerCancel: (_) => _cancel(),
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: box,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: _dim ? .5 : 1,
              child: RepaintBoundary(
                child: _FabVisual(
                  look: look,
                  size: s,
                  spin: _spin,
                  breath: _breath,
                  still: !foreground || motion == MotionLevel.off || systemStill,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(left: pos.dx, top: pos.dy, width: box, height: box, child: face),
        // right under the button, above its glow; it appears once the tunnel is up
        if (cfg.showPing)
          Positioned(
            left: pillLeft,
            top: pillTop,
            width: pillW,
            child: Center(child: PingPill(visible: look == FabLook.on)),
          ),
      ],
    );
  }
}

/// The button itself: halo + breathing glow, the turning ring and the 64 dp disc with the power icon.
class _FabVisual extends StatelessWidget {
  const _FabVisual({
    required this.look,
    required this.size,
    required this.spin,
    required this.breath,
    required this.still,
  });

  final FabLook look;
  final double size;
  final Animation<double> spin, breath;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final on = look == FabLook.on;
    final connecting = look == FabLook.connecting;
    final k = size / 64; // every measure of the spec is for the 64 dp button
    final dur = still ? Duration.zero : const Duration(milliseconds: 280);
    final locked = look == FabLook.locked;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        // Subtle deep-blue to sky-blue outer ring while idle so the orb echoes the NOX web accent.
        if (!on && !connecting)
          OverflowBox(
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: Container(
              width: size + 14 * k,
              height: size + 14 * k,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0x263B82F6).withValues(alpha: locked ? .06 : .16),
                    const Color(0x2438BDF8).withValues(alpha: locked ? .04 : .14),
                  ],
                ),
                border: Border.all(color: ThemeTokens.fabOffBorder.withValues(alpha: locked ? .20 : .55)),
              ),
            ),
          ),
        // The light behind the button: a translucent halo with a gentle breathing green glow while connected;
        // a deep royal-blue to sky-blue aura while connecting.
        AnimatedBuilder(
          animation: breath,
          builder: (context, _) {
            final glow = on ? (still ? .8 : .6 + .4 * breath.value) : 0.0;
            final lit = on || connecting;
            return OverflowBox(
              maxWidth: double.infinity,
              maxHeight: double.infinity,
              child: AnimatedOpacity(
                duration: dur,
                opacity: lit ? 1 : 0,
                child: Container(
                  width: 88 * k,
                  height: 88 * k,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? ThemeTokens.fabHalo : const Color(0x2B1D4ED8),
                    boxShadow: on
                        ? [
                            BoxShadow(
                              color: ThemeTokens.fabGlow.withValues(alpha: ThemeTokens.fabGlow.a * glow),
                              blurRadius: 30,
                            ),
                          ]
                        : const [BoxShadow(color: ThemeTokens.fabConnGlow, blurRadius: 26)],
                  ),
                ),
              ),
            );
          },
        ),
        // the disc
        Opacity(
          opacity: locked ? .5 : 1,
          child: AnimatedContainer(
            duration: dur,
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: on
                    ? const [ThemeTokens.fabOnTop, ThemeTokens.fabOnBottom]
                    : connecting
                    ? const [ThemeTokens.fabConnTop, ThemeTokens.fabConnBottom]
                    : const [ThemeTokens.fabOffTop, ThemeTokens.fabOffBottom],
              ),
              border: Border.all(
                color: on
                    ? ThemeTokens.fabOnBorder
                    : connecting
                    ? ThemeTokens.fabConnBorder
                    : ThemeTokens.fabOffBorder,
                width: 1.75,
              ),
              boxShadow: const [BoxShadow(color: ThemeTokens.fabShadow, blurRadius: 20, offset: Offset(0, 8))],
            ),
            child: Icon(Icons.power_settings_new_rounded, size: size * .46, color: ThemeTokens.fabIcon),
          ),
        ),
        // connecting arc / failed ring
        if (look == FabLook.connecting || look == FabLook.failed)
          AnimatedBuilder(
            animation: spin,
            builder: (context, _) => OverflowBox(
              maxWidth: double.infinity,
              maxHeight: double.infinity,
              child: CustomPaint(
                size: Size.square(size + 12 * k),
                painter: _RingPainter(
                  color: look == FabLook.failed ? ThemeTokens.fabFailed : ThemeTokens.fabConnRing,
                  turn: still ? .12 : spin.value,
                  full: look == FabLook.failed,
                ),
              ),
            ),
          ),
        if (locked)
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(shape: BoxShape.circle, color: ThemeTokens.fabOffBottom),
              child: Icon(Icons.lock_rounded, size: 14 * k.clamp(.9, 1.2).toDouble(), color: ThemeTokens.fabIcon),
            ),
          ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.color, required this.turn, required this.full});

  final Color color;
  final double turn;
  final bool full;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color;
    final r = rect.deflate(1.5);
    if (full) {
      canvas.drawCircle(r.center, r.width / 2, paint);
    } else {
      canvas.drawArc(r, turn * math.pi * 2 - math.pi / 2, math.pi * .7, false, paint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.turn != turn || old.color != color || old.full != full;
}

/// The "Ping" pill under (or over) the button. Visible only while connected. A tap measures the
/// latency through the tunnel (5 s timeout), shows it for 8 s and then goes back to "Ping".
/// It never toggles the VPN, and taps during a measurement are ignored.
class PingPill extends ConsumerStatefulWidget {
  const PingPill({super.key, required this.visible, bool? enabled}) : enabled = enabled ?? visible;

  /// Shown at all. When false it shrinks away and ignores touches.
  final bool visible;

  /// Usable: a tap measures. When false (VPN off) the pill stays in place, dimmed, and a tap does nothing.
  final bool enabled;

  @override
  ConsumerState<PingPill> createState() => _PingPillState();
}

enum _PingPhase { idle, testing, result }

class _PingPillState extends ConsumerState<PingPill> with SingleTickerProviderStateMixin {
  static const _showFor = Duration(seconds: 8);

  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  _PingPhase _phase = _PingPhase.idle;
  int? _ms;
  Timer? _back;

  @override
  void didUpdateWidget(PingPill old) {
    super.didUpdateWidget(old);
    if ((!widget.visible && old.visible) || (!widget.enabled && old.enabled)) _reset();
  }

  @override
  void dispose() {
    _back?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  void _reset() {
    _back?.cancel();
    _pulse.stop();
    _phase = _PingPhase.idle;
    _ms = null;
  }

  Future<void> _run() async {
    if (_phase == _PingPhase.testing || !widget.visible || !widget.enabled) return;
    _back?.cancel();
    if (ref.read(fabSettingsProvider).haptic) unawaited(HapticFeedback.selectionClick());
    setState(() => _phase = _PingPhase.testing);
    unawaited(_pulse.repeat(reverse: true));
    final ms = await ref.read(delayProbeProvider)(ref.read(probeSettingsProvider).delayUrl);
    if (!mounted) return;
    _pulse.stop();
    if (!widget.visible || !widget.enabled) return setState(_reset);
    setState(() {
      _phase = _PingPhase.result;
      _ms = ms;
    });
    ref.read(activePingProvider.notifier).recordExternal(ms);
    _back = Timer(_showFor, () {
      if (mounted) setState(_reset);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ms = _ms;
    final (String text, Color color) = switch (_phase) {
      _PingPhase.result when ms != null => (
        l.serversMs(localizeDigits('$ms', context.lang, ref.watch(digitsProvider))),
        switch (pingClassOf(ms)) {
          PingClass.good => ThemeTokens.ok,
          PingClass.medium => ThemeTokens.warn,
          PingClass.bad => ThemeTokens.err,
        },
      ),
      _PingPhase.result => (l.serversNoAnswer, ThemeTokens.err),
      _ => (l.fabPing, ThemeTokens.text),
    };
    final testing = _phase == _PingPhase.testing;
    final hasResult = _phase == _PingPhase.result;
    final borderColor = hasResult
        ? color.withValues(alpha: .65)
        : testing
        ? ThemeTokens.aqua.withValues(alpha: .8)
        : ThemeTokens.fabPingBorder;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return IgnorePointer(
      ignoring: !widget.visible || !widget.enabled,
      child: AnimatedScale(
        duration: still ? Duration.zero : const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        scale: widget.visible ? 1 : .6,
        child: AnimatedOpacity(
          duration: still ? Duration.zero : const Duration(milliseconds: 180),
          opacity: !widget.visible ? 0 : (widget.enabled ? 1 : .5),
          child: Semantics(
            button: true,
            label: text,
            excludeSemantics: true,
            onTap: _run,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _run,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: AnimatedContainer(
                    duration: still ? Duration.zero : const Duration(milliseconds: 180),
                    constraints: const BoxConstraints(minHeight: 34),
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                    decoration: BoxDecoration(
                      color: hasResult ? Color.alphaBlend(color.withValues(alpha: .14), ThemeTokens.fabPingFill) : ThemeTokens.fabPingFill,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: borderColor, width: 1.1),
                      boxShadow: [
                        BoxShadow(
                          color: (hasResult ? color : ThemeTokens.aqua).withValues(alpha: hasResult ? .25 : .14),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (testing)
                          FadeTransition(
                            opacity: Tween<double>(begin: 1, end: .35).animate(_pulse),
                            child: const Icon(Icons.radar_rounded, size: 15, color: ThemeTokens.aqua),
                          )
                        else
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: hasResult ? color : ThemeTokens.aqua,
                              boxShadow: [BoxShadow(color: (hasResult ? color : ThemeTokens.aqua).withValues(alpha: .75), blurRadius: 6)],
                            ),
                          ),
                        const SizedBox(width: 5),
                        Flexible(
                          // the pill is never wider than its slot (button + 12 dp): long text shrinks
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              text,
                              maxLines: 1,
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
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
      ),
    );
  }
}
