import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/advanced/advanced_settings.dart';
import '../../core/map/country_coords.g.dart';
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

/// Offline, zero-CDN 2D Natural Earth I world map background with:
/// - Smooth camera pan to the active server's geographic location
/// - Solid matte land silhouettes (`#263042`) with crisp coastal outlines (`#36445C`)
/// - Clipped emerald radial aura over land around the active server
/// - Animated dashed route arc from origin to destination when connected
/// - Glowing emerald radar pin + compact floating `IP • CC` / `CC` badge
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
          // Top & bottom vignette + radial edge darkening for crisp readability of header & cards
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xDB060A12),
                    Color(0x1A060A12),
                    Color(0x08060A12),
                    Color(0xCC060A12),
                    Color(0xFA060A12),
                  ],
                  stops: [0.0, 0.18, 0.50, 0.82, 1.0],
                ),
              ),
            ),
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.4),
                  radius: 1.05,
                  colors: [Colors.transparent, Color(0x85060A12)],
                  stops: [0.38, 1.0],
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

  static final List<List<(double, double)>> _projectedRings = [
    for (final poly in _worldPolygons) [for (final pt in poly) projectNaturalEarth(pt.$1, pt.$2)],
  ];

  Offset _toScreen(double px, double py, double anchorX, double anchorY, double scale) =>
      Offset(anchorX + (px - camX) * scale, anchorY - (py - camY) * scale);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.max(size.width, 320.0) * 0.44;
    final anchorX = size.width * 0.5;
    final anchorY = size.height * 0.24;

    final pinProj = projectNaturalEarth(pinLon, pinLat);
    final pinPos = _toScreen(pinProj.$1, pinProj.$2, anchorX, anchorY, scale);

    // 1. Unified matte land silhouettes (Natural Earth I, Antarctica excluded)
    final landPath = Path();
    for (final ring in _projectedRings) {
      if (ring.length < 3) continue;
      final first = _toScreen(ring[0].$1, ring[0].$2, anchorX, anchorY, scale);
      landPath.moveTo(first.dx, first.dy);
      for (var i = 1; i < ring.length; i++) {
        final p = _toScreen(ring[i].$1, ring[i].$2, anchorX, anchorY, scale);
        landPath.lineTo(p.dx, p.dy);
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
        ..strokeWidth = 0.8
        ..strokeJoin = StrokeJoin.round,
    );

    // Emerald glow clipped strictly to land surrounding the active server
    canvas.clipPath(landPath);
    final glowRadius = connected ? 94.0 : 64.0;
    final glowRect = Rect.fromCircle(center: pinPos, radius: glowRadius);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color(connected ? 0x5C10B981 : 0x2E10B981),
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
    final pulseR = 6.5 + pulse * 13.5;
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

    // 4. Floating capsule badge right above the emerald pin
    final label = badgeText?.trim();
    if (label != null && label.isNotEmpty) {
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Color(0xFF6EE7B7),
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: size.width - 40);

      final boxW = tp.width + 16;
      const boxH = 20.0;
      final boxX = (pinPos.dx - boxW / 2).clamp(12.0, size.width - boxW - 12.0);
      final boxY = (pinPos.dy - 33).clamp(8.0, size.height - boxH - 8.0);
      final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(boxX, boxY, boxW, boxH), const Radius.circular(10));

      canvas.drawRRect(rrect, Paint()..color = const Color(0xE0080D18));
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

