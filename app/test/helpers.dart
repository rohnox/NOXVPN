import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vpn_app/app.dart';
import 'package:vpn_app/core/advanced/advanced_settings.dart';
import 'package:vpn_app/core/db/app_database.dart';
import 'package:vpn_app/core/security/config_cipher.dart';
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';

import 'fakes.dart';

/// Battery saver forced on (or off): decorative animations stand still in tests.
class FixedPowerSave extends PowerSaveController {
  FixedPowerSave([this.on = true]);

  final bool on;

  @override
  bool build() => on;

  @override
  Future<void> refresh() async {}
}

/// Fresh in-memory database (no isolate, so it works inside widget tests).
Future<AppDatabase> memoryDb() => AppDatabase.open(inMemoryDatabasePath, factory: databaseFactoryFfiNoIsolate);

/// Settings repository on a fresh in-memory database, optionally pre-filled.
Future<SettingsRepository> memorySettings([Map<String, String> values = const {}]) async {
  final repo = await SettingsRepository.load(await memoryDb());
  for (final e in values.entries) {
    await repo.set(e.key, e.value);
  }
  return repo;
}

/// Server repository on its own in-memory database.
Future<ServerRepository> memoryRepo({SubscriptionFetcher? fetcher}) async =>
    ServerRepository(await memoryDb(), await ConfigCipher.open(MemorySecretStore()), fetcher ?? FakeFetcher());

/// Repository that already holds [sampleRealityLink] as a manual server.
Future<ServerRepository> repoWithSample() async {
  final r = await memoryRepo();
  await r.addManual(parseShareLink(sampleRealityLink));
  return r;
}

/// The whole app with test storage and a fake native tunnel.
ProviderScope testApp(
  SettingsRepository settings, {
  required ServerRepository repo,
  FakeTunnelPlatform? platform,
  FakeIpChecker? ip,
  bool batterySaver = true,

  /// The shop feature flag (closed by default, like the app). Shop tests open it.
  bool shopOpen = false,

  /// The secret store (a fresh in-memory one by default).
  SecretStore? secrets,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(settings),
      secretStoreProvider.overrideWithValue(secrets ?? MemorySecretStore()),
      serverRepositoryProvider.overrideWithValue(repo),
      tunnelPlatformProvider.overrideWithValue(platform ?? FakeTunnelPlatform()),
      ipCheckerProvider.overrideWithValue(ip ?? FakeIpChecker(const [])),
      // battery saver on in tests: the silk flag stands still, so pumpAndSettle can settle
      powerSaveProvider.overrideWith(() => FixedPowerSave(batterySaver)),
      shopEnabledProvider.overrideWithValue(shopOpen),
      ...overrides,
    ],
    child: const App(),
  );
}

/// Sample fetched subscription used across unit, widget, and golden tests.
FetchedSubscription sampleSub() => FetchedSubscription(
  decoded: decodeSubscription('$sampleRealityLink\n'),
  title: 'NOX',
  updateHours: 12,
  usage: const SubscriptionUsage(upload: 0, download: 1 << 30, total: 30 << 30, expire: null),
);

/// A REALITY link with made-up values (never a real server).
const sampleRealityLink =
    'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@vl.example.com:443'
    '?encryption=none&security=reality&sni=www.microsoft.com&fp=chrome'
    '&pbk=jNXHt1yRo0vDuchQlIP6Z0ZvjT3KtzVI-T4E7RoLJS0&sid=0123abcd&type=tcp&flow=xtls-rprx-vision#Germany%20%C2%B7%201';

bool _fontsLoaded = false;

/// Loads the real Vazirmatn font so golden images show real text instead of boxes.
Future<void> loadAppFonts() async {
  if (_fontsLoaded) return;
  final loader = FontLoader('Vazirmatn');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/vazirmatn/Vazirmatn-$w.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
  // Material icons for goldens.
  final iconFont = File(
    '${Platform.environment['FLUTTER_ROOT'] ?? _flutterRoot()}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (iconFont.existsSync()) {
    final icons = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(iconFont.readAsBytesSync().buffer)));
    await icons.load();
  }
  _fontsLoaded = true;
}

String _flutterRoot() {
  // flutter_tester runs from <flutter>/bin/cache/artifacts/engine/...; walk up to the SDK root.
  var dir = File(Platform.resolvedExecutable).parent;
  while (dir.parent.path != dir.path) {
    final isRoot = File('${dir.path}/bin/flutter').existsSync() || File('${dir.path}/bin/flutter.bat').existsSync();
    if (isRoot) return dir.path;
    dir = dir.parent;
  }
  return '';
}
