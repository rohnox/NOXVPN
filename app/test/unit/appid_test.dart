import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/brand/brand_config.g.dart';

/// Revision 4.1, step 12: the Android application id lives in ONE place (brand/brand.yaml). Everything
/// else is generated from it. The final id is chosen once before the first public APK: edit brand.yaml,
/// run tools\gen-brand.ps1, rebuild. This test fails if the id is hard-coded anywhere else.
void main() {
  final yaml = File('../brand/brand.yaml').readAsStringSync();
  final id = RegExp(r'application_id:\s*([\w.]+)').firstMatch(yaml)!.group(1)!;

  test('brand.yaml, android/brand.properties and BrandConfig agree', () {
    expect(File('android/brand.properties').readAsStringSync(), contains('applicationId=$id'));
    expect(BrandConfig.applicationId, id);
  });

  test('the id is a valid package name', () {
    expect(RegExp(r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$').hasMatch(id), isTrue, reason: id);
  });

  test('nothing else hard-codes the id (sources, manifest, gradle, scripts)', () {
    final generated = {'brand_config.g.dart', 'brand.properties'};
    final hits = <String>[];
    for (final root in ['lib', 'android/app/src', 'android/app/build.gradle.kts', '../tools', 'test']) {
      final e = FileSystemEntity.typeSync(root) == FileSystemEntityType.directory
          ? Directory(root).listSync(recursive: true).whereType<File>()
          : [File(root)];
      for (final f in e) {
        final name = f.path.replaceAll(r'\', '/').split('/').last;
        if (generated.contains(name) || name == 'appid_test.dart') continue;
        if (!RegExp(r'\.(dart|kt|xml|kts|gradle|ps1|sh|properties|yaml)$').hasMatch(name)) continue;
        if (f.readAsStringSync().contains(id)) hits.add(f.path);
      }
    }
    expect(hits, isEmpty, reason: 'the application id is hard-coded in: $hits');
  });

  test('the manifest takes the id from gradle, never as a literal', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest.contains(id), isFalse);
    expect(manifest.contains('package="'), isFalse, reason: 'the package comes from build.gradle (namespace)');
  });

  test('the id is not the placeholder once the project is released (reminder, not a failure)', () {
    if (id.startsWith('dev.placeholder')) {
      // ignore: avoid_print
      print(
        'NOTE: application id is still the temporary "$id"; set the final one in brand/brand.yaml before the first public APK.',
      );
    }
  });
}
