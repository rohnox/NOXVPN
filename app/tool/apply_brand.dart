// Applies brand/ to the app: ONE command, safe to run again and again (idempotent).
//
//   dart run tool/apply_brand.dart              check brand/, then generate everything
//   dart run tool/apply_brand.dart --check      only verify that the generated files belong to the current brand/
//   dart run tool/apply_brand.dart --strict     release mode: placeholders (app id, name, salt) are errors
//   dart run tool/apply_brand.dart --print KEY  print one derived value (app_name, short_name, application_id, file_prefix)
//   dart run tool/apply_brand.dart --summary    print a Markdown summary of the brand (names, colors; never secrets)
//
// Generated files are NOT committed (see .gitignore); they are produced here at build time:
//   lib/core/brand/brand_config.g.dart                       the in-app BrandConfig
//   assets/brand/logo.png, icon.png                          in-app images
//   android/brand.properties, android/brand.stamp            applicationId + "brand was applied" proof for Gradle
//   res/values/brand.xml                                     app_name, app_short_name, brand colors, widget text colors
//   res/mipmap-*/ic_launcher(.png|_round.png), mipmap-anydpi-v26/*.xml, res/drawable-*/ic_launcher_*.png,
//   res/values/colors.xml                                    launcher icon (classic, round, adaptive, themed)  [flutter_launcher_icons]
//   res/drawable-*/ic_stat_brand.png, ic_tile_brand.png,
//   ic_shortcut_toggle.png, ic_shortcut_servers.png          status-bar, Quick Settings tile and shortcut icons
//   res/drawable-nodpi/ic_splash_icon.png, widget_preview_*.png   Android 12 splash icon, widget picker previews
//   res/values-v31/brand_splash.xml, values-night-v31/...    Android 12 splash screen
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data' show BytesBuilder;

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;

import 'brand_validation.dart';

const _densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};

void main(List<String> args) {
  final appDir = Directory.current;
  if (!File('${appDir.path}/pubspec.yaml').existsSync()) {
    stderr.writeln('Run this from the app folder:  cd app  &&  dart run tool/apply_brand.dart');
    exit(2);
  }
  final brandDir = Directory('${appDir.path}/../brand');
  final strict = args.contains('--strict');

  if (args.contains('--check')) {
    exit(_check(appDir, brandDir) ? 0 : 1);
  }

  final r = validateBrand(brandDir, strict: strict);
  if (args.contains('--print') || args.contains('--summary')) {
    if (r.spec == null) {
      reportIssues(r.issues);
      exit(2);
    }
    if (args.contains('--summary')) {
      stdout.write(_summary(r.spec!, r.issues));
    } else {
      final key = args[args.indexOf('--print') + 1];
      final s = r.spec!;
      final values = {
        'app_name': s.appName,
        'short_name': s.shortName,
        'application_id': s.applicationId,
        'file_prefix': s.filePrefix,
        'token': s.token,
      };
      if (!values.containsKey(key)) {
        stderr.writeln('unknown key "$key" (known: ${values.keys.join(', ')})');
        exit(2);
      }
      stdout.write(values[key]);
    }
    return;
  }
  if (!reportIssues(r.issues) || r.spec == null) exit(2);
  _apply(appDir, brandDir, r.spec!);
}

// ───────────────────────── check ─────────────────────────

/// SHA-256 over every file of brand/ (README.md excluded): relative path, 0, bytes, 0 - sorted by path.
/// android/app/build.gradle.kts computes the very same value and refuses to build when it differs.
String brandHash(Directory brandDir) {
  final root = brandDir.absolute.path.replaceAll('\\', '/');
  final files =
      brandDir
          .listSync(recursive: true)
          .whereType<File>()
          .map((f) {
            final p = f.absolute.path.replaceAll('\\', '/');
            return (p.startsWith('$root/') ? p.substring(root.length + 1) : p, f);
          })
          .where((e) => e.$1 != 'README.md')
          .toList()
        ..sort((a, b) => a.$1.compareTo(b.$1));
  final all = BytesBuilder(copy: false);
  for (final (rel, f) in files) {
    all
      ..add(utf8.encode(rel))
      ..addByte(0)
      ..add(f.readAsBytesSync())
      ..addByte(0);
  }
  return sha256.convert(all.takeBytes()).toString();
}

