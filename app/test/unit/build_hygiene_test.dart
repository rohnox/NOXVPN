import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Revision 4.1, step 12: build hygiene that must not silently regress.
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

  group('split tunneling: package visibility', () {
    test('no QUERY_ALL_PACKAGES permission', () {
      expect(RegExp(r'<uses-permission[^>]*QUERY_ALL_PACKAGES').hasMatch(manifest), isFalse);
    });

    test('<queries> declares the launcher intent (Android 11+ then lists every app with a launcher icon)', () {
      final queries = RegExp(r'<queries>([\s\S]*?)</queries>').firstMatch(manifest)!.group(1)!;
      expect(queries, contains('android.intent.action.MAIN'));
      expect(queries, contains('android.intent.category.LAUNCHER'));
    });

    test('the app list is built from exactly that launcher query (and from nothing broader)', () {
      final kt = File('android/app/src/main/kotlin/app/vpnclient/core/AppList.kt').readAsStringSync();
      expect(kt, contains('Intent.ACTION_MAIN'));
      expect(kt, contains('Intent.CATEGORY_LAUNCHER'));
      expect(kt, contains('queryIntentActivities'));
      expect(kt.contains('getInstalledApplications'), isFalse, reason: 'needs QUERY_ALL_PACKAGES');
      expect(kt.contains('getInstalledPackages'), isFalse, reason: 'needs QUERY_ALL_PACKAGES');
    });
  });

  group('no Google services in the build (the privacy text says nothing leaves the phone)', () {
    final lock = File('pubspec.lock').readAsStringSync();
    final pubspec = File('pubspec.yaml').readAsStringSync();

    test('no ML Kit / Firebase / Play Services packages', () {
      for (final bad in ['mobile_scanner', 'google_mlkit', 'firebase', 'google_sign_in', 'play_services', 'gms']) {
        expect(pubspec.contains(bad), isFalse, reason: 'pubspec.yaml mentions $bad');
        expect(RegExp('^  $bad', multiLine: true).hasMatch(lock), isFalse, reason: 'pubspec.lock has $bad');
      }
    });

    test('the QR scanner is ZXing C++ (flutter_zxing, MIT)', () {
      expect(pubspec, contains('flutter_zxing'));
    });

    test('gradle files add no Google services plugin or Firebase / ML Kit / datatransport dependency', () {
      final gradle = [
        File('android/app/build.gradle.kts').readAsStringSync(),
        File('android/build.gradle.kts').readAsStringSync(),
        File('android/settings.gradle.kts').readAsStringSync(),
      ].join('\n');
      for (final bad in ['google-services', 'firebase', 'mlkit', 'datatransport', 'play-services']) {
        expect(gradle.contains(bad), isFalse, reason: bad);
      }
    });
  });

  group('release build settings', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();

    test('R8 minify + resource shrinking are explicit, with the keep rules for the Go cores', () {
      expect(gradle, contains('isMinifyEnabled = true'));
      expect(gradle, contains('isShrinkResources = true'));
      expect(gradle, contains('proguard-rules.pro'));
      final rules = File('android/app/proguard-rules.pro').readAsStringSync();
      expect(rules, contains('-keep class go.**'));
      expect(rules, contains('-keep class io.nekohasekai.**'));
    });

    test('release APK is universal and bundles all Android ABIs in one file', () {
      final script = File('../tools/build-apk.ps1').readAsStringSync();
      expect(script, isNot(contains('--split-per-abi')));
      expect(script, contains('--target-platform android-arm,android-arm64,android-x64'));
    });

    test('releases are signed with the release key (v2 + v3 checked; a debug-signed build is refused)', () {
      final script = File('../tools/build-apk.ps1').readAsStringSync();
      expect(script, contains('-AllowDebugKey'));
      expect(script, contains('Refusing to build a debug-signed APK'));
      expect(script, contains('v2'), reason: 'the script checks the v2 signature');
      expect(script, contains('v3'), reason: 'the script checks the v3 signature');
    });
  });
}
