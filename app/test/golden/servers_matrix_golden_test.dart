// Servers goldens on every required size (the Home matrix), in LTR (en) and RTL (fa), at font scale 1.0
// and 1.3. See screens_golden_test.dart for how to update / check.
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../widget/home_layout_test.dart' show homeTestSizes;
import '../widget/servers_layout_test.dart' show openServers;

void main() {
  setUpAll(loadAppFonts);

  for (final e in homeTestSizes.entries) {
    for (final lang in ['en', 'fa']) {
      for (final scale in [1.0, 1.3]) {
        final name = 'servers_${e.key.replaceAll(' ', '_')}_${lang}_x${scale == 1.0 ? '10' : '13'}';
        testWidgets(name, (tester) async {
          await openServers(tester, e.value, lang, scale);
          expect(tester.takeException(), isNull);
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/servers_matrix/$name.png'));
        });
      }
    }
  }
}
