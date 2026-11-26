import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/fab/fab_logic.dart';
import 'package:vpn_app/core/fab/fab_settings.dart';
import 'package:vpn_app/core/format/formatters.dart';
import 'package:vpn_app/core/tunnel/tunnel_state.dart';
import 'package:vpn_app/features/home/config_box.dart';
import 'package:vpn_app/features/shell/floating_button.dart';

/// Revision 5, step 3: the floating connect button's maths and settings (no widgets here).
void main() {
  group('FabGeometry', () {
    const g = FabGeometry(area: Rect.fromLTRB(0, 50, 400, 700), size: 64, margin: 14);

    test('the button moves between the margins, inside the area', () {
      expect(g.minX, 14);
      expect(g.maxX, 400 - 14 - 64);
      expect(g.minY, 50);
      expect(g.maxY, 700 - 64);
    });

    test('fractions round-trip: stored as fractions, restored to the same place', () {
      for (final f in [(0.0, 0.0), (1.0, 1.0), (.3, .8), (1.0, .72)]) {
        final p = g.positionFor(f.$1, f.$2);
        final back = g.fractionsOf(p);
        expect(back.$1, closeTo(f.$1, 1e-9));
        expect(back.$2, closeTo(f.$2, 1e-9));
      }
    });

    test('the same fractions give a sensible place after a rotation (new area)', () {
      const rotated = FabGeometry(area: Rect.fromLTRB(0, 30, 800, 340), size: 64, margin: 14);
      final p = rotated.positionFor(1, .5);
      expect(p.dx, rotated.maxX, reason: 'still on the right edge');
      expect(p.dy, inInclusiveRange(rotated.minY, rotated.maxY));
    });

    test('clamp keeps a dragged button inside', () {
      expect(g.clamp(const Offset(-50, -50)), const Offset(14, 50));
      expect(g.clamp(const Offset(9999, 9999)), Offset(g.maxX, g.maxY));
    });

    test('snap: the nearest horizontal edge, looking ahead along the fling', () {
      expect(g.snapX(100, 0), g.minX);
      expect(g.snapX(300, 0), g.maxX);
      // just left of the middle but flung to the right: it goes right
      final mid = (g.minX + g.maxX) / 2;
      expect(g.snapX(mid - 5, 2000), g.maxX);
      expect(g.snapX(mid + 5, -2000), g.minX);
    });

    test('a tiny area never produces NaN or an inverted range', () {
      const tiny = FabGeometry(area: Rect.fromLTRB(0, 0, 50, 50), size: 64, margin: 14);
      final p = tiny.positionFor(.5, .5);
      expect(p.dx.isFinite && p.dy.isFinite, isTrue);
      final f = tiny.fractionsOf(p);
      expect(f.$1.isFinite && f.$2.isFinite, isTrue);
    });
  });

  group('tap or drag', () {
    test('under 6 dp is a tap, from 6 dp it is a drag', () {
      expect(isFabDrag(Offset.zero, const Offset(5.9, 0)), isFalse);
      expect(isFabDrag(Offset.zero, const Offset(6, 0)), isTrue);
      expect(isFabDrag(Offset.zero, const Offset(4, 4.5)), isTrue, reason: 'distance, not one axis');
    });
  });

  group('Ping colours', () {
    test('green under 150 ms, amber up to 300, red above', () {
      expect(pingClassOf(0), PingClass.good);
      expect(pingClassOf(149), PingClass.good);
      expect(pingClassOf(150), PingClass.medium);
      expect(pingClassOf(300), PingClass.medium);
      expect(pingClassOf(301), PingClass.bad);
    });
  });

  group('look', () {
    test('connected / connecting / failed / locked / off', () {
      FabLook look(TunnelState s, {bool failed = false, bool locked = false}) =>
          fabLookFor(s, failedFlash: failed, locked: locked);
      expect(look(TunnelState.connected), FabLook.on);
      expect(look(TunnelState.connecting), FabLook.connecting);
      expect(look(TunnelState.disconnecting), FabLook.connecting);
      expect(look(TunnelState.failed, failed: true), FabLook.failed);
      expect(look(TunnelState.failed), FabLook.off, reason: 'the failed ring is only a short moment');
      expect(look(TunnelState.disconnected, locked: true), FabLook.locked);
      expect(look(TunnelState.connected, locked: true), FabLook.on, reason: 'a live tunnel can always be switched off');
      expect(look(TunnelState.connecting, locked: true), FabLook.connecting);
    });
  });

  group('FabSettings', () {
    test('defaults match the spec', () {
      const s = FabSettings();
      expect(s.size.dp, 64);
      expect(s.snap, isTrue);
      expect(s.snapMargin, 14);
      expect(s.autoDimSeconds, 0);
      expect(s.showPing, isTrue);
      expect(s.fixed, isFalse);
      expect(s.confirmDisconnect, isFalse);
      expect(s.everywhere, isTrue);
      expect([FabSize.small.dp, FabSize.normal.dp, FabSize.large.dp], [52, 64, 76]);
    });

    test('encode / decode round-trip', () {
      const s = FabSettings(
        size: FabSize.large,
        fixed: true,
        snap: false,
        snapMargin: 20,
        autoDimSeconds: 5,
        showPing: false,
        haptic: false,
        confirmDisconnect: true,
        everywhere: false,
        fx: .25,
        fy: .5,
      );
      final d = FabSettings.decode(s.encode());
      expect(d.encode(), s.encode());
      expect(d.size, FabSize.large);
      expect(d.snapMargin, 20);
      expect(d.autoDimSeconds, 5);
      expect(d.everywhere, isFalse);
    });

    test('garbage, wrong types and out-of-range values fall back to defaults', () {
      for (final raw in [null, '', 'not json', '[]', '{"margin":99,"dim":7,"fx":5,"fy":-3,"size":"huge"}']) {
        final d = FabSettings.decode(raw);
        expect(d.snapMargin, 14);
        expect(d.autoDimSeconds, 0);
        expect(d.size, FabSize.normal);
        expect(d.fx, inInclusiveRange(0.0, 1.0));
        expect(d.fy, inInclusiveRange(0.0, 1.0));
      }
    });
  });

  group('formatting used by the config box and the usage pill', () {
    test('duration is hh:mm:ss, hours do not wrap at 24', () {
      expect(formatDuration(Duration.zero), '00:00:00');
      expect(formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)), '01:02:03');
      expect(formatDuration(const Duration(hours: 30, seconds: 5)), '30:00:05');
    });

    test('compact bytes: "45 GB", Persian "۴۵ گیگ"', () {
      const gb = 1 << 30;
      expect(formatBytesCompact(45 * gb, lang: 'en', digits: DigitStyle.local), '45 GB');
      expect(formatBytesCompact(45 * gb, lang: 'fa', digits: DigitStyle.local), '۴۵ گیگ');
      expect(formatBytesCompact(1536 * 1024 * 1024, lang: 'en', digits: DigitStyle.latin), '1.5 GB');
      expect(formatBytesCompact(0, lang: 'en', digits: DigitStyle.latin), '0 B');
    });
  });
}
