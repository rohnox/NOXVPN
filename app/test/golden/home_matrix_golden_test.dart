// Home goldens on every required size (320x568, 360x640, 360x780, 390x844, 412x915, tablet 800x1280,
// landscape phone 780x360, unfolded foldable 673x841), each with and without the announcement banner, in
// LTR (en) and RTL (fa), at font scale 1.0 and 1.3. See screens_golden_test.dart for how to update / check.
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';

import '../fakes.dart';
import '../helpers.dart';
import '../widget/home_layout_test.dart' show homeTestSizes, repoWith;

void main() {
  setUpAll(loadAppFonts);

  for (final e in homeTestSizes.entries) {
    for (final banner in [false, true]) {
      for (final lang in ['en', 'fa']) {
        for (final scale in [1.0, 1.3]) {
          final name =
              'home_${e.key.replaceAll(' ', '_')}_${banner ? 'banner' : 'nobanner'}_${lang}_x${scale == 1.0 ? '10' : '13'}';
          testWidgets(name, (tester) async {
            tester.view.physicalSize = e.value;
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.reset);
            addTearDown(tester.platformDispatcher.clearAllTestValues);
            final s = await tester.runAsync(
              () => memorySettings({SettingsRepository.kLocale: lang, SettingsRepository.kOnboarded: '1'}),
            );
            final repo = await tester.runAsync(() => repoWith(banner: banner));
            await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: repo!));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/home_matrix/$name.png'));
          });
        }
      }
    }
  }
}
