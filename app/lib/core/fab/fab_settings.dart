import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';

const _kFab = 'fab.v1';

/// The three sizes of the floating connect button, in dp.
enum FabSize {
  small(52),
  normal(64),
  large(76);

  const FabSize(this.dp);
  final double dp;
}

/// Everything the user can change about the floating connect button (Settings > Floating button).
class FabSettings {
  const FabSettings({
    this.useFloating = false,
    this.size = FabSize.normal,
    this.fixed = false,
    this.snap = true,
    this.snapMargin = 14,
    this.autoDimSeconds = 0,
    this.showPing = true,
    this.haptic = true,
    this.confirmDisconnect = false,
    this.everywhere = true,
    this.fx = defaultFx,
    this.fy = defaultFy,
    this.placed = false,
  });

  /// Physical left edge (14 dp margin) - the default place, under the Home config box.
  static const defaultFx = 0.0;

  /// Only used before the Home screen has measured its config box (and in tests): lower part of the room.
  static const defaultFy = .72;
  static const snapMargins = [8, 10, 12, 14, 16, 18, 20, 22, 24];
  static const dimChoices = [0, 3, 5];

  /// False (default) = full-width 60 dp capsule connect button on Home.
  /// True = draggable floating connect orb above the tabs.
  final bool useFloating;

  final FabSize size;

  /// Dragging is off.
  final bool fixed;

  /// After a drag the button springs to the nearest left / right edge.
  final bool snap;

  /// dp between the screen edge and the snapped button (8..24).
  final int snapMargin;

  /// 0 = never dim; otherwise dim to about half opacity after this many idle seconds.
  final int autoDimSeconds;
  final bool showPing;
  final bool haptic;
  final bool confirmDisconnect;

  /// Shown on every tab (true) or only on Home (false).
  final bool everywhere;

  /// Position as FRACTIONS of the room the button can move in: fx 0 = left edge, 1 = right edge;
  /// fy 0 = top of the allowed area, 1 = bottom. Physical (left/right), so it survives rotation
  /// and a switch between left-to-right and right-to-left languages unchanged.
  final double fx, fy;

  /// False until the user has moved the button (or after "Reset position"): the button then sits at its
  /// default place - the physical left edge, vertically centred in the free zone directly under the
  /// Home config box - and follows that zone when the layout changes.
  final bool placed;

  FabSettings copyWith({
    bool? useFloating,
    FabSize? size,
    bool? fixed,
    bool? snap,
    int? snapMargin,
    int? autoDimSeconds,
    bool? showPing,
    bool? haptic,
    bool? confirmDisconnect,
    bool? everywhere,
    double? fx,
    double? fy,
    bool? placed,
  }) => FabSettings(
    useFloating: useFloating ?? this.useFloating,
    size: size ?? this.size,
    fixed: fixed ?? this.fixed,
    snap: snap ?? this.snap,
    snapMargin: snapMargin ?? this.snapMargin,
    autoDimSeconds: autoDimSeconds ?? this.autoDimSeconds,
    showPing: showPing ?? this.showPing,
    haptic: haptic ?? this.haptic,
    confirmDisconnect: confirmDisconnect ?? this.confirmDisconnect,
    everywhere: everywhere ?? this.everywhere,
    fx: fx ?? this.fx,
    fy: fy ?? this.fy,
    placed: placed ?? this.placed,
  );

  String encode() => jsonEncode({
    'floating': useFloating,
    'size': size.name,
    'fixed': fixed,
    'snap': snap,
    'margin': snapMargin,
    'dim': autoDimSeconds,
    'ping': showPing,
    'haptic': haptic,
    'confirm': confirmDisconnect,
    'all': everywhere,
    'fx': fx,
    'fy': fy,
    'placed': placed,
  });

  /// Tolerant: anything missing or out of range falls back to the default.
  static FabSettings decode(String? raw) {
    if (raw == null || raw.isEmpty) return const FabSettings();
    try {
      final m = jsonDecode(raw);
      if (m is! Map) return const FabSettings();
      double frac(Object? v, double d) => v is num && v.isFinite ? v.toDouble().clamp(0.0, 1.0) : d;
      int inRange(Object? v, int lo, int hi, int d) => v is int && v >= lo && v <= hi ? v : d;
      final dim = m['dim'];
      return FabSettings(
        useFloating: m['floating'] == true,
        size: FabSize.values.where((s) => s.name == m['size']).firstOrNull ?? FabSize.normal,
        fixed: m['fixed'] == true,
        snap: m['snap'] != false,
        snapMargin: inRange(m['margin'], 8, 24, 14),
        autoDimSeconds: dimChoices.contains(dim) ? dim as int : 0,
        showPing: m['ping'] != false,
        haptic: m['haptic'] != false,
        confirmDisconnect: m['confirm'] == true,
        everywhere: m['all'] != false,
        fx: frac(m['fx'], defaultFx),
        fy: frac(m['fy'], defaultFy),
        placed: m['placed'] == true,
      );
    } on Object {
      return const FabSettings();
    }
  }
}

class FabController extends Notifier<FabSettings> {
  @override
  FabSettings build() => FabSettings.decode(ref.read(settingsRepositoryProvider).get(_kFab));

  Future<void> update(FabSettings Function(FabSettings s) change) async {
    final next = change(state);
    state = next;
    await ref.read(settingsRepositoryProvider).set(_kFab, next.encode());
  }

  /// Remembers where the user left the button (called when a drag ends).
  Future<void> moved(double fx, double fy) =>
      update((s) => s.copyWith(fx: fx.clamp(0.0, 1.0), fy: fy.clamp(0.0, 1.0), placed: true));

  Future<void> resetPosition() =>
      update((s) => s.copyWith(fx: FabSettings.defaultFx, fy: FabSettings.defaultFy, placed: false));
}

final fabSettingsProvider = NotifierProvider<FabController, FabSettings>(FabController.new);

/// Where Home's config box ends (global y, dp), reported by the box itself; null until Home has laid
/// out. The floating button's default place is centred between this and the bottom menu.
class HomeZoneController extends Notifier<double?> {
  @override
  double? build() => null;

  void set(double? bottom) {
    if (bottom == null && state == null) return;
    if (bottom != null && state != null && (state! - bottom).abs() < .5) return;
    state = bottom;
  }
}

final homeZoneProvider = NotifierProvider<HomeZoneController, double?>(HomeZoneController.new);
