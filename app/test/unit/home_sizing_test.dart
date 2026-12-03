import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/features/home/home_sizing.dart';

/// The sizing algorithm of the Home prompt, with its worked examples (A = top safe area to the top of the
/// bottom menu; the banner is 64 dp tall with its margin when present).
void main() {
  HomeSizing size(double a, {double banner = 64, double width = 360, double fontScale = 1}) =>
      homeSizing(availableHeight: a, bannerHeight: banner, contentWidth: width, fontScale: fontScale);

  test('360x780 with banner: globe about 245, box 192', () {
    final s = size(703);
    expect(s.globe, closeTo(245.3, 1));
    expect(s.box, closeTo(192, 1));
    expect(s.scrolls, isFalse);
    expect(s.gap, greaterThanOrEqualTo(homeGap));
    expect(s.gap, lessThanOrEqualTo(homeGap * 1.5));
    expect(s.box / s.globe, inInclusiveRange(.70, .85), reason: 'balanced box-to-globe ratio');
    expect(s.globe / 360, inInclusiveRange(.64, .74), reason: 'globe about 0.68 of the width');
  });

  test('360x640 with banner: box 150, globe about 156, fits cleanly', () {
    final s = size(563);
    expect(s.box, 150);
    expect(s.globe, inInclusiveRange(156, 185));
    expect(s.total(64) - 563, lessThan(40));
  });

  test('412x915: globe 260, box 192, the leftover goes to spacing (at most +50 %)', () {
    final s = size(838, width: 412);
    expect(s.globe, 260);
    expect(s.box, 192);
    expect(s.scrolls, isFalse);
    expect(s.gap, greaterThan(homeGap));
    expect(s.gap, lessThanOrEqualTo(homeGap * 1.5));
  });

  test('320x568: not enough height - tight sizes and the page scrolls', () {
    final s = size(491, width: 320);
    expect(s.box, 150);
    expect(s.globe, 156);
    expect(s.scrolls, isTrue);
  });

  test('without the banner the globe and box grow, never past their caps', () {
    final withBanner = size(703);
    final without = size(703, banner: 0);
    expect(without.globe, greaterThan(withBanner.globe));
    expect(without.globe, lessThanOrEqualTo(260));
    expect(without.box, lessThanOrEqualTo(192));
  });

  test('the globe is never wider than 0.76 of the content width', () {
    final s = size(2000, width: 320);
    expect(s.globe, lessThanOrEqualTo(.76 * 320 + .01));
  });

  test('a bigger system font lets the box grow up to 1.25 x, then the globe shrinks', () {
    final normal = size(703);
    final big = size(703, fontScale: 1.3);
    expect(big.box, greaterThan(normal.box));
    expect(big.box, lessThanOrEqualTo(192 * 1.25 + .01));
    expect(big.globe, lessThanOrEqualTo(normal.globe));
  });

  test('no overlap with the button zone: everything fits the height unless it scrolls', () {
    for (final a in <double>[450, 491, 563, 640, 703, 760, 838, 1100]) {
      for (final banner in <double>[0, 64]) {
        for (final w in <double>[320, 360, 412, 440]) {
          final s = size(a, banner: banner, width: w);
          if (!s.scrolls) {
            expect(s.total(banner), lessThanOrEqualTo(a + .5), reason: 'A=$a banner=$banner w=$w -> $s');
          }
          expect(s.globe, inInclusiveRange(156, 260));
          expect(s.box, inInclusiveRange(150, 192 * 1.25));
        }
      }
    }
  });
}
