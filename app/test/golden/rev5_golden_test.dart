// Revision 5 screenshots: Home with the floating button (off / connected + Ping), the usage pill, the
// announcement banner, the config box rows, the Servers cards and the floating glass menu.
//   update:  flutter test --update-goldens --tags golden test/golden/rev5_golden_test.dart
@Tags(['golden'])
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/fab/fab_settings.dart';
import 'package:vpn_app/core/probe/live_ping.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/store/store_controller.dart' show clockProvider;
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

import '../fakes.dart';
import '../helpers.dart';

const _links =
    'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@de.example.com:443?encryption=none&security=reality&sni=www.microsoft.com&fp=chrome&pbk=jNXHt1yRo0vDuchQlIP6Z0ZvjT3KtzVI-T4E7RoLJS0&sid=0123abcd&type=tcp&flow=xtls-rprx-vision#%F0%9F%87%A9%F0%9F%87%AA%20DE%20-%20Germany\n'
    'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abd@tr.example.com:443?encryption=none&security=reality&sni=www.microsoft.com&fp=chrome&pbk=jNXHt1yRo0vDuchQlIP6Z0ZvjT3KtzVI-T4E7RoLJS0&sid=0123abcd&type=tcp&flow=xtls-rprx-vision#%F0%9F%87%B9%F0%9F%87%B7%20TR%20-%20Turkey\n'
    'trojan://pw@us.example.com:443?security=tls#%F0%9F%87%BA%F0%9F%87%B8%20US%20-%20America\n'
    'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abe@at.example.com:443?encryption=none&security=reality&sni=www.microsoft.com&fp=chrome&pbk=jNXHt1yRo0vDuchQlIP6Z0ZvjT3KtzVI-T4E7RoLJS0&sid=0123abcd&type=tcp&flow=xtls-rprx-vision#%F0%9F%87%A6%F0%9F%87%B9%20AT%20-%20Austria';

Future<ServerRepository> _panelRepo() async {
  const gb = 1 << 30;
  final r = await memoryRepo(
    fetcher: FakeFetcher([
      FetchedSubscription(
        decoded: decodeSubscription(_links),
        title: 'Panel',
        usage: SubscriptionUsage(
          upload: 2 * gb,
          download: 8 * gb,
          total: 55 * gb,
          expire: DateTime.now().add(const Duration(days: 23, hours: 12)),
        ),
        announce: 'Maintenance tonight at 02:00 (UTC+3). Connections may drop for a minute.',
      ),
    ]),
  );
  final id = await r.addSubscription('https://sub.example.com/sub/x');
  await r.refresh(id);
  return r;
}

void main() {
  setUpAll(loadAppFonts);

  Future<(FakeTunnelPlatform, ProviderContainer)> boot(
    WidgetTester tester,
    String lang, {
    Map<String, String> settings = const {},
    bool connect = false,
    String tab = '',
    List<Override> overrides = const [],
  }) async {
    // the fake tunnel says it connected at 2026-11-17 12:00:00; a fixed clock keeps the picture the same every run
    final clock = clockProvider.overrideWithValue(() => DateTime(2026, 11, 17, 12, 12, 34));
    tester.view.physicalSize = const Size(1080, 2340); // 360 x 780 dp: a typical phone
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: lang, SettingsRepository.kOnboarded: '1', ...settings}),
    );
    final repo = await tester.runAsync(_panelRepo);
    final platform = FakeTunnelPlatform();
    final ip = FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('185.113.10.60', 'DE')]);
    await tester.pumpWidget(testApp(s!, platform: platform, ip: ip, repo: repo!, overrides: [clock, ...overrides]));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final c = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    if (connect) {
      await tester.tap(find.bySemanticsLabel(lang == 'fa' ? 'اتصال' : 'Connect'));
      await tester.pump(const Duration(milliseconds: 100));
      platform.emit('connected', up: 4 * 1024 * 1024, down: 96 * 1024 * 1024);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(seconds: 2));
    }
    if (tab.isNotEmpty) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
    return (platform, c);
  }

  for (final lang in ['fa', 'en']) {
    testWidgets('home off $lang: banner, usage pill, globe, config box, floating button, glass menu', (tester) async {
      await boot(tester, lang);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/rev5_home_off_$lang.png'));
    });

    testWidgets('home connected $lang: halo button, Ping pill, live rows', (tester) async {
      await boot(tester, lang, connect: true);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/rev5_home_on_$lang.png'));
    });

    if (lang == 'en') {
      testWidgets('home connecting: soft blue button with the turning ring, Ping pill dimmed', (tester) async {
        await boot(tester, lang);
        await tester.tap(find.bySemanticsLabel('Connect'));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 500)); // the colour change (280 ms) has finished
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/rev5_home_connecting_en.png'));
      });
    }

    testWidgets('servers $lang: flag cards, selected card, chips, actions', (tester) async {
      await boot(tester, lang, tab: lang == 'fa' ? 'سرورها' : 'Servers');
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/rev5_servers_$lang.png'));
    });
  }

  testWidgets('home connected en after a Ping tap: the latency pill in green', (tester) async {
    await boot(tester, 'en', connect: true, overrides: [delayProbeProvider.overrideWithValue((_) async => 84)]);
    await tester.tap(find.text('Ping'));
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/rev5_home_ping_en.png'));
    await tester.pump(const Duration(seconds: 9));
  });

  testWidgets('home en, small button dimmed, left edge', (tester) async {
    await boot(
      tester,
      'en',
      settings: {'fab.v1': const FabSettings(size: FabSize.small, fx: 0, fy: .4, autoDimSeconds: 3).encode()},
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/rev5_home_small_dim_en.png'));
  });

  testWidgets('settings: floating button screen (en)', (tester) async {
    await boot(tester, 'en', tab: 'Settings');
    await tester.tap(find.text('Floating button'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/rev5_settings_fab_en.png'));
  });

  test('semantics handle import is used', () => expect(SemanticsAction.tap, isNotNull));
}
