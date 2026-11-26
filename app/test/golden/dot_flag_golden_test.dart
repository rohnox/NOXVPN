// Goldens of the dot-matrix flag card (model D): TR, DE, US and AT, in LTR and RTL, selected and
// not selected. See screens_golden_test.dart for how to update / check.
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/theme/app_theme.dart';
import 'package:vpn_app/core/theme/tokens.dart';
import 'package:vpn_app/features/flags/dot_flag.dart';

import '../helpers.dart';

Widget _card(String code, String name, int ms, {bool selected = false}) {
  return SizedBox(
    height: 84,
    child: FlagCard(
      country: code,
      selected: selected,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const Text('sing-box · VLESS reality', style: TextStyle(color: Color(0xFFB8C2DE), fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xCC0A0E1E), borderRadius: BorderRadius.circular(99)),
              child: Text(
                '$ms ms',
                style: const TextStyle(color: ThemeTokens.ok, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> shoot(WidgetTester tester, TextDirection dir, String name) async {
    tester.view.physicalSize = const Size(1080, 1500);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: dir,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(ThemeTokens.all.first),
          home: Directionality(
            textDirection: dir,
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    for (final (code, label, ms, sel) in [
                      ('TR', 'Türkiye', 206, false),
                      ('DE', 'Germany', 139, true),
                      ('US', 'United States', 204, false),
                      ('AT', 'Austria', 87, false),
                      ('JP', 'Japan', 301, true),
                    ]) ...[_card(code, label, ms, selected: sel), const SizedBox(height: 10)],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  testWidgets('dot flags, LTR (flag on the right)', (tester) async {
    await shoot(tester, TextDirection.ltr, 'dotflag_ltr');
  });

  testWidgets('dot flags, RTL (flag on the left)', (tester) async {
    await shoot(tester, TextDirection.rtl, 'dotflag_rtl');
  });
}
