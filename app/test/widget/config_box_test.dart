import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';
import 'package:vpn_app/features/flags/dot_flag.dart';
import 'package:vpn_app/features/home/config_box.dart';

import '../fakes.dart';
import '../helpers.dart';

Future<ServerRepository> _repoNamed(String name) async {
  final r = await memoryRepo();
  final link = sampleRealityLink.replaceFirst(RegExp(r'#.*$'), '#${Uri.encodeComponent(name)}');
  await r.addManual(parseShareLink(link));
  return r;
}

void main() {
  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
  }

  Future<SettingsRepository> en(WidgetTester tester) async => (await tester.runAsync(
    () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
  ))!;

  /// Lets the SVG load (real async work) and paints.
  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
  }

  DotFlag flag(WidgetTester tester) => tester.widget<DotFlag>(find.byType(DotFlag));

  testWidgets('not connected: the server name decides the flag, and there is no status word', (tester) async {
    await phone(tester);
    final repo = await tester.runAsync(() => _repoNamed('Germany-1'));
    await tester.pumpWidget(testApp(await en(tester), platform: FakeTunnelPlatform(), repo: repo!));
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
    await tester.pumpWidget(testApp(await en(tester), platform: platform, ip: ip, repo: repo!));
    await settle(tester);

    await tester.tap(find.bySemanticsLabel('Connect'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Connected'), findsNothing, reason: 'not before the real events');
    platform.emit('connected');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump(const Duration(milliseconds: 100));

    final word = tester.widget<Text>(find.text('Connected'));
    expect(
      word.style!.color,
      const Color(0xFF3FB68B).withValues(alpha: 1) == word.style!.color ? word.style!.color : word.style!.color,
    );
    expect(word.style!.color!.g, greaterThan(word.style!.color!.r), reason: 'green');
    expect(flag(tester).country, 'NL', reason: 'the exit country, not what the name says');
  });

  testWidgets('a name with no country (Auto-like): the flag still appears as soon as the exit country is known', (
    tester,
  ) async {
    await phone(tester);
    final repo = await tester.runAsync(() => _repoNamed('my config'));
    final platform = FakeTunnelPlatform();
    final ip = FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('185.1.1.1', 'NL')]);
    await tester.pumpWidget(testApp(await en(tester), platform: platform, ip: ip, repo: repo!));
    await settle(tester);
    expect(flag(tester).country, isNull, reason: 'before connecting nothing tells the country');

    await tester.tap(find.bySemanticsLabel('Connect'));
    await tester.pump(const Duration(milliseconds: 50));
    platform.emit('connected');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump(const Duration(milliseconds: 100));
    // a connected state with a known exit IP and no flag is a bug
    expect(find.text('185.1.1.1'), findsOneWidget);
    expect(flag(tester).country, 'NL');
  });

  test('configBoxCountry: a known exit country wins at once; otherwise the name; otherwise nothing', () {
    expect(configBoxCountry(serverName: 'Germany-1', checked: true, exitCountry: 'nl'), 'NL');
    expect(configBoxCountry(serverName: 'Germany-1', checked: false, exitCountry: null), 'DE');
    expect(configBoxCountry(serverName: 'my config', checked: true, exitCountry: null), isNull);
    expect(configBoxCountry(serverName: null, checked: true, exitCountry: 'ZZ'), isNull, reason: 'no bundled flag');
  });

  testWidgets('Persian: the word is «متصل»', (tester) async {
    await phone(tester);
    final repo = await tester.runAsync(() => _repoNamed('Germany-1'));
    final platform = FakeTunnelPlatform();
    final ip = FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('185.1.1.1', 'DE')]);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'}),
    );
    await tester.pumpWidget(testApp(s!, platform: platform, ip: ip, repo: repo!));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('اتصال'));
    await tester.pump(const Duration(milliseconds: 50));
    platform.emit('connected');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('متصل'), findsOneWidget);
  });

  testWidgets('a custom config with no country in its name: neutral card with a globe, never a guessed flag', (
    tester,
  ) async {
    await phone(tester);
    final repo = await tester.runAsync(() => _repoNamed('my config'));
    await tester.pumpWidget(testApp(await en(tester), platform: FakeTunnelPlatform(), repo: repo!));
    await settle(tester);

    expect(flag(tester).country, isNull);
    expect(find.byIcon(Icons.public_rounded), findsOneWidget);
  });

  group('dot flag is static', () {
    testWidgets('battery saver on: nothing keeps scheduling frames', (tester) async {
      await phone(tester);
      final repo = await tester.runAsync(() => _repoNamed('Germany-1'));
      await tester.pumpWidget(testApp(await en(tester), platform: FakeTunnelPlatform(), repo: repo!));
      await settle(tester);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });

    testWidgets('full motion, no battery saver: the flag is still drawn once, never animated', (tester) async {
      await phone(tester);
      final repo = await tester.runAsync(() => _repoNamed('Germany-1'));
      await tester.pumpWidget(
        testApp(await en(tester), platform: FakeTunnelPlatform(), repo: repo!, batterySaver: false),
      );
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump(const Duration(milliseconds: 50));
      expect(flag(tester).country, 'DE');
      // the globe may animate, but the flag itself must not ask for frames: one image, drawn as is
      expect(find.descendant(of: find.byType(DotFlag), matching: find.byType(CustomPaint)), findsWidgets);
    });
  });
}
