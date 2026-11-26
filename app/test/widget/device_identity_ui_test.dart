// Settings > Account and subscription: "Send device info" switch, "This device" row; and the distinct
// "Device limit reached" state on the Servers screen and in the subscription card.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/device/device_providers.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';

import '../fakes.dart';
import '../helpers.dart';

const _tr = 'trojan://pw@tr.example.com:443?security=tls#TR';
const _hy = 'hysteria2://pw@hy.example.com:8443?sni=hy.example.com#HY';

void main() {
  Future<SettingsRepository> boot(
    WidgetTester tester, {
    ServerRepository? repo,
    Map<String, String> extra = const {},
  }) async {
    await tester.pumpWidget(const SizedBox());
    tester.view.physicalSize = const Size(1170, 4000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1', ...extra}),
    );
    final r = repo ?? (await tester.runAsync(memoryRepo))!;
    await tester.pumpWidget(
      testApp(
        s!,
        platform: FakeTunnelPlatform(),
        repo: r,
        overrides: [
          deviceIdentityProvider.overrideWithValue(
            testIdentity(null, FakeDevicePlatform(rawId: 'a1b2c3d4e5f60718', model: 'Pixel 7', osVersion: '14')),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    return s;
  }

  Future<void> openAccount(WidgetTester tester) async {
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account and subscription'));
    await tester.pumpAndSettle();
  }

  group('Settings > Account and subscription', () {
    testWidgets('"Send device info" is on by default; turning it off asks first and can be cancelled', (tester) async {
      final s = await boot(tester);
      await openAccount(tester);
      final row = find.text('Send device info to the subscription provider');
      expect(row, findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(find.text('Turn off device info?'), findsOneWidget);
      expect(find.textContaining('Subscriptions that limit the number of devices may stop working'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
      expect(s.get(sendDeviceInfoKey), isNull);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Turn off'));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
      expect(s.get(sendDeviceInfoKey), '0');

      // turning it back on needs no question
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
      expect(s.get(sendDeviceInfoKey), '1');
    });

    testWidgets('"This device" shows model, Android version and the first 8 characters of the id, with a copy button', (
      tester,
    ) async {
      await boot(tester);
      await openAccount(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      expect(find.text('This device'), findsOneWidget);
      final info = await tester.runAsync(
        () =>
            testIdentity(null, FakeDevicePlatform(rawId: 'a1b2c3d4e5f60718', model: 'Pixel 7', osVersion: '14')).info(),
      );
      expect(find.text('Pixel 7 · Android 14 · ID ${info!.shortId}'), findsOneWidget);
      // never the full id on screen
      expect(find.textContaining(info.hwid), findsNothing);

      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await tester.tap(find.byTooltip('Copy device ID'));
      await tester.pumpAndSettle();
      expect(copied, info.shortId);
      expect(find.textContaining('Device ID copied'), findsOneWidget);
    });
  });

  group('device limit reached', () {
    Future<ServerRepository> refusedRepo() async {
      final fetcher = FakeFetcher([
        FetchedSubscription(decoded: decodeSubscription('$_tr\n$_hy'), title: 'NOX'),
        const SubscriptionFetchException('device_limit'),
      ]);
      final r = await memoryRepo(fetcher: fetcher);
      final id = await r.addSubscription('https://sub.example.com/sub/x');
      await r.refresh(id); // the panel refuses this device
      return r;
    }

    testWidgets('the Servers screen says so, with a way to support, and the old servers stay listed', (tester) async {
      final repo = await tester.runAsync(refusedRepo);
      await boot(tester, repo: repo);
      await tester.tap(find.text('Servers').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('device-limit-box')), findsOneWidget);
      expect(find.text('Device limit reached'), findsOneWidget);
      expect(find.textContaining('Remove an old device in your account or contact support'), findsOneWidget);
      expect(find.textContaining('TR'), findsWidgets, reason: 'the last good servers are still there');
    });

    testWidgets('the subscription card shows the distinct state, not the generic "update failed"', (tester) async {
      final repo = await tester.runAsync(refusedRepo);
      await boot(tester, repo: repo);
      await openAccount(tester);
      await tester.tap(find.text('Subscriptions'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('device-limit-box')), findsOneWidget);
      expect(find.text('Device limit reached'), findsOneWidget);
      expect(find.textContaining('The last update failed'), findsNothing);
      expect(
        find.text('Contact support'),
        findsOneWidget,
        reason: 'the placeholder brand and the panel gave no support link',
      );
    });
  });
}
