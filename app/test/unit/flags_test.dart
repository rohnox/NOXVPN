import 'dart:typed_data' show ByteData;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/flags/country.dart';
import 'package:vpn_app/core/flags/flag_codes.g.dart';
import 'package:vpn_app/core/theme/tokens.dart';
import 'package:vpn_app/features/flags/dot_flag.dart';

Future<(int, int, int)> _pixel(ui.Image img, double fx, double fy) async {
  final data = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  final x = (fx * (img.width - 1)).round(), y = (fy * (img.height - 1)).round();
  final o = (y * img.width + x) * 4;
  return (data.getUint8(o), data.getUint8(o + 1), data.getUint8(o + 2));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('country from a server name', () {
    test('flag emoji wins', () {
      expect(countryFromName('🇩🇪 Frankfurt 1'), 'DE');
      expect(countryFromName('x 🇳🇱'), 'NL');
    });

    test('English and Persian names, and cities', () {
      expect(countryFromName('Germany-1'), 'DE');
      expect(countryFromName('NOX Netherlands PQ'), 'NL');
      expect(countryFromName('United States · LA'), 'US');
      expect(countryFromName('south korea'), 'KR');
      expect(countryFromName('آلمان ۱'), 'DE');
      expect(countryFromName('سرور ترکیه'), 'TR');
      expect(countryFromName('Helsinki 3'), 'FI');
    });

    test('a bare upper-case code is accepted only as its own token', () {
      expect(countryFromName('DE-1'), 'DE');
      expect(countryFromName('NL | Amsterdam'), 'NL');
      expect(countryFromName('fast FI'), 'FI');
      expect(countryFromName('UK 2'), 'GB');
      expect(countryFromName('DEVELOP'), isNull);
      expect(countryFromName('ok server'), isNull);
    });

    test('nothing to go on: no country, never a guess', () {
      expect(countryFromName('Server 3'), isNull);
      expect(countryFromName('my config'), isNull);
      expect(countryFromName('indiana'), isNull); // not "india"
      expect(countryFromName(''), isNull);
    });

    test('flagCode only answers for bundled flags', () {
      expect(flagCode('de'), 'DE');
      expect(flagCode(' NL '), 'NL');
      expect(flagCode('ZZ'), isNull);
      expect(flagCode('DEU'), isNull);
      expect(flagCode(null), isNull);
    });
  });

  group('vector flags', () {
    testWidgets('every bundled flag renders to a real, non-blank bitmap', (tester) async {
      await tester.runAsync(() async {
        final failures = <String>[];
        for (final code in flagCodes) {
          final img = await FlagImages.instance.load(code, 128);
          if (img == null) {
            failures.add('$code: did not render');
            continue;
          }
          if (img.width != 128 || img.height < 80) failures.add('$code: odd size ${img.width}x${img.height}');
          // not fully transparent: sample a grid
          final data = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
          var seen = 0;
          for (var i = 3; i < data.lengthInBytes; i += 4 * 97) {
            if (data.getUint8(i) > 0) seen++;
          }
          if (seen < 10) failures.add('$code: blank');
        }
        expect(failures, isEmpty);
      });
    });

    testWidgets('rendered at the size asked, with the right colours (Germany)', (tester) async {
      await tester.runAsync(() async {
        final img = (await FlagImages.instance.load('DE', 640))!;
        expect(img.width, 640);
        expect(img.height, 480);
        final top = await _pixel(img, .5, .1), mid = await _pixel(img, .5, .5), bottom = await _pixel(img, .5, .9);
        expect(top.$1 + top.$2 + top.$3, lessThan(60)); // black
        expect(mid.$1, greaterThan(200)); // red
        expect(mid.$2, lessThan(40));
        expect(bottom.$1, greaterThan(200)); // gold
        expect(bottom.$2, greaterThan(150));
        expect(bottom.$3, lessThan(60));
      });
    });

    test('width buckets share images: multiples of 64, capped', () {
      expect(FlagImages.bucket(100), 128);
      expect(FlagImages.bucket(1080), 1088);
      expect(FlagImages.bucket(5000), 1152);
      expect(FlagImages.bucket(1), 64);
    });

    testWidgets('a flag not in the set gives null, not a crash', (tester) async {
      await tester.runAsync(() async {
        expect(await FlagImages.instance.load('ZZ', 128), isNull);
      });
    });
  });

  group('dot-matrix flag (model D)', () {
    test('fade: full to 30 %, gone before the text block, never grows back', () {
      expect(DotFlagStyle.strength(0), 1);
      expect(DotFlagStyle.strength(DotFlagStyle.fullUntil), 1);
      expect(DotFlagStyle.strength(DotFlagStyle.goneAt), 0);
      expect(DotFlagStyle.strength(.9), 0);
      var last = 1.0;
      for (var t = 0.0; t <= 1.0; t += .02) {
        final s = DotFlagStyle.strength(t);
        expect(s, lessThanOrEqualTo(last + 1e-9));
        last = s;
      }
      // the text block starts after the dots are gone
      expect(DotFlagStyle.goneAt, lessThan(.8));
    });

    test('dark flag parts are lifted, never left pure black; light parts untouched', () {
      final black = DotFlagStyle.lift(const ui.Color(0xFF000000));
      expect(black.computeLuminance(), greaterThan(.02));
      const white = ui.Color(0xFFFFFFFF), red = ui.Color(0xFFDD0000);
      expect(DotFlagStyle.lift(white), white);
      expect(DotFlagStyle.lift(red), red);
    });

    testWidgets('renders once per key and is cached (LRU)', (tester) async {
      await tester.runAsync(() async {
        DotFlagImages.instance.clear();
        const k = DotFlagKey('DE', 320, 80, 2, true);
        final a = await DotFlagImages.instance.load(k);
        final b = await DotFlagImages.instance.load(k);
        expect(a, isNotNull);
        expect(identical(a, b), isTrue);
        expect(a!.width, 640);
        expect(a.height, 160);
        expect(DotFlagImages.instance.cached, 1);
        for (var i = 0; i < 20; i++) {
          await DotFlagImages.instance.load(DotFlagKey('DE', 200.0 + i, 80, 2, true));
        }
        expect(DotFlagImages.instance.cached, lessThanOrEqualTo(16));
      });
    });

    testWidgets('Germany: black, red, gold bands on the flag side; the text side is clean', (tester) async {
      await tester.runAsync(() async {
        // LTR: the text is on the start (left) side, the flag on the right
        final img = (await DotFlagImages.instance.load(const DotFlagKey('DE', 360, 90, 1, false)))!;
        final data = (await img.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!;
        (int, int, int, int) at(double fx, double fy) {
          final x = (fx * (img.width - 1)).round(), y = (fy * (img.height - 1)).round();
          final o = (y * img.width + x) * 4;
          return (data.getUint8(o), data.getUint8(o + 1), data.getUint8(o + 2), data.getUint8(o + 3));
        }

        // brightest alpha in a small patch (a dot is round, the gaps between dots are clear)
        (int, int, int, int) peak(double fx, double fy) {
          var best = at(fx, fy);
          for (var dx = -3; dx <= 3; dx++) {
            for (var dy = -3; dy <= 3; dy++) {
              final x = ((fx * (img.width - 1)).round() + dx).clamp(0, img.width - 1);
              final y = ((fy * (img.height - 1)).round() + dy).clamp(0, img.height - 1);
              final o = (y * img.width + x) * 4;
              if (data.getUint8(o + 3) > best.$4) {
                best = (data.getUint8(o), data.getUint8(o + 1), data.getUint8(o + 2), data.getUint8(o + 3));
              }
            }
          }
          return best;
        }

        final red = peak(.95, .50), gold = peak(.95, .88), black = peak(.95, .10);
        expect(red.$1, greaterThan(180)); // red band
        expect(red.$2, lessThan(60));
        expect(gold.$1, greaterThan(180)); // gold band
        expect(gold.$2, greaterThan(150));
        expect(gold.$3, lessThan(80));
        expect(black.$4, greaterThan(200)); // dark band: a dim, visible dot - not transparent
        expect(black.$1, greaterThan(20));
        // text side (left 20 %): no dot at all
        for (var fy = 0.05; fy < 1; fy += .1) {
          expect(peak(.04, fy).$4, 0, reason: 'text side stays clean at y=$fy');
        }
      });
    });

    testWidgets('mirrored for RTL: the flag is on the left, and not itself mirrored', (tester) async {
      await tester.runAsync(() async {
        final rtl = (await DotFlagImages.instance.load(const DotFlagKey('TR', 360, 90, 1, true)))!;
        final ltr = (await DotFlagImages.instance.load(const DotFlagKey('TR', 360, 90, 1, false)))!;
        final a = (await rtl.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!;
        final b = (await ltr.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!;
        int alphaSum(ByteData d, int w, int h, int x0, int x1) {
          var n = 0;
          for (var y = 0; y < h; y++) {
            for (var x = x0; x < x1; x++) {
              n += d.getUint8((y * w + x) * 4 + 3);
            }
          }
          return n;
        }

        final w = rtl.width, h = rtl.height;
        expect(alphaSum(a, w, h, 0, w ~/ 5), greaterThan(alphaSum(a, w, h, w - w ~/ 5, w) * 20));
        expect(alphaSum(b, w, h, w - w ~/ 5, w), greaterThan(alphaSum(b, w, h, 0, w ~/ 5) * 20));
      });
    });

    testWidgets('no flag: a neutral dotted card, still fading out', (tester) async {
      await tester.runAsync(() async {
        final img = (await DotFlagImages.instance.load(const DotFlagKey(null, 360, 90, 1, false)))!;
        expect(img.width, 360);
      });
    });
  });

  test('latency pill stays AA in every theme (green / amber / red on its own dark plate)', () {
    double contrast(ui.Color a, ui.Color b) {
      final l1 = a.computeLuminance(), l2 = b.computeLuminance();
      return (l1 > l2 ? l1 + .05 : l2 + .05) / ((l1 > l2 ? l2 : l1) + .05);
    }

    final failures = <String>[];
    for (final th in ThemeTokens.all) {
      // text on the clean navy of the text side: the dots are gone there, so it is just the card
      for (final (name, c) in [
        ('tx', th.tx),
        ('tx2', th.tx2),
        ('ok', ThemeTokens.ok),
        ('warn', ThemeTokens.warn),
        ('err', ThemeTokens.err),
      ]) {
        final r = contrast(c, th.base2);
        if (r < 4.5) failures.add('${th.id} $name on card: ${r.toStringAsFixed(2)}');
      }
      final pill = th.base.withValues(alpha: flagPillAlpha);
      for (final (name, c) in [('ok', ThemeTokens.ok), ('warn', ThemeTokens.warn), ('err', ThemeTokens.err)]) {
        final r = contrast(c, ui.Color.from(alpha: 1, red: pill.r, green: pill.g, blue: pill.b));
        if (r < 4.5) failures.add('${th.id} $name on pill: ${r.toStringAsFixed(2)}');
      }
    }
    expect(failures, isEmpty);
  });
}
