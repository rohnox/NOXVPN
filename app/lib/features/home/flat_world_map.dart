import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/advanced/advanced_settings.dart';
import '../../core/map/country_coords.g.dart';
import '../../core/map/world_land.g.dart';
import '../../core/stats/stats_policy.dart';
import '../shell/shell.dart' show homeTab, shellTabProvider;

/// Origin point for the connected dashed route arc (Tehran, IR).
const _originLatLon = (35.6892, 51.3890);

/// Default map focus when no country is known yet (Frankfurt, DE).
const _defaultLatLon = (50.11, 8.68);

/// Exact Natural Earth I projection matching the NOX flat-map design.
/// Returns projected (x, y) in radians-scaled plane coordinates.
(double, double) projectNaturalEarth(double lonDeg, double latDeg) {
  final lambda = lonDeg * math.pi / 180.0;
  final phi = latDeg * math.pi / 180.0;
  final phi2 = phi * phi;
  final phi4 = phi2 * phi2;
  final l = 0.8707 - 0.131979 * phi2 - 0.013791 * phi4 + 0.003971 * phi4 * phi2 - 0.001529 * phi4 * phi4;
  final d =
      1.007226 * phi +
      0.015085 * phi * phi2 -
      0.044475 * phi * phi4 +
      0.028874 * phi * phi4 * phi2 -
      0.005916 * phi * phi4 * phi4;
  return (lambda * l, d);
}

/// Resolves (latitude, longitude) for an ISO-2 country code (defaulting to Frankfurt when unknown).
(double, double) mapCoordForCountry(String? code) {
  final c = code?.trim().toUpperCase();
  if (c == null || c.isEmpty) return _defaultLatLon;
  if (c == 'IR') return _originLatLon;
  return countryCentroids[c] ?? _defaultLatLon;
}

/// Offline, zero-CDN 2D Natural Earth I 110m world map background with:
/// - Authentic baked Natural Earth 110m coastlines (118 rings, Antarctica omitted)
/// - Smooth camera pan centering the active server's geographic pin cleanly above the connect orb
/// - Solid matte land silhouettes (`#263042`) with crisp coastal outlines (`#36445C`)
/// - Clipped emerald radial aura over land around the active server
/// - Animated dashed route arc from origin to destination when connected
/// - Glowing emerald radar pin + crisp floating `CC • IP` / `CC` badge
class FlatWorldMap extends ConsumerStatefulWidget {
  const FlatWorldMap({
    super.key,
    required this.countryCode,
    required this.connected,
    required this.connecting,
    this.badgeText,
  });

  final String? countryCode;
  final bool connected;
  final bool connecting;
  final String? badgeText;

  @override
  ConsumerState<FlatWorldMap> createState() => _FlatWorldMapState();
}

