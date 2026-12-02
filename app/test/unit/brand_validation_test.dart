import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../tool/apply_brand.dart' show brandHash;
import '../../tool/brand_validation.dart';

/// brand/ is edited by hand on GitHub: the checks must reject a broken brand with a clear message.
void main() {
  late Directory tmp;
  final real = Directory('../brand');

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('brand-test');
    for (final f in real.listSync().whereType<File>()) {
      if (f.path.endsWith('README.md')) continue;
      f.copySync('${tmp.path}/${f.uri.pathSegments.last}');
    }
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  Iterable<BrandIssue> errors(Directory d, {bool strict = false}) =>
      validateBrand(d, strict: strict).issues.where((i) => i.error);

  void editYaml(String from, String to) {
    final f = File('${tmp.path}/brand.yaml');
    final t = f.readAsStringSync();
    expect(t, contains(from));
    f.writeAsStringSync(t.replaceFirst(from, to));
  }

  void writePng(String name, img.Image im) => File('${tmp.path}/$name').writeAsBytesSync(img.encodePng(im));

  test('the committed brand is valid', () {
    final r = validateBrand(real);
    expect(r.issues.where((i) => i.error), isEmpty);
    expect(r.spec, isNotNull);
  });

  test('strict (release) mode refuses the placeholder id, salt and name', () {
    expect(errors(real, strict: true), isEmpty);
    final yaml = File('${tmp.path}/brand.yaml').readAsStringSync();
    final id = RegExp(r'application_id:\s*([\w.]+)').firstMatch(yaml)!;
    editYaml(id.group(0)!, 'application_id: dev.placeholder.vpnclient');
    final msgs = errors(tmp, strict: true).map((e) => e.message).join('\n');
    expect(msgs, contains('placeholder'));
    expect(msgs, contains('application_id'));
  });

  test('the panel profile: bad header names and a bad limit status are rejected with a fix', () {
    editYaml('hwid_header: x-hwid', 'hwid_header: "x hwid!"');
    editYaml('limit_status: 0', 'limit_status: 999');
    final m = errors(tmp).map((e) => e.message).join(' | ');
    expect(m, contains('panel_profile.hwid_header'));
    expect(m, contains('panel_profile.limit_status'));
    expect(errors(tmp).every((e) => e.fix.isNotEmpty), isTrue);
  });

  test('the panel profile may be left out entirely (defaults apply)', () {
    final f = File('${tmp.path}/brand.yaml');
    final t = f.readAsStringSync();
    f.writeAsStringSync(t.substring(0, t.indexOf('# Panel profile')) + t.substring(t.indexOf('# Feature switches')));
    expect(errors(tmp), isEmpty);
  });

  test('a missing image names the file and how to fix it', () {
    File('${tmp.path}/icon_foreground.png').deleteSync();
    final e = errors(tmp).single;
    expect(e.file, 'brand/icon_foreground.png');
    expect(e.message, contains('missing'));
    expect(e.fix, isNotEmpty);
  });

  test('a picture that is not square or too small is rejected', () {
    writePng('icon.png', img.Image(width: 1024, height: 700, numChannels: 4));
    writePng('logo.png', img.Image(width: 100, height: 100, numChannels: 4));
    final m = errors(tmp).map((e) => '${e.file}: ${e.message}').join('\n');
    expect(m, contains('icon.png'));
    expect(m, contains('square'));
    expect(m, contains('logo.png'));
    expect(m, contains('too small'));
  });

  test('a status-bar icon with colors, or without transparency, is rejected', () {
    final colored = img.Image(width: 96, height: 96, numChannels: 4)..clear(img.ColorRgba8(255, 255, 255, 0));
    img.fillCircle(colored, x: 48, y: 48, radius: 30, color: img.ColorRgba8(220, 30, 30, 255));
    writePng('notification_icon.png', colored);
    expect(errors(tmp).map((e) => e.message).join(), contains('colors'));

    final solid = img.Image(width: 96, height: 96, numChannels: 4)..clear(img.ColorRgba8(255, 255, 255, 255));
    writePng('notification_icon.png', solid);
    expect(errors(tmp).map((e) => e.message).join(), contains('no transparent area'));
  });

  test('names that are too long for the launcher are rejected', () {
    final t = File('${tmp.path}/brand.yaml').readAsStringSync();
    final sn = RegExp(r'short_name:[^\n#]+').firstMatch(t)!;
    final an = RegExp(r'app_name:[^\n#]+').firstMatch(t)!;
    editYaml(sn.group(0)!, 'short_name: AVeryLongShortName ');
    editYaml(an.group(0)!, 'app_name: Application name over thirty chars ');
    final m = errors(tmp).map((e) => e.message).join('\n');
    expect(m, contains('short_name'));
    expect(m, contains('app_name'));
  });

  test('bad colors, a bad application id and an unknown theme are rejected', () {
    final yaml = File('${tmp.path}/brand.yaml').readAsStringSync();
    final primary = RegExp(r'primary_color:\s*"#[0-9A-Fa-f]{6}"').firstMatch(yaml)!;
    final id = RegExp(r'application_id:\s*([\w.]+)').firstMatch(yaml)!;
    final theme = RegExp(r'default_theme:\s*(\w+)').firstMatch(yaml)!;
    editYaml(primary.group(0)!, 'primary_color: "blue"');
    editYaml(id.group(0)!, 'application_id: NotAPackage');
    editYaml(theme.group(0)!, 'default_theme: neon');
    final m = errors(tmp).map((e) => e.message).join('\n');
    expect(m, contains('primary_color'));
    expect(m, contains('application_id'));
    expect(m, contains('default_theme'));
  });

  test('the account shop settings are checked: https addresses, plain domains, paths starting with /', () {
    editYaml('  base_urls: []', '  base_urls: ["http://shop.example.com"]');
    editYaml('  web_domains: []', '  web_domains: ["https://example.com/panel"]');
    editYaml('  paths: {}', '  paths: {plans: api/plans}');
    final m = errors(tmp).map((e) => e.message).join(' | ');
    expect(m, contains('shop_api.base_urls'));
    expect(m, contains('shop_api.web_domains'));
    expect(m, contains('shop_api.paths.plans'));
  });

  test('a valid account shop mapping passes', () {
    editYaml('  base_urls: []', '  base_urls: ["https://api.example.com", "https://backup.example.com"]');
    editYaml('  web_domains: []', '  web_domains: [example.com]');
    editYaml('  paths: {}', '  paths: {plans: /api/v1/plans}');
    expect(errors(tmp), isEmpty);
  });

  test('an unreadable brand.yaml gives a friendly message, not a crash', () {
    File('${tmp.path}/brand.yaml').writeAsStringSync('app_name: [oops\n\tbad');
    expect(errors(tmp).single.message, contains('cannot be read'));
  });

  test('the brand hash changes with the brand, but not with README.md', () {
    final a = brandHash(tmp);
    File('${tmp.path}/README.md').writeAsStringSync('notes');
    expect(brandHash(tmp), a);
    editYaml('tagline:', 'tagline:\n  de: Hallo');
    expect(brandHash(tmp), isNot(a));
    expect(brandHash(tmp), hasLength(64));
  });
}