/// Curated offline Natural Earth 110m-grade continent & major island polygons as (lon, lat) degrees.
/// Antarctica is intentionally omitted to match the clean dark-glass framing.
const List<List<(double, double)>> _worldPolygons = [
  // North & Central America
  [
    (-166, 65),
    (-162, 70),
    (-141, 70),
    (-126, 70),
    (-110, 69),
    (-95, 70),
    (-82, 66),
    (-94, 59),
    (-82, 53),
    (-78, 62),
    (-65, 60),
    (-56, 52),
    (-60, 46),
    (-67, 45),
    (-70, 42),
    (-75, 39),
    (-76, 35),
    (-81, 31),
    (-80, 25),
    (-82, 26),
    (-84, 30),
    (-90, 29),
    (-97, 26),
    (-97, 21),
    (-91, 18),
    (-87, 21),
    (-88, 16),
    (-83, 14),
    (-83, 10),
    (-78, 8),
    (-82, 8),
    (-86, 11),
    (-92, 14),
    (-99, 16),
    (-105, 20),
    (-109, 25),
    (-112, 31),
    (-110, 23),
    (-115, 29),
    (-117, 33),
    (-122, 37),
    (-124, 42),
    (-124, 48),
    (-130, 54),
    (-138, 59),
    (-148, 60),
    (-156, 57),
    (-162, 56),
    (-165, 61),
  ],
  // Greenland
  [
    (-44, 60),
    (-52, 64),
    (-54, 71),
    (-61, 76),
    (-50, 82),
    (-30, 83),
    (-18, 81),
    (-20, 74),
    (-24, 68),
    (-36, 65),
  ],
  // Baffin & Arctic islands
  [
    (-78, 63),
    (-84, 70),
    (-74, 73),
    (-64, 67),
    (-67, 62),
  ],
  // Cuba
  [
    (-84.5, 22),
    (-80, 23),
    (-74.5, 20.2),
    (-77, 19.8),
    (-82, 21.5),
  ],
  // South America
  [
    (-78, 9),
    (-74, 11),
    (-67, 11),
    (-60, 8),
    (-52, 5),
    (-49, 0),
    (-41, -3),
    (-35, -6),
    (-35, -10),
    (-39, -15),
    (-41, -22),
    (-48, -26),
    (-52, -33),
    (-57, -36),
    (-63, -40),
    (-65, -46),
    (-68, -53),
    (-72, -54),
    (-75, -48),
    (-73, -38),
    (-71, -28),
    (-71, -18),
    (-77, -12),
    (-81, -5),
    (-80, 1),
    (-78, 5),
  ],
  // Eurasia (Europe + Middle East + Asia)
  [
    // Iberia & Western Europe
    (-9, 37),
    (-9, 43),
    (-2, 43.5),
    (-4.5, 48),
    (2, 51),
    (5, 53),
    (8.5, 54),
    (8, 57),
    (10.5, 57.5),
    (10, 54.5),
    (14, 54),
    (19, 55),
    (21, 56),
    (24, 57),
    (24.5, 59.5),
    (28, 60.5),
    // Scandinavia
    (21, 61),
    (21, 65),
    (18, 63),
    (16, 57),
    (13, 55.5),
    (11, 59),
    (6, 58.5),
    (5, 62),
    (11, 65),
    (17, 69),
    (25, 71),
    (31, 70),
    // Northern Russia & Siberia
    (40, 67),
    (45, 67),
    (55, 68),
    (68, 70),
    (73, 73),
    (86, 74),
    (104, 77),
    (115, 73),
    (132, 72),
    (150, 71),
    (172, 69),
    (178, 66),
    // Far East Russia & Kamchatka
    (170, 62),
    (162, 60),
    (162, 55),
    (156, 51),
    (156, 57),
    (148, 59),
    (140, 54),
    (136, 45),
    (131, 42.5),
    // Korea
    (129, 38),
    (129, 35),
    (126.5, 34.5),
    (126, 38),
    // China & SE Asia
    (124, 40),
    (119, 39),
    (122, 37),
    (120, 34),
    (122, 31),
    (120, 26),
    (114, 22),
    (108, 21),
    (109, 13),
    (105, 9),
    (101, 13),
    (100, 8),
    (104, 1.5),
    (100, 5),
    (98, 12),
    (96, 16),
    (92, 22),
    // India
    (88, 22),
    (85, 19),
    (80, 14),
    (78, 8),
    (74, 15),
    (72.5, 21),
    (68.5, 23),
    // Pakistan, Iran, Arabian Peninsula
    (66, 25),
    (61, 25),
    (56.5, 27),
    (52, 28),
    (49, 30),
    (50, 26),
    (54, 24),
    (59.5, 22.5),
    (55, 17),
    (49, 14),
    (44, 12.5),
    (42, 16),
    (39, 22),
    (35, 28),
    (32.5, 30),
    // Levant & Turkey
    (35.5, 33),
    (36, 36.5),
    (32, 36.5),
    (27, 37),
    (26, 40),
    (29, 41.2),
    (35, 42),
    (41.5, 41.5),
    (38, 44.5),
    (33, 45.5),
    (30, 46),
    (28, 42),
    // Greece, Balkans, Italy, Mediterranean
    (24, 40.5),
    (23, 37),
    (20, 39.5),
    (17, 43),
    (13.5, 45.5),
    (14, 42),
    (18, 40),
    (15.5, 38),
    (12, 42),
    (9, 44.3),
    (5, 43.3),
    (3, 42),
    (0, 39),
    (-5.5, 36),
  ],
  // Great Britain
  [
    (-5.5, 50),
    (-3, 51.5),
    (-5, 52),
    (-3, 53.5),
    (-5, 55),
    (-5.8, 57.5),
    (-3, 58.6),
    (-1.8, 57.5),
    (-1.5, 55),
    (1.7, 52.5),
    (1.2, 51),
    (-2, 50.5),
  ],
  // Ireland
  [
    (-9.8, 51.5),
    (-10, 53.8),
    (-7.5, 55.2),
    (-5.8, 54.5),
    (-6.2, 52.2),
  ],
  // Iceland
  [
    (-24, 65),
    (-22, 66.3),
    (-15, 66.2),
    (-13.8, 64.5),
    (-19, 63.5),
    (-22.5, 64),
  ],
  // Africa
  [
    (-6, 35.8),
    (3, 36.8),
    (10.5, 37),
    (11, 33),
    (15, 32),
    (20, 32.5),
    (25, 31.5),
    (32.5, 31),
    (35, 25),
    (38, 19),
    (43, 12),
    (51, 11.5),
    (49, 6),
    (41, -2),
    (39.5, -8),
    (40.5, -15),
    (35, -20),
    (32.8, -26),
    (28, -33),
    (20, -34.8),
    (18, -32),
    (15, -26),
    (12, -17),
    (13, -10),
    (11, -3),
    (9, 4),
    (3, 6.4),
    (-4, 5),
    (-8, 4.5),
    (-13, 8.5),
    (-17.4, 14.7),
    (-16, 20),
    (-13, 27),
    (-9.5, 31.5),
  ],
  // Madagascar
  [
    (49.2, -12),
    (50.3, -16),
    (47, -25),
    (44, -25),
    (44, -19),
    (46.5, -15),
  ],
  // Japan (Honshu + Hokkaido)
  [
    (130.5, 31.5),
    (131, 34),
    (136, 34.5),
    (140.5, 35.5),
    (141.8, 39.5),
    (145, 43.3),
    (142, 45.2),
    (140, 42),
    (139.5, 38),
    (136, 36.8),
    (131, 34.5),
    (129.5, 32.8),
  ],
  // Taiwan
  [
    (120.2, 22),
    (121.5, 25.2),
    (121.8, 24),
    (120.9, 21.9),
  ],
  // Philippines
  [
    (120, 18.5),
    (122.4, 18),
    (124, 13),
    (126.2, 7.5),
    (124, 6),
    (122, 9),
    (120.2, 14.5),
  ],
  // Sumatra
  [
    (95.3, 5.5),
    (99.5, 3),
    (104.5, -2),
    (105.6, -5.8),
    (103.5, -5.5),
    (100, -1),
    (96, 3.5),
  ],
  // Java
  [
    (105.5, -6.2),
    (114.4, -8),
    (114, -8.7),
    (106, -7),
  ],
  // Borneo
  [
    (109.2, 1.5),
    (115.5, 5),
    (118.8, 5.5),
    (117.5, -3.5),
    (111.5, -3.2),
    (109.5, -1),
  ],
  // New Guinea
  [
    (131, -1.5),
    (136, -1.8),
    (141, -2.5),
    (147, -6.5),
    (150.5, -10.2),
    (147, -9.5),
    (141, -8.5),
    (136, -4.5),
    (132.5, -3.5),
  ],
  // Sri Lanka
  [
    (80, 9.7),
    (81.8, 7.5),
    (80.6, 6),
    (79.8, 7.5),
  ],
  // Australia
  [
    (114, -22),
    (122, -18),
    (130, -12),
    (136, -12.5),
    (137, -15.5),
    (141.5, -15.5),
    (142.5, -11),
    (146, -18),
    (150.5, -23),
    (153.5, -28),
    (150, -37.5),
    (144, -38.5),
    (138, -35.5),
    (131, -31.8),
    (122, -33.8),
    (115, -34.2),
    (113.5, -26),
  ],
  // Tasmania
  [
    (144.8, -40.8),
    (148.2, -41),
    (147, -43.5),
    (145.3, -42.5),
  ],
  // New Zealand (North + South Island)
  [
    (173, -34.8),
    (178.4, -37.7),
    (175.5, -41.3),
    (174, -39),
  ],
  [
    (174, -41.2),
    (172.5, -43.5),
    (168.5, -46.5),
    (166.5, -45.5),
    (171, -42.5),
  ],
];