bool _check(Directory appDir, Directory brandDir) {
  final stamp = File('${appDir.path}/android/brand.stamp');
  final want = brandHash(brandDir);
  final have = stamp.existsSync() ? stamp.readAsStringSync().trim() : '';
  if (have == want && File('${appDir.path}/lib/core/brand/brand_config.g.dart').existsSync()) {
    stdout.writeln('brand is applied and up to date');
    return true;
  }
  stderr.writeln(
    stamp.existsSync()
        ? 'The brand folder changed after the brand was applied.'
        : 'The brand has not been applied yet.',
  );
  stderr.writeln(
    'Run:  cd app  &&  dart run tool/apply_brand.dart      (or on Windows: powershell -File tools\\apply-brand.ps1)',
  );
  return false;
}

// ───────────────────────── apply ─────────────────────────

String _q(String s) => "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$')}'";
String _qm(Map<String, String> m) => '{${m.entries.map((e) => '${_q(e.key)}: ${_q(e.value)}').join(', ')}}';
String _ql(List<String> l) => '[${l.map(_q).join(', ')}]';
String _xml(String s) =>
    const HtmlEscape(HtmlEscapeMode.element).convert(s).replaceAll("'", r"\'").replaceAll('@', r'\@');
String _panel(BrandSpec s, String key, String d) => (s.panel[key] ?? d).toString().trim();
String _argb(String hex) => '0xFF${hex.substring(1).toUpperCase()}';

void _write(File f, String content) {
  f.parent.createSync(recursive: true);
  if (f.existsSync() && f.readAsStringSync() == content) return;
  f.writeAsStringSync(content);
}

void _writePng(File f, img.Image im) {
  f.parent.createSync(recursive: true);
  f.writeAsBytesSync(img.encodePng(im));
}

img.Image _load(Directory brandDir, String name) => img.decodePng(File('${brandDir.path}/$name').readAsBytesSync())!;

img.Image _resize(img.Image src, int size) =>
    img.copyResize(src, width: size, height: size, interpolation: img.Interpolation.average);

/// Same shape, one solid color (keeps the alpha).
img.Image _tint(img.Image src, int r, int g, int b) {
  final out = img.Image.from(src);
  for (final p in out) {
    p
      ..r = r
      ..g = g
      ..b = b;
  }
  return out;
}

(int, int, int) _rgb(String hex) => (
  int.parse(hex.substring(1, 3), radix: 16),
  int.parse(hex.substring(3, 5), radix: 16),
  int.parse(hex.substring(5, 7), radix: 16),
);

/// A readable text color ("#AARRGGBB") for a background: near-black on light colors, white on dark ones (WCAG luminance).
String _onColor(String bgHex, double alpha) {
  final (r, g, b) = _rgb(bgHex);
  double lin(int v) {
    final c = v / 255;
    return c <= .03928 ? c / 12.92 : math.pow((c + .055) / 1.055, 2.4).toDouble();
  }

  final lum = .2126 * lin(r) + .7152 * lin(g) + .0722 * lin(b);
  final a = (alpha * 255).round().toRadixString(16).padLeft(2, '0').toUpperCase();
  return lum > .4 ? '#${a}1B1B1B' : '#${a}FFFFFF';
}

String _hex((int, int, int) c) =>
    '#${c.$1.toRadixString(16).padLeft(2, '0')}${c.$2.toRadixString(16).padLeft(2, '0')}${c.$3.toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();

