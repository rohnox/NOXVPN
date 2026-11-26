// Globe goldens: disconnected, connecting, connected (near and far). The painter is drawn with a
// fixed scene, so the images never depend on a clock. See screens_golden_test.dart for how to
// update / check.
@Tags(['golden'])
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/globe/globe_data.dart';
import 'package:vpn_app/core/globe/globe_math.dart';
import 'package:vpn_app/core/globe/quality.dart';
import 'package:vpn_app/core/theme/tokens.dart';
import 'package:vpn_app/features/globe/globe.dart';

GlobeLand _land() => GlobeLand.decode(ByteData.sublistView(File('assets/globe/land.bin').readAsBytesSync()));

GlobeScene _scene({
  required GlobePhase phase,
  required String from,
  String? to,
  double progress = 0,
  double time = 0,
  double? lat,
  double? lon,
}) {
  final o = countryPoint(from)!;
  final s = GlobeScene(originLat: o.$1, originLon: o.$2)
    ..phase = phase
    ..arcProgress = progress
    ..time = time;
  if (to != null) {
    final t = countryPoint(to)!;
    s
      ..targetLat = t.$1
      ..targetLon = t.$2;
    final m = routeView(o.$1, o.$2, t.$1, t.$2);
    s
      ..centerLat = m.$1
      ..centerLon = m.$2;
  }
  if (lat != null) s.centerLat = lat;
  if (lon != null) s.centerLon = lon;
  return s;
}

Future<void> _shoot(WidgetTester tester, GlobeScene scene, String name, {String theme = 'softPurple'}) async {
  final t = ThemeTokens.byId(theme);
  tester.view.physicalSize = const Size(720, 720);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        child: ColoredBox(
          color: t.base,
          child: CustomPaint(
            painter: GlobePainter(scene: scene, land: _land(), governor: QualityGovernor(), tokens: t),
            size: const Size(360, 360),
          ),
        ),
      ),
    ),
  );
  await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile('goldens/$name.png'));
}

void main() {
  testWidgets('globe: disconnected (slow idle, no arcs)', (tester) async {
    await _shoot(tester, _scene(phase: GlobePhase.idle, from: 'IR', lat: 18, lon: 40), 'globe_disconnected');
  });

  testWidgets('globe: connecting (view on the route, arcs growing, pulses)', (tester) async {
    await _shoot(
      tester,
      _scene(phase: GlobePhase.connecting, from: 'IR', to: 'DE', progress: .55, time: 1.3),
      'globe_connecting',
    );
  });

  testWidgets('globe: connected (3 arcs, ping ring on the target)', (tester) async {
    await _shoot(
      tester,
      _scene(phase: GlobePhase.connected, from: 'IR', to: 'NL', progress: 1, time: 3.1),
      'globe_connected',
    );
  });

  testWidgets('globe: connected, a long route (higher arcs)', (tester) async {
    await _shoot(
      tester,
      _scene(phase: GlobePhase.connected, from: 'IR', to: 'US', progress: 1, time: 2.2),
      'globe_connected_far',
    );
  });

  testWidgets('globe: light theme', (tester) async {
    await _shoot(
      tester,
      _scene(phase: GlobePhase.connected, from: 'IR', to: 'FI', progress: 1, time: 4.0),
      'globe_connected_ice',
      theme: 'iceBlue',
    );
  });
}
