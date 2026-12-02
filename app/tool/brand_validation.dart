// Reads brand/brand.yaml (+ the images next to it), checks everything and returns friendly problems.
// Shared by tool/validate_brand.dart (checks only) and tool/apply_brand.dart (checks, then generates).
//
// Every problem says WHAT is wrong, in WHICH file, and HOW to fix it, in plain language. In GitHub Actions the
// problems are also printed as annotations and written into the job summary.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;
import 'package:yaml/yaml.dart';

const themeIds = {'softPurple', 'iceBlue', 'minimalBlue', 'minimalYellow', 'minimalPink', 'aurora', 'oled'};
const languageCodes = {'system', 'fa', 'en', 'ar', 'de', 'fr', 'ru', 'tr', 'zh'};

class BrandIssue {
  const BrandIssue(this.error, this.file, this.message, this.fix);
  final bool error;
  final String file;
  final String message;
  final String fix;
}

/// Everything read from brand.yaml, already trimmed. Only valid when there were no errors.
class BrandSpec {
  BrandSpec(this.dir, this.y);
  final Directory dir;
  final YamlMap y;

  String s(String key) => y[key]?.toString().trim() ?? '';
  List<String> list(String key) => ((y[key] as YamlList?) ?? YamlList()).map((e) => e.toString().trim()).toList();
  Map<String, String> localized(String key) => {
    for (final e in ((y[key] as YamlMap?) ?? YamlMap()).entries) e.key.toString(): e.value.toString().trim(),
  };

  String get appName => s('app_name');
  String get shortName => s('short_name');
  String get applicationId => ((y['android'] as YamlMap?)?['application_id'] ?? '').toString().trim();
  YamlMap get store => (y['store'] as YamlMap?) ?? YamlMap();
  YamlMap get shopApi => (y['shop_api'] as YamlMap?) ?? YamlMap();
  YamlMap get panel => (y['panel_profile'] as YamlMap?) ?? YamlMap();

  /// "#RRGGBB" when icon_background is a color, otherwise null (an image file name).
  String? get iconBackgroundColor =>
      RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(s('icon_background')) ? s('icon_background') : null;

  /// A safe token for the User-Agent and for file names: letters, digits, dot, dash.
  String get token {
    var t = shortName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '');
    if (t.isEmpty) t = applicationId.split('.').last.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '');
    return t.isEmpty ? 'VpnApp' : t;
  }

  String get filePrefix => token.toLowerCase();
}

typedef BrandResult = ({BrandSpec? spec, List<BrandIssue> issues});

bool _hasAlpha(img.Image im) {
  for (final p in im) {
    if (p.a < 250) return true;
  }
  return false;
}

