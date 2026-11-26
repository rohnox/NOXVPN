import 'dart:math' as math;
import 'dart:ui';

import '../servers/servers_controller.dart';
import '../servers/usage_view.dart';

/// Where the floating connect button may sit: the top-left corner of the button moves inside this.
class FabGeometry {
  const FabGeometry({required this.area, required this.size, required this.margin, this.reserveBelow = 0});

  /// The room for the button: inside the safe area, above the bottom menu (with a small gap).
  final Rect area;

  /// Button diameter in dp.
  final double size;

  /// Distance to the left / right screen edge.
  final double margin;

  /// Room kept free under the button for its Ping pill (gap + pill + a small gap). It is the same
  /// whether or not the pill is visible, so the button never jumps when the pill appears.
  final double reserveBelow;

  double get minX => area.left + margin;
  double get maxX => math.max(minX, area.right - margin - size);
  double get minY => area.top;
  double get maxY => math.max(minY, area.bottom - size - reserveBelow);

  /// Top-left corner for the stored fractions (0..1 of the room on each axis).
  Offset positionFor(double fx, double fy) =>
      Offset(minX + fx.clamp(0.0, 1.0) * (maxX - minX), minY + fy.clamp(0.0, 1.0) * (maxY - minY));

  Offset clamp(Offset p) => Offset(p.dx.clamp(minX, maxX), p.dy.clamp(minY, maxY));

  /// The fractions to store for a top-left corner (inverse of [positionFor]).
  (double, double) fractionsOf(Offset p) {
    final w = maxX - minX, h = maxY - minY;
    return (w <= 0 ? 1.0 : ((p.dx - minX) / w).clamp(0.0, 1.0), h <= 0 ? 0.0 : ((p.dy - minY) / h).clamp(0.0, 1.0));
  }

  /// The edge a released button settles on: the nearest one, looking a little ahead along the
  /// fling ([velocityX] in px/s) like iOS does.
  double snapX(double x, double velocityX) {
    final projected = x + velocityX * .12;
    return projected < (minX + maxX) / 2 ? minX : maxX;
  }
}

/// A tap is a tap until the finger has moved this far (dp); beyond it the touch is a drag.
const fabTapSlop = 6.0;

/// True when the touch moved far enough from where it started to count as a drag.
bool isFabDrag(Offset start, Offset now) => (now - start).distance >= fabTapSlop;

/// The button is locked ("disabled") while the subscription the selected server belongs to has
/// run out: no days or no traffic left. Single configs and files are never locked.
bool fabLocked(ServersState s, DateTime now) => fabLockedSubscriptionId(s, now) != null;

/// The id of the run-out subscription that locks the button, or null when it is not locked.
int? fabLockedSubscriptionId(ServersState s, DateTime now) {
  final subId = s.selected?.subscriptionId ?? (s.group is SubscriptionGroup ? s.activeSubscription?.id : null);
  if (subId == null) return null;
  final sub = s.subscriptions.where((x) => x.id == subId).firstOrNull;
  if (sub == null) return null;
  final view = UsageView.of(sub, now);
  return !view.isEmpty && view.worst == UsageLevel.finished ? subId : null;
}

/// Latency colour classes of the Ping pill: green under 150 ms, amber up to 300, red above.
enum PingClass { good, medium, bad }

PingClass pingClassOf(int ms) => ms < 150 ? PingClass.good : (ms <= 300 ? PingClass.medium : PingClass.bad);
