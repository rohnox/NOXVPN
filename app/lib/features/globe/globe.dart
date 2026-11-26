import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/globe/globe_data.dart';
import '../../core/globe/globe_math.dart';
import '../../core/globe/quality.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';

/// Below this height the globe is not drawn at all (the zone gives way to everything else).
const double kGlobeMinHeight = 110;

/// What the globe shows.
enum GlobePhase { idle, connecting, connected, disconnecting }

/// Everything the painter reads. The widget's ticker mutates it and calls [touch]; nothing is
/// reallocated per frame.
class GlobeScene extends ChangeNotifier {
  GlobeScene({this.originLat = 35.6892, this.originLon = 51.3890});

  double centerLat = 18, centerLon = 50;

  /// 0..1: how much of each arc is drawn (grows while connecting, shrinks while disconnecting).
  double arcProgress = 0;

  /// Seconds; drives pulses, the ping ring and the slow breathing of the arcs.
  double time = 0;

  GlobePhase phase = GlobePhase.idle;
  double originLat, originLon;
  double? targetLat, targetLon;

  /// Set by the painter: true when the zone is too short to draw in.
  bool hidden = false;

  bool get hasTarget => targetLat != null && targetLon != null;

  void touch() => notifyListeners();
}

/// The dotted globe. Orthographic projection, front hemisphere only, land dots baked from
/// Natural Earth, atmosphere glow and soft shading in the theme's colours.
///
///  idle: slow rotation, no arcs. connecting: the view settles on the middle between origin and
///  target while arcs grow along the great circle and light pulses travel. connected: 3 thin arcs
///  with staggered pulses that breathe slowly, a ping ring on the target, a marker at the origin.
///  disconnecting: the arcs retract.
///
/// No touch handling (wrap it in IgnorePointer). [animate] false = a still globe with the arcs drawn.
/// 30 fps cap, quality tiers that step down on slow devices, ticker stops when the tab is hidden or
/// the zone is too short.
class Globe extends ConsumerStatefulWidget {
  const Globe({super.key, required this.phase, required this.originCountry, this.targetCountry, this.animate = true});

  final GlobePhase phase;
  final String originCountry;
  final String? targetCountry;
  final bool animate;

  @override
  ConsumerState<Globe> createState() => _GlobeState();
}

