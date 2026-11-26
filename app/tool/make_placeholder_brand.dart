// Draws the neutral PLACEHOLDER brand images into ../brand/ (a ring with a dot, no name, no text).
//   dart run tool/make_placeholder_brand.dart
// Only needed once, to create the starting files. The owner replaces them with the real brand images.
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

typedef _Rgb = (int, int, int);

/// Coverage (0..1) of a disc of radius [r] at distance [d] from its center (1 px anti-aliased edge).
double _cov(double d, double r) => (r - d + .5).clamp(0.0, 1.0);

img.Image _render(int size, {_Rgb? bg, required _Rgb ring, required _Rgb dot, double scale = 1}) {
  final im = img.Image(width: size, height: size, numChannels: 4);
  final c = (size - 1) / 2;
  final rOut = size * .30 * scale, rIn = size * .215 * scale, rDot = size * .085 * scale;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final d = math.sqrt(math.pow(x - c, 2) + math.pow(y - c, 2));
      final ringA = (_cov(d, rOut) - _cov(d, rIn)).clamp(0.0, 1.0);
      final dotA = _cov(d, rDot);
      // composite: bg, then ring, then dot
      var r = bg?.$1.toDouble() ?? 0,
          g = bg?.$2.toDouble() ?? 0,
          b = bg?.$3.toDouble() ?? 0,
          a = bg == null ? 0.0 : 1.0;
      void over(_Rgb col, double ca) {
        if (ca <= 0) return;
        final outA = ca + a * (1 - ca);
        r = (col.$1 * ca + r * a * (1 - ca)) / outA;
        g = (col.$2 * ca + g * a * (1 - ca)) / outA;
        b = (col.$3 * ca + b * a * (1 - ca)) / outA;
        a = outA;
      }

      over(ring, ringA);
      over(dot, dotA);
      im.setPixelRgba(x, y, r.round(), g.round(), b.round(), (a * 255).round());
    }
  }
  return im;
}

void main() {
  final out = Directory('${Directory.current.path}/../brand')..createSync(recursive: true);
  void save(String name, img.Image im) {
    File('${out.path}/$name').writeAsBytesSync(img.encodePng(im));
    stdout.writeln('wrote brand/$name (${im.width}x${im.height})');
  }

  const white = (255, 255, 255), primary = (0x5B, 0x6C, 0xFF), accent = (0x35, 0xD0, 0xBA), navy = (0x15, 0x19, 0x2B);
  save('icon.png', _render(1024, bg: navy, ring: white, dot: accent));
  // foreground: the glyph sits inside the middle 66% (Android's adaptive-icon safe zone)
  save('icon_foreground.png', _render(1024, ring: white, dot: accent, scale: 1.0));
  save('icon_monochrome.png', _render(1024, ring: white, dot: white));
  save('notification_icon.png', _render(96, ring: white, dot: white, scale: 1.45));
  save('logo.png', _render(512, ring: primary, dot: accent, scale: 1.45));
}
