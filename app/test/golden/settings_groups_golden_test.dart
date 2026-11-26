// Golden (screenshot) tests of the reorganised Settings tab: the top page and two group pages, in
// right-to-left (fa) and left-to-right (en), at font scale 1.0 and 1.3.
//   update:  flutter test --update-goldens --tags golden test/golden/settings_groups_golden_test.dart
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/features/settings/settings_mode.dart';

import '../fakes.dart';
import '../helpers.dart';
import 'screens_golden_test.dart' show precacheImages;

void main() {
  setUpAll(loadAppFonts);

  Future<void> shoot(
    WidgetTester tester, {
    required String lang,
    required double scale,
    required String name,
    List<String> taps = const [],
    bool advanced = false,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final s = await tester.runAsync(
      () => memorySettings({
        SettingsRepository.kLocale: lang,
        SettingsRepository.kOnboarded: '1',
        if (advanced) settingsModeKey: 'advanced',
      }),
    );
    await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: (await tester.runAsync(memoryRepo))!));
    await tester.pumpAndSettle();
    await precacheImages(tester);
    for (final text in taps) {
      final f = find.text(text);
      await tester.ensureVisible(f.last);
      await tester.pumpAndSettle();
      await tester.tap(f.last);
      await tester.pumpAndSettle();
      await precacheImages(tester);
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  const names = {
    'en': (settings: 'Settings', connection: 'Connection', appearance: 'Appearance and language'),
    'fa': (settings: 'تنظیمات', connection: 'اتصال', appearance: 'ظاهر و زبان'),
  };

  for (final lang in ['fa', 'en']) {
    for (final scale in [1.0, 1.3]) {
      final tag = '${lang}_x${scale == 1.0 ? '10' : '13'}';
      final n = names[lang]!;

      testWidgets('settings top page $tag', (tester) async {
        await shoot(tester, lang: lang, scale: scale, name: 'settings_top_$tag', taps: [n.settings]);
      });

      testWidgets('settings group Connection (Advanced) $tag', (tester) async {
        await shoot(
          tester,
          lang: lang,
          scale: scale,
          name: 'settings_connection_$tag',
          advanced: true,
          taps: [n.settings, n.connection],
        );
      });

      testWidgets('settings group Appearance and language $tag', (tester) async {
        await shoot(
          tester,
          lang: lang,
          scale: scale,
          name: 'settings_appearance_$tag',
          advanced: true,
          taps: [n.settings, n.appearance],
        );
      });
    }
  }
}
