import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/globe/globe_math.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/theme/app_theme.dart';
import 'package:vpn_app/core/theme/tokens.dart';
import 'package:vpn_app/features/globe/globe.dart';
import 'package:vpn_app/features/home/config_box.dart';

import '../fakes.dart';
import '../helpers.dart';

void main() {
  Widget host({
    required GlobePhase phase,
    String? target,
    bool animate = true,
    double height = 300,
    String origin = 'IR',
  }) => ProviderScope(
    child: MaterialApp(
      theme: buildTheme(ThemeTokens.byId('softPurple'))
          .copyWith(extensions: [AppColors(ThemeTokens.byId('softPurple'))]),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 320,
            height: height,
            child: Globe(
              key: const Key('g'),
              phase: phase,
              originCountry: origin,
              targetCountry: target,
              animate: animate,
            ),
          ),
        ),
      ),
    ),
  );

  GlobeScene sceneOf(WidgetTester tester) {
    final p = tester.widget<CustomPaint>(
      find.descendant(of: find.byKey(const Key('g')), matching: find.byType(CustomPaint)).first,
    );
    return (p.painter! as GlobePainter).scene;
  }

  /// The land data is read from the asset bundle (real async work).
  Future<void> loadLand(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
  }

  Future<void> run(WidgetTester tester, Duration total, {Duration step = const Duration(milliseconds: 16)}) async {
    for (var t = Duration.zero; t < total; t += step) {
      await tester.pump(step);
    }
  }

  testWidgets('connecting: the arcs grow to the full length and the view settles on the route', (tester) async {
    await tester.pumpWidget(host(phase: GlobePhase.connecting, target: 'DE'));
    await loadLand(tester);
    final scene = sceneOf(tester);
    expect(scene.arcProgress, lessThan(1));
    await run(tester, const Duration(milliseconds: 600));
    expect(scene.arcProgress, inExclusiveRange(0, 1), reason: 'growing');
    await run(tester, const Duration(milliseconds: 2500));
    expect(scene.arcProgress, 1);
    final want = routeView(scene.originLat, scene.originLon, scene.targetLat!, scene.targetLon!);
    expect(scene.centerLat, closeTo(want.$1, 1.0));
    expect(shortestDelta(scene.centerLon, want.$2).abs(), lessThan(1.0));
  });

  testWidgets('connected: arcs stay drawn, the ping/pulse clock keeps running', (tester) async {
    await tester.pumpWidget(host(phase: GlobePhase.connected, target: 'NL'));
    await loadLand(tester);
    final scene = sceneOf(tester);
    await run(tester, const Duration(seconds: 3));
    expect(scene.arcProgress, 1);
    final t0 = scene.time;
    await run(tester, const Duration(seconds: 1));
    expect(scene.time, greaterThan(t0));
  });

  testWidgets('disconnecting: the arcs retract, then the target is forgotten and the globe turns again', (
    tester,
  ) async {
    await tester.pumpWidget(host(phase: GlobePhase.connected, target: 'NL'));
    await loadLand(tester);
    final scene = sceneOf(tester);
    await run(tester, const Duration(seconds: 3));
    expect(scene.arcProgress, 1);

    await tester.pumpWidget(host(phase: GlobePhase.disconnecting));
    await run(tester, const Duration(milliseconds: 300));
    expect(scene.arcProgress, inExclusiveRange(0, 1), reason: 'retracting, not vanished');
    expect(scene.hasTarget, isTrue, reason: 'still drawn toward the old target while it retracts');
    await run(tester, const Duration(milliseconds: 1200));
    expect(scene.arcProgress, 0);
    expect(scene.hasTarget, isFalse);

    final lon0 = scene.centerLon;
    await run(tester, const Duration(seconds: 2));
    expect(shortestDelta(lon0, scene.centerLon).abs(), greaterThan(3), reason: 'idle rotation');
  });

  testWidgets('disconnected / idle: slow rotation, never any arc', (tester) async {
    await tester.pumpWidget(host(phase: GlobePhase.idle));
    await loadLand(tester);
    final scene = sceneOf(tester);
    final lon0 = scene.centerLon;
    await run(tester, const Duration(seconds: 3));
    expect(scene.arcProgress, 0);
    final turned = shortestDelta(lon0, scene.centerLon).abs();
    expect(turned, inInclusiveRange(5, 30), reason: 'a few degrees per second, not a spin');
  });

  testWidgets('connecting without any known target draws no arc (nothing is invented)', (tester) async {
    await tester.pumpWidget(host(phase: GlobePhase.connecting));
    await loadLand(tester);
    final scene = sceneOf(tester);
    await run(tester, const Duration(seconds: 2));
    expect(scene.hasTarget, isFalse);
    expect(scene.arcProgress, 0);
  });

  testWidgets('reduced motion: a still globe with the arcs already drawn, and no frames are scheduled', (tester) async {
    await tester.pumpWidget(host(phase: GlobePhase.connected, target: 'NL', animate: false));
    await loadLand(tester);
    final scene = sceneOf(tester);
    expect(scene.arcProgress, 1);
    final want = routeView(scene.originLat, scene.originLon, scene.targetLat!, scene.targetLon!);
    expect(scene.centerLat, closeTo(want.$1, 1e-9));
    await tester.pump(const Duration(milliseconds: 100));
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    final t0 = scene.time;
    await run(tester, const Duration(seconds: 1));
    expect(scene.time, t0, reason: 'nothing moves');
  });

  testWidgets('reduced motion, disconnected: a still globe without arcs', (tester) async {
    await tester.pumpWidget(host(phase: GlobePhase.idle, animate: false));
    await loadLand(tester);
    final scene = sceneOf(tester);
    expect(scene.arcProgress, 0);
    await tester.pump(const Duration(milliseconds: 100));
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
  });

  testWidgets('frame cap: never more than 30 repaints a second', (tester) async {
    await tester.pumpWidget(host(phase: GlobePhase.connected, target: 'NL'));
    await loadLand(tester);
    final scene = sceneOf(tester);
    var n = 0;
    scene.addListener(() => n++);
    await run(tester, const Duration(seconds: 2), step: const Duration(milliseconds: 8)); // a 125 Hz screen
    expect(n, inInclusiveRange(30, 62), reason: '2 s at a 30 fps cap');
  });

  testWidgets('a zone shorter than the minimum draws nothing and stops asking for frames', (tester) async {
    await tester.pumpWidget(host(phase: GlobePhase.connected, target: 'NL', height: kGlobeMinHeight - 20));
    await loadLand(tester);
    await run(tester, const Duration(milliseconds: 200));
    final scene = sceneOf(tester);
    expect(scene.hidden, isTrue);
    await tester.pump(const Duration(milliseconds: 100));
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse, reason: 'a hidden globe costs nothing');
  });

  testWidgets('Home: the globe is wrapped so it can never take a touch, and never overlaps the config box', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    final repo = await tester.runAsync(repoWithSample);
    await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: repo!));
    await tester.pumpAndSettle();
    final globe = find.byKey(const Key('home-globe'));
    expect(globe, findsOneWidget);
    expect(find.ancestor(of: globe, matching: find.byType(IgnorePointer)), findsWidgets);
    expect(find.ancestor(of: globe, matching: find.byType(RepaintBoundary)), findsWidgets);
    expect(tester.getRect(globe).overlaps(tester.getRect(find.byType(ConfigBox))), isFalse);
  });
}