class _GlobeState extends ConsumerState<Globe> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _scene = GlobeScene();
  final _governor = QualityGovernor();
  Duration _last = Duration.zero;
  bool _timings = false;

  @override
  void initState() {
    super.initState();
    // animated: arcs grow in from nothing; still (reduced motion): drawn at once
    _applyInputs(snap: !widget.animate);
  }

  @override
  void didUpdateWidget(Globe old) {
    super.didUpdateWidget(old);
    final changed =
        old.phase != widget.phase ||
        old.originCountry != widget.originCountry ||
        old.targetCountry != widget.targetCountry;
    if (changed || old.animate != widget.animate) _applyInputs(snap: !widget.animate);
    _syncTicker();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.sizeOf(context); // a new size (rotation, split screen) may reveal a hidden globe
    _scene.hidden = false;
    _syncTicker();
  }

  void _applyInputs({required bool snap}) {
    final o = countryPoint(widget.originCountry) ?? tehran;
    final t = countryPoint(widget.targetCountry);
    _scene
      ..originLat = o.$1
      ..originLon = o.$2
      ..phase = widget.phase;
    if (t != null) {
      _scene
        ..targetLat = t.$1
        ..targetLon = t.$2;
    } else if (!widget.animate || _scene.arcProgress <= 0) {
      _scene
        ..targetLat = null
        ..targetLon = null;
    } // else: the arcs are still retracting toward the old target
    if (snap || !widget.animate) {
      final arcs = _scene.hasTarget && (widget.phase == GlobePhase.connected || widget.phase == GlobePhase.connecting);
      _scene.arcProgress = arcs ? 1 : 0;
      if (arcs) {
        final m = routeView(o.$1, o.$2, t!.$1, t.$2);
        _scene.centerLat = m.$1;
        _scene.centerLon = m.$2;
      } else {
        _scene.centerLat = 18;
        _scene.centerLon = o.$2; // a still globe looks at where the user is
      }
      _scene.touch();
    }
  }

  bool get _running => widget.animate && !_scene.hidden;

  void _syncTicker() {
    if (_running && !_ticker.isActive) {
      _last = Duration.zero;
      _addTimings();
      _ticker.start();
    } else if (!_running && _ticker.isActive) {
      _ticker.stop();
      _removeTimings();
    }
  }

  void _addTimings() {
    if (_timings) return;
    _timings = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void _removeTimings() {
    if (!_timings) return;
    _timings = false;
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
  }

  void _onTimings(List<ui.FrameTiming> timings) {
    for (final f in timings) {
      final ms = (f.buildDuration + f.rasterDuration).inMicroseconds / 1000;
      if (_governor.report(ms)) _scene.touch(); // painter reads the new tier
    }
  }

  void _tick(Duration elapsed) {
    if (_scene.hidden) {
      _syncTicker(); // too short to draw: stop scheduling frames
      return;
    }
    final frame = _governor.current.frame;
    if (elapsed - _last < frame) return;
    final dt = _last == Duration.zero ? 0.0 : (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _step(dt.clamp(0.0, .1), elapsed.inMicroseconds / 1e6);
    _scene.touch();
  }

  void _step(double dt, double now) {
    final s = _scene;
    s.time = now;
    final live = s.hasTarget && (s.phase == GlobePhase.connected || s.phase == GlobePhase.connecting);
    // arcs grow while connecting, stay while connected, retract otherwise
    if (live) {
      final speed = s.phase == GlobePhase.connecting ? 1 / 1.6 : 1 / 0.9;
      s.arcProgress = math.min(1, s.arcProgress + dt * speed);
    } else {
      s.arcProgress = math.max(0, s.arcProgress - dt / 0.8);
      if (s.arcProgress <= 0) {
        s.targetLat = null;
        s.targetLon = null;
      }
    }
    // the view: settle on the middle of the route, or turn slowly
    if (live) {
      final m = routeView(s.originLat, s.originLon, s.targetLat!, s.targetLon!);
      final k = 1 - math.exp(-3 * dt);
      s.centerLat += (m.$1 - s.centerLat) * k;
      s.centerLon += shortestDelta(s.centerLon, m.$2) * k;
    } else {
      final k = 1 - math.exp(-1.5 * dt);
      s.centerLat += (18 - s.centerLat) * k;
      s.centerLon = (s.centerLon + 4.5 * dt) % 360;
      if (s.centerLon > 180) s.centerLon -= 360;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _removeTimings();
    _scene.dispose();
    super.dispose();
  }

  GlobePainter? _painter;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final land = ref.watch(globeLandProvider).value;
    if (land == null) return const SizedBox.expand();
    final old = _painter;
    // buffers live as long as the painter: only a new theme or new land data makes a new one
    if (old == null || !identical(old.land, land) || !identical(old.tokens, t)) {
      _painter = GlobePainter(scene: _scene, land: land, governor: _governor, tokens: t);
    }
    return CustomPaint(
      painter: _painter,
      size: Size.zero, // no child: it fills the (tight) zone it is given and has no intrinsic height
    );
  }
}

/// Draws the scene. Buffers (projected dots, path, paints, shaders) live as long as the painter.
class GlobePainter extends CustomPainter {
  GlobePainter({required this.scene, required this.land, required this.governor, required this.tokens})
    : _near = Float32List(land.count * 2),
      _mid = Float32List(land.count * 2),
      _far = Float32List(land.count * 2),
      super(repaint: scene);

  final GlobeScene scene;
  final GlobeLand land;
  final QualityGovernor governor;
  final ThemeTokens tokens;

  final Float32List _near, _mid, _far;
  final _rot = ViewRotation();
  final _p = List<double>.filled(3, 0);
  final _a = List<double>.filled(3, 0);
  final _b = List<double>.filled(3, 0);
  final _m = List<double>.filled(3, 0);
  final _path = Path();
  final _dotPaint = Paint()
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final _fill = Paint();

  ui.Shader? _glow, _sphere;
  double _shaderRadius = -1;
  ThemeTokens? _shaderTokens;

  /// The glow ends inside the zone (the globe is 0.96 of the half-size), so it is never cut off; the ring is thin
  /// (about 2 % of the diameter) so it does not waste space.
  static const _glowReach = 1.04;

  static const _segments = 44;
  static const _arcCount = 3;

  void _prepareShaders(Offset c, double r) {
    if (_shaderRadius == r && identical(_shaderTokens, tokens) && _sphere != null) return;
    _shaderRadius = r;
    _shaderTokens = tokens;
    _glow = ui.Gradient.radial(
      c,
      r * _glowReach,
      [
        tokens.a1.withValues(alpha: 0),
        tokens.a1.withValues(alpha: .0),
        tokens.a1.withValues(alpha: .30),
        tokens.a1.withValues(alpha: 0),
      ],
      const [0, .83, .90, 1],
    );
    _sphere = ui.Gradient.radial(
      c + Offset(-r * .35, -r * .4),
      r * 1.5,
      [tokens.hi.withValues(alpha: .95), tokens.base.withValues(alpha: .96)],
      const [0, 1],
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    scene.hidden = size.height < kGlobeMinHeight;
    if (scene.hidden || size.width <= 0) return;
    final tier = governor.current;
    final r = math.min(size.width, size.height) / 2 * .96;
    final c = Offset(size.width / 2, size.height / 2);
    _prepareShaders(c, r);
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    if (tier.glow) {
      canvas.drawCircle(c, r * _glowReach, _fill..shader = _glow);
    }
    if (tier.shading) {
      // soft light from the upper left, shadow toward the lower right
      canvas.drawCircle(c, r, _fill..shader = _sphere);
    } else {
      canvas.drawCircle(
        c,
        r,
        _fill
          ..shader = null
          ..color = tokens.card,
      );
    }
    _fill.shader = null;

    _rot.set(scene.centerLat, scene.centerLon);
    _drawDots(canvas, c, r, tier.dotStride);
    _drawRoute(canvas, c, r);
    canvas.restore();
  }

  void _drawDots(Canvas canvas, Offset c, double r, int stride) {
    var nn = 0, nm = 0, nf = 0;
    final xyz = land.xyz;
    for (var i = 0; i < land.count; i += stride) {
      final x = xyz[i * 3], y = xyz[i * 3 + 1], z = xyz[i * 3 + 2];
      final z1 = _rot.rz1(x, z);
      final depth = _rot.rz(y, z1);
      if (depth <= 0) continue; // back hemisphere: never drawn
      final sx = (c.dx + _rot.rx(x, z) * r).toDouble();
      final sy = (c.dy - _rot.ry(y, z1) * r).toDouble();
      if (depth > .55) {
        _near[nn++] = sx;
        _near[nn++] = sy;
      } else if (depth > .22) {
        _mid[nm++] = sx;
        _mid[nm++] = sy;
      } else {
        _far[nf++] = sx;
        _far[nf++] = sy;
      }
    }
    final w = math.max(1.4, r / 78);
    _dotPaint
      ..color = tokens.a1.withValues(alpha: .34)
      ..strokeWidth = w * .8;
    if (nf > 0) canvas.drawRawPoints(ui.PointMode.points, Float32List.sublistView(_far, 0, nf), _dotPaint);
    _dotPaint
      ..color = tokens.a1.withValues(alpha: .62)
      ..strokeWidth = w;
    if (nm > 0) canvas.drawRawPoints(ui.PointMode.points, Float32List.sublistView(_mid, 0, nm), _dotPaint);
    _dotPaint
      ..color = tokens.a2.withValues(alpha: .95)
      ..strokeWidth = w * 1.15;
    if (nn > 0) canvas.drawRawPoints(ui.PointMode.points, Float32List.sublistView(_near, 0, nn), _dotPaint);
  }

  /// Screen position of unit vector (x, y, z) at [radius]; null when hidden behind the globe.
  Offset? _screen(Offset c, double r, double x, double y, double z, double radius) {
    if (!_rot.project(x, y, z, radius, _p, 0)) return null;
    return Offset(c.dx + _p[0] * r, c.dy + _p[1] * r);
  }

  void _drawRoute(Canvas canvas, Offset c, double r) {
    final s = scene;
    final live = s.phase == GlobePhase.connected || s.phase == GlobePhase.connecting;
    // origin marker: always when visible, ringing while connecting
    latLonToUnit(s.originLat, s.originLon, _a);
    final o = _screen(c, r, _a[0], _a[1], _a[2], 1);
    if (o != null && (live || s.arcProgress > .001)) {
      _fill
        ..shader = null
        ..color = tokens.tx;
      canvas.drawCircle(o, math.max(2.2, r / 55), _fill);
      if (s.phase == GlobePhase.connecting) {
        final ph = (s.time * .8) % 1.0;
        _line
          ..color = tokens.tx.withValues(alpha: 1 - ph)
          ..strokeWidth = 1.2;
        canvas.drawCircle(o, r * (.03 + .06 * ph), _line);
      }
    }
    if (!s.hasTarget || s.arcProgress <= .001) return;
    latLonToUnit(s.targetLat!, s.targetLon!, _b);
    final angle = angularDistance(s.originLat, s.originLon, s.targetLat!, s.targetLon!);
    final baseLift = arcLift(angle);
    const mult = [1.0, .5, 1.55];
    final connected = s.phase == GlobePhase.connected && s.arcProgress >= .999;
    final arcs = s.phase == GlobePhase.connecting || s.arcProgress < .999 ? 1 : _arcCount;
    for (var k = 0; k < arcs; k++) {
      final breathe = 1 + .06 * math.sin(2 * math.pi * s.time / 6 + k * 2.1);
      final lift = baseLift * mult[k] * breathe;
      _path.reset();
      var pen = false;
      final steps = math.max(2, (_segments * s.arcProgress).ceil());
      for (var i = 0; i <= steps; i++) {
        final t = s.arcProgress * i / steps;
        slerp(_a, _b, t, _m);
        final pt = _screen(c, r, _m[0], _m[1], _m[2], arcRadius(t, lift));
        if (pt == null) {
          pen = false;
          continue;
        }
        if (pen) {
          _path.lineTo(pt.dx, pt.dy);
        } else {
          _path.moveTo(pt.dx, pt.dy);
          pen = true;
        }
      }
      final alpha = k == 0 ? 1.0 : .7;
      _line
        ..color = tokens.a2.withValues(alpha: .20 * alpha)
        ..strokeWidth = math.max(3.0, r / 40);
      canvas.drawPath(_path, _line);
      _line
        ..color = tokens.a2.withValues(alpha: .95 * alpha)
        ..strokeWidth = math.max(1.1, r / 110);
      canvas.drawPath(_path, _line);

      // light pulses travelling origin -> target, staggered between the arcs
      final head = ((s.time * .42 + k * .31) % 1.0) * s.arcProgress;
      for (var j = 0; j < 6; j++) {
        final t = head - j * .022 * s.arcProgress.clamp(.4, 1.0);
        if (t < 0) continue;
        slerp(_a, _b, t, _m);
        final pt = _screen(c, r, _m[0], _m[1], _m[2], arcRadius(t, lift));
        if (pt == null) continue;
        _fill
          ..shader = null
          ..color = tokens.tx.withValues(alpha: (1 - j / 6) * .95 * alpha);
        canvas.drawCircle(pt, math.max(1.0, r / 70) * (1 - j * .1), _fill);
      }
    }

    if (connected) _drawPing(canvas, c, r);
  }

  /// A soft ring that spreads from the target on the surface (foreshortened like the sphere).
  void _drawPing(Canvas canvas, Offset c, double r) {
    final s = scene;
    latLonToUnit(s.targetLat!, s.targetLon!, _b);
    if (!_rot.project(_b[0], _b[1], _b[2], 1, _p, 0) || _p[2] <= 0) return;
    final center = Offset(c.dx + _p[0] * r, c.dy + _p[1] * r);
    _fill
      ..shader = null
      ..color = tokens.a2;
    canvas.drawCircle(center, math.max(2.6, r / 48), _fill);
    final ph = (s.time / 2.2) % 1.0;
    final rho = r * (.04 + .17 * ph);
    final radial = math.atan2(_p[1], _p[0]);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(radial);
    // along the radial direction the circle is squeezed by the depth (cos of the angle to the viewer)
    final squeeze = _p[2].clamp(.15, 1.0);
    _line
      ..color = tokens.a2.withValues(alpha: (1 - ph) * .85)
      ..strokeWidth = math.max(1.2, r / 90);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 2 * rho * squeeze, height: 2 * rho), _line);
    canvas.restore();
  }

  @override
  bool shouldRepaint(GlobePainter old) => old.tokens != tokens || old.land != land;
}
