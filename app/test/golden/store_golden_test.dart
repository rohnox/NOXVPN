// Screens of the shop (design boards 35, 36, 36b, 37) with a fake, signing shop server.
//   update:  flutter test --update-goldens --tags golden test/golden/store_golden_test.dart
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/store/store_controller.dart';

import '../fakes.dart';
import '../helpers.dart';
import '../store_fakes.dart';
import '../unit/store_test.dart' show sampleSub;
import 'screens_golden_test.dart' show precacheImages;

void main() {
  setUpAll(loadAppFonts);

  Future<FakeShop> open(WidgetTester tester, {List<String> taps = const []}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final shop = (await tester.runAsync(FakeShop.create))!;
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'}),
    );
    final repo = await tester.runAsync(() => memoryRepo(fetcher: FakeFetcher([sampleSub()])));
    await tester.pumpWidget(
      testApp(
        s!,
        repo: repo!,
        store: shop.api(),
        shopOpen: true,
        overrides: [
          clockProvider.overrideWithValue(() => DateTime.fromMillisecondsSinceEpoch(1_800_000_000 * 1000 + 263_000)),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await precacheImages(tester);
    for (final t in ['فروشگاه', 'خرید اشتراک', ...taps]) {
      // revision 4: the Shop tab
      await tester.tap(find.text(t).last);
      await settle(tester);
    }
    return shop;
  }

  testWidgets('store plans fa', (tester) async {
    await open(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/store_plans_fa.png'));
  });

  testWidgets('order card fa', (tester) async {
    await open(tester, taps: ['خرید', 'کارت‌به‌کارت']);
    expect(find.text('انتخاب عکس رسید'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/store_order_card_fa.png'));
  });

  testWidgets('order usdt fa', (tester) async {
    await open(tester, taps: ['خرید', 'تتر (USDT · TRC20)']);
    expect(find.text('2.5137 USDT'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/store_order_usdt_fa.png'));
  });

  testWidgets('order done fa', (tester) async {
    final shop = await open(tester, taps: ['خرید', 'کارت‌به‌کارت']);
    shop.finish(shop.orders.keys.single, 'https://sub.example.com/sub/abc123def456');
    await tester.pump(const Duration(seconds: 6)); // the screen checks again by itself
    await settle(tester);
    expect(find.text('اشتراکت فعال شد!'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/store_order_done_fa.png'));
  });
}

/// pumpAndSettle never ends while a spinner turns, so pump a fixed time instead; network
/// fakes answer through real futures, which need runAsync to complete.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 400));
  }
}
