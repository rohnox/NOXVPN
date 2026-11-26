// Phase 3 screens: routing tab, apps, DNS, connection / kill switch, leak test.
//   update:  flutter test --update-goldens --tags golden test/golden/routing_golden_test.dart
@Tags(['golden'])
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/routing/leak_test.dart';
import 'package:vpn_app/core/routing/net_settings.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';
import 'package:vpn_app/features/routing/leak_test_screen.dart';

import '../fakes.dart';
import '../helpers.dart';
import 'screens_golden_test.dart' show precacheImages;

void main() {
  setUpAll(loadAppFonts);

  final net = const NetSettings(appMode: AppSplitMode.exclude, apps: ['ir.nasim']).withProfile(
    const RoutingProfile(
      id: defaultProfileId,
      name: '',
      mode: RoutingMode.smart,
      blockAds: true,
      rules: [
        RouteRule(id: 'a', type: RuleType.suffix, value: 'youtube.com', action: RuleAction.proxy),
        RouteRule(id: 'b', type: RuleType.cidr, value: '5.160.0.0/14', action: RuleAction.direct),
        RouteRule(id: 'c', type: RuleType.keyword, value: 'tracker', action: RuleAction.block, enabled: false),
      ],
    ),
  );

  Future<void> shoot(WidgetTester tester, String name, List<String> taps, {List<AppInfo> apps = const []}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({
        SettingsRepository.kLocale: 'fa',
        SettingsRepository.kOnboarded: '1',
        'net.v1': net.encode(),
      }),
    );
    final platform = FakeTunnelPlatform()..apps = apps;
    final leak = LeakTester(
      ip: FakeIpChecker(const [IpInfo('45.135.195.69', 'NL')]),
      get: (url, _) async => switch (url.toString()) {
        'https://bash.ws/id' => '123456',
        'https://bash.ws/dnsleak/test/123456?json' => jsonEncode([
          {'ip': '172.70.1.1', 'country': 'NL', 'asn': 'AS13335 Cloudflare', 'type': 'dns'},
          {'ip': '172.70.2.2', 'country': 'DE', 'asn': 'AS13335 Cloudflare', 'type': 'dns'},
        ]),
        _ => null,
      },
      lookup: (_) async {},
    );
    await tester.pumpWidget(
      testApp(
        s!,
        repo: (await tester.runAsync(memoryRepo))!,
        platform: platform,
        overrides: [leakTesterProvider.overrideWithValue(leak)],
      ),
    );
    await tester.pumpAndSettle();
    await precacheImages(tester);
    for (final t in taps) {
      if (find.text(t).evaluate().isEmpty) {
        await tester.dragUntilVisible(find.text(t), find.byType(Scrollable).hitTestable().first, const Offset(0, -200));
      }
      await tester.tap(find.text(t).last);
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  // routing, DNS and apps are rows of "Routing and DNS"; the leak test is an Advanced row of "Security and privacy"
  // and the connection page is the "Connection" group
  testWidgets('routing fa', (tester) => shoot(tester, 'routing_fa', ['تنظیمات', 'مسیریابی و DNS', 'مسیریابی']));

  testWidgets('apps fa', (tester) {
    return shoot(
      tester,
      'routing_apps_fa',
      ['تنظیمات', 'مسیریابی و DNS', 'اپ‌ها (تونل جدا)'],
      apps: const [
        AppInfo(package: 'ir.nasim', label: 'بله'),
        AppInfo(package: 'com.digikala', label: 'دیجی‌کالا'),
        AppInfo(package: 'org.telegram.messenger', label: 'Telegram'),
        AppInfo(package: 'com.google.android.youtube', label: 'YouTube'),
      ],
    );
  });

  testWidgets('dns fa', (tester) => shoot(tester, 'routing_dns_fa', ['تنظیمات', 'مسیریابی و DNS', 'DNS']));

  testWidgets('connection fa', (tester) => shoot(tester, 'routing_connection_fa', ['تنظیمات', 'اتصال']));

  testWidgets(
    'leak test fa',
    (tester) => shoot(tester, 'routing_leak_fa', ['تنظیمات', 'پیشرفته', 'امنیت و حریم خصوصی', 'تست نشت', 'شروع تست']),
  );
}