/// Checks the brand folder. [strict] turns the "still a placeholder" warnings into errors (release builds).
BrandResult validateBrand(Directory brandDir, {bool strict = false}) {
  final issues = <BrandIssue>[];
  void err(String file, String message, String fix) => issues.add(BrandIssue(true, file, message, fix));
  void warn(String file, String message, String fix) => issues.add(BrandIssue(false, file, message, fix));

  final yamlFile = File('${brandDir.path}/brand.yaml');
  if (!yamlFile.existsSync()) {
    err(
      'brand/brand.yaml',
      'the file is missing',
      'Put brand.yaml back into the brand folder (copy it from the repository history).',
    );
    return (spec: null, issues: issues);
  }
  late YamlMap y;
  try {
    final loaded = loadYaml(yamlFile.readAsStringSync());
    if (loaded is! YamlMap) throw const FormatException('the file must contain "key: value" lines');
    y = loaded;
  } on Object catch (e) {
    err(
      'brand/brand.yaml',
      'it cannot be read: ${e.toString().split('\n').first}',
      'Open the file and check the line mentioned: every line must look like  key: value  and be indented with spaces only (no tabs).',
    );
    return (spec: null, issues: issues);
  }
  final spec = BrandSpec(brandDir, y);
  const yf = 'brand/brand.yaml';

  String required(String key) {
    final v = spec.s(key);
    if (v.isEmpty) err(yf, '"$key" is empty or missing', 'Add a line like  $key: something  to brand.yaml.');
    return v;
  }

  // ── names ──
  final appName = required('app_name');
  final shortName = required('short_name');
  required('brand_name');
  required('copyright');
  if (appName.length > 30) {
    err(yf, 'app_name "$appName" is ${appName.length} characters long (max 30)', 'Use a shorter app_name.');
  }
  if (shortName.length > 12) {
    err(
      yf,
      'short_name "$shortName" is ${shortName.length} characters long (max 12): Android cuts longer names under the launcher icon',
      'Use a shorter short_name, at most 12 characters.',
    );
  }
  if (RegExp(r'[\n\r\t]').hasMatch(appName + shortName)) {
    err(yf, 'app_name and short_name must be one line', 'Remove line breaks from the names.');
  }
  for (final k in ['tagline', 'description']) {
    final v = y[k];
    if (v is! YamlMap) {
      err(
        yf,
        '"$k" must list languages, like  $k:\\n  en: text',
        'Write  $k:  and under it an indented  en: ...  line (fa: ... is optional).',
      );
    } else if ((v['en'] ?? '').toString().trim().isEmpty) {
      err(yf, '"$k.en" is missing (English is the fallback language)', 'Add an indented  en: ...  line under $k.');
    }
  }

  // ── colors ──
  for (final k in ['primary_color', 'accent_color', 'notification_color']) {
    if (!RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(spec.s(k))) {
      err(
        yf,
        '$k "${spec.s(k)}" is not a color',
        'Write it like  $k: "#5B6CFF"  (a # and six letters/digits, in quotes).',
      );
    }
  }

  // ── links ──
  for (final k in ['support_url', 'privacy_url', 'website_url', 'support_telegram', 'api_base_url']) {
    final v = spec.s(k);
    if (v.isEmpty) continue;
    final uri = Uri.tryParse(v);
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http')) || uri.host.isEmpty) {
      err(yf, '$k "$v" is not a web address', 'Start it with https://  or leave it empty ("").');
    }
  }
  final email = spec.s('support_email');
  if (email.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    err(yf, 'support_email "$email" is not an email address', 'Write it like  support@example.com  or leave it empty.');
  }

  // ── language, themes ──
  if (!languageCodes.contains(spec.s('default_language'))) {
    err(
      yf,
      'default_language "${spec.s('default_language')}" is not supported',
      'Use one of: ${languageCodes.join(', ')}.',
    );
  }
  final themes = spec.list('themes');
  final defaultTheme = required('default_theme');
  if (themes.isEmpty) err(yf, '"themes" is empty', 'List at least one theme, e.g.  themes: [softPurple].');
  for (final t in themes) {
    if (!themeIds.contains(t)) err(yf, 'unknown theme "$t"', 'Known themes: ${themeIds.join(', ')}.');
  }
  if (defaultTheme.isNotEmpty && !themes.contains(defaultTheme)) {
    err(
      yf,
      'default_theme "$defaultTheme" is not in the "themes" list',
      'Add it to "themes" or pick another default_theme.',
    );
  }

  // ── application id, salt ──
  final appId = spec.applicationId;
  if (!RegExp(r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$').hasMatch(appId)) {
    err(
      yf,
      'android.application_id "$appId" is not a valid package name',
      'Use lowercase letters, digits and underscores in at least two parts separated by dots, e.g. com.example.myvpn.',
    );
  } else if (appId.startsWith('dev.placeholder.')) {
    final m = 'android.application_id is still the placeholder "$appId"';
    const f =
        'Choose the final id ONCE before the first public APK (changing it later stops updates for installed users).';
    strict ? err(yf, m, f) : warn(yf, m, f);
  }
  final salt = required('device_id_salt');
  if (salt.length < 8) {
    err(yf, 'device_id_salt is too short', 'Use a long random text (at least 8 characters, 24+ is better).');
  }
  if (salt.contains('change-me')) {
    const m = 'device_id_salt is still the placeholder';
    const f = 'Replace it with your own long random text, ONCE, and never change it afterwards.';
    strict ? err(yf, m, f) : warn(yf, m, f);
  }
  // ── panel profile (device-limit headers and the limit answer) ──
  final panel = spec.panel;
  final headerName = RegExp(r'^[A-Za-z0-9][A-Za-z0-9-]{0,39}$');
  for (final (k, d) in [
    ('hwid_header', 'x-hwid'),
    ('os_header', 'x-device-os'),
    ('os_version_header', 'x-ver-os'),
    ('model_header', 'x-device-model'),
  ]) {
    final v = (panel[k] ?? d).toString().trim();
    if (!headerName.hasMatch(v)) {
      err(
        yf,
        'panel_profile.$k "$v" is not a valid header name',
        'Use letters, digits and dashes only (at most 40 characters), e.g. $d.',
      );
    }
  }
  final limitStatus = panel['limit_status'] ?? 0;
  if (limitStatus is! int || (limitStatus != 0 && (limitStatus < 100 || limitStatus > 599))) {
    err(
      yf,
      'panel_profile.limit_status "$limitStatus" is not an HTTP status',
      'Use 0 (not used) or a code such as 403.',
    );
  }
  final limitHeader = (panel['limit_header'] ?? '').toString().trim();
  if (limitHeader.isNotEmpty && !headerName.hasMatch(limitHeader)) {
    err(
      yf,
      'panel_profile.limit_header "$limitHeader" is not a valid header name',
      'Use letters, digits and dashes only.',
    );
  }
  for (final k in ['limit_header_value', 'limit_body_contains']) {
    if ((panel[k] ?? '').toString().length > 200) {
      err(yf, 'panel_profile.$k is longer than 200 characters', 'Use a short, characteristic piece of the text.');
    }
  }
  if (panel['brand_user_agent'] != null && panel['brand_user_agent'] is! bool) {
    err(yf, 'panel_profile.brand_user_agent must be true or false', 'Write  brand_user_agent: false  (or true).');
  }

  if (strict && appName.contains('Your Brand')) {
    err(yf, 'app_name is still the placeholder "$appName"', 'Write your real app name in brand.yaml.');
  }

  // ── store ──
  final payments = spec.store['payments'] is YamlList
      ? (spec.store['payments'] as YamlList).map((e) => e.toString()).toList()
      : <String>[];
  final apiUrls = spec.store['api_urls'] is YamlList
      ? (spec.store['api_urls'] as YamlList).map((e) => e.toString().trim()).toList()
      : <String>[];
  final publicKey = (spec.store['public_key'] ?? '').toString().trim();
  for (final p in payments) {
    if (!{'card', 'usdt', 'play_billing'}.contains(p)) {
      err(yf, 'unknown payment "$p"', 'Use card, usdt or play_billing.');
    }
  }
  for (final u in apiUrls) {
    final uri = Uri.tryParse(u);
    if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) {
      err(yf, 'store.api_urls: "$u" must be an https:// address', 'Write the address with https://.');
    }
  }
  if (apiUrls.isNotEmpty) {
    List<int>? key;
    try {
      key = base64.decode(publicKey);
    } on FormatException {
      key = null;
    }
    if (key?.length != 32) {
      err(
        yf,
        'store.public_key must be the 32-byte Ed25519 key (base64) printed by the shop server',
        'Copy it again from the shop server.',
      );
    }
  }
  // ── account shop (docs/shop-api-contract.md) ──
  for (final u in (spec.shopApi['base_urls'] as YamlList? ?? YamlList())) {
    final uri = Uri.tryParse(u.toString().trim());
    if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) {
      err(yf, 'shop_api.base_urls: "$u" must be an https:// address', 'Write the address with https://.');
    }
  }
  for (final d in (spec.shopApi['web_domains'] as YamlList? ?? YamlList())) {
    if (!RegExp(r'^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$').hasMatch(d.toString().trim().toLowerCase()) ||
        d.toString().contains('/')) {
      err(
        yf,
        'shop_api.web_domains: "$d" must be a plain domain such as example.com',
        'Write only the domain, no https:// and no path.',
      );
    }
  }
  for (final e in ((spec.shopApi['paths'] as YamlMap?) ?? YamlMap()).entries) {
    if (!e.value.toString().startsWith('/')) {
      err(yf, 'shop_api.paths.${e.key}: "${e.value}" must start with /', 'Write a path such as /v1/plans.');
    }
  }
  final distribution = required('distribution');
  if (!{'direct', 'play'}.contains(distribution)) {
    err(yf, 'distribution must be "direct" or "play"', 'Write  distribution: direct.');
  }
  if (distribution == 'play' && (payments.contains('card') || payments.contains('usdt'))) {
    err(
      yf,
      'store builds (distribution: play) may not offer card or usdt payments',
      'Use payments: [play_billing] for store builds.',
    );
  }

  // ── images ──
  img.Image? readImage(String key, {required String what, int? minSize, int? maxSize, bool square = true}) {
    final name = spec.s(key);
    final path = 'brand/$name';
    if (name.isEmpty) {
      err(yf, '"$key" is empty', 'Write the image file name, e.g.  $key: $key.png');
      return null;
    }
    final f = File('${brandDir.path}/$name');
    if (!f.existsSync()) {
      err(
        path,
        'the file is missing ($what)',
        'Upload a PNG named "$name" into the brand folder, or fix the "$key" line in brand.yaml.',
      );
      return null;
    }
    final bytes = f.readAsBytesSync();
    if (bytes.length > 5 * 1024 * 1024) {
      err(
        path,
        'the file is ${(bytes.length / 1048576).toStringAsFixed(1)} MB (max 5 MB)',
        'Export the picture smaller; icons never need more than 1024 x 1024 pixels.',
      );
    } else if (bytes.length > 2 * 1024 * 1024) {
      warn(
        path,
        'the file is ${(bytes.length / 1048576).toStringAsFixed(1)} MB',
        'Under 2 MB is better so the browser upload stays quick.',
      );
    }
    final im = img.decodePng(bytes);
    if (im == null) {
      err(path, 'it is not a PNG picture ($what)', 'Export the image as PNG (not JPG, WebP or SVG renamed to .png).');
      return null;
    }
    if (square && (im.width - im.height).abs() > 1) {
      err(
        path,
        'the picture is ${im.width} x ${im.height}, it must be square ($what)',
        'Export it with the same width and height.',
      );
    }
    if (minSize != null && math.min(im.width, im.height) < minSize) {
      err(
        path,
        'the picture is ${im.width} x ${im.height}, too small (at least $minSize x $minSize, $what)',
        'Export a bigger picture.',
      );
    }
    if (maxSize != null && math.max(im.width, im.height) > maxSize) {
      err(
        path,
        'the picture is ${im.width} x ${im.height}, too big (at most $maxSize x $maxSize, $what)',
        'Export a smaller picture.',
      );
    }
    return im;
  }

  final logo = readImage('logo', what: 'in-app logo', minSize: 256);
  if (logo != null && !_hasAlpha(logo)) {
    warn(
      'brand/${spec.s('logo')}',
      'the logo has no transparent area',
      'A transparent background looks better on every theme.',
    );
  }
  final icon = readImage('icon', what: 'launcher icon', minSize: 512);
  if (icon != null && _hasAlpha(icon)) {
    warn(
      'brand/${spec.s('icon')}',
      'the icon has transparent corners',
      'Old launchers show transparency as black; fill the whole square.',
    );
  }
  final fg = readImage('icon_foreground', what: 'adaptive icon front', minSize: 512);
  if (fg != null) {
    final name = 'brand/${spec.s('icon_foreground')}';
    if (!_hasAlpha(fg)) {
      err(
        name,
        'the picture has no transparent area; the adaptive icon front must be transparent around the artwork',
        'Export the artwork on a transparent background.',
      );
    } else {
      var minX = fg.width, minY = fg.height, maxX = -1, maxY = -1;
      for (final p in fg) {
        if (p.a > 32) {
          minX = math.min(minX, p.x);
          maxX = math.max(maxX, p.x);
          minY = math.min(minY, p.y);
          maxY = math.max(maxY, p.y);
        }
      }
      if (maxX >= 0 && (maxX - minX + 1 > fg.width * .72 || maxY - minY + 1 > fg.height * .72)) {
        warn(
          name,
          'the artwork is wider than the middle 66-72% of the square; some launchers will cut its edges',
          'Make the artwork smaller and keep it in the middle.',
        );
      }
    }
  }
  final mono = readImage('icon_monochrome', what: 'themed icon', minSize: 432);
  if (mono != null && !_hasAlpha(mono)) {
    err(
      'brand/${spec.s('icon_monochrome')}',
      'the picture has no transparent area; the themed icon must be a shape on a transparent background',
      'Export one solid shape on a transparent background.',
    );
  }
  final note = readImage('notification_icon', what: 'status-bar icon', minSize: 48, maxSize: 512);
  if (note != null) {
    final name = 'brand/${spec.s('notification_icon')}';
    var opaque = 0, colored = 0, clear = 0;
    for (final p in note) {
      if (p.a < 16) {
        clear++;
        continue;
      }
      opaque++;
      if (p.a >= 32 && math.min(p.r, math.min(p.g, p.b)) < 235) colored++;
    }
    if (clear == 0) {
      err(
        name,
        'the picture has no transparent area (no alpha); the status bar would show a solid square',
        'Export a white shape on a transparent background.',
      );
    } else if (opaque == 0) {
      err(name, 'the picture is completely transparent', 'Draw a white shape on it.');
    } else if (colored > 0) {
      err(
        name,
        'the picture has colors; the status-bar icon must be pure white on transparent ($colored colored pixels found)',
        'Fill the shape with white (#FFFFFF). Android tints it itself.',
      );
    }
  }
  final bg = spec.s('icon_background');
  if (bg.isEmpty) {
    err(yf, '"icon_background" is empty', 'Write a color like "#15192B" or an image file name.');
  } else if (spec.iconBackgroundColor == null) {
    readImage('icon_background', what: 'adaptive icon back', minSize: 512);
  }

  return (spec: issues.any((i) => i.error) ? null : spec, issues: issues);
}

