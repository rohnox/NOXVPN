// The Settings tab: ten groups, Simple / Advanced rows, search that opens a group and lights a row,
// one owner page per row.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/features/settings/settings_mode.dart';
import 'package:vpn_app/features/settings/settings_registry.dart';
import 'package:vpn_app/l10n/gen/app_localizations.dart';

import '../fakes.dart';
import '../helpers.dart';

void main() {
  late AppLocalizations en;

  setUpAll(() async {
    en = await AppLocalizations.delegate.load(const Locale('en'));
  });

  /// A tall phone, so a whole group page is built at once (lists build only what is near the screen).
  Future<SettingsRepository> boot(
    WidgetTester tester, {
    bool advanced = false,
    String? mode,
    bool shopOpen = false,
    String lang = 'en',
    double textScale = 1.0,
  }) async {
    await tester.pumpWidget(const SizedBox()); // a second boot in one test starts from nothing
    tester.view.physicalSize = const Size(1170, 14000);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final s = await tester.runAsync(
      () => memorySettings({
        SettingsRepository.kLocale: lang,
        SettingsRepository.kOnboarded: '1',
        if (mode != null || advanced) settingsModeKey: mode ?? 'advanced',
      }),
    );
    await tester.pumpWidget(
      testApp(s!, platform: FakeTunnelPlatform(), repo: (await tester.runAsync(memoryRepo))!, shopOpen: shopOpen),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(lang == 'en' ? 'Settings' : 'تنظیمات'));
    await tester.pumpAndSettle();
    return s;
  }

  Iterable<String> renderedRows(WidgetTester tester) => [
    for (final w in find.byWidgetPredicate((w) => w.key is ValueKey<String>, skipOffstage: false).evaluate())
      if ((w.widget.key! as ValueKey<String>).value.startsWith('setting-row:'))
        (w.widget.key! as ValueKey<String>).value.substring('setting-row:'.length),
  ];

  testWidgets('the top page lists the ten groups in order, with the Simple / Advanced switch and search on top', (
    tester,
  ) async {
    await boot(tester);
    expect(find.text('Search settings, e.g. DNS'), findsOneWidget);
    expect(find.text('Simple'), findsOneWidget);
    expect(find.text('Advanced'), findsOneWidget);
    final tops = [for (final g in SettingGroup.values) tester.getTopLeft(find.text(groupTitle(en, g))).dy];
    expect([...tops]..sort(), tops, reason: 'top to bottom in the order of the brief');
    for (final g in SettingGroup.values) {
      expect(find.text(groupSummary(en, g)), findsOneWidget, reason: g.name);
    }
  });

  testWidgets('every row is rendered in exactly one group page (Advanced mode)', (tester) async {
    await boot(tester, advanced: true);
    final seen = <String, SettingGroup>{};
    for (final g in SettingGroup.values) {
      await tester.tap(find.text(groupTitle(en, g)));
      await tester.pumpAndSettle();
      final ids = renderedRows(tester).toList();
      expect(ids.toSet().length, ids.length, reason: 'no row twice on the ${g.name} page');
      for (final id in ids) {
        expect(rowById(id).group, g, reason: '$id is shown on the ${g.name} page but belongs elsewhere');
        expect(seen.containsKey(id), isFalse, reason: '$id is on two pages');
        seen[id] = g;
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    const shopRows = {'orders', 'shopSecure', 'shopLock'}; // only while the shop is open
    final expected = settingRows.where((r) => !shopRows.contains(r.id)).map((r) => r.id).toSet(); // the shop is closed
    expect(seen.keys.toSet(), expected, reason: 'a row is missing from every page');
  });

  testWidgets('Simple mode hides the Advanced rows and says so; Advanced shows them with a tag', (tester) async {
    await boot(tester);
    await tester.tap(find.text('Connection'));
    await tester.pumpAndSettle();
    var rows = renderedRows(tester).toSet();
    expect(rows, containsAll(['kill', 'alwaysOn', 'boot']));
    expect(rows, isNot(contains('failoverAttempts')));
    expect(rows, isNot(contains('share')));
    expect(find.text('More options are shown in Advanced mode.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Advanced'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Connection'));
    await tester.pumpAndSettle();
    rows = renderedRows(tester).toSet();
    expect(rows, containsAll(['kill', 'failoverAttempts', 'share', 'qsTile']));
    expect(find.text('Advanced'), findsWidgets, reason: 'the small tag on each Advanced row');
    expect(find.text('More options are shown in Advanced mode.'), findsNothing);
  });

  testWidgets('the mode is saved, and the old stored value `full` opens in Advanced', (tester) async {
    final s = await boot(tester);
    await tester.tap(find.text('Advanced'));
    await tester.pumpAndSettle();
    expect(s.get(settingsModeKey), 'advanced');
    await tester.tap(find.text('Simple'));
    await tester.pumpAndSettle();
    expect(s.get(settingsModeKey), 'simple');

    await boot(tester, mode: 'full');
    await tester.tap(find.text('Routing and DNS'));
    await tester.pumpAndSettle();
    expect(renderedRows(tester), contains('ipv6'), reason: 'the old "full" value means Advanced');
  });

  testWidgets('search opens the group and lights up the row, also an Advanced row in Simple mode', (tester) async {
    await boot(tester);
    await tester.enterText(find.byType(TextField), 'mux');
    await tester.pumpAndSettle();
    expect(find.text('Simple'), findsNothing, reason: 'the mode switch makes room for the results');
    await tester.tap(find.text('Multiplex (Mux)'));
    await tester.pumpAndSettle();
    expect(find.text('Cores and protocols'), findsWidgets);
    expect(renderedRows(tester), contains('anti'), reason: 'the focused row is shown even though it is Advanced');
  });

  testWidgets('search also finds a group by its name, and says when nothing matches', (tester) async {
    await boot(tester);
    await tester.enterText(find.byType(TextField), 'notific');
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'zzzz-nothing');
    await tester.pumpAndSettle();
    expect(find.text('No setting matches.'), findsOneWidget);
  });

  testWidgets('moved settings still work: kill switch and connect-on-boot live in Connection only', (tester) async {
    final s = await boot(tester);
    await tester.tap(find.text('Connection'));
    await tester.pumpAndSettle();
    expect(find.text('Kill switch'), findsOneWidget);
    expect(find.text('Connect when the phone starts'), findsOneWidget);
    await tester.tap(find.byType(Switch).first); // the kill switch is the first row
    await tester.pumpAndSettle();
    expect(s.get('net.v1'), contains('"killSwitch":true'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Security and privacy'));
    await tester.pumpAndSettle();
    expect(find.text('Connect when the phone starts'), findsNothing, reason: 'one owner page');
  });

  testWidgets('the shop row exists only while the shop is open', (tester) async {
    await boot(tester, advanced: true);
    await tester.tap(find.text('Account and subscription'));
    await tester.pumpAndSettle();
    expect(renderedRows(tester), isNot(contains('orders')));
    await boot(tester, advanced: true, shopOpen: true);
    await tester.tap(find.text('Account and subscription'));
    await tester.pumpAndSettle();
    expect(renderedRows(tester), contains('orders'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Security and privacy'));
    await tester.pumpAndSettle();
    expect(renderedRows(tester), containsAll(['shopSecure', 'shopLock']));
  });

  for (final lang in ['en', 'fa']) {
    testWidgets('no overflow at font scale 1.3 on every page (Advanced, $lang)', (tester) async {
      await boot(tester, advanced: true, lang: lang, textScale: 1.3);
      expect(tester.takeException(), isNull);
      for (var i = 0; i < SettingGroup.values.length; i++) {
        final tiles = find.byIcon(groupIcon(SettingGroup.values[i]));
        await tester.tap(tiles.first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: SettingGroup.values[i].name);
        await tester.tap(find.byIcon(Icons.chevron_left)); // the back arrow (its tooltip is translated)
        await tester.pumpAndSettle();
      }
    });
  }
}
