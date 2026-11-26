/// One quality level of the globe.
class GlobeTier {
  const GlobeTier({required this.dotStride, required this.fps, required this.glow, required this.shading});

  /// 1 = every land dot, 2 = every second one...
  final int dotStride;

  /// Frame cap (the globe never draws more often than this).
  final int fps;

  /// Atmosphere glow around the globe.
  final bool glow;

  /// Soft light / shadow on the sphere.
  final bool shading;

  Duration get frame => Duration(microseconds: 1000000 ~/ fps);
}

const globeTiers = <GlobeTier>[
  GlobeTier(dotStride: 1, fps: 30, glow: true, shading: true),
  GlobeTier(dotStride: 2, fps: 24, glow: true, shading: false),
  GlobeTier(dotStride: 3, fps: 20, glow: false, shading: false),
];

/// Steps the globe's quality DOWN when frames are slow. A frame's cost (build + raster) is averaged
/// over a window; above the budget the tier drops one step and the window starts again, so one
/// slow stretch costs one step, not a collapse. It never climbs back within a session (no flicker
/// between tiers on a device that is borderline).
class QualityGovernor {
  QualityGovernor({this.window = 30, this.budgetMs = 12.0});

  final int window;
  final double budgetMs;
  int tier = 0;

  final _costs = <double>[];

  GlobeTier get current => globeTiers[tier];

  /// Feeds one frame's cost in milliseconds. Returns true when the tier changed.
  bool report(double frameCostMs) {
    if (tier >= globeTiers.length - 1) return false;
    _costs.add(frameCostMs);
    if (_costs.length < window) return false;
    final avg = _costs.reduce((a, b) => a + b) / _costs.length;
    _costs.clear();
    if (avg <= budgetMs) return false;
    tier++;
    return true;
  }
}