/// Prints the problems (and GitHub annotations / job summary when running in Actions). Returns true when there is no error.
bool reportIssues(List<BrandIssue> issues) {
  final gh = Platform.environment['GITHUB_ACTIONS'] == 'true';
  final errors = issues.where((i) => i.error).toList();
  final warnings = issues.where((i) => !i.error).toList();
  for (final i in [...errors, ...warnings]) {
    final tag = i.error ? 'ERROR' : 'warning';
    stderr.writeln('${i.error ? '✗' : '!'} [$tag] ${i.file}: ${i.message}\n    How to fix: ${i.fix}');
    if (gh) {
      stdout.writeln(
        '::${i.error ? 'error' : 'warning'} file=${i.file.replaceFirst(RegExp(r'^brand/'), 'brand/')}::${i.message}. ${i.fix}',
      );
    }
  }
  final summary = Platform.environment['GITHUB_STEP_SUMMARY'];
  if (summary != null && issues.isNotEmpty) {
    final b = StringBuffer('### Brand check: ${errors.isEmpty ? 'passed with warnings' : 'FAILED'}\n\n');
    for (final i in [...errors, ...warnings]) {
      b.writeln('- ${i.error ? '❌' : '⚠️'} **${i.file}** — ${i.message}. _How to fix:_ ${i.fix}');
    }
    File(summary).writeAsStringSync('${b.toString()}\n', mode: FileMode.append);
  }
  if (errors.isEmpty) {
    stdout.writeln(warnings.isEmpty ? 'brand check OK' : 'brand check OK (${warnings.length} warning(s))');
  } else {
    stderr.writeln(
      '\nThe brand is not valid: ${errors.length} problem(s). Fix them in the brand folder and run again.',
    );
  }
  return errors.isEmpty;
}
