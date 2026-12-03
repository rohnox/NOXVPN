import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data' show ByteData;
import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/flags/country.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';

/// Renders a bundled vector flag (flag-icons, MIT) to a bitmap ONCE at the size it is sampled at
/// (device pixels), and keeps a few of them. Emoji are never scaled: every flag is an SVG drawn
/// at its final resolution.
class FlagImages {
  FlagImages._();

  static final instance = FlagImages._();

  static const _maxEntries = 12;
  final _cache = <String, ui.Image>{}; // insertion-ordered: oldest first
  final _pending = <String, Future<ui.Image?>>{};

  /// Width is rounded up to a multiple of 64 and capped, so equal-looking requests share one image.
  static int bucket(double pxWidth) => (math.min(1152, math.max(64, pxWidth)) / 64).ceil() * 64;

  Future<ui.Image?> load(String code, int pxWidth) {
    final key = '$code@$pxWidth';
    final hit = _cache.remove(key);
    if (hit != null) {
      _cache[key] = hit; // most recently used last
      return Future.value(hit);
    }
    return _pending.putIfAbsent(key, () async {
      try {
        final info = await vg.loadPicture(SvgAssetLoader('assets/flags/${code.toLowerCase()}.svg'), null);
        final scale = pxWidth / info.size.width;
        final h = math.max(1, (info.size.height * scale).ceil());
        final rec = ui.PictureRecorder();
        final canvas = Canvas(rec)..scale(scale);
        canvas.drawPicture(info.picture);
        final img = await rec.endRecording().toImage(pxWidth, h);
        info.picture.dispose();
        _cache[key] = img;
        // the cache owns the images; widgets only borrow them while they are in it
        while (_cache.length > _maxEntries) {
          _cache.remove(_cache.keys.first)?.dispose();
        }
        return img;
      } on Object {
        return null; // a broken asset: the caller shows the neutral card
      } finally {
        unawaited(Future<void>.microtask(() => _pending.remove(key)));
      }
    });
  }

  void clear() {
    for (final i in _cache.values) {
      i.dispose();
    }
    _cache.clear();
  }
}

/// Look of the dot-matrix flag (model D: fine, dense, sharp dots). Values are logical pixels.
class DotFlagStyle {
  const DotFlagStyle._();

  /// Distance between neighbouring dots in a row.
  static const pitch = 4.0;

  /// Dot radius as a share of the pitch (dense and crisp).
  static const radiusShare = .46;

  /// The flag keeps its own proportions (it fills the card height); on a very wide card it never takes
  /// more than this share of the width. Past its edge the last column of the flag is continued, so
  /// stripes run on into the fade instead of ending in a hard edge.
  static const span = .62;

  /// The dots keep full size / full colour up to this share of the card width ...
  static const fullUntil = .30;

  /// ... and are gone (size 40 %, opacity 0) at this share, before the text block starts.
  static const goneAt = .74;

  /// Smallest dot, as a share of the full radius, just before it disappears.
  static const minRadius = .40;

  /// Share of the flag's height that is shown (centered): the card is much wider than a flag, so the
  /// full height would squash the stripes.
  static const cropBand = .84;

  /// Samples per axis for the average under one dot (3 x 3 = 9 samples).
  static const superSample = 3;

  /// Dark flag parts (black, navy) are lifted towards this colour so the shape stays readable.
  static const dim = Color(0xFF3B455E);

  /// A neutral (no flag) card is dotted in this colour.
  static const neutral = Color(0xFF6A7596);

  /// 0 .. 1: how much of a dot survives at [t] (distance from the flag side as a share of the width).
  static double strength(double t) {
    if (t <= fullUntil) return 1;
    if (t >= goneAt) return 0;
    final x = (t - fullUntil) / (goneAt - fullUntil);
    return 1 - x * x * (3 - 2 * x); // smoothstep, eased out
  }

  /// A dot colour: a pure dark colour is lifted so it never vanishes into the card.
  static Color lift(Color c) {
    final l = c.computeLuminance();
    if (l >= .12) return c;
    return Color.lerp(c, dim, .62 * (1 - l / .12).clamp(0, 1) + .2)!;
  }
}

/// The pre-rendered dot flag for one (country, card size, density, side) - the cache key.
class DotFlagKey {
  const DotFlagKey(this.code, this.width, this.height, this.dpr, this.flagOnLeft);

  /// Null = neutral card (no flag).
  final String? code;
  final double width, height, dpr;

  /// The flag side is the side opposite the text: the left in RTL, the right in LTR.
  final bool flagOnLeft;