void _apply(Directory appDir, Directory brandDir, BrandSpec s) {
  final res = Directory('${appDir.path}/android/app/src/main/res');
  File app(String p) => File('${appDir.path}/$p');
  File r(String p) => File('${res.path}/$p');

  final y = s.y;
  final store = s.store;
  final payments = store['payments'] is List
      ? (store['payments'] as List).map((e) => e.toString()).toList()
      : <String>[];
  final apiUrls = store['api_urls'] is List
      ? (store['api_urls'] as List).map((e) => e.toString().trim()).toList()
      : <String>[];
  final shopApi = s.shopApi;
  final shopBases = [for (final e in (shopApi['base_urls'] as List? ?? const [])) e.toString().trim()];
  final shopDomains = [
    for (final e in (shopApi['web_domains'] as List? ?? const [])) e.toString().trim().toLowerCase(),
  ];
  final shopPaths = <String, String>{
    for (final e in ((shopApi['paths'] as Map?) ?? const {}).entries) e.key.toString(): e.value.toString().trim(),
  };
  final socials = <Map<String, String>>[
    for (final x in (y['socials'] as List? ?? const []))
      {'name': (x as Map)['name'].toString(), 'url': x['url'].toString()},
  ];
  final openvpn = y['openvpn_enabled'] == true;
  final bgColor = s.iconBackgroundColor;
  // the window background behind the splash: the icon background color, or the average color of the background picture
  late final String windowBg;
  if (bgColor != null) {
    windowBg = bgColor.toUpperCase();
  } else {
    final bg = _load(brandDir, s.s('icon_background'));
    var rr = 0, gg = 0, bb = 0, n = 0;
    for (final p in bg) {
      rr += p.r.toInt();
      gg += p.g.toInt();
      bb += p.b.toInt();
      n++;
    }
    windowBg = _hex((rr ~/ n, gg ~/ n, bb ~/ n));
  }

  // ── Dart ──
  _write(app('lib/core/brand/brand_config.g.dart'), '''
// GENERATED by tool/apply_brand.dart from brand/brand.yaml - do not edit, do not commit.
// To change the brand, edit the brand folder and run tool/apply_brand.dart (see brand/README.md).
import 'dart:ui' show Color;

abstract final class BrandConfig {
  static const String appName = ${_q(s.appName)};
  static const String shortName = ${_q(s.shortName)};
  static const String brandName = ${_q(s.s('brand_name'))};
  static const Map<String, String> taglineByLang = ${_qm(s.localized('tagline'))};
  static const Map<String, String> descriptionByLang = ${_qm(s.localized('description'))};
  static const String supportUrl = ${_q(s.s('support_url'))};
  static const String privacyUrl = ${_q(s.s('privacy_url'))};
  static const String supportEmail = ${_q(s.s('support_email'))};
  static const String supportTelegram = ${_q(s.s('support_telegram'))};
  static const String websiteUrl = ${_q(s.s('website_url'))};
  static const String apiBaseUrl = ${_q(s.s('api_base_url'))};
  static const List<Map<String, String>> socials = [${socials.map(_qm).join(', ')}];
  static const String copyright = ${_q(s.s('copyright'))};
  static const Color primaryColor = Color(${_argb(s.s('primary_color'))});
  static const Color accentColor = Color(${_argb(s.s('accent_color'))});
  static const Color notificationColor = Color(${_argb(s.s('notification_color'))});
  static const String logoAsset = 'assets/brand/logo.png';
  static const String iconAsset = 'assets/brand/icon.png';
  static const String defaultLanguage = ${_q(s.s('default_language'))};
  static const String defaultTheme = ${_q(s.s('default_theme'))};
  static const List<String> themes = ${_ql(s.list('themes'))};
  static const String applicationId = ${_q(s.applicationId)};

  /// Letters, digits, dot and dash only: used in the User-Agent and in file names.
  static const String userAgentToken = ${_q(s.token)};
  static const String filePrefix = ${_q(s.filePrefix)};

  /// Mixed into the hashed device id. Never sent as is.
  static const String deviceIdSalt = ${_q(s.s('device_id_salt'))};

  /// Panel profile: header names and the device-limit answer (docs/device-identity.md). Configuration only.
  static const String panelHwidHeader = ${_q(_panel(s, 'hwid_header', 'x-hwid'))};
  static const String panelOsHeader = ${_q(_panel(s, 'os_header', 'x-device-os'))};
  static const String panelOsVersionHeader = ${_q(_panel(s, 'os_version_header', 'x-ver-os'))};
  static const String panelModelHeader = ${_q(_panel(s, 'model_header', 'x-device-model'))};
  static const bool panelBrandUserAgent = ${s.panel['brand_user_agent'] == true};
  static const int panelLimitStatus = ${s.panel['limit_status'] is int ? s.panel['limit_status'] : 0};
  static const String panelLimitHeader = ${_q(_panel(s, 'limit_header', ''))};
  static const String panelLimitHeaderValue = ${_q(_panel(s, 'limit_header_value', ''))};
  static const String panelLimitBodyContains = ${_q(_panel(s, 'limit_body_contains', ''))};
  static const bool shopEnabled = ${y['shop_enabled'] == true};
  // The brand value, unless a test build overrides it: flutter build apk --dart-define=OPENVPN_ENGINE=true
  // (tools/build-apk.ps1 -OpenVpn does that together with the native build).
  static const bool openvpnEnabled = bool.fromEnvironment('OPENVPN_ENGINE', defaultValue: $openvpn);
  static const List<String> storePayments = ${_ql(payments)};
  static const List<String> storeApiUrls = ${_ql(apiUrls)};
  static const String storePublicKey = ${_q((store['public_key'] ?? '').toString().trim())};
  // The account shop (mini-app of the website), docs/shop-api-contract.md
  static const List<String> shopApiBaseUrls = ${_ql(shopBases)};
  static const List<String> shopWebDomains = ${_ql(shopDomains)};
  static const Map<String, String> shopPaths = ${_qm(shopPaths)};
  static const String distribution = ${_q(s.s('distribution'))};
}
''');
  for (final (dst, src) in [('logo.png', s.s('logo')), ('icon.png', s.s('icon'))]) {
    final f = app('assets/brand/$dst');
    f.parent.createSync(recursive: true);
    f.writeAsBytesSync(File('${brandDir.path}/$src').readAsBytesSync());
  }

  // ── Android build values ──
  _write(
    app('android/brand.properties'),
    '# GENERATED by tool/apply_brand.dart from brand/brand.yaml - do not edit, do not commit.\n'
    'applicationId=${s.applicationId}\nopenvpnEnabled=$openvpn\n',
  );
  _write(r('values/brand.xml'), '''<?xml version="1.0" encoding="utf-8"?>
<!-- GENERATED by tool/apply_brand.dart from brand/brand.yaml - do not edit, do not commit. -->
<resources>
    <string name="app_name">${_xml(s.appName)}</string>
    <string name="app_short_name">${_xml(s.shortName)}</string>
    <color name="brand_primary">${s.s('primary_color').toUpperCase()}</color>
    <color name="brand_accent">${s.s('accent_color').toUpperCase()}</color>
    <color name="brand_notification">${s.s('notification_color').toUpperCase()}</color>
    <color name="brand_window_background">$windowBg</color>
    <color name="brand_widget_text">${_onColor(windowBg, 1.0)}</color>
    <color name="brand_widget_text_dim">${_onColor(windowBg, .72)}</color>
    <color name="brand_on_accent">${_onColor(s.s('accent_color'), 1.0)}</color>
</resources>
''');

  // ── launcher icons (classic, adaptive, themed) with flutter_launcher_icons ──
  _write(
    app('flutter_launcher_icons.yaml'),
    '''# GENERATED by tool/apply_brand.dart from brand/brand.yaml - do not edit, do not commit.
flutter_launcher_icons:
  android: true
  ios: false
  image_path: "../brand/${s.s('icon')}"
  adaptive_icon_background: "${bgColor ?? '../brand/${s.s('icon_background')}'}"
  adaptive_icon_foreground: "../brand/${s.s('icon_foreground')}"
  adaptive_icon_monochrome: "../brand/${s.s('icon_monochrome')}"
  min_sdk_android: 24
''',
  );
  final lr = Process.runSync(
    Platform.resolvedExecutable,
    ['run', 'flutter_launcher_icons', '-f', 'flutter_launcher_icons.yaml'],
    workingDirectory: appDir.path,
    runInShell: Platform.isWindows,
  );
  if (lr.exitCode != 0) {
    stderr.writeln('The launcher icons could not be made:\n${lr.stdout}\n${lr.stderr}');
    exit(2);
  }
  // flutter_launcher_icons rewrites EVERY android:icon in the manifest to the launcher icon, including the
  // Quick Settings tile service, whose icon must be the monochrome tile glyph. Put it back.
  final manifest = File('${appDir.path}/android/app/src/main/AndroidManifest.xml');
  if (manifest.existsSync()) {
    final xml = manifest.readAsStringSync();
    final fixed = xml.replaceFirstMapped(
      RegExp(r'(android:name="\.core\.QuickTile"[^>]*?android:icon=")[^"]*(")'),
      (m) => '${m[1]}@drawable/ic_tile_brand${m[2]}',
    );
    if (fixed != xml) manifest.writeAsStringSync(fixed);
  }
  // the round launcher icon (Android 7.1 and newer launchers that ask for it)
  final adaptive = r('mipmap-anydpi-v26/ic_launcher.xml');
  if (adaptive.existsSync()) _write(r('mipmap-anydpi-v26/ic_launcher_round.xml'), adaptive.readAsStringSync());
  final iconSrc = _load(brandDir, s.s('icon'));
  for (final e in _densities.entries) {
    final px = (48 * e.value).round();
    final round = img.copyCropCircle(_resize(iconSrc, px), radius: px ~/ 2, centerX: px ~/ 2, centerY: px ~/ 2);
    _writePng(r('mipmap-${e.key}/ic_launcher_round.png'), round);
  }

  // ── monochrome glyphs: status bar, Quick Settings tile, shortcuts ──
  final note = _load(brandDir, s.s('notification_icon'));
  final mono = _load(brandDir, s.s('icon_monochrome'));
  final accent = _rgb(s.s('accent_color'));
  final primary = _rgb(s.s('primary_color'));
  for (final e in _densities.entries) {
    final px24 = (24 * e.value).round();
    final stat = _resize(note, px24);
    _writePng(r('drawable-${e.key}/ic_stat_brand.png'), stat);
    _writePng(r('drawable-${e.key}/ic_tile_brand.png'), stat);
    final px48 = (48 * e.value).round();
    // shortcut icons: the themed-icon shape in brand colors, with a little air around it
    img.Image glyph(int size, (int, int, int) c) {
      final inner = _tint(_resize(mono, (size * .82).round()), c.$1, c.$2, c.$3);
      final canvas = img.Image(width: size, height: size, numChannels: 4);
      img.compositeImage(canvas, inner, dstX: (size - inner.width) ~/ 2, dstY: (size - inner.height) ~/ 2);
      return canvas;
    }

    _writePng(r('drawable-${e.key}/ic_shortcut_toggle.png'), glyph(px48, primary));
    _writePng(r('drawable-${e.key}/ic_shortcut_servers.png'), glyph(px48, accent));
  }

  // ── Android 12 splash ──
  final fg = _load(brandDir, s.s('icon_foreground'));
  _writePng(r('drawable-nodpi/ic_splash_icon.png'), _resize(fg, math.min(960, fg.width)));
  for (final (dir, parent) in [
    ('values-v31', 'Theme.Light.NoTitleBar'),
    ('values-night-v31', 'Theme.Black.NoTitleBar'),
  ]) {
    _write(r('$dir/brand_splash.xml'), '''<?xml version="1.0" encoding="utf-8"?>
<!-- GENERATED by tool/apply_brand.dart from brand/brand.yaml - do not edit, do not commit. -->
<resources>
    <style name="LaunchTheme" parent="@android:style/$parent">
        <item name="android:windowBackground">@drawable/launch_background</item>
        <item name="android:windowSplashScreenBackground">@color/brand_window_background</item>
        <item name="android:windowSplashScreenAnimatedIcon">@drawable/ic_splash_icon</item>
    </style>
</resources>
''');
  }

  // ── widget previews (shown in the widget picker) ──
  final bgRgb = _rgb(windowBg);
  img.Image disc(int size, (int, int, int) c) {
    final im = img.Image(width: size, height: size, numChannels: 4);
    img.fillCircle(im, x: size ~/ 2, y: size ~/ 2, radius: size ~/ 2 - 1, color: img.ColorRgba8(c.$1, c.$2, c.$3, 255));
    return im;
  }

  final glyphWhite = _tint(mono, 255, 255, 255);
  img.Image button(int size) {
    final d = disc(size, primary);
    final g = _resize(glyphWhite, (size * .8).round());
    img.compositeImage(d, g, dstX: (size - g.width) ~/ 2, dstY: (size - g.height) ~/ 2);
    return d;
  }

  _writePng(r('drawable-nodpi/widget_preview_small.png'), button(256));
  final medium = img.Image(width: 640, height: 256, numChannels: 4);
  img.fillRect(
    medium,
    x1: 0,
    y1: 0,
    x2: 639,
    y2: 255,
    radius: 48,
    color: img.ColorRgba8(bgRgb.$1, bgRgb.$2, bgRgb.$3, 255),
  );
  final big = button(168);
  img.compositeImage(medium, big, dstX: 640 - 168 - 44, dstY: 44);
  for (final (i, w) in [(0, 280), (1, 190)]) {
    img.fillRect(
      medium,
      x1: 44,
      y1: 70 + i * 58,
      x2: 44 + w,
      y2: 70 + i * 58 + 26,
      radius: 13,
      color: img.ColorRgba8(accent.$1, accent.$2, accent.$3, i == 0 ? 255 : 150),
    );
  }
  _writePng(r('drawable-nodpi/widget_preview_medium.png'), medium);

  // ── proof for the Gradle pre-build check (written last) ──
  _write(app('android/brand.stamp'), '${brandHash(brandDir)}\n');
  stdout.writeln('brand applied: "${s.appName}" (${s.applicationId}). Rebuild the app to see it.');
}

String _summary(BrandSpec s, List<BrandIssue> issues) {
  final b = StringBuffer('### Brand applied\n\n| | |\n|---|---|\n');
  b.writeln('| App name | ${s.appName} |');
  b.writeln('| Short name | ${s.shortName} |');
  b.writeln('| Application id | `${s.applicationId}` |');
  b.writeln(
    '| Primary / accent / notification | ${s.s('primary_color')} / ${s.s('accent_color')} / ${s.s('notification_color')} |',
  );
  b.writeln('| Default language / theme | ${s.s('default_language')} / ${s.s('default_theme')} |');
  b.writeln('| Shop | ${s.y['shop_enabled'] == true ? 'on' : 'off'} |');
  for (final i in issues.where((i) => !i.error)) {
    b.writeln('\n> ⚠️ **${i.file}**: ${i.message}');
  }
  return '$b\n';
}
