import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/theme/tokens.dart';

/// WCAG 2.x contrast ratio between two opaque colors.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
}

void main() {
  test('seven themes with unique ids', () {
    expect(ThemeTokens.all.length, 7);
    expect(ThemeTokens.all.map((t) => t.id).toSet().length, 7);
  });

  test('unknown id falls back to Soft Purple', () {
    expect(ThemeTokens.byId('nope').id, 'softPurple');
  });

  for (final t in ThemeTokens.all) {
    group(t.id, () {
      test('text is readable on the background (WCAG AA 4.5:1)', () {
        expect(contrast(t.tx, t.base), greaterThanOrEqualTo(4.5));
        expect(contrast(t.tx2, t.base), greaterThanOrEqualTo(4.5));
        expect(contrast(ThemeTokens.text, t.base), greaterThanOrEqualTo(4.5));
      });

      // Every text color on every surface it is drawn on (cards and the top glow are see-through,
      // so they are blended onto the page first). Phase 7 accessibility.
      test('all text colors are readable on cards, highlighted cards and the top glow (4.5:1)', () {
        final card = Color.alphaBlend(t.card, t.base);
        final glow = Color.alphaBlend(t.tint, t.base);
        final surfaces = {
          'base': t.base,
          'card': card,
          'card on glow': Color.alphaBlend(t.card, glow),
          'highlighted card': Color.alphaBlend(t.hi, card),
          'glow': glow,
        };
        final texts = {
          'tx': t.tx,
          'tx2': t.tx2,
          'text': ThemeTokens.text,
          'muted': ThemeTokens.muted,
          'ok': ThemeTokens.ok,
          'warn': ThemeTokens.warn,
          'err': ThemeTokens.err,
        };
        final low = [
          for (final s in surfaces.entries)
            for (final x in texts.entries)
              if (contrast(x.value, s.value) < 4.5)
                '${x.key} on ${s.key}: ${contrast(x.value, s.value).toStringAsFixed(2)}',
        ];
        expect(low, isEmpty);
      });

      test('bottom bar: tabs that are not selected stay readable (label 4.5:1, icon 3:1)', () {
        expect(contrast(ThemeTokens.navLabel, t.base), greaterThanOrEqualTo(4.5));
        expect(contrast(ThemeTokens.navIcon, t.base), greaterThanOrEqualTo(3.0));
      });

      test('button label is readable on both ends of the button gradient (4.5:1)', () {
        expect(contrast(t.btx, t.btn1), greaterThanOrEqualTo(4.5));
        expect(contrast(t.btx, t.btn2), greaterThanOrEqualTo(4.5));
      });
    });
  }
}
