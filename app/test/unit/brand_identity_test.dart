import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/brand/brand_config.g.dart';

/// The brand lives only in brand/. This fails when an old product name or the placeholder application id
/// is typed anywhere in the app's own source, resources or translations.
///
/// Not scanned: generated files (brand_config.g.dart, android/brand.*), the native engine sources, build scripts and docs.
/// Allowed on purpose:
///  * `app.vpnclient`: the fixed Kotlin namespace (the task says to keep it); the real application id comes from brand.yaml.
///  * the one legacy backup header in backup.dart, so backups made before the brand system still restore.
void main() {
  // (`openvpn-client` is sing-box's own endpoint type, not a product name)
  final old = RegExp(r'(?<!open)vpn[ _-]?client|nexus|dev\.placeholder', caseSensitive: false);
  const namespace = 'app.vpnclient';
  const allowedLines = {
    'lib/core/backup/backup.dart': ["const legacyBackupMagic = 'NEXUS-BACKUP 1';"],
  };

  Iterable<File> files() sync* {
    for (final dir in ['lib', 'android/app/src/main/kotlin', 'android/app/src/main/res']) {
      for (final e in Directory(dir).listSync(recursive: true)) {
        if (e is! File) continue;
        final p = e.path.replaceAll('\\', '/');
        if (p.contains('/l10n/gen/') || p.endsWith('.g.dart')) continue;
        if (!RegExp(r'\.(dart|kt|xml|arb|yaml|json)$').hasMatch(p)) continue;
        yield e;
      }
    }
    for (final p in [
      'pubspec.yaml',
      'android/app/src/main/AndroidManifest.xml',
      'android/app/build.gradle.kts',
      'android/app/proguard-rules.pro',
    ]) {
      yield File(p);
    }
  }

  String rel(File f) => f.path.replaceAll('\\', '/').replaceFirst(RegExp(r'^.*?/app/(?=lib/|android/|pubspec)'), '');

  test('no old product name or placeholder id in the source, resources or translations', () {
    final found = <String>[];
    for (final f in files()) {
      final name = rel(f);
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if ((allowedLines[name] ?? const []).any((a) => line.trim() == a)) continue;
        if (old.hasMatch(line.replaceAll(namespace, ''))) found.add('$name:${i + 1}: ${line.trim()}');
      }
    }
    expect(
      found,
      isEmpty,
      reason: 'old names must come from brand/brand.yaml (BrandConfig / generated resources):\n${found.join('\n')}',
    );
  });

  test('no translation file contains the brand name as typed text (use a placeholder instead)', () {
    final names = {BrandConfig.appName, BrandConfig.shortName, BrandConfig.brandName}.where((n) => n.length > 2);
    final arbs = Directory('lib/l10n').listSync().whereType<File>().where((f) => f.path.endsWith('.arb')).toList();
    expect(arbs.length, 8, reason: 'all eight languages are checked');
    for (final f in arbs) {
      final text = f.readAsStringSync();
      for (final n in names) {
        expect(
          text.contains(n),
          isFalse,
          reason: '${f.path} contains the brand name "$n"; use a {appName} placeholder',
        );
      }
    }
  });

  test('the application id is only the Gradle value: no Kotlin or manifest file spells it', () {
    for (final f in files().where((f) => f.path.endsWith('.kt') || f.path.endsWith('AndroidManifest.xml'))) {
      final text = f.readAsStringSync().replaceAll(namespace, '');
      expect(text.contains(BrandConfig.applicationId), isFalse, reason: '${f.path} spells the application id');
    }
  });
}
