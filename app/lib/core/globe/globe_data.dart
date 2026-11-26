import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';
import 'country_data.g.dart';
import 'globe_math.dart';

/// Tehran: the default origin of the arcs (a country's label point would land in the desert).
const tehran = (35.6892, 51.3890);

/// The default origin country.
const defaultOriginCountry = 'IR';

/// (latitude, longitude) of a country code, or null for an unknown code. Iran is Tehran.
(double, double)? countryPoint(String? code) {
  final c = code?.trim().toUpperCase();
  if (c == null || c.isEmpty) return null;
  if (c == 'IR') return tehran;
  return countryCentroids[c];
}

/// Country name in the app language ([lang] = en, fa, ar, tr, de, ru, fr, zh), English if missing.
String countryName(String code, String lang) {
  final names = countryNames[code.toUpperCase()];
  if (names == null) return code.toUpperCase();
  const order = ['en', 'fa', 'ar', 'tr', 'de', 'ru', 'fr', 'zh'];
  final i = order.indexOf(lang);
  return names[i < 0 ? 0 : i];
}

/// Land dots baked from Natural Earth (public domain): unit vectors, 3 floats per dot.
class GlobeLand {
  const GlobeLand(this.xyz);

  final Float32List xyz;

  int get count => xyz.length ~/ 3;

  /// Decodes the asset format: 'GLB1', uint32 count, then count x (int16 lat, int16 lon) in 0.01 degrees.
  static GlobeLand decode(ByteData data) {
    if (data.lengthInBytes < 8 || data.getUint32(0, Endian.big) != 0x474C4231) {
      throw const FormatException('not a globe land file');
    }
    final n = data.getUint32(4, Endian.little);
    if (data.lengthInBytes < 8 + n * 4) throw const FormatException('globe land file is cut short');
    final out = Float32List(n * 3);
    final tmp = List<double>.filled(3, 0);
    for (var i = 0; i < n; i++) {
      final lat = data.getInt16(8 + i * 4, Endian.little) / 100;
      final lon = data.getInt16(10 + i * 4, Endian.little) / 100;
      latLonToUnit(lat, lon, tmp);
      out[i * 3] = tmp[0];
      out[i * 3 + 1] = tmp[1];
      out[i * 3 + 2] = tmp[2];
    }
    return GlobeLand(out);
  }

  static Future<GlobeLand> load() async => decode(await rootBundle.load('assets/globe/land.bin'));
}

final globeLandProvider = FutureProvider<GlobeLand>((ref) => GlobeLand.load());

const _kOrigin = 'globe.origin';

/// Where the arcs start. Default Iran (Tehran); the user can pick another country in settings.
class GlobeOriginController extends Notifier<String> {
  @override
  String build() {
    final saved = ref.read(settingsRepositoryProvider).get(_kOrigin)?.toUpperCase();
    return saved != null && countryPoint(saved) != null ? saved : defaultOriginCountry;
  }

  Future<void> select(String code) async {
    final c = code.toUpperCase();
    if (countryPoint(c) == null) return;
    state = c;
    await ref.read(settingsRepositoryProvider).set(_kOrigin, c);
  }
}

final globeOriginProvider = NotifierProvider<GlobeOriginController, String>(GlobeOriginController.new);

/// Countries to choose from, sorted by their name in [lang].
List<String> originChoices(String lang) {
  final codes = countryCentroids.keys.toList()..sort((a, b) => countryName(a, lang).compareTo(countryName(b, lang)));
  return codes;
}

/// Convenience for tests / widgets: angular distance between two country codes, radians.
double countryDistance(String a, String b) {
  final p = countryPoint(a), q = countryPoint(b);
  if (p == null || q == null) return math.pi;
  return angularDistance(p.$1, p.$2, q.$1, q.$2);
}
