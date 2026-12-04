import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/scheduler.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/advanced/advanced_settings.dart';
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/theme/app_theme.dart';
import 'package:vpn_app/core/theme/tokens.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';
import 'package:vpn_app/features/flags/dot_flag.dart';
import 'package:vpn_app/features/home/config_box.dart';
import 'package:vpn_app/l10n/gen/app_localizations.dart';

import '../fakes.dart';
import '../helpers.dart';

Future<ServerRepository> _repoNamed(String name) async {
  final r = await memoryRepo();
  final link = sampleRealityLink.replaceFirst(RegExp(r'#.*$'), '#${Uri.encodeComponent(name)}');
  await r.addManual(parseShareLink(link));
  return r;
}

Widget _boxHost(
  SettingsRepository s, {
  required ServerRepository repo,
  FakeTunnelPlatform? platform,
  FakeIpChecker? ip,
  String lang = 'en',
}) => ProviderScope(
  overrides: [
    settingsRepositoryProvider.overrideWithValue(s),
    secretStoreProvider.overrideWithValue(MemorySecretStore()),
    serverRepositoryProvider.overrideWithValue(repo),
    tunnelPlatformProvider.overrideWithValue(platform ?? FakeTunnelPlatform()),
    ipCheckerProvider.overrideWithValue(ip ?? FakeIpChecker(const [])),
    powerSaveProvider.overrideWith(FixedPowerSave.new),
  ],
  child: MaterialApp(
    locale: Locale(lang),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildTheme(ThemeTokens.aurora),
    home: const Scaffold(
      body: Padding(padding: EdgeInsets.all(18), child: ConfigBox()),
    ),
  ),
);

void main() {
  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
  }

  Future<SettingsRepository> en(WidgetTester tester) async => (await tester.runAsync(
    () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
  ))!;

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
  }

  DotFlag flag(WidgetTester tester) => tester.widget<DotFlag>(find.byType(DotFlag));

  testWidgets('not connected: the server name decides the flag, and there is no status word', (tester) async {
    await phone(tester);
    final repo = await tester.runAsync(() => _repoNamed('Germany-1'));
    await tester.pumpWidget(_boxHost(await en(tester), repo: repo!));
    await settle(tester);

    expect(find.byType(ConfigBox), findsOneWidget);
    expect(find.text('Germany-1'), findsOneWidget);
    expect(find.text('Connected'), findsNothing);
    expect(flag(tester).country, 'DE');
  });

  testWidgets('connected: the green "Connected" word, and the REAL exit country wins over the name', (tester) async {
    await phone(tester);
    final repo = await tester.runAsync(() => _repoNamed('Germany-1'));
    final platform = FakeTunnelPlatform();
    final ip = FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('185.1.1.1', 'NL')]);
    await tester.pumpWidget(_boxHost(await en(tester), platform: platform, ip: ip, repo: repo!));
    await settle(tester);

    final c = ProviderScope.containerOf(tester.element(find.byType(ConfigBox)));
    await c.read(tunnelProvider.notifier).connect();
    await tester.pump(const Duration(milliseconds: 50));
    platform.emit('connected');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump(const Duration(milliseconds: 100));

    final word = tester.widget<Text>(find.text('Connected'));
    expect(word.style!.color!.g, greaterThan(word.style!.color!.r), reason: 'green');
    expect(flag(tester).country, 'NL', reason: 'the exit country, not what the name says');
  });

  testWidgets('a name with no country (Auto-like): the flag appears as soon as the exit country is known', (
    tester,
  ) async {
    await phone(tester);
    final repo = await tester.runAsync(() => _repoNamed('my config'));
    final platform = FakeTunnelPlatform();
    final ip = FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('185.1.1.1', 'NL')]);
    await tester.pumpWidget(_boxHost(await en(tester), platform: platform, ip: ip, repo: repo!));
    await settle(tester);
    expect(flag(tester).country, isNull);

    final c = ProviderScope.containerOf(tester.element(find.byType(ConfigBox)));
    await c.read(tunnelProvider.notifier).connect();
    await tester.pump(const Duration(milliseconds: 50));
    platform.emit('connected');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('185.1.1.1'), findsOneWidget);
    expect(flag(tester).country, 'NL');
  });

  test('configBoxCountry: a known exit country wins at once; otherwise the name; otherwise nothing', () {
    expect(configBoxCountry(serverName: 'Germany-1', checked: true, exitCountry: 'nl'), 'NL');
    expect(configBoxCountry(serverName: 'Germany-1', checked: false, exitCountry: null), 'DE');
    expect(configBoxCountry(serverName: 'my config', checked: true, exitCountry: null), isNull);
    expect(configBoxCountry(serverName: null, checked: true, exitCountry: 'ZZ'), isNull, reason: 'no bundled flag');
  });

  testWidgets('a custom config with no country in its name: neutral card with a globe, never a guessed flag', (
    tester,
  ) async {
    await phone(tester);
    final repo = await tester.runAsync(() => _repoNamed('my config'));
    await tester.pumpWidget(_boxHost(await en(tester), repo: repo!));
    await settle(tester);

    expect(flag(tester).country, isNull);
    expect(find.byIcon(Icons.public_rounded), findsOneWidget);
  });

  testWidgets('dot flag is static: battery saver on schedules zero frames', (tester) async {
    await phone(tester);
    final repo = await tester.runAsync(() => _repoNamed('Germany-1'));
    await tester.pumpWidget(_boxHost(await en(tester), repo: repo!));
    await settle(tester);
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
  });
}
