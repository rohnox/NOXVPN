import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/brand/brand_config.g.dart';
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/shop/shop_api.dart';
import 'package:vpn_app/core/shop/shop_state.dart';
import 'package:vpn_app/features/welcome/welcome_screen.dart';

import '../fakes.dart';
import '../helpers.dart';

/// Revision 4.1, step 8: the shop is closed by a feature flag. Closed = a localized "Under
/// development" page, no network call to the shop server, no order / receipt screen reachable, and
/// a privacy text that claims no shop traffic.
void main() {
  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
  }

  Future<SettingsRepository> settings(WidgetTester tester, String lang, [Map<String, String> extra = const {}]) async =>
      (await tester.runAsync(
        () => memorySettings({SettingsRepository.kLocale: lang, SettingsRepository.kOnboarded: '1', ...extra}),
      ))!;

  test('the flag is false in the shipped brand', () {
    expect(BrandConfig.shopEnabled, isFalse);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(shopEnabledProvider), isFalse);
  });

  group('closed', () {
    testWidgets('the Shop tab says "Under development" (English)', (tester) async {
      await phone(tester);
      await tester.pumpWidget(
        testApp(
          await settings(tester, 'en'),
          platform: FakeTunnelPlatform(),
          repo: (await tester.runAsync(memoryRepo))!,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shop'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shop-dev-title')), findsOneWidget);
      expect(find.text('Under development'), findsOneWidget);
      expect(find.textContaining('not open yet'), findsOneWidget);
      // a calm ring motif with a storefront glyph; the only connect control is the floating button
      expect(find.byIcon(Icons.storefront_rounded), findsWidgets);
    });

    testWidgets('and in Persian: «در حال توسعه»', (tester) async {
      await phone(tester);
      await tester.pumpWidget(
        testApp(
          await settings(tester, 'fa'),
          platform: FakeTunnelPlatform(),
          repo: (await tester.runAsync(memoryRepo))!,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('فروشگاه'));
      await tester.pumpAndSettle();
      expect(find.text('در حال توسعه'), findsOneWidget);
    });

    testWidgets('no buy / orders / renew entry anywhere: tab, welcome, home, settings', (tester) async {
      await phone(tester);
      await tester.pumpWidget(
        testApp(
          await settings(tester, 'en'),
          platform: FakeTunnelPlatform(),
          repo: (await tester.runAsync(memoryRepo))!,
        ),
      );
      await tester.pumpAndSettle();
      // home (no servers yet): no "Buy subscription"
      expect(find.text('Buy subscription'), findsNothing);
      await tester.tap(find.text('Shop'));
      await tester.pumpAndSettle();
      expect(find.text('Buy subscription'), findsNothing);
      expect(find.text('My orders'), findsNothing);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('My orders'), findsNothing);
    });

    testWidgets('the welcome screen offers no purchase', (tester) async {
      await phone(tester);
      final s = await tester.runAsync(() => memorySettings({SettingsRepository.kLocale: 'en'}));
      await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: (await tester.runAsync(memoryRepo))!));
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byIcon(Icons.shopping_cart_outlined), findsNothing);
    });

    test('the real (non-overridden) shop API has no address while closed: any call fails before the network', () async {
      final secrets = MemorySecretStore();
      final c = ProviderContainer(
        overrides: [
          secretStoreProvider.overrideWithValue(secrets),
          shopEnabledProvider.overrideWithValue(false),
        ],
      );
      addTearDown(c.dispose);
      final api = c.read(shopApiProvider);
      expect(api.configured, isFalse);
      await expectLater(api.plans(), throwsA(isA<ShopException>().having((e) => e.code, 'code', 'not_configured')));
      expect(await secrets.read('device.install'), isNull, reason: 'no install id is even created');
    });

    testWidgets('privacy text: no claim of shop communication while closed', (tester) async {
      await phone(tester);
      await tester.pumpWidget(
        testApp(
          await settings(tester, 'en'),
          platform: FakeTunnelPlatform(),
          repo: (await tester.runAsync(memoryRepo))!,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Security and privacy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Security and privacy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Privacy'));
      await tester.pumpAndSettle();
      final text = tester.widget<Text>(find.byKey(const Key('about-privacy-body'))).data!.toLowerCase();
      expect(text, isNot(contains('shop')));
      expect(text, isNot(contains('order')));
      expect(text, isNot(contains('receipt')));
      expect(text, contains('no log'));
    });

    test('the same in every language: no word for shop / order / receipt in the closed privacy text', () {
      // the bundled texts themselves (key aboutPrivacyBodyNoShop)
      const words = {
        'en': ['shop', 'order', 'receipt'],
        'fa': ['فروشگاه', 'سفارش', 'رسید'],
        'ar': ['المتجر', 'طلب', 'إيصال'],
        'tr': ['mağaza', 'sipariş', 'makbuz'],
        'de': ['shop', 'bestell', 'beleg'],
        'ru': ['магазин', 'заказ', 'квитанц'],
        'fr': ['boutique', 'commande', 'reçu'],
        'zh': ['商店', '订单', '收据'],
      };
      for (final e in words.entries) {
        final raw = File('lib/l10n/app_${e.key}.arb').readAsStringSync();
        final text = RegExp('"aboutPrivacyBodyNoShop": "([^"]*)"').firstMatch(raw)!.group(1)!.toLowerCase();
        for (final w in e.value) {
          expect(text.contains(w), isFalse, reason: '${e.key}: "$w" in the closed privacy text');
        }
      }
    });
  });
  group('open (the flag is on): the shop code is still there', () {
    testWidgets('shop server not set up: the honest "coming soon" card, not the development page', (tester) async {
      await phone(tester);
      await tester.pumpWidget(
        testApp(
          await settings(tester, 'en'),
          platform: FakeTunnelPlatform(),
          repo: (await tester.runAsync(memoryRepo))!,
          shopOpen: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shop'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shop-dev-title')), findsNothing);
      expect(find.text('Under development'), findsNothing);
    });

    testWidgets('privacy text mentions the shop again', (tester) async {
      await phone(tester);
      await tester.pumpWidget(
        testApp(
          await settings(tester, 'en'),
          platform: FakeTunnelPlatform(),
          repo: (await tester.runAsync(memoryRepo))!,
          shopOpen: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Security and privacy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Security and privacy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Privacy'));
      await tester.pumpAndSettle();
      final text = tester.widget<Text>(find.byKey(const Key('about-privacy-body'))).data!.toLowerCase();
      expect(text, contains('shop'));
    });
  });
}
