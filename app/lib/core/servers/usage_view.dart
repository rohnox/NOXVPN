import 'server_repository.dart';

/// How a usage figure should look: normal, low (amber) or finished (error).
enum UsageLevel { normal, low, finished }

/// One segment of the usage box. [value] null = unlimited (∞).
class UsageSegment {
  const UsageSegment(this.value, this.level);

  final int? value;
  final UsageLevel level;

  bool get unlimited => value == null;
}

/// What the Home usage box shows, from the `subscription-userinfo` numbers the panel sent
/// (upload, download, total, expire). Nothing is invented: a figure the panel did not send is
/// absent, not "0".
class UsageView {
  const UsageView({this.days, this.data});

  /// Remaining days = ceil((expire - now) / 86400); `value` null = no expiry (expire = 0).
  final UsageSegment? days;

  /// Remaining traffic = total - upload - download in bytes; `value` null = unlimited (total = 0).
  final UsageSegment? data;

  /// Both unlimited: one clean "∞ Unlimited" box.
  bool get fullyUnlimited => (days?.unlimited ?? false) && (data?.unlimited ?? false);

  bool get isEmpty => days == null && data == null;

  UsageLevel get worst =>
      [days?.level ?? UsageLevel.normal, data?.level ?? UsageLevel.normal].reduce((a, b) => a.index >= b.index ? a : b);

  /// Low = 3 days or less, or under 10 percent of the traffic left.
  static UsageView of(SubscriptionRow sub, DateTime now) {
    final u = sub.usage;
    UsageSegment? days, data;

    final expire = u.expire;
    if (expire != null) {
      if (u.unlimitedTime) {
        days = const UsageSegment(null, UsageLevel.normal);
      } else {
        final secs = expire.difference(now).inSeconds;
        final d = secs <= 0 ? 0 : (secs / 86400).ceil();
        days = UsageSegment(d, d <= 0 ? UsageLevel.finished : (d <= 3 ? UsageLevel.low : UsageLevel.normal));
      }
    }

    final total = u.total;
    if (total != null) {
      if (u.unlimitedData) {
        data = const UsageSegment(null, UsageLevel.normal);
      } else {
        final left = (total - (u.used ?? 0)).clamp(0, total);
        data = UsageSegment(
          left,
          left <= 0 ? UsageLevel.finished : (left / total < .10 ? UsageLevel.low : UsageLevel.normal),
        );
      }
    }
    return UsageView(days: days, data: data);
  }
}
