import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/advanced/advanced_settings.dart';
import '../../core/map/country_coords.g.dart';
import '../../core/map/world_land.g.dart';
import '../../core/stats/stats_policy.dart';
import '../../core/theme/app_theme.dart';
import '../shell/shell.dart' show homeTab, shellTabProvider;

/// Origin point for the connected dashed route arc (Tehran, IR).
const _originLatLon = (35.6892, 51.3890);

/// Default map focus when no country is known yet (Frankfurt, DE).
const _defaultLatLon = (50.11, 8.68);

/// Flat Miller Cylindrical projection (upright, clean world proportions without extreme polar stretch).
/// Returns projected (x, y) in radians.
(double, double) projectFlatWorld(double lonDeg, double latDeg) {
  final clampedLat = latDeg.clamp(-82.0, 82.0);
  final lambda = lonDeg * math.pi / 180.0;
  final phi = clampedLat * math.pi / 180.0;
  final y = 1.25 * math.log(math.tan(math.pi / 4.0 + 0.4 * phi));
  return (lambda, y);
}

/// Resolves (latitude, longitude) for an ISO-2 country code (defaulting to Frankfurt when unknown).
(double, double) mapCoordForCountry(String? code) {
  final c = code?.trim().toUpperCase();
  if (c == null || c.isEmpty) return _defaultLatLon;
  if (c == 'IR') return _originLatLon;
  return countryCentroids[c] ?? _defaultLatLon;
}

