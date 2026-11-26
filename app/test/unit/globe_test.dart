import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/flags/flag_codes.g.dart';
import 'package:vpn_app/core/globe/country_data.g.dart';
import 'package:vpn_app/core/globe/globe_data.dart';
import 'package:vpn_app/core/globe/globe_math.dart';
import 'package:vpn_app/core/globe/globe_target.dart';
import 'package:vpn_app/core/globe/quality.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/tunnel/tunnel_state.dart';

import '../helpers.dart';

double _deg(double rad) => rad * 180 / math.pi;

void main() {
  group('projection and great-circle math', () {
    final u = List<double>.filled(3, 0);
    final out = List<double>.filled(3, 0);

    test('lat/lon <-> unit vector round trip', () {
      for (final p in [(0.0, 0.0), (35.69, 51.39), (-33.9, 151.2), (89.0, 10.0), (-45.0, -170.0)]) {
        latLonToUnit(p.$1, p.$2, u);
        expect(math.sqrt(u[0] * u[0] + u[1] * u[1] + u[2] * u[2]), closeTo(1, 1e-12));
        final back = unitToLatLon(u[0], u[1], u[2]);
        expect(back.$1, closeTo(p.$1, 1e-9));
        expect(back.$2, closeTo(p.$2, 1e-9));
      }
    });

    test('the view centre lands in the middle of the disc, facing the viewer', () {
      final rot = ViewRotation()..set(35.0, 51.0);
      latLonToUnit(35.0, 51.0, u);
      expect(rot.project(u[0], u[1], u[2], 1, out, 0), isTrue);
      expect(out[0], closeTo(0, 1e-9));
      expect(out[1], closeTo(0, 1e-9));
      expect(out[2], closeTo(1, 1e-9));
    });

    test('north is up, east is right', () {
      final rot = ViewRotation()..set(0, 0);
      latLonToUnit(30, 0, u); // north of the centre
      rot.project(u[0], u[1], u[2], 1, out, 0);
      expect(out[1], lessThan(0), reason: 'screen y grows downward, so north is negative');
      latLonToUnit(0, 30, u); // east of the centre
      rot.project(u[0], u[1], u[2], 1, out, 0);
      expect(out[0], greaterThan(0));
    });

    test('the limb is 90 degrees away; beyond it is the back hemisphere (hidden)', () {
      final rot = ViewRotation()..set(0, 0);
      latLonToUnit(0, 90, u);
      expect(rot.project(u[0], u[1], u[2], 1, out, 0), isTrue);
      expect(out[0], closeTo(1, 1e-9));
      latLonToUnit(0, 100, u);
      expect(rot.project(u[0], u[1], u[2], 1, out, 0), isFalse);
      latLonToUnit(0, 180, u); // the antipode
      expect(rot.project(u[0], u[1], u[2], 1, out, 0), isFalse);
    });

    test('a lifted arc point just behind the limb still shows when it sticks out past the silhouette', () {
      final rot = ViewRotation()..set(0, 0);
      latLonToUnit(0, 98, u); // behind the globe
      expect(rot.project(u[0], u[1], u[2], 1.0, out, 0), isFalse);
      expect(rot.project(u[0], u[1], u[2], 1.3, out, 0), isTrue);
      latLonToUnit(0, 150, u); // far behind: lifting does not bring it out
      expect(rot.project(u[0], u[1], u[2], 1.1, out, 0), isFalse);
    });

    test('great circle: ends are the ends, the middle is equally far from both', () {
      final a = List<double>.filled(3, 0), b = List<double>.filled(3, 0), m = List<double>.filled(3, 0);
      latLonToUnit(35.69, 51.39, a);
      latLonToUnit(52.2, 5.3, b);
      slerp(a, b, 0, m);
      expect(m[0], closeTo(a[0], 1e-9));
      slerp(a, b, 1, m);
      expect(m[2], closeTo(b[2], 1e-9));
      slerp(a, b, .5, m);
      final da = math.acos(a[0] * m[0] + a[1] * m[1] + a[2] * m[2]);
      final db = math.acos(b[0] * m[0] + b[1] * m[1] + b[2] * m[2]);
      expect(da, closeTo(db, 1e-9));
      expect(math.sqrt(m[0] * m[0] + m[1] * m[1] + m[2] * m[2]), closeTo(1, 1e-9), reason: 'stays on the sphere');
    });

    test('angular distance: known distances', () {
      // Tehran - Frankfurt is about 3,770 km ~ 33.9 degrees of arc
      final d = _deg(angularDistance(35.69, 51.39, 50.11, 8.68));
      expect(d, closeTo(33.9, 0.6));
      expect(angularDistance(10, 10, 10, 10), closeTo(0, 1e-6));
      expect(_deg(angularDistance(0, 0, 0, 180)), closeTo(180, 1e-6));
      expect(_deg(angularDistance(90, 0, -90, 0)), closeTo(180, 1e-6));
    });

    test('arc height: zero at both ends, highest in the middle, longer routes rise more', () {
      final lift = arcLift(math.pi / 3);
      expect(arcRadius(0, lift), 1);
      expect(arcRadius(1, lift), closeTo(1, 1e-12));
      expect(arcRadius(.5, lift), closeTo(1 + lift, 1e-12));
      expect(arcLift(math.pi * .9), greaterThan(arcLift(.2)));
      expect(arcLift(100), lessThanOrEqualTo(.25 + 1e-9), reason: 'capped');
    });

    test('shortest turn between longitudes wraps around 180', () {
      expect(shortestDelta(170, -170), closeTo(20, 1e-9));
      expect(shortestDelta(-170, 170), closeTo(-20, 1e-9));
      expect(shortestDelta(10, 30), closeTo(20, 1e-9));
      expect(shortestDelta(0, 180).abs(), closeTo(180, 1e-9));
    });

    test('the route view shows both ends and tilts so the arcs bulge upward on screen', () {
      for (final pair in [
        ((35.69, 51.39), (52.2, 5.3)),
        ((35.69, 51.39), (37.0, -95.0)),
        ((35.69, 51.39), (-33.9, 151.2)),
        ((35.69, 51.39), (1.35, 103.8)),
        ((35.69, 51.39), (-23.5, -46.6)), // Sao Paulo
        ((35.69, 51.39), (35.7, 139.7)), // Tokyo
      ]) {
        final mid = midpoint(pair.$1.$1, pair.$1.$2, pair.$2.$1, pair.$2.$2);
        expect(angularDistance(mid.$1, mid.$2, pair.$1.$1, pair.$1.$2), lessThan(math.pi / 2));
        final m = routeView(pair.$1.$1, pair.$1.$2, pair.$2.$1, pair.$2.$2);
        expect(m.$1, lessThan(mid.$1), reason: 'camera to the south of the middle');
        expect(m.$2, closeTo(mid.$2, 1e-9));
        final rot = ViewRotation()..set(m.$1, m.$2);
        for (final p in [pair.$1, pair.$2]) {
          latLonToUnit(p.$1, p.$2, u);
          expect(rot.project(u[0], u[1], u[2], 1, out, 0), isTrue);
        }
      }
    });
  });

  group('baked data', () {
    final land = GlobeLand.decode(ByteData.sublistView(File('assets/globe/land.bin').readAsBytesSync()));

    bool dotNear(double lat, double lon, double maxDeg) {
      latLonToUnit(lat, lon, [0, 0, 0]);
      final t = List<double>.filled(3, 0);
      latLonToUnit(lat, lon, t);
      final cosMax = math.cos(maxDeg * math.pi / 180);
      for (var i = 0; i < land.count; i++) {
        final d = land.xyz[i * 3] * t[0] + land.xyz[i * 3 + 1] * t[1] + land.xyz[i * 3 + 2] * t[2];
        if (d >= cosMax) return true;
      }
      return false;
    }

    test('thousands of land dots, unit length', () {
      expect(land.count, inInclusiveRange(3000, 8000));
      for (var i = 0; i < land.count; i += 97) {
        final x = land.xyz[i * 3], y = land.xyz[i * 3 + 1], z = land.xyz[i * 3 + 2];
        expect(math.sqrt(x * x + y * y + z * z), closeTo(1, 1e-5));
      }
    });

    test('dots where there is land, none in the open ocean', () {
      for (final p in [
        (52.5, 13.4), // Berlin
        (35.7, 51.4), // Tehran
        (23.0, 10.0), // Sahara
        (-25.0, 134.0), // Australia
        (40.0, -100.0), // USA
        (72.0, -42.0), // Greenland
        (-80.0, 20.0), // Antarctica
        (60.0, 100.0), // Siberia
      ]) {
        expect(dotNear(p.$1, p.$2, 2.2), isTrue, reason: 'land at $p');
      }
      for (final p in [
        (0.0, -140.0), // Pacific
        (-35.0, -140.0),
        (30.0, -40.0), // North Atlantic
        (-40.0, 80.0), // Indian Ocean
        (-55.0, -120.0), // Southern Pacific
      ]) {
        expect(dotNear(p.$1, p.$2, 1.2), isFalse, reason: 'ocean at $p');
      }
    });

    test('a broken file is refused, not half-read', () {
      expect(() => GlobeLand.decode(ByteData(4)), throwsFormatException);
      final bad = ByteData(16)..setUint32(0, 0x12345678, Endian.big);
      expect(() => GlobeLand.decode(bad), throwsFormatException);
      final cut = ByteData(12)
        ..setUint32(0, 0x474C4231, Endian.big)
        ..setUint32(4, 100, Endian.little);
      expect(() => GlobeLand.decode(cut), throwsFormatException);
    });

    test('country table: label points + names in all 8 languages, Iran is Tehran', () {
      expect(countryCentroids.length, greaterThan(200));
      expect(countryPoint('IR'), tehran);
      expect(countryPoint('ir'), tehran);
      expect(countryPoint('NL')!.$1, closeTo(52, 2));
      expect(countryPoint('ZZ'), isNull);
      expect(countryPoint(null), isNull);
      expect(countryName('DE', 'en'), 'Germany');
      expect(countryName('DE', 'fa'), 'آلمان');
      expect(countryName('DE', 'zh'), '德国');
      expect(countryName('XX', 'en'), 'XX');
      for (final names in countryNames.values) {
        expect(names, hasLength(8));
        expect(names.every((n) => n.isNotEmpty), isTrue);
      }
    });

    test('every bundled flag country has a place on the globe (the ones a server can be in)', () {
      final missing = [
        'DE',
        'NL',
        'FI',
        'FR',
        'GB',
        'SE',
        'NO',
        'DK',
        'PL',
        'CZ',
        'AT',
        'CH',
        'IT',
        'ES',
        'PT',
        'IE',
        'US',
        'CA',
        'JP',
        'SG',
        'HK',
        'TR',
        'AE',
        'IR',
        'RU',
        'UA',
        'IN',
        'AU',
        'BR',
      ].where((c) => countryPoint(c) == null || !flagCodes.contains(c)).toList();
      expect(missing, isEmpty);
    });

    test('origin choices are sorted by the name in the chosen language', () {
      final fa = originChoices('fa');
      final names = fa.map((c) => countryName(c, 'fa')).toList();
      expect(names, [...names]..sort());
      expect(fa, contains('IR'));
    });
  });

  group('origin setting', () {
    test('default Iran; the choice is saved and a bad code is ignored', () async {
      final s = await memorySettings();
      final c = ProviderContainer(overrides: [settingsRepositoryProvider.overrideWithValue(s)]);
      addTearDown(c.dispose);
      expect(c.read(globeOriginProvider), 'IR');
      await c.read(globeOriginProvider.notifier).select('tr');
      expect(c.read(globeOriginProvider), 'TR');
      expect(s.get('globe.origin'), 'TR');
      await c.read(globeOriginProvider.notifier).select('ZZ');
      expect(c.read(globeOriginProvider), 'TR');

      final c2 = ProviderContainer(overrides: [settingsRepositoryProvider.overrideWithValue(s)]);
      addTearDown(c2.dispose);
      expect(c2.read(globeOriginProvider), 'TR');
    });
  });

  group('target country', () {
    test('disconnected / failed: no target (no arcs)', () {
      expect(
        globeTarget(state: TunnelState.disconnected, verified: false, exitCountry: 'DE', serverName: 'Germany'),
        isNull,
      );
      expect(globeTarget(state: TunnelState.failed, verified: false, exitCountry: null, serverName: 'Germany'), isNull);
    });

    test('verified tunnel: the REAL exit country wins over the server name', () {
      expect(
        globeTarget(state: TunnelState.connected, verified: true, exitCountry: 'NL', serverName: 'Germany-1'),
        'NL',
      );
    });

    test('connecting / not yet verified: the server config country is the fallback', () {
      expect(
        globeTarget(state: TunnelState.connecting, verified: false, exitCountry: null, serverName: 'Germany-1'),
        'DE',
      );
      expect(
        globeTarget(state: TunnelState.connected, verified: false, exitCountry: 'NL', serverName: 'Finland 2'),
        'FI',
      );
    });

    test('verified but the exit check says nothing usable: fall back to the name; nothing known: no target', () {
      expect(
        globeTarget(state: TunnelState.connected, verified: true, exitCountry: null, serverName: 'Finland 2'),
        'FI',
      );
      expect(
        globeTarget(state: TunnelState.connected, verified: true, exitCountry: 'ZZ', serverName: 'Finland 2'),
        'FI',
      );
      expect(
        globeTarget(state: TunnelState.connected, verified: true, exitCountry: null, serverName: 'my config'),
        isNull,
      );
      expect(globeTarget(state: TunnelState.connecting, verified: false, exitCountry: null, serverName: null), isNull);
    });
  });

  group('quality tiers', () {
    test('good frames keep the best tier', () {
      final g = QualityGovernor(window: 10);
      for (var i = 0; i < 100; i++) {
        expect(g.report(6), isFalse);
      }
      expect(g.tier, 0);
      expect(g.current.fps, 30);
    });

    test('a slow stretch costs one step, then the window starts again', () {
      final g = QualityGovernor(window: 10);
      var changes = 0;
      for (var i = 0; i < 10; i++) {
        if (g.report(25)) changes++;
      }
      expect(changes, 1);
      expect(g.tier, 1);
      expect(g.current.dotStride, 2);
      expect(g.current.fps, lessThan(30));
    });

    test('keeps stepping down while slow, stops at the lowest tier, never climbs back', () {
      final g = QualityGovernor(window: 5);
      for (var i = 0; i < 200; i++) {
        g.report(40);
      }
      expect(g.tier, globeTiers.length - 1);
      expect(g.current.glow, isFalse);
      for (var i = 0; i < 200; i++) {
        g.report(1);
      }
      expect(g.tier, globeTiers.length - 1);
    });

    test('tiers are ordered from rich to light', () {
      for (var i = 1; i < globeTiers.length; i++) {
        expect(globeTiers[i].dotStride, greaterThanOrEqualTo(globeTiers[i - 1].dotStride));
        expect(globeTiers[i].fps, lessThanOrEqualTo(globeTiers[i - 1].fps));
      }
      expect(globeTiers.first.fps, lessThanOrEqualTo(30), reason: 'frame cap 30 fps');
    });
  });
}
