import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Velin + Animation Handbook + Devigner UI lightweight 60/120fps motion primitives for NOXVPN.

/// Ultra-lightweight GPU-friendly live sparkline for Download/Upload speed telemetry.
class NoxLiveSparkline extends StatelessWidget {
  const NoxLiveSparkline({
    super.key,
    required this.samples,
    required this.color,
    this.height = 18,
  });

  final List<double> samples;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _SparklinePainter(samples: samples, color: color),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.samples, required this.color});

  final List<double> samples;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final pts = samples.length >= 2 ? samples : const <double>[0, 0];
    double maxVal = 0;
    for (final v in pts) {
      if (v > maxVal) maxVal = v;
    }
    final range = maxVal <= 0 ? 1.0 : maxVal;
    const padY = 2.5;
    final usableH = math.max(1.0, size.height - padY * 2);
    final stepX = size.width / (pts.length - 1);

    final offsets = <Offset>[];
    for (var i = 0; i < pts.length; i++) {
      final norm = (pts[i] / range).clamp(0.0, 1.0);
      final x = i * stepX;
      final y = size.height - padY - (norm * usableH);
      offsets.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 0; i < offsets.length - 1; i++) {
      final p0 = offsets[i];
      final p1 = offsets[i + 1];
      final midX = (p0.dx + p1.dx) * 0.5;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;
    canvas.drawPath(areaPath, fillPaint);

    final strokePaint = Paint()
      ..color = color.withValues(alpha: 0.92)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(linePath, strokePaint);

    final last = offsets.last;
    canvas.drawCircle(last, 2.2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) {
    if (oldDelegate.color != color || oldDelegate.samples.length != samples.length) {
      return true;
    }
    for (var i = 0; i < samples.length; i++) {
      if (oldDelegate.samples[i] != samples[i]) return true;
    }
    return false;
  }
}

/// Devigner UI 1px top-edge specular glass highlight overlay for Bento cards.
class NoxSpecularHighlight extends StatelessWidget {
  const NoxSpecularHighlight({
    super.key,
    this.color = Colors.white,
    this.opacity = 0.22,
  });

  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: FractionallySizedBox(
          widthFactor: 0.72,
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  color.withValues(alpha: opacity),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Animation Handbook tactile spring-morph switcher for numeric metrics (Ping / Status).
class NoxMorphText extends StatelessWidget {
  const NoxMorphText({
    super.key,
    required this.text,
    required this.style,
    this.maxLines = 1,
  });

  final String text;
  final TextStyle style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final child = Text(
      text,
      key: ValueKey(text),
      maxLines: maxLines,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    if (still) return child;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutExpo,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (w, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(anim),
          child: w,
        ),
      ),
      child: child,
    );
  }
}

/// Devigner UI / iOS-style animated sliding pill segmented switch (with optional haptic).
class NoxSlidingPillSwitch extends StatelessWidget {
  const NoxSlidingPillSwitch({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    required this.accentColor,
    this.backgroundColor = const Color(0x99070B18),
    this.haptic = true,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Color accentColor;
  final Color backgroundColor;
  final bool haptic;

  @override
  Widget build(BuildContext context) {
    final count = labels.length;
    if (count < 2) return const SizedBox.shrink();
    final safeIdx = selectedIndex.clamp(0, count - 1);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final normX = count == 1 ? 0.0 : -1.0 + (2.0 * safeIdx / (count - 1));
    final alignX = isRtl ? -normX : normX;

    return Container(
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutExpo,
            alignment: Alignment(alignX, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / count,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: accentColor.withValues(alpha: 0.22),
                  border: Border.all(color: accentColor.withValues(alpha: 0.55)),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < count; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (i == safeIdx) return;
                      if (haptic) unawaited(HapticFeedback.selectionClick());
                      onChanged(i);
                    },
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: i == safeIdx ? FontWeight.w800 : FontWeight.w600,
                          color: i == safeIdx ? Colors.white : Colors.white.withValues(alpha: 0.62),
                        ),
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
