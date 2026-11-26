import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/routing/net_settings.dart';
import 'package:vpn_app/core/routing/route_config.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/tunnel/openvpn_engine.dart';

import 'vpn_file_test.dart' show mikrotik;

/// The native OpenVPN 3 engine cannot run on this PC, so these tests check what CAN be checked from the sources:
/// the Kotlin `external` declarations, the interface the core calls back, the C++ registration table and the JSON /
/// option keys passed between Dart, Kotlin and C++ all agree with each other (a mismatch would only show on a phone as
/// an `UnsatisfiedLinkError` or a silently ignored setting).
void main() {
  final root = Directory.current.path; // .../app
  String read(String rel) => File('$root/$rel').readAsStringSync();
  final kotlin = 'android/app/src/main/kotlin/app/vpnclient/core';
  final cpp = read('android/app/src/main/cpp/ovpn_engine.cpp');
  final native = read('$kotlin/OpenVpnNative.kt');
  final host = read('$kotlin/OpenVpnHost.kt');
  final engine = read('$kotlin/OpenVpnEngine.kt');

  /// Kotlin type -> JNI descriptor.
  String jni(String t) {
    t = t.trim();
    return switch (t) {
      'String' => 'Ljava/lang/String;',
      'Boolean' => 'Z',
      'Int' => 'I',
      'Long' => 'J',
      'LongArray' => '[J',
      'Array<String>' => '[Ljava/lang/String;',
      'OpenVpnHost' => 'Lapp/vpnclient/core/OpenVpnHost;',
      _ => throw StateError('unmapped Kotlin type "$t"'),
    };
  }

  /// "(a: String, b: Int): Boolean" -> JNI signature "(Ljava/lang/String;I)Z".
  String signature(String params, String? ret) {
    final p = params
        .split(RegExp(r',(?![^<]*>)'))
        .where((x) => x.trim().isNotEmpty) // trailing comma / no parameters
        .map((x) => jni(x.split(':').last))
        .join();
    return '($p)${ret == null || ret.trim().isEmpty ? 'V' : jni(ret)}';
  }

  Map<String, String> kotlinSignatures(String src, RegExp declaration) => {
    for (final m in declaration.allMatches(src)) m[1]!: signature(m[2]!, m[3]),
  };

  // @JvmStatic external fun name(params): Ret    (params may span lines)
  final externals = kotlinSignatures(
    native,
    RegExp(r'@JvmStatic external fun (\w+)\(([^)]*)\)(?::\s*([\w<>]+))?', dotAll: true),
  );
  // fun name(params): Ret   inside the interface
  final callbacks = kotlinSignatures(host, RegExp(r'^\s*fun (\w+)\(([^)]*)\)(?::\s*([\w<>]+))?', multiLine: true));

  Map<String, String> cppTable(String start, String end) {
    final block = cpp.substring(cpp.indexOf(start), cpp.indexOf(end, cpp.indexOf(start)));
    final out = <String, String>{};
    // {"name", "sig" "sig continued", fn}   or   {&slot, "name", "sig"}
    for (final m in RegExp(r'\{\s*(?:&\w+\.\w+,\s*)?"(\w+)",\s*((?:"[^"]*"\s*)+)', dotAll: true).allMatches(block)) {
      out[m[1]!] = RegExp(r'"([^"]*)"').allMatches(m[2]!).map((s) => s[1]!).join();
    }
    return out;
  }

  final registered = cppTable('const JNINativeMethod kMethods[]', 'struct HostMethodSpec');
  final hostCalls = cppTable('const HostMethodSpec specs[]', 'for (const auto &s : specs)');

  group('JNI signatures', () {
    test('every Kotlin external is registered by the C++ table, with the same signature', () {
      expect(externals, isNotEmpty);
      expect(registered.keys.toSet(), externals.keys.toSet(), reason: 'registered natives vs Kotlin externals');
      for (final e in externals.entries) {
        expect(registered[e.key], e.value, reason: 'signature of ${e.key}');
      }
    });

    test('every callback the C++ looks up exists in OpenVpnHost with the same signature', () {
      expect(callbacks, isNotEmpty);
      expect(hostCalls.keys.toSet(), callbacks.keys.toSet(), reason: 'callbacks used by C++ vs the interface');
      for (final e in callbacks.entries) {
        expect(hostCalls[e.key], e.value, reason: 'signature of ${e.key}');
      }
    });

    test('the class names the C++ looks up are the Kotlin ones', () {
      expect(cpp, contains('"app/vpnclient/core/OpenVpnNative"'));
      expect(cpp, contains('"app/vpnclient/core/OpenVpnHost"'));
      expect(native, contains('package app.vpnclient.core'));
      expect(host, contains('package app.vpnclient.core'));
      expect(engine, contains('class OpenVpnEngine('));
      expect(engine, contains(') : OpenVpnHost, StatsConsumer'));
    });

    test('the library is loaded under the name CMake builds', () {
      expect(native, contains('System.loadLibrary("ovpnengine")'));
      expect(read('android/app/src/main/cpp/CMakeLists.txt'), contains('add_library(ovpnengine SHARED'));
    });

    test('only JNI_OnLoad is exported from the library (version script)', () {
      final map = read('android/app/src/main/cpp/exports.map');
      expect(map, contains('JNI_OnLoad;'));
      expect(map, contains('local:'));
      expect(read('android/app/src/main/cpp/CMakeLists.txt'), contains('--version-script='));
    });

    test('R8 keeps the Kotlin side the native code calls by name', () {
      final rules = read('android/app/proguard-rules.pro');
      expect(rules, contains('-keep class app.vpnclient.core.** { *; }'));
      expect(rules, contains('-keepclasseswithmembernames class * { native <methods>; }'));
    });
  });

  group('Dart -> Kotlin -> C++ keys', () {
    test('the request JSON Dart builds has exactly the keys Kotlin reads', () {
      final parse = engine.substring(engine.indexOf('fun parse(json: String)'), engine.indexOf('fun toJson'));
      final read = {
        for (final m in RegExp(r'\b(?:getString|optString|optInt|optBoolean|list)\("(\w+)"').allMatches(parse)) m[1]!,
      };
      final spec = VpnFile.parse(mikrotik).copyWith(username: 'u', password: 'p').toSpec();
      final sent = (jsonDecode(
        buildOpenVpnRequest(spec, net: const NetOptions(settings: NetSettings())),
      ) as Map<String, dynamic>).keys.toSet();
      expect(sent, read);
      // and Kotlin's own toJson (used for tests / always-on) writes the same keys
      final write = engine.substring(
        engine.indexOf('fun toJson'),
        engine.indexOf('companion object {', engine.indexOf('fun toJson')),
      );
      expect({for (final m in RegExp(r'\.put\("(\w+)"').allMatches(write)) m[1]!}, read);
    });

    test('every option Kotlin passes to the core is read by the C++ (and nothing is silently dropped)', () {
      final options = engine.substring(engine.indexOf('fun options('), engine.indexOf('fun canonical('));
      final keys = {for (final m in RegExp(r'"(\w+)=').allMatches(options)) m[1]!};
      expect(keys, containsAll(['gui', 'platform', 'conn_timeout', 'route_emulation', 'tls_min', 'compression']));
      for (final k in keys) {
        expect(cpp, contains('"$k"'), reason: 'option $k is never read in ovpn_engine.cpp');
      }
    });
  });

  group('build wiring', () {
    final gradle = read('android/app/build.gradle.kts');

    test('the native library is built only when the engine is switched on', () {
      expect(gradle, contains('val openvpnEngine = brand.getProperty("openvpnEnabled") == "true"'));
      expect(gradle, contains('System.getenv("OPENVPN_ENGINE") == "1"'));
      expect(gradle, contains('if (openvpnEngine)'));
      expect(gradle, contains('abiFilters.addAll((System.getenv("OVPN_ABIS") ?: "arm64-v8a")'));
      // with the shipped brand the property is false
      expect(read('android/brand.properties'), contains('openvpnEnabled=false'));
    });

    test('the Dart flag can be overridden only by an explicit --dart-define, default = brand value (false)', () {
      expect(
        read('lib/core/brand/brand_config.g.dart'),
        contains("bool.fromEnvironment('OPENVPN_ENGINE', defaultValue: false)"),
      );
      expect(read('../brand/brand.yaml'), contains('openvpn_enabled: false'));
    });

    test('third-party sources are pinned (no "latest") and checked by SHA-256', () {
      final deps = File('$root/../tools/build-ovpn3-deps.ps1').readAsStringSync();
      expect(deps, contains('4f3bdef73245d4ee9e8216c5d65baccc9568f6ef')); // openvpn3 release/3.11.8
      expect(deps, contains('openssl-3.5.9'));
      expect(deps, contains('asio-1-24-0'));
      expect(deps, contains('lz4-1.8.3'));
      final hashes = RegExp(r'h = "([0-9a-f]+)"').allMatches(deps).map((m) => m[1]!).toList();
      expect(hashes, hasLength(4));
      expect(hashes.every((h) => h.length == 64), isTrue);
      expect(deps, contains('SHA-256 mismatch'));
      expect(deps, isNot(contains('/latest')));
    });

    test('the OpenVPN 3 core is used under MPL-2.0 and OpenSSL 3 under Apache-2.0 (recorded in the app licences)', () {
      final lic = Directory('$root/assets/licenses')
          .listSync()
          .whereType<File>()
          .map((f) => f.readAsStringSync())
          .join();
      expect(lic, contains('OpenVPN 3'));
      expect(lic, contains('MPL-2.0'));
      expect(lic, contains('OpenSSL'));
      expect(lic, contains('Apache-2.0'));
    });
  });

  test('ServerSpec constants', () {
    expect(engineOpenVpn, 'openvpn3');
  });
}
