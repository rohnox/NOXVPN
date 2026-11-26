import 'dart:math' as math;

/// Pure math of the 3D globe (orthographic projection, great circles). Everything here writes
/// into caller-owned buffers or returns plain numbers: nothing allocates per frame.
const _deg = math.pi / 180;

double toRad(double deg) => deg * _deg;
double toDeg(double rad) => rad / _deg;

/// Latitude / longitude (degrees) -> unit vector, written to out[o], out[o+1], out[o+2].
/// Axes: x east, y north, z toward the viewer when the view is centred on (0, 0).
void latLonToUnit(double latDeg, double lonDeg, List<double> out, [int o = 0]) {
  final la = latDeg * _deg, lo = lonDeg * _deg;
  final c = math.cos(la);
  out[o] = c * math.sin(lo);
  out[o + 1] = math.sin(la);
  out[o + 2] = c * math.cos(lo);
}

/// Unit vector -> (latitude, longitude) in degrees.
(double, double) unitToLatLon(double x, double y, double z) =>
    (math.asin(y.clamp(-1.0, 1.0)) / _deg, math.atan2(x, z) / _deg);

/// Angle between two points on the sphere, in radians (0..pi).
double angularDistance(double lat1, double lon1, double lat2, double lon2) {
  final a = List<double>.filled(3, 0), b = List<double>.filled(3, 0);
  latLonToUnit(lat1, lon1, a);
  latLonToUnit(lat2, lon2, b);
  return math.acos((a[0] * b[0] + a[1] * b[1] + a[2] * b[2]).clamp(-1.0, 1.0));
}

/// Rotation that brings (centerLat, centerLon) in front of the viewer with north up:
/// yaw about the polar axis, then pitch about the east axis. Holds the 6 numbers it needs.
class ViewRotation {
  ViewRotation();

  double _cy = 1, _sy = 0, _cp = 1, _sp = 0;

  void set(double centerLat, double centerLon) {
    final yaw = centerLon * _deg, pitch = centerLat * _deg;
    _cy = math.cos(yaw);
    _sy = math.sin(yaw);
    _cp = math.cos(pitch);
    _sp = math.sin(pitch);
  }

  /// Rotated x (screen right), y (screen up) and z (toward the viewer: > 0 is the front).
  double rx(double x, double z) => x * _cy - z * _sy;

  double rz1(double x, double z) => x * _sy + z * _cy;

  double ry(double y, double z1) => y * _cp - z1 * _sp;

  double rz(double y, double z1) => y * _sp + z1 * _cp;

  /// Projects unit-vector (x, y, z) scaled by [radius] (1 = on the surface, > 1 = lifted above it).
  /// Returns false when the point is hidden behind the globe. Writes screen offsets in
  /// units of the globe radius (x right, y DOWN) to out[o], out[o+1] and depth to out[o+2].
  bool project(double x, double y, double z, double radius, List<double> out, int o) {
    final z1 = rz1(x, z);
    final px = rx(x, z) * radius;
    final py = ry(y, z1) * radius;
    final pz = rz(y, z1) * radius;
    out[o] = px;
    out[o + 1] = -py;
    out[o + 2] = pz;
    if (pz >= 0) return true;
    // behind the disc, but a lifted point can still stick out past the silhouette
    return px * px + py * py > 1;
  }
}

/// Point at fraction [t] (0..1) on the great circle from unit vector a to b, written to out[o..o+2].
void slerp(List<double> a, List<double> b, double t, List<double> out, [int o = 0]) {
  final dot = (a[0] * b[0] + a[1] * b[1] + a[2] * b[2]).clamp(-1.0, 1.0);
  final w = math.acos(dot);
  if (w < 1e-6) {
    out[o] = a[0];
    out[o + 1] = a[1];
    out[o + 2] = a[2];
    return;
  }
  final s = math.sin(w);
  final k1 = math.sin((1 - t) * w) / s, k2 = math.sin(t * w) / s;
  out[o] = a[0] * k1 + b[0] * k2;
  out[o + 1] = a[1] * k1 + b[1] * k2;
  out[o + 2] = a[2] * k1 + b[2] * k2;
}

/// How high an arc rises above the surface at its middle, as a fraction of the globe radius:
/// short hops stay low, long ones rise more (capped).
double arcLift(double angle) => 0.05 + 0.20 * (angle / math.pi).clamp(0.0, 1.0);

/// Radius factor along the arc at fraction [t]: 1 at both ends, 1 + lift in the middle.
double arcRadius(double t, double lift) => 1 + lift * math.sin(math.pi * t);

/// Shortest signed way from angle a to b in degrees, (-180, 180].
double shortestDelta(double a, double b) {
  var d = (b - a) % 360;
  if (d > 180) d -= 360;
  if (d <= -180) d += 360;
  return d;
}

/// The view centre that shows both points: the middle of the great circle between them.
(double, double) midpoint(double lat1, double lon1, double lat2, double lon2) {
  final a = List<double>.filled(3, 0), b = List<double>.filled(3, 0), m = List<double>.filled(3, 0);
  latLonToUnit(lat1, lon1, a);
  latLonToUnit(lat2, lon2, b);
  final dot = a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  if (dot < -0.9999) return (lat1, lon1); // antipodal: any side is as good as the other
  slerp(a, b, .5, m);
  return unitToLatLon(m[0], m[1], m[2]);
}

/// Where to look to show a route: the middle of the great circle, then tilted so the camera sits a
/// little to the south. Looking straight down on the middle would hide the arcs' height (they rise
/// toward the viewer); with the tilt they bulge upward on screen. Both ends stay in view.
(double, double) routeView(double lat1, double lon1, double lat2, double lon2) {
  final m = midpoint(lat1, lon1, lat2, lon2);
  final d = toDeg(angularDistance(lat1, lon1, lat2, lon2));
  final tilt = (26 - d * .12).clamp(12.0, 24.0);
  return ((m.$1 - tilt).clamp(-80.0, 80.0), m.$2);
}
