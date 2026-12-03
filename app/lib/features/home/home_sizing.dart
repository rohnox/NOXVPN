import 'dart:math' as math;

/// Reference design size (dp). Everything below is tuned for 360 x 780 and scaled by the rules in
/// [homeSizing].
const homeReferenceSize = (width: 360.0, height: 780.0);

/// The content column is never wider than this; on tablets and unfolded foldables it is centred.
const homeMaxContentWidth = 440.0;

/// The free zone under the config box (down to the bottom menu): button 64 + 6 gap + Ping pill 34 + 12.
const homeButtonZone = 116.0;

/// Height of the usage pill.
const homeUsageHeight = 37.0;

/// One of the 4 gaps between banner / usage pill / globe / config box / button zone.
const homeGap = 10.0;

const _globeMin = 156.0, _globeFloor = 176.0, _globeCap = 260.0;
const _boxMin = 150.0, _boxCap = 192.0;

/// The result of [homeSizing] (all dp).
class HomeSizing {
  const HomeSizing({required this.globe, required this.box, required this.gap, required this.scrolls});

  /// Height (= width) of the globe zone.
  final double globe;

  /// Height of the config box.
  final double box;

  /// The gap between the stacked parts (10 dp, up to +50 % on a tall screen).
  final double gap;

  /// True when even the tight layout does not fit: the content scrolls (it never overlaps the button zone).
  final bool scrolls;

  /// Everything stacked, as a column: banner + usage + globe + box + zone + 4 gaps.
  double total(double banner, [double usage = homeUsageHeight]) =>
      banner + usage + globe + box + homeButtonZone + 4 * gap;

  @override
  String toString() =>
      'HomeSizing(globe ${globe.toStringAsFixed(1)}, box ${box.toStringAsFixed(1)}, gap $gap, scrolls $scrolls)';
}

/// Sizes the Home parts. Pure: no widgets, no context.
///
/// * [availableHeight] - from the top safe area to the top of the bottom menu.
/// * [bannerHeight] - the announcement banner's measured height, 0 when there is none (its own bottom
///   margin included).
/// * [contentWidth] - width of the content column (already capped at [homeMaxContentWidth]).
/// * [usageHeight] - the usage pill's measured height (about 37 dp; bigger with big text).
/// * [fontScale] - the system text scale as the config box sees it (capped at 1.3 by the caller): a bigger
///   text lets the box grow, up to 1.25 x, before the globe shrinks.
///
/// 1. Normal: globe = clamp(0.55 B, 176, min(260, 0.76 width)); box = clamp(B - globe, 150, 192).
/// 2. Tight: the box shrinks first (compact layout, down to 150), then the globe down to 156; if it still
///    does not fit, the content scrolls.
/// 3. Tall: the globe grows to its cap, then the box to its cap, then the rest becomes extra spacing
///    (at most +50 % of each gap).
HomeSizing homeSizing({
  required double availableHeight,
  required double bannerHeight,
  required double contentWidth,
  double usageHeight = homeUsageHeight,
  double fontScale = 1,
}) {
  // the box may grow with the text, to 1.25 x
  final k = (1 + (fontScale - 1) * .8).clamp(1.0, 1.25);
  final boxMin = _boxMin * k, boxCap = _boxCap * k;
  final fixed = bannerHeight + usageHeight + homeButtonZone;
  final b = availableHeight - fixed - 4 * homeGap;
  final globeCap = math.min(_globeCap, .76 * contentWidth);

  var globe = (.55 * b).clamp(math.min(_globeFloor, globeCap), globeCap).toDouble();
  var box = (b - globe).clamp(boxMin, boxCap).toDouble();
  var gap = homeGap;
  var scrolls = false;

  if (globe + box > b) {
    // tight: box first (already at its minimum when B - globe < boxMin), then the globe
    box = math.max(boxMin, math.min(box, b - globe));
    if (globe + box > b) globe = math.max(_globeMin, b - box);
    scrolls = globe + box > b + .5;
  } else {
    // tall: the globe is at its cap or the box is; the rest is spread as spacing, at most +50 %
    final rest = b - globe - box;
    gap = homeGap + math.min(rest, 4 * homeGap * .5) / 4;
  }
  return HomeSizing(globe: globe, box: box, gap: gap, scrolls: scrolls);
}