  @override
  bool operator ==(Object other) =>
      other is DotFlagKey &&
      other.code == code &&
      other.width == width &&
      other.height == height &&
      other.dpr == dpr &&
      other.flagOnLeft == flagOnLeft;

  @override
  int get hashCode => Object.hash(code, width, height, dpr, flagOnLeft);

  @override
  String toString() => '$code ${width}x$height@$dpr ${flagOnLeft ? 'L' : 'R'}';
}

/// One image per [DotFlagKey], drawn once and reused (LRU). Nothing is animated and nothing is blurred:
/// a card draws the cached picture and never re-samples the flag.
class DotFlagImages {
  DotFlagImages._();

  static final instance = DotFlagImages._();

  static const _maxEntries = 16;
  final _cache = <DotFlagKey, ui.Image>{};
  final _pending = <DotFlagKey, Future<ui.Image?>>{};

  Future<ui.Image?> load(DotFlagKey key) {
    final hit = _cache.remove(key);
    if (hit != null) {
      _cache[key] = hit;
      return Future.value(hit);
    }
    return _pending.putIfAbsent(key, () async {
      try {
        final img = await _render(key);
        if (img != null) {
          _cache[key] = img;
          while (_cache.length > _maxEntries) {
            _cache.remove(_cache.keys.first)?.dispose();
          }
        }
        return img;
      } on Object {
        return null;
      } finally {
        unawaited(Future<void>.microtask(() => _pending.remove(key)));
      }
    });
  }

  void clear() {
    for (final i in _cache.values) {
      i.dispose();
    }
    _cache.clear();
  }

  int get cached => _cache.length;

  Future<ui.Image?> _render(DotFlagKey k) async {
    if (k.width < 8 || k.height < 8) return null;
    ui.Image? flag;
    ByteData? bytes;
    if (k.code != null) {
      // the picture only has to be fine enough for 3x supersampling under each dot
      flag = await FlagImages.instance.load(k.code!, 512);
      if (flag == null) return null;
      bytes = await flag.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
      if (bytes == null) return null;
    }
    final w = k.width, h = k.height;
    final pitch = DotFlagStyle.pitch;
    final rowStep = pitch * .8660254; // hexagonal grid: every other row is offset by half a pitch
    final rMax = pitch * DotFlagStyle.radiusShare;
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec)..scale(k.dpr);
    final paint = Paint()..isAntiAlias = true;
    final band = DotFlagStyle.cropBand;
    final fw = flag?.width ?? 0, fh = flag?.height ?? 0;
    final span = flag == null ? w : math.min(w * DotFlagStyle.span, h * (fw / fh) / band);
    var row = 0;
    for (var y = rowStep / 2; y < h; y += rowStep, row++) {
      for (var x = (row.isOdd ? pitch : pitch / 2); x < w; x += pitch) {
        // distance from the flag side, as a share of the width
        final t = (k.flagOnLeft ? x : w - x) / w;
        final s = DotFlagStyle.strength(t);
        if (s <= 0) continue;
        Color color;
        if (bytes == null) {
          color = DotFlagStyle.neutral;
        } else {
          // where this dot sits on the flag picture (never mirrored, whichever side it is on)
          final along = (k.flagOnLeft ? x : x - (w - span)) / span;
          final u = along.clamp(0.0, 1.0);
          final v = (1 - band) / 2 + band * (y / h);
          color = _average(bytes, fw, fh, u, v, rMax / span * .5, rMax / h * band * .5);
          color = DotFlagStyle.lift(color);
        }
        // a neutral card is only a hint, so it is fainter than a real flag
        paint.color = color.withValues(alpha: bytes == null ? s * .45 : s);
        canvas.drawCircle(Offset(x, y), rMax * (DotFlagStyle.minRadius + (1 - DotFlagStyle.minRadius) * s), paint);
      }
    }
    return rec.endRecording().toImage((w * k.dpr).ceil(), (h * k.dpr).ceil());
  }

  /// Mean colour of [DotFlagStyle.superSample]^2 samples around (u, v) on the flag bitmap, in
  /// premultiplied-free (straight) space; transparent pixels of a flag are treated as black.
  static Color _average(ByteData d, int w, int h, double u, double v, double du, double dv) {
    const n = DotFlagStyle.superSample;
    var r = 0.0, g = 0.0, b = 0.0;
    for (var j = 0; j < n; j++) {
      for (var i = 0; i < n; i++) {
        final su = (u + du * ((i + .5) / n * 2 - 1)).clamp(0.0, 1.0);
        final sv = (v + dv * ((j + .5) / n * 2 - 1)).clamp(0.0, 1.0);
        final px = math.min(w - 1, (su * w).floor()), py = math.min(h - 1, (sv * h).floor());
        final o = (py * w + px) * 4;
        final a = d.getUint8(o + 3) / 255;
        r += d.getUint8(o) * a;
        g += d.getUint8(o + 1) * a;
        b += d.getUint8(o + 2) * a;
      }
    }
    final m = n * n;
    return Color.fromARGB(255, (r / m).round(), (g / m).round(), (b / m).round());
  }
}