/// Offline, zero-CDN flat 2D country-bordered world map background:
/// - 176 individual Natural Earth 110m countries with crisp dark borders between countries
/// - Upright Miller Cylindrical projection matching the flat bordered reference map
/// - Smooth camera pan centering the active country & green IP pin above the central connect orb
/// - Highlights the active country's exact silhouette in glowing emerald when selected/connected
/// - Animated dashed route arc from origin (Iran) to the destination pin while connected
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
    _toCam = projectFlatWorld(coord.$2, coord.$1);
    _fromCam = _toCam;
  }

  @override
  void didUpdateWidget(covariant FlatWorldMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.countryCode != widget.countryCode) {
      final t = Curves.easeOutCubic.transform(_pan.value);
      _fromCam = (_fromCam.$1 + (_toCam.$1 - _fromCam.$1) * t, _fromCam.$2 + (_toCam.$2 - _fromCam.$2) * t);
      final coord = mapCoordForCountry(widget.countryCode);
      _toCam = projectFlatWorld(coord.$2, coord.$1);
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
    final activeIso = widget.countryCode?.trim().toUpperCase();
    final tokens = context.tokens;
    final ocean = tokens.base;
    final landFill = Color.lerp(tokens.base2, tokens.a2, 0.22)!;
    final badgeBg = tokens.base2.withValues(alpha: .92);

    return ColoredBox(
      color: ocean,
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
                    activeCountryCode: activeIso,
                    connected: widget.connected,
                    radarPhase: animate ? _radar.value : 0.35,
                    badgeText: widget.badgeText,
                    landFill: landFill,
                    borderColor: ocean,
                    badgeBg: badgeBg,
                  ),
                  size: Size.infinite,
                );
              },
            ),
          ),
          // Smooth top & bottom vignette melting seamlessly into the active theme's base surface
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ocean,
                    ocean.withValues(alpha: .80),
                    ocean.withValues(alpha: .18),
                    ocean.withValues(alpha: 0),
                    ocean.withValues(alpha: .76),
                    ocean.withValues(alpha: .98),
                  ],
                  stops: const [0.0, 0.08, 0.19, 0.42, 0.76, 1.0],
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.35),
                  radius: 1.08,
                  colors: [Colors.transparent, ocean.withValues(alpha: .50)],
                  stops: const [0.42, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectedCountry {
  const _ProjectedCountry(this.code, this.rings);

  final String code;
  final List<Float32List> rings;
}

class _FlatWorldMapPainter extends CustomPainter {
  _FlatWorldMapPainter({
    required this.camX,
    required this.camY,
    required this.pinLat,
    required this.pinLon,
    required this.activeCountryCode,
    required this.connected,
    required this.radarPhase,
    required this.badgeText,
    required this.landFill,
    required this.borderColor,
    required this.badgeBg,
  });

  final double camX;
  final double camY;
  final double pinLat;
  final double pinLon;
  final String? activeCountryCode;
  final bool connected;
  final double radarPhase;
  final String? badgeText;
  final Color landFill;
  final Color borderColor;
  final Color badgeBg;

  // Pre-project all 176 countries once into compact Float32Lists for smooth 60fps painting.
  static final List<_ProjectedCountry> _projectedCountries = _buildProjectedCountries();

  static List<_ProjectedCountry> _buildProjectedCountries() {
    final out = <_ProjectedCountry>[];
    for (final c in worldCountries) {
      final projectedRings = <Float32List>[];
      for (final ring in c.rings) {
        if (ring.length < 6) continue;
        final buf = Float32List(ring.length);
        for (var i = 0; i + 1 < ring.length; i += 2) {
          final p = projectFlatWorld(ring[i], ring[i + 1]);
          buf[i] = p.$1;
          buf[i + 1] = p.$2;
        }
        projectedRings.add(buf);
      }
      if (projectedRings.isNotEmpty) {
        out.add(_ProjectedCountry(c.code, projectedRings));
      }
    }
    return out;
  }

  Offset _toScreen(double px, double py, double anchorX, double anchorY, double scale) =>
      Offset(anchorX + (px - camX) * scale, anchorY - (py - camY) * scale);

  void _addRings(Path target, List<Float32List> rings, double anchorX, double anchorY, double scale) {
    for (final ring in rings) {
      if (ring.length < 6) continue;
      target.moveTo(anchorX + (ring[0] - camX) * scale, anchorY - (ring[1] - camY) * scale);
      for (var i = 2; i + 1 < ring.length; i += 2) {
        target.lineTo(anchorX + (ring[i] - camX) * scale, anchorY - (ring[i + 1] - camY) * scale);
      }
      target.close();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.max(size.width, 340.0) * 0.42;
    final anchorX = size.width * 0.5;
    final anchorY = size.height * 0.23;

    final pinProj = projectFlatWorld(pinLon, pinLat);
    final pinPos = _toScreen(pinProj.$1, pinProj.$2, anchorX, anchorY, scale);

    // 1. Build unified path for all countries + separate path for the active highlighted country
    final allCountriesPath = Path();
    Path? activeCountryPath;
    for (final c in _projectedCountries) {
      _addRings(allCountriesPath, c.rings, anchorX, anchorY, scale);
      if (activeCountryCode != null && activeCountryCode!.isNotEmpty && c.code == activeCountryCode) {
        activeCountryPath ??= Path();
        _addRings(activeCountryPath, c.rings, anchorX, anchorY, scale);
      }
    }

    // Theme-harmonized country fills + crisp dark borders between every country
    canvas.save();
    canvas.drawPath(allCountriesPath, Paint()..color = landFill);
    canvas.drawPath(
      allCountriesPath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..strokeJoin = StrokeJoin.round,
    );

    // Clipped subtle emerald aura across surrounding land
    canvas.clipPath(allCountriesPath);
    final glowRadius = connected ? 105.0 : 72.0;
    final glowRect = Rect.fromCircle(center: pinPos, radius: glowRadius);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color(connected ? 0x4510B981 : 0x2410B981),
            const Color(0x0010B981),
          ],
        ).createShader(glowRect),
    );
    canvas.restore();

    // 2. Active country highlight: illuminate the exact connected/selected country silhouette
    if (activeCountryPath != null) {
      canvas.drawPath(
        activeCountryPath,
        Paint()..color = Color(connected ? 0x5910B981 : 0x3310B981),
      );
      canvas.drawPath(
        activeCountryPath,
        Paint()
          ..color = Color(connected ? 0xCC34D399 : 0x8034D399)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // 3. Animated dashed quadratic route arc from origin (Iran) to destination pin while connected
    if (connected) {
      final origProj = projectFlatWorld(_originLatLon.$2, _originLatLon.$1);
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

    // 4. Glowing emerald radar pin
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

    // 5. Floating emerald capsule badge right above the pin (e.g. "DE • 185.216.34.12")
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

      canvas.drawRRect(rrect, Paint()..color = badgeBg);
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
      old.activeCountryCode != activeCountryCode ||
      old.connected != connected ||
      old.radarPhase != radarPhase ||
      old.badgeText != badgeText ||
      old.landFill != landFill ||
      old.borderColor != borderColor ||
      old.badgeBg != badgeBg;
}