class _FlatWorldMapState extends ConsumerState<FlatWorldMap> with TickerProviderStateMixin {
  late final AnimationController _pan = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 680),
  );
  late final AnimationController _radar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  late (double, double) _fromCam;
  late (double, double) _toCam;

  @override
  void initState() {
    super.initState();
    final coord = mapCoordForCountry(widget.countryCode);
    _toCam = projectNaturalEarth(coord.$2, coord.$1);
    _fromCam = _toCam;
  }

  @override
  void didUpdateWidget(covariant FlatWorldMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.countryCode != widget.countryCode) {
      final t = Curves.easeOutCubic.transform(_pan.value);
      _fromCam = (_fromCam.$1 + (_toCam.$1 - _fromCam.$1) * t, _fromCam.$2 + (_toCam.$2 - _fromCam.$2) * t);
      final coord = mapCoordForCountry(widget.countryCode);
      _toCam = projectNaturalEarth(coord.$2, coord.$1);
      final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (still) {
        _fromCam = _toCam;
        _pan.value = 1;
      } else {
        unawaited(_pan.forward(from: 0));
      }
    }
  }

  @override
  void dispose() {
    _pan.dispose();
    _radar.dispose();
    super.dispose();
  }

  void _syncRadar(bool shouldRun) {
    if (shouldRun && !_radar.isAnimating) {
      unawaited(_radar.repeat());
    } else if (!shouldRun && _radar.isAnimating) {
      _radar.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final foreground = ref.watch(appForegroundProvider);
    final onHome = ref.watch(shellTabProvider) == homeTab;
    final animate = foreground && onHome && (widget.connected || widget.connecting) && decorativeMotionOn(ref, context);
    _syncRadar(animate);

    final coord = mapCoordForCountry(widget.countryCode);

    return ColoredBox(
      color: const Color(0xFF060A12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: Listenable.merge([_pan, _radar]),
              builder: (context, _) {
                final t = _pan.isAnimating ? Curves.easeOutCubic.transform(_pan.value) : 1.0;
                final camX = _fromCam.$1 + (_toCam.$1 - _fromCam.$1) * t;
                final camY = _fromCam.$2 + (_toCam.$2 - _fromCam.$2) * t;
                return CustomPaint(
                  painter: _FlatWorldMapPainter(
                    camX: camX,
                    camY: camY,
                    pinLat: coord.$1,
                    pinLon: coord.$2,
                    connected: widget.connected,
                    radarPhase: animate ? _radar.value : 0.35,
                    badgeText: widget.badgeText,
                  ),
                  size: Size.infinite,
                );
              },
            ),
          ),
          // Top & bottom vignette + radial edge darkening for crisp readability of header & lower stack
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xDB060A12),
                    Color(0x18060A12),
                    Color(0x05060A12),
                    Color(0xCC060A12),
                    Color(0xFA060A12),
                  ],
                  stops: [0.0, 0.16, 0.50, 0.78, 1.0],
                ),
              ),
            ),
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.35),
                  radius: 1.08,
                  colors: [Colors.transparent, Color(0x80060A12)],
                  stops: [0.40, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlatWorldMapPainter extends CustomPainter {
  _FlatWorldMapPainter({
    required this.camX,
    required this.camY,
    required this.pinLat,
    required this.pinLon,
    required this.connected,
    required this.radarPhase,
    required this.badgeText,
  });

  final double camX;
  final double camY;
  final double pinLat;
  final double pinLon;
  final bool connected;
  final double radarPhase;
  final String? badgeText;

  // Pre-project all 118 Natural Earth 110m rings once into compact Float32Lists for 60fps painting.
  static final List<Float32List> _projectedRings = _buildProjectedRings();

  static List<Float32List> _buildProjectedRings() {
    final out = <Float32List>[];
    for (final ring in worldLandRings) {
      if (ring.length < 6) continue;
      final buf = Float32List(ring.length);
      for (var i = 0; i + 1 < ring.length; i += 2) {
        final p = projectNaturalEarth(ring[i], ring[i + 1]);
        buf[i] = p.$1;
        buf[i + 1] = p.$2;
      }
      out.add(buf);
    }
    return out;
  }

  Offset _toScreen(double px, double py, double anchorX, double anchorY, double scale) =>
      Offset(anchorX + (px - camX) * scale, anchorY - (py - camY) * scale);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.max(size.width, 340.0) * 0.46;
    final anchorX = size.width * 0.5;
    final anchorY = size.height * 0.23;

    final pinProj = projectNaturalEarth(pinLon, pinLat);
    final pinPos = _toScreen(pinProj.$1, pinProj.$2, anchorX, anchorY, scale);

    // 1. Unified matte land silhouettes (Natural Earth I 110m)
    final landPath = Path();
    for (final ring in _projectedRings) {
      if (ring.length < 6) continue;
      final x0 = anchorX + (ring[0] - camX) * scale;
      final y0 = anchorY - (ring[1] - camY) * scale;
      landPath.moveTo(x0, y0);
      for (var i = 2; i + 1 < ring.length; i += 2) {
        landPath.lineTo(anchorX + (ring[i] - camX) * scale, anchorY - (ring[i + 1] - camY) * scale);
      }
      landPath.close();
    }

    canvas.save();
    canvas.drawPath(landPath, Paint()..color = const Color(0xFF263042));
    canvas.drawPath(
      landPath,
      Paint()
        ..color = const Color(0xFF36445C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75
        ..strokeJoin = StrokeJoin.round,
    );

    // Emerald glow clipped strictly to land surrounding the active server
    canvas.clipPath(landPath);
    final glowRadius = connected ? 94.0 : 66.0;
    final glowRect = Rect.fromCircle(center: pinPos, radius: glowRadius);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color(connected ? 0x5C10B981 : 0x3010B981),
            const Color(0x0010B981),
          ],
        ).createShader(glowRect),
    );
    canvas.restore();

    // 2. Animated dashed quadratic route arc from origin (Iran) to destination pin while connected
    if (connected) {
      final origProj = projectNaturalEarth(_originLatLon.$2, _originLatLon.$1);
      final origPos = _toScreen(origProj.$1, origProj.$2, anchorX, anchorY, scale);
      if ((origPos - pinPos).distance > 8) {
        final ctrl = Offset((origPos.dx + pinPos.dx) / 2, math.min(origPos.dy, pinPos.dy) - 34);
        final arcPath = Path()
          ..moveTo(origPos.dx, origPos.dy)
          ..quadraticBezierTo(ctrl.dx, ctrl.dy, pinPos.dx, pinPos.dy);
        _drawDashedArc(canvas, arcPath, phase: radarPhase);
        canvas.drawCircle(origPos, 2.6, Paint()..color = const Color(0xD9CBD5E1));
      }
    }

    // 3. Glowing emerald radar pin
    final pulse = (math.sin(radarPhase * math.pi * 2) + 1) * 0.5;
    final pulseR = 6.5 + pulse * 13.0;
    canvas.drawCircle(pinPos, pulseR, Paint()..color = const Color(0x3810B981));
    canvas.drawCircle(
      pinPos,
      7.5,
      Paint()
        ..color = const Color(0xCC34D399)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawCircle(
      pinPos,
      6.5,
      Paint()
        ..color = const Color(0x8810B981)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawCircle(pinPos, 4.2, Paint()..color = const Color(0xFF10B981));

    // 4. Floating emerald capsule badge right above the pin (e.g. "DE • 185.216.34.12")
    final label = badgeText?.trim();
    if (label != null && label.isNotEmpty) {
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Color(0xFF6EE7B7),
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.25,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: size.width - 40);

      final boxW = tp.width + 18;
      const boxH = 22.0;
      final boxX = (pinPos.dx - boxW / 2).clamp(12.0, size.width - boxW - 12.0);
      final boxY = (pinPos.dy - 36).clamp(8.0, size.height - boxH - 8.0);
      final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(boxX, boxY, boxW, boxH), const Radius.circular(11));

      canvas.drawRRect(rrect, Paint()..color = const Color(0xE6080D18));
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = const Color(0x7310B981)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      tp.paint(canvas, Offset(boxX + (boxW - tp.width) / 2, boxY + (boxH - tp.height) / 2));
    }
  }

  void _drawDashedArc(Canvas canvas, Path path, {required double phase}) {
    final paint = Paint()
      ..color = const Color(0xA610B981)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    const dashLen = 4.5;
    const gapLen = 4.5;
    final step = dashLen + gapLen;
    final offset = (phase * step * 4) % step;
    for (final metric in path.computeMetrics()) {
      var dist = offset;
      while (dist < metric.length) {
        final end = math.min(dist + dashLen, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += step;
      }
    }
  }

  @override
  bool shouldRepaint(_FlatWorldMapPainter old) =>
      old.camX != camX ||
      old.camY != camY ||
      old.pinLat != pinLat ||
      old.pinLon != pinLon ||
      old.connected != connected ||
      old.radarPhase != radarPhase ||
      old.badgeText != badgeText;
}