/// The dot-matrix flag: a hexagonal grid of small round dots, each in the flag's colour at that point.
/// Full size and colour on the flag side, smaller and fainter towards the text, gone before the text
/// block. Rendered once into a cached image and drawn as that image: no animation, no blur.
/// An unknown country gets a neutral dotted gradient with a small globe glyph.
class DotFlag extends StatelessWidget {
  const DotFlag({super.key, required this.country});

  /// ISO 3166-1 alpha-2 code, or null / unknown for the neutral card.
  final String? country;

  @override
  Widget build(BuildContext context) {
    final code = flagCode(country);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // the flag side is opposite the text, and the text starts on the start side
    final onLeft = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth.isFinite ? c.maxWidth : 0.0;
        final h = c.maxHeight.isFinite ? c.maxHeight : 0.0;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (w > 0 && h > 0)
              _DotFlagBody(
                // round the logical size so a layout wobble of a fraction of a pixel never re-renders
                dotKey: DotFlagKey(code, w.roundToDouble(), h.roundToDouble(), dpr, onLeft),
              ),
            if (code == null)
              Align(
                alignment: onLeft ? Alignment.centerLeft : Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: ExcludeSemantics(
                    child: Icon(Icons.public_rounded, size: 44, color: context.tokens.tx.withValues(alpha: .22)),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DotFlagBody extends StatefulWidget {
  const _DotFlagBody({required this.dotKey});

  final DotFlagKey dotKey;

  @override
  State<_DotFlagBody> createState() => _DotFlagBodyState();
}

class _DotFlagBodyState extends State<_DotFlagBody> {
  ui.Image? _image;
  int _ticket = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(_DotFlagBody old) {
    super.didUpdateWidget(old);
    if (old.dotKey != widget.dotKey) unawaited(_load());
  }

  Future<void> _load() async {
    final ticket = ++_ticket;
    final cached = await DotFlagImages.instance.load(widget.dotKey);
    if (!mounted || ticket != _ticket) return;
    // each widget holds its own handle: the cache may evict (dispose) its own at any time
    final mine = cached?.clone();
    setState(() {
      _image?.dispose();
      _image = mine;
    });
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final img = _image;
    if (img == null) return const SizedBox.shrink();
    return RepaintBoundary(
      child: CustomPaint(painter: _ImagePainter(img, widget.dotKey.dpr), size: Size.infinite),
    );
  }
}

class _ImagePainter extends CustomPainter {
  _ImagePainter(this.image, this.dpr);

  final ui.Image image;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_ImagePainter old) => old.image != image;
}

/// Opacity of the latency pill (coloured text: green / amber / red) over the flag side: opaque enough
/// for 4.5 : 1 on a bright flag (checked for every theme in tests).
const flagPillAlpha = 1.0;

/// The shared flag background (Home config box and Servers cards): a dark navy card with the dot-matrix
/// flag on the side opposite the text. The dots fade out before the text block, so the text sits on
/// clean navy (plain theme colours: AA in every theme).
class FlagBackground extends StatelessWidget {
  const FlagBackground({super.key, required this.country, this.radius = 20});

  final String? country;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: Color.alphaBlend(t.card, t.base2)),
          ExcludeSemantics(child: DotFlag(country: country)),
        ],
      ),
    );
  }
}

/// A frosted dark-glass card on the flag background matching the NOX web aesthetic:
/// rounded corners, crisp white/ice glass hairline border and soft violet-ice elevation.
class FlagCard extends StatelessWidget {
  const FlagCard({
    super.key,
    required this.country,
    required this.child,
    this.selected = false,
    this.onTap,
    this.radius = 20,
  });

  final String? country;
  final Widget child;
  final bool selected;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: (selected ? ThemeTokens.aqua : ThemeTokens.flagGlow).withValues(alpha: selected ? .22 : .12),
            blurRadius: selected ? 18 : 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Stack(
            children: [
              Positioned.fill(
                child: FlagBackground(country: country, radius: radius),
              ),
              Positioned.fill(
                // the border is drawn on top of the flag so the flag never covers it
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: r,
                      border: Border.all(
                        color: selected ? ThemeTokens.aqua : t.line2.withValues(alpha: .72),
                        width: selected ? 1.8 : 1,
                      ),
                    ),
                  ),
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
