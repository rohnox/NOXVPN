// Screens of the account shop (mini-app of the website) against the fake website API, in right-to-left (fa) and
// left-to-right (en), at font scale 1.0 and 1.3.
//   update:  flutter test --update-goldens --tags golden test/golden/shop_golden_test.dart
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/l10n/gen/app_localizations.dart';
import 'package:vpn_app/l10n/gen/app_localizations_en.dart';
import 'package:vpn_app/l10n/gen/app_localizations_fa.dart';
import 'package:vpn_app/ui/widgets.dart';

import '../fakes.dart';
import '../helpers.dart';
import '../support/shop_harness.dart';
import '../unit/store_test.dart' show sampleSub;
import 'screens_golden_test.dart' show precacheImages;

Future<void> settle(WidgetTester tester, [int rounds = 5]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(loadAppFonts);

  Future<ShopHarness> shoot(
    WidgetTester tester, {
    required String lang,
    required double scale,
    required String name,
    bool signedIn = false,
    Future<void> Function(WidgetTester tester, AppLocalizations l, ShopHarness h)? flow,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final l = lang == 'fa' ? AppLocalizationsFa() : AppLocalizationsEn();
    final h = ShopHarness();
    if (signedIn) await tester.runAsync(h.signIn);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: lang, SettingsRepository.kOnboarded: '1'}),
    );
    final repo = (await tester.runAsync(() => memoryRepo(fetcher: FakeFetcher([sampleSub()]))))!;
    await tester.pumpWidget(testApp(s!, repo: repo, shopOpen: true, secrets: h.secrets, overrides: h.overrides));
    await tester.pumpAndSettle();
    await precacheImages(tester);
    await tester.tap(find.text(l.navShop).last);
    await settle(tester);
    await flow?.call(tester, l, h);
    tester.view.physicalSize = const Size(1170, 2532); // back to a phone for the picture
    await settle(tester, 2);
    await precacheImages(tester);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
    return h;
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f.first);
    await settle(tester);
  }

  /// A tall window while tapping through (the buttons are far down a long page).
  void tall(WidgetTester tester) => tester.view.physicalSize = const Size(1170, 6400);

  Future<void> toCheckout(WidgetTester tester, AppLocalizations l) async {
    tall(tester);
    await tap(tester, find.text(l.shopActBuy));
    await tap(tester, find.widgetWithText(PrimaryButton, l.storeBuy));
  }

  Future<void> toOrder(WidgetTester tester, AppLocalizations l) async {
    await toCheckout(tester, l);
    await tap(tester, find.text(l.shopMethodCard));
    await tap(tester, find.widgetWithText(PrimaryButton, l.shopPay));
  }

  for (final lang in ['fa', 'en']) {
    for (final scale in [1.0, 1.3]) {
      final tag = '${lang}_x${scale == 1.0 ? '10' : '13'}';

      testWidgets('shop public home $tag', (tester) async {
        await shoot(tester, lang: lang, scale: scale, name: 'shop_public_$tag');
      });

      testWidgets('shop login (email + password) $tag', (tester) async {
        await shoot(
          tester,
          lang: lang,
          scale: scale,
          name: 'shop_login_$tag',
          flow: (t, l, h) async {
            await tap(t, find.widgetWithText(PrimaryButton, l.shopLogin));
            await t.enterText(find.widgetWithText(TextField, l.shopLoginEmail), 'sara@example.com');
            await t.enterText(find.widgetWithText(TextField, l.shopLoginPassword), 'wrong-pass');
            await t.pump();
            await tap(t, find.widgetWithText(PrimaryButton, l.shopLoginVerify));
          },
        );
      });

      testWidgets('shop customer home $tag', (tester) async {
        await shoot(tester, lang: lang, scale: scale, name: 'shop_home_$tag', signedIn: true);
      });

      testWidgets('shop checkout $tag', (tester) async {
        await shoot(
          tester,
          lang: lang,
          scale: scale,
          name: 'shop_checkout_$tag',
          signedIn: true,
          flow: (t, l, h) => toCheckout(t, l),
        );
      });

      testWidgets('shop order, card to card $tag', (tester) async {
        await shoot(
          tester,
          lang: lang,
          scale: scale,
          name: 'shop_order_card_$tag',
          signedIn: true,
          flow: (t, l, h) => toOrder(t, l),
        );
      });

      testWidgets('shop order done $tag', (tester) async {
        await shoot(
          tester,
          lang: lang,
          scale: scale,
          name: 'shop_order_done_$tag',
          signedIn: true,
          flow: (t, l, h) async {
            await toOrder(t, l);
            h.server.complete(h.server.orders.keys.single);
            await t.pump(const Duration(seconds: 4));
            await settle(t, 8);
          },
        );
      });

      testWidgets('shop wallet $tag', (tester) async {
        await shoot(
          tester,
          lang: lang,
          scale: scale,
          name: 'shop_wallet_$tag',
          signedIn: true,
          flow: (t, l, h) => tap(t, find.text(l.shopTopUp)),
        );
      });
    }
  }
}
