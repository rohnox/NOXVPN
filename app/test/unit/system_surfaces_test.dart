// The numbers pushed to the home-screen widgets, and the "live speeds in the notification" setting.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/android/system_surfaces.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/providers.dart';

import '../helpers.dart';

class FakeSurfaces implements SystemSurfaces {
  final infos = <WidgetInfo>[];
  final speeds = <bool>[];

  @override
  Future<void> setWidgetInfo(WidgetInfo info) async => infos.add(info);

  @override
  Future<void> setNotificationSpeeds({required bool on}) async => speeds.add(on);
}

SubscriptionRow _sub(SubscriptionUsage u) => SubscriptionRow(id: 1, name: 'x', serverCount: 0, usage: u);

void main() {
  group('WidgetInfo.of (same rules as the Home usage pill)', () {
    test('no subscription or no numbers: nothing is invented', () {
      expect(WidgetInfo.of(null).isEmpty, isTrue);
      expect(WidgetInfo.of(_sub(const SubscriptionUsage())).isEmpty, isTrue);
      expect(WidgetInfo.none.toJson(), isNull); // clears the numbers on the phone side
    });

    test('days and data left', () {
      final expire = DateTime.utc(2030, 1, 1);
      final i = WidgetInfo.of(_sub(SubscriptionUsage(upload: 100, download: 200, total: 1000, expire: expire)));
      expect(i.expireAtMs, expire.millisecondsSinceEpoch);
      expect(i.remainingBytes, 700);
      expect(i.unlimitedTime, isFalse);
      expect(i.unlimitedData, isFalse);
      expect(jsonDecode(i.toJson()!), {
        'expireAtMs': expire.millisecondsSinceEpoch,
        'unlimitedTime': false,
        'remainingBytes': 700,
        'unlimitedData': false,
      });
    });

    test('total 0 and expire 0 mean unlimited, not zero', () {
      final i = WidgetInfo.of(
        _sub(
          SubscriptionUsage(
            upload: 5,
            download: 5,
            total: 0,
            expire: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
          ),
        ),
      );
      expect(i.unlimitedData, isTrue);
      expect(i.unlimitedTime, isTrue);
      expect(i.remainingBytes, -1);
      expect(i.expireAtMs, 0);
    });

    test('a used-up quota is 0 bytes left (the widget opens the app instead of connecting)', () {
      final i = WidgetInfo.of(_sub(const SubscriptionUsage(upload: 900, download: 900, total: 1000)));
      expect(i.remainingBytes, 0);
    });

    test('equal numbers are equal (so the phone is told only when something changed)', () {
      final a = WidgetInfo.of(_sub(const SubscriptionUsage(total: 10)));
      final b = WidgetInfo.of(_sub(const SubscriptionUsage(total: 10)));
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == WidgetInfo.of(_sub(const SubscriptionUsage(total: 11))), isFalse);
    });
  });

  group('notification speeds setting', () {
    test('off by default, stored, and told to the phone side', () async {
      final fake = FakeSurfaces();
      final repo = await memorySettings();
      final c = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repo), systemSurfacesProvider.overrideWithValue(fake)],
      );
      addTearDown(c.dispose);
      expect(c.read(notificationSpeedsProvider), isFalse);

      await c.read(notificationSpeedsProvider.notifier).set(on: true);
      expect(c.read(notificationSpeedsProvider), isTrue);
      expect(repo.get('notif.speeds'), '1');
      expect(fake.speeds, [true]);

      await c.read(notificationSpeedsProvider.notifier).set(on: false);
      expect(repo.get('notif.speeds'), '0');
      expect(fake.speeds, [true, false]);
    });

    test('a stored value is read back', () async {
      final repo = await memorySettings({'notif.speeds': '1'});
      final c = ProviderContainer(overrides: [settingsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      expect(c.read(notificationSpeedsProvider), isTrue);
    });
  });
}
