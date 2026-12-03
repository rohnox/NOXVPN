import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/brand/brand_config.g.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_state.dart';

/// Modern NOX Aurora dashboard hero (website-aligned frosted violet & ice-blue cockpit, replacing
/// the 3D globe). Purely visual and battery-friendly: schedules zero animation frames while idle
/// or when motion is reduced.
class NoxAuroraHero extends StatefulWidget {
  const NoxAuroraHero({
    super.key,
    required this.state,
    required this.originCountry,
    required this.targetCountry,
    required this.animate,
  });

  final TunnelState state;
  final String originCountry;
  final String? targetCountry;
  final bool animate;

  @override
  State<NoxAuroraHero> createState() => _NoxAuroraHeroState();
}

class _NoxAuroraHeroState extends State<NoxAuroraHero> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  bool get _shouldAnimate =>
      widget.animate &&
      (widget.state == TunnelState.connecting ||
          widget.state == TunnelState.disconnecting ||
          widget.state == TunnelState.connected);

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(NoxAuroraHero old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state || old.animate != widget.animate) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (_shouldAnimate) {
      if (!_ctrl.isAnimating) unawaited(_ctrl.repeat());
    } else {
      if (_ctrl.isAnimating) _ctrl.stop();
      _ctrl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final connected = widget.state == TunnelState.connected;
    final connecting = widget.state == TunnelState.connecting || widget.state == TunnelState.disconnecting;
    final failed = widget.state == TunnelState.failed;

    final primaryAccent = connected
        ? ThemeTokens.fabOnTop
        : failed
        ? ThemeTokens.err
        : t.a3;
    final secondaryAccent = connected
        ? ThemeTokens.ok
        : failed
        ? ThemeTokens.warn
        : t.a2;

    final origin = widget.originCountry.trim().toUpperCase();
    final target = widget.targetCountry?.trim().toUpperCase();
    final hasRoute = target != null && target.isNotEmpty;

    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxHeight.isFinite ? c.maxHeight : 220.0;
        final w = c.maxWidth.isFinite ? c.maxWidth : 320.0;
        final ringSize = math.min(h * .88, w * .82).clamp(112.0, 236.0);
        final medallion = (ringSize * .44).clamp(52.0, 96.0);
        final logoSize = (medallion * .58).clamp(30.0, 56.0);

        return Center(
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Soft static aurora halo behind the concentric cockpit rings
                Container(
                  width: ringSize * 1.12,
                  height: ringSize * 1.12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        primaryAccent.withValues(alpha: connected ? .24 : (connecting ? .28 : .16)),
                        secondaryAccent.withValues(alpha: connected ? .10 : .08),
                        primaryAccent.withValues(alpha: 0),
                      ],
                      stops: const [0, .52, 1],
                    ),
                  ),
                ),
                // Concentric aurora radar rings & live energy arc
                AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) => CustomPaint(
                    size: Size.square(ringSize),
                    painter: _AuroraRingsPainter(
                      primary: primaryAccent,
                      secondary: secondaryAccent,
                      line: t.line,
                      progress: _ctrl.value,
                      connected: connected,
                      connecting: connecting,
                    ),
                  ),
                ),
                // Center frosted brand medallion + optional route pill
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: medallion,
                        height: medallion,
                        padding: const EdgeInsets.all(1.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              primaryAccent.withValues(alpha: connected ? .85 : .65),
                              secondaryAccent.withValues(alpha: connected ? .85 : .55),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primaryAccent.withValues(alpha: connected ? .34 : .22),
                              blurRadius: 22,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color.alphaBlend(t.hi.withValues(alpha: .42), t.base2),
                                t.base,
                              ],
                            ),
                          ),
                          child: Center(
                            child: Image.asset(
                              BrandConfig.logoAsset,
                              width: logoSize,
                              height: logoSize,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.shield_rounded,
                                size: logoSize * .72,
                                color: secondaryAccent,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Color.alphaBlend(t.card, t.base2).withValues(alpha: .90),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: connected
                                ? ThemeTokens.ok.withValues(alpha: .45)
                                : t.line2.withValues(alpha: .72),
                          ),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: connected
                                      ? ThemeTokens.ok
                                      : connecting
                                      ? ThemeTokens.aqua
                                      : primaryAccent,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                hasRoute ? '$origin  →  $target' : BrandConfig.shortName.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.1,
                                  color: connected ? ThemeTokens.ok : t.tx2,
                                  fontFeatures: tabular,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AuroraRingsPainter extends CustomPainter {
  const _AuroraRingsPainter({
    required this.primary,
    required this.secondary,
    required this.line,
    required this.progress,
    required this.connected,
    required this.connecting,
  });

  final Color primary;
  final Color secondary;
  final Color line;
  final double progress;
  final bool connected;
  final bool connecting;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.shortestSide / 2 - 4;
    final midR = outerR * .78;

    // Outer subtle glass ring
    final outerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = line.withValues(alpha: .95);
    canvas.drawCircle(center, outerR, outerPaint);

    // Subtle tick dots around the outer orbit (12 compass points)
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 12; i++) {
      final angle = i * (math.pi * 2 / 12) - math.pi / 2;
      final pt = Offset(center.dx + outerR * math.cos(angle), center.dy + outerR * math.sin(angle));
      dotPaint.color = (i.isEven ? secondary : primary).withValues(alpha: connected ? .55 : .32);
      canvas.drawCircle(pt, i.isEven ? 2.0 : 1.3, dotPaint);
    }

    // Middle frosted gradient ring
    final midRect = Rect.fromCircle(center: center, radius: midR);
    final midPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = connected ? 1.8 : 1.25
      ..shader = SweepGradient(
        colors: [
          primary.withValues(alpha: connected ? .72 : .42),
          secondary.withValues(alpha: connected ? .82 : .48),
          primary.withValues(alpha: .10),
          primary.withValues(alpha: connected ? .72 : .42),
        ],
        stops: const [0, .38, .72, 1],
        transform: GradientRotation(connecting ? progress * math.pi * 2 : -math.pi / 4),
      ).createShader(midRect);
    canvas.drawCircle(center, midR, midPaint);

    // Active sweep arc while connecting, or calm dual pulse while connected
    if (connecting) {
      final sweepPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          colors: [primary.withValues(alpha: 0), secondary, primary],
          transform: GradientRotation(progress * math.pi * 2 - math.pi / 2),
        ).createShader(Rect.fromCircle(center: center, radius: outerR));
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerR),
        progress * math.pi * 2 - math.pi / 2,
        math.pi * .85,
        false,
        sweepPaint,
      );
    } else if (connected) {
      final pulse = 0.5 - 0.5 * math.cos(progress * math.pi * 2);
      final pulseR = midR + (outerR - midR) * (.25 + .55 * pulse);
      final pulsePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = secondary.withValues(alpha: (.38 * (1 - pulse)).clamp(.05, .4));
      canvas.drawCircle(center, pulseR, pulsePaint);
    }
  }

  @override
  bool shouldRepaint(_AuroraRingsPainter old) =>
      old.progress != progress ||
      old.connected != connected ||
      old.connecting != connecting ||
      old.primary != primary ||
      old.secondary != secondary ||
      old.line != line;
}
