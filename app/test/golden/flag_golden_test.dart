// Goldens of the config box on its flag: not connected (name decides) and connected (green word,
// real exit country), on a dark and on the lightest theme. See screens_golden_test.dart for how
// to update / check.
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/store/store_controller.dart' show clockProvider;
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

import '../fakes.dart';
import '../helpers.dart';

Future<ServerRepository> _repoNamed(String name) async {
  final r = await memoryRepo();
  final link = sampleRealityLink.replaceFirst(RegExp(r'#.*$'), '#${Uri.encodeComponent(name)}');
  final id = await r.addManual(parseShareLink(link));
  await r.recordTest(id, tcpMs: 60, delayMs: 142);
  return r;
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> shoot(
    WidgetTester tester, {
    required String name,
    required String serverName,
    String theme = 'softPurple',
    String exitCountry = 'DE',
    bool connect = false,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({
        SettingsRepository.kLocale: 'fa',
        SettingsRepository.kOnboarded: '1',
        SettingsRepository.kTheme: theme,
      }),
    );
    final repo = await tester.runAsync(() => _repoNamed(serverName));
    final platform = FakeTunnelPlatform();
    final ip = FakeIpChecker([const IpInfo('5.6.7.8', 'IR'), IpInfo('185.1.1.1', exitCountry)]);
    await tester.pumpWidget(
      testApp(
        s!,
        platform: platform,
        ip: ip,
        repo: repo!,
        overrides: [clockProvider.overrideWithValue(() => DateTime(2026, 11, 17, 12, 12, 34))],
      ),
    );
    await tester.pumpAndSettle();
    if (connect) {
      await tester.tap(find.bySemanticsLabel('اتصال'));
      await tester.pump(const Duration(milliseconds: 50));
      platform.emit('connected');
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  testWidgets('config box: name decides the flag (fa)', (tester) async {
    await shoot(tester, name: 'configbox_name_fa', serverName: 'آلمان · ۱');
  });

  testWidgets('config box: connected, exit country wins (fa)', (tester) async {
    await shoot(tester, name: 'configbox_connected_fa', serverName: 'Germany-1', exitCountry: 'NL', connect: true);
  });

  testWidgets('config box: lightest theme, white-heavy flag (fa)', (tester) async {
    await shoot(tester, name: 'configbox_ice_fa', serverName: 'Finland 2', theme: 'iceBlue');
  });

  testWidgets('config box: unknown country is a neutral card (fa)', (tester) async {
    await shoot(tester, name: 'configbox_neutral_fa', serverName: 'my config');
  });
}
