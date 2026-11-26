import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';

import '../fakes.dart';
import '../helpers.dart';

void main() {
  testWidgets('Settings > Globe origin: Iran by default, searchable in the app language, the choice is saved', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: (await tester.runAsync(memoryRepo))!));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account and subscription'));
    await tester.pumpAndSettle();
    expect(find.text('Globe origin'), findsOneWidget);
    expect(find.text('Iran'), findsOneWidget, reason: 'the row shows the current origin');

    await tester.tap(find.text('Globe origin'));
    await tester.pumpAndSettle();
    expect(find.text('The country the arcs on the home globe start from. Default: Iran (Tehran).'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'turk');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Turkey'));
    await tester.pumpAndSettle();
    expect(s.get('globe.origin'), 'TR');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Turkey'), findsOneWidget, reason: 'the settings row follows the choice');
  });

  testWidgets('the origin list is in Persian when the app is Persian', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'}),
    );
    await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: (await tester.runAsync(memoryRepo))!));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تنظیمات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حساب و اشتراک'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مبدأ کره'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ترکیه');
    await tester.pumpAndSettle();
    expect(find.text('ترکیه'), findsWidgets);
  });
}
