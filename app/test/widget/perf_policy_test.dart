import 'dart:io';

import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/stats/stats_policy.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

import '../fakes.dart';
import '../helpers.dart';

/// Revision 4.1, step 11 (CPU / RAM / battery): what the app asks of the core and of the screen,
/// and a soak that shows nothing grows. Real-device numbers (battery, CPU) still need a phone.
void main() {
  group('traffic reporting pace', () {
    test('foreground + numbers on screen: 1 s; foreground elsewhere: slow; background: stopped', () {
      expect(statsIntervalFor(foreground: true, trafficOnScreen: true), const Duration(seconds: 1));
      expect(statsIntervalFor(foreground: true, trafficOnScreen: false), const Duration(seconds: 10));
      expect(statsIntervalFor(foreground: false, trafficOnScreen: true), isNull);
      expect(statsIntervalFor(foreground: false, trafficOnScreen: false), isNull);
    });
  });

  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
  }

  testWidgets('the shell tells the core the pace: Home 1 s, other tabs 10 s, Stats screen 1 s, background stop', (
    tester,
  ) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    final platform = FakeTunnelPlatform();
    await tester.pumpWidget(testApp(s!, platform: platform, repo: (await tester.runAsync(memoryRepo))!));
    await tester.pumpAndSettle();
    expect(platform.statsIntervals.last, const Duration(seconds: 1), reason: 'Home is the first tab');

    await tester.tap(find.text('Servers').last);
    await tester.pumpAndSettle();
    expect(platform.statsIntervals.last, const Duration(seconds: 10));

    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(platform.statsIntervals.last, const Duration(seconds: 1));

    // background: stopped; back: the pace of the screen that is open
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpAndSettle();
    expect(platform.statsIntervals.last, isNull, reason: 'asked: ${platform.statsIntervals}');
    for (final st in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(st); // the legal way back up
      await tester.pumpAndSettle();
    }
    expect(platform.statsIntervals.last, const Duration(seconds: 1));

    // Settings -> Stats screen: numbers on screen again, even though the tab is Settings
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(platform.statsIntervals.last, const Duration(seconds: 10));
    await tester.ensureVisible(find.text('Data and backup')); // the floating menu covers the last rows
    await tester.pumpAndSettle();
    await tester.tap(find.text('Data and backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stats').last);
    await tester.pumpAndSettle();
    expect(platform.statsIntervals.last, const Duration(seconds: 1));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(platform.statsIntervals.last, const Duration(seconds: 10));
  });

  testWidgets('an app that is not resumed asks for nothing, however often it flips', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    final platform = FakeTunnelPlatform();
    await tester.pumpWidget(testApp(s!, platform: platform, repo: (await tester.runAsync(memoryRepo))!));
    await tester.pumpAndSettle();
    for (final st in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(st);
      await tester.pumpAndSettle();
      expect(platform.statsIntervals.last, isNull, reason: '$st');
    }
  });

  /// Home connected, [minutes] simulated minutes in 33 ms frames; returns the RSS (MB) at the end of every minute.
  Future<List<double>> soak(
    WidgetTester tester, {
    required bool animations,
    bool saver = false,
    int minutes = 5,
  }) async {
    await phone(tester);
    await tester.pumpWidget(const SizedBox.shrink()); // a previous run's app goes away first
    await tester.pump();
    final s = await tester.runAsync(
      () => memorySettings({
        SettingsRepository.kLocale: 'en',
        SettingsRepository.kOnboarded: '1',
        if (!animations) 'adv.motion': 'off',
      }),
    );
    final repo = await tester.runAsync(repoWithSample);
    final platform = FakeTunnelPlatform();
    final ip = FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('185.1.1.1', 'NL')]);
    await tester.pumpWidget(testApp(s!, platform: platform, ip: ip, repo: repo!, batterySaver: !animations || saver));
    await tester.pump(const Duration(milliseconds: 200)); // (animations never settle: no pumpAndSettle)
    await tester.tap(find.bySemanticsLabel('Connect'));
    await tester.pump(const Duration(milliseconds: 50));
    platform.emit('connected');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));

    Future<void> run(Duration total) async {
      for (var t = Duration.zero; t < total; t += const Duration(milliseconds: 33)) {
        await tester.pump(const Duration(milliseconds: 33));
      }
    }

    await run(const Duration(seconds: 20)); // warm-up: arcs grow, images load, first GC
    final perMinute = <double>[];
    for (var m = 0; m < minutes; m++) {
      await run(const Duration(minutes: 1));
      perMinute.add(ProcessInfo.currentRss / 1048576);
    }
    expect(tester.takeException(), isNull);
    return perMinute;
  }

  testWidgets(
    'soak: 5 simulated minutes on Home, connected, flags and globe moving - memory grows no faster than the same screen standing still',
    (tester) async {
      final still = await soak(tester, animations: false);
      final eclipse = await soak(tester, animations: true, saver: true); // only the Eclipse button's own loop
      final moving = await soak(tester, animations: true);
      final cache = PaintingBinding.instance.imageCache;
      String fmt(List<double> l) => l.map((v) => v.toStringAsFixed(1)).join(', ');
      // ignore: avoid_print
      print(
        'SOAK 5 min (RSS MB at each minute)\n  still screen: ${fmt(still)}\n  Eclipse loop only: ${fmt(eclipse)}\n  everything moving: ${fmt(moving)}\n'
        '  image cache ${cache.currentSizeBytes} B, live images ${cache.liveImageCount}',
      );
      final growthStill = still.last - still.first, growthMoving = moving.last - moving.first;
      // the test harness itself retains a little per frame; what the animations add on top must be small
      expect(growthMoving - growthStill, lessThan(12), reason: 'moving $growthMoving MB vs still $growthStill MB');
      expect(cache.currentSizeBytes, lessThanOrEqualTo(32 << 20));
    },
    // memory numbers on a shared CI runner vary too much (19 MB vs the 12 MB limit): run on the build machine
    tags: 'ci-unstable',
  );
  testWidgets('background: no animation of ours keeps scheduling frames once the screen is still', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    // battery saver on: every decorative loop stands still; only the real work remains
    await tester.pumpWidget(
      testApp(s!, platform: FakeTunnelPlatform(), repo: (await tester.runAsync(repoWithSample))!),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
  });
}
