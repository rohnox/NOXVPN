import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/theme/app_theme.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';
import 'package:vpn_app/features/home/home_screen.dart';
import 'package:vpn_app/features/welcome/welcome_screen.dart';

import '../fakes.dart';
import '../helpers.dart';

void main() {
  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
  }

  testWidgets('fresh install defaults to Persian, right-to-left, without saved locale', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(memorySettings);
    await tester.pumpWidget(testApp(s!, repo: (await tester.runAsync(memoryRepo))!));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('چطور شروع کنیم؟'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(WelcomeScreen))), TextDirection.rtl);
  });

  testWidgets('first launch shows the welcome screen in Persian, right-to-left', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(() => memorySettings({SettingsRepository.kLocale: 'fa'}));
    await tester.pumpWidget(testApp(s!, repo: (await tester.runAsync(memoryRepo))!));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('چطور شروع کنیم؟'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(WelcomeScreen))), TextDirection.rtl);
  });

  testWidgets('skip on welcome opens home and is remembered', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(() => memorySettings({SettingsRepository.kLocale: 'fa'}));
    await tester.pumpWidget(testApp(s!, repo: (await tester.runAsync(memoryRepo))!));
    await tester.pumpAndSettle();
    await tester.tap(find.text('رد شدن'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('محافظت نمی‌شوید'), findsNothing);
    expect(s.get(SettingsRepository.kOnboarded), '1');
  });

  testWidgets('without a config, the connect button opens the Servers tab with a hint instead of connecting', (
    tester,
  ) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    final platform = FakeTunnelPlatform();
    await tester.pumpWidget(testApp(s!, platform: platform, repo: (await tester.runAsync(memoryRepo))!));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('primary-connect-pill')));
    await tester.pumpAndSettle();
    expect(find.text('Choose a server first'), findsOneWidget);
    expect(platform.calls, isEmpty);
  });

  testWidgets('adding a link and connecting updates the hero status chip after real events', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    final repo = await tester.runAsync(repoWithSample);
    final platform = FakeTunnelPlatform();
    final ip = FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('185.113.10.60', 'DE')]);
    await tester.pumpWidget(testApp(s!, platform: platform, ip: ip, repo: repo!));
    await tester.pumpAndSettle();
    expect(find.text('Germany · 1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('primary-connect-pill')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('You are protected'), findsNothing);

    platform.emit('connected');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('You are protected'), findsNothing);
  });

  testWidgets('switching the theme recolors the app and is saved', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    await tester.pumpWidget(testApp(s!, repo: (await tester.runAsync(memoryRepo))!));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Appearance and language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appearance and language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aurora'));
    await tester.pumpAndSettle();

    final ctx = tester.element(find.text('Aurora'));
    expect(ctx.tokens.id, 'aurora');
    expect(s.get(SettingsRepository.kTheme), 'aurora');
  });

  testWidgets('switching the language to English flips the layout to left-to-right', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'}),
    );
    await tester.pumpWidget(testApp(s!, repo: (await tester.runAsync(memoryRepo))!));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تنظیمات'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ظاهر و زبان'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ظاهر و زبان'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('زبان'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsWidgets);
    expect(Directionality.of(tester.element(find.text('Language').first)), TextDirection.ltr);
    expect(s.get(SettingsRepository.kLocale), 'en');
  });

  testWidgets('tapping the Home hero card opens the quick server switcher sheet', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    final repo = await tester.runAsync(repoWithSample);
    await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: repo!));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-hero-card')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quick-server-sheet')), findsOneWidget);
    expect(find.text('Quick switch server'), findsOneWidget);
    expect(find.text('Details'), findsOneWidget);
  });

  testWidgets('tapping the dock Ping tile updates the latency inside the config hero card', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    final repo = await tester.runAsync(repoWithSample);
    final platform = FakeTunnelPlatform()..probeResult = const {'s0': 118};
    await tester.pumpWidget(testApp(s!, platform: platform, repo: repo!));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('capsule-ping-btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.descendant(of: find.byKey(const Key('home-hero-card')), matching: find.text('118 ms')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const Key('capsule-ping-btn')), matching: find.text('118 ms')),
      findsOneWidget,
    );
  });
}
