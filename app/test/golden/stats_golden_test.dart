// Stats tab with recorded traffic.
//   update:  flutter test --update-goldens --tags golden test/golden/stats_golden_test.dart
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/stats/stats_controller.dart';
import 'package:vpn_app/core/stats/stats_repository.dart';
import 'package:vpn_app/core/store/store_controller.dart' show clockProvider;

import '../helpers.dart';
import 'screens_golden_test.dart' show precacheImages;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('stats fa', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'}),
    );
    final stats = (await tester.runAsync(() async => StatsRepository(await memoryDb())))!;
    final now = DateTime(2026, 11, 18, 15); // fixed, so the picture does not change every day
    await tester.runAsync(() async {
      for (var i = 0; i < 14; i++) {
        final day = DateTime(now.year, now.month, now.day - i, 12);
        final mb = 1 << 20;
        await stats.record(startedAt: day, up: (20 + i * 7 % 30) * mb, down: (300 + (i * 137) % 900) * mb, now: day);
        await stats.endOpen(now: day.add(Duration(minutes: 30 + i * 5)));
      }
    });
    await tester.pumpWidget(
      testApp(
        s!,
        repo: (await tester.runAsync(memoryRepo))!,
        overrides: [statsRepositoryProvider.overrideWithValue(stats), clockProvider.overrideWithValue(() => now)],
      ),
    );
    await tester.pumpAndSettle();
    await precacheImages(tester);
    // revision 4: statistics live in Settings
    await tester.tap(find.text('تنظیمات').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('داده و پشتیبان‌گیری')); // the floating menu covers the lowest rows
    await tester.pumpAndSettle();
    await tester.tap(find.text('داده و پشتیبان‌گیری'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('آمار').last);
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('۱۴ روز اخیر'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/stats_fa.png'));
  });
}
