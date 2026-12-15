import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app.dart';
import 'core/brand/brand_config.g.dart';
import 'core/db/app_database.dart';
import 'core/device/device_headers.dart';
import 'core/device/device_identity.dart';
import 'core/device/device_providers.dart';
import 'core/device/panel_profile.dart';
import 'core/security/config_cipher.dart';
import 'core/security/secret_store.dart';
import 'core/servers/server_repository.dart';
import 'core/servers/servers_controller.dart';
import 'core/servers/share_link.dart';
import 'core/servers/subscription.dart';
import 'core/settings/providers.dart';
import 'core/settings/settings_repository.dart';
import 'core/stats/stats_controller.dart';
import 'core/stats/stats_repository.dart';
import 'core/tunnel/profile_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Images are few (logo, theme art; flags have their own small cache): keep Flutter's image cache
  // at 32 MB instead of its 100 MB default, so a long session cannot grow it.
  PaintingBinding.instance.imageCache
    ..maximumSizeBytes = 32 << 20
    ..maximumSize = 100;

  // Bundled licenses (shown in About → open-source licenses).
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Vazirmatn font',
    ], await rootBundle.loadString('assets/fonts/vazirmatn/OFL.txt'));
    yield LicenseEntryWithLineBreaks(const ['sing-box'], await rootBundle.loadString('assets/licenses/sing-box.txt'));
    yield LicenseEntryWithLineBreaks(const [
      'Iran rule lists (Chocolate4U/Iran-sing-box-rules)',
    ], await rootBundle.loadString('assets/licenses/iran-rules.txt'));
    yield LicenseEntryWithLineBreaks(const [
      'flag-icons (country flags)',
    ], await rootBundle.loadString('assets/licenses/flag-icons-LICENSE.txt'));
    // Only builds that really contain the OpenVPN engine (openvpn_enabled / the -OpenVpn test build).
    if (BrandConfig.openvpnEnabled) {
      yield LicenseEntryWithLineBreaks(const [
        'OpenVPN 3 core (MPL-2.0)',
        'OpenSSL 3 (Apache-2.0)',
        'asio (Boost)',
        'lz4 (BSD-2-Clause)',
      ], await rootBundle.loadString('assets/licenses/openvpn3.txt'));
    }
  });

  String dbPath;
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final baseDir = Platform.environment['APPDATA'] ?? Platform.environment['HOME'] ?? Directory.systemTemp.path;
    final appDir = Directory(p.join(baseDir, 'NOXVPN'));
    if (!appDir.existsSync()) await appDir.create(recursive: true);
    dbPath = p.join(appDir.path, AppDatabase.fileName);
  } else {
    dbPath = p.join(await getDatabasesPath(), AppDatabase.fileName);
  }
  final db = await AppDatabase.open(dbPath);
  final settings = await SettingsRepository.load(db);
  final secrets = KeystoreSecretStore();
  // One identity for the whole app: the subscription fetcher (device-limit headers) and the shop share it.
  final identity = DeviceIdentity(platform: ChannelDevicePlatform(), secrets: secrets);
  const profile = PanelProfile();
  final fetcher = HttpSubscriptionFetcher(
    profile: profile,
    device: DeviceRequestHeaders(
      identity: identity,
      profile: profile,
      enabled: () => sendDeviceInfoStored(settings.get(sendDeviceInfoKey)),
    ),
  );
  final repo = ServerRepository(db, await ConfigCipher.open(secrets), fetcher);
  await migratePhase1Profile(secrets, repo, settings);

  runApp(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settings),
        secretStoreProvider.overrideWithValue(secrets),
        deviceIdentityProvider.overrideWithValue(identity),
        serverRepositoryProvider.overrideWithValue(repo),
        statsRepositoryProvider.overrideWithValue(StatsRepository(db)),
      ],
      child: const App(),
    ),
  );
}

/// 0.2.0 kept one VLESS link in the secret store; move it into the server list once.
Future<void> migratePhase1Profile(SecretStore secrets, ServerRepository repo, SettingsRepository settings) async {
  final old = ProfileStore(secrets);
  await old.load();
  final p = old.current;
  if (p == null) return;
  final link = await secrets.read('profile.active.link');
  if (link != null) {
    try {
      final id = await repo.addManual(parseShareLink(link));
      await settings.set('server.group', 'manual');
      await settings.set('server.selected', '$id');
    } on ShareLinkException {
      // unreadable old link: drop it
    }
  }
  await old.clear();
}
