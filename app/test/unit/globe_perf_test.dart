import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/globe/globe_data.dart';
import 'package:vpn_app/core/globe/globe_math.dart';
import 'package:vpn_app/core/globe/quality.dart';
import 'package:vpn_app/core/theme/tokens.dart';
import 'package:vpn_app/features/globe/globe.dart';

/// Records how long the painter's own work takes per frame (Dart side only, on this PC in debug
/// mode: far slower than a release build, so these are an upper bound for the CPU part).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final land = GlobeLand.decode(ByteData.sublistView(File('assets/globe/land.bin').readAsBytesSync()));
  final tokens = ThemeTokens.byId('softPurple');

  ({double avg, double p95}) measure(int tier, {required bool arcs}) {
    final governor = QualityGovernor()..tier = tier;
    final o = countryPoint('IR')!, t = countryPoint('NL')!;
    final view = routeView(o.$1, o.$2, t.$1, t.$2);
    final scene = GlobeScene(originLat: o.$1, originLon: o.$2)
      ..phase = arcs ? GlobePhase.connected : GlobePhase.idle
      ..arcProgress = arcs ? 1 : 0
      ..centerLat = view.$1
      ..centerLon = view.$2;
    if (arcs) {
      scene
        ..targetLat = t.$1
        ..targetLon = t.$2;
    }
    final painter = GlobePainter(scene: scene, land: land, governor: governor, tokens: tokens);
    const size = Size(360, 330);
    final ms = <double>[];
    for (var i = 0; i < 360; i++) {
      scene
        ..time = i / 30
        ..centerLon = view.$2 + i * .15;
      final rec = ui.PictureRecorder();
      final sw = Stopwatch()..start();
      painter.paint(Canvas(rec), size);
      sw.stop();
      rec.endRecording().dispose();
      if (i >= 30) ms.add(sw.elapsedMicroseconds / 1000); // skip warm-up
    }
    ms.sort();
    return (avg: ms.reduce((a, b) => a + b) / ms.length, p95: ms[(ms.length * .95).floor()]);
  }

  test('painter cost per frame, every quality tier (PC, debug mode)', () {
    final lines = <String>[];
    for (var tier = 0; tier < globeTiers.length; tier++) {
      for (final arcs in [false, true]) {
        final r = measure(tier, arcs: arcs);
        lines.add(
          'tier $tier (${globeTiers[tier].fps} fps, stride ${globeTiers[tier].dotStride}) '
          '${arcs ? 'connected' : 'idle     '}: avg ${r.avg.toStringAsFixed(2)} ms, p95 ${r.p95.toStringAsFixed(2)} ms',
        );
        expect(r.avg, lessThan(12), reason: 'tier $tier arcs=$arcs');
      }
    }
    // ignore: avoid_print
    print('GLOBE PERF\n${lines.join('\n')}');
    // the lightest tier must be cheaper than the richest
    expect(measure(2, arcs: true).avg, lessThanOrEqualTo(measure(0, arcs: true).avg * 1.2));
  });

  test('buffers are allocated once: a frame never grows memory with the number of frames', () {
    final o = countryPoint('IR')!;
    final scene = GlobeScene(originLat: o.$1, originLon: o.$2);
    final painter = GlobePainter(scene: scene, land: land, governor: QualityGovernor(), tokens: tokens);
    final before = ProcessInfo.currentRss;
    for (var i = 0; i < 3000; i++) {
      scene
        ..time = i / 30
        ..centerLon = i * .1;
      final rec = ui.PictureRecorder();
      painter.paint(Canvas(rec), const Size(360, 330));
      rec.endRecording().dispose();
    }
    final grown = ProcessInfo.currentRss - before;
    // 3000 frames must not retain anything per frame (generous bound against GC noise)
    expect(grown, lessThan(60 * 1024 * 1024), reason: 'RSS grew by ${(grown / 1048576).toStringAsFixed(1)} MB');
  });
}
