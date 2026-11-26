import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/brand/brand_config.g.dart';
import 'package:vpn_app/core/theme/tokens.dart';

void main() {
  test('brand has the required fields', () {
    expect(BrandConfig.appName.trim(), isNotEmpty);
    expect(BrandConfig.shortName.trim(), isNotEmpty);
    expect(BrandConfig.copyright.trim(), isNotEmpty);
    expect(BrandConfig.taglineByLang['en'], isNotEmpty, reason: 'English is the fallback');
    expect(BrandConfig.descriptionByLang['en'], isNotEmpty);
  });

  test('every enabled theme exists and the default is enabled', () {
    final known = ThemeTokens.all.map((t) => t.id).toSet();
    expect(BrandConfig.themes, isNotEmpty);
    for (final id in BrandConfig.themes) {
      expect(known, contains(id));
    }
    expect(BrandConfig.themes, contains(BrandConfig.defaultTheme));
  });

  test('package id is valid and separate from the display name', () {
    expect(RegExp(r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$').hasMatch(BrandConfig.applicationId), isTrue);
  });

  test('store builds never offer card / USDT payments', () {
    if (BrandConfig.distribution == 'play') {
      expect(BrandConfig.storePayments, isNot(contains('card')));
      expect(BrandConfig.storePayments, isNot(contains('usdt')));
    }
  });
}
