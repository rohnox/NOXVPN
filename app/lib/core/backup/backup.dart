import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../servers/server_repository.dart';
import '../servers/subscription.dart';
import '../settings/settings_repository.dart';

/// Encrypted backup of servers, subscriptions and settings.
///
/// File = "VPN-BACKUP 1\n" + base64(JSON envelope). The envelope holds the PBKDF2 salt and
/// iterations and the AES-256-GCM box of the content; the key comes only from the passphrase,
/// so without it the file is useless (and nothing is ever stored in plain text).
/// The content format is versioned ([backupVersion]); newer files are refused, never half-read.
const backupMagic = 'VPN-BACKUP 1';

/// First line of files made by builds before the brand system; they are still restored.
const legacyBackupMagic = 'NEXUS-BACKUP 1';
const backupVersion = 1;
const _iterations = 200000;

/// Settings that travel with a backup (never the store's device id or the database key).
const backupSettingKeys = [
  SettingsRepository.kTheme,
  SettingsRepository.kLocale,
  SettingsRepository.kDigits,
  SettingsRepository.kCalendar,
  'net.v1',
  'server.group',
  'proto.v1', // protocol settings
  'share.v1', // proxy sharing (its password stays inside the encrypted backup)
  'probe.v1', // Settings > Test addresses
  'settings.mode', // Settings shown simple / full
];

class BackupException implements Exception {
  const BackupException(this.code);

  /// not_backup, wrong_passphrase, too_new, broken
  final String code;
}

class RestoreReport {
  const RestoreReport({required this.servers, required this.subscriptions, required this.failedSubscriptions});

  final int servers;
  final int subscriptions;

  /// Subscriptions that could not be downloaded now (offline, panel down); they are not added.
  final int failedSubscriptions;
}

Future<SecretKey> _key(String passphrase, List<int> salt, int iterations) => Pbkdf2(
  macAlgorithm: Hmac.sha256(),
  iterations: iterations,
  bits: 256,
).deriveKeyFromPassword(password: passphrase, nonce: salt);

Future<String> sealBackup(Map<String, Object?> content, String passphrase, {int iterations = _iterations}) async {
  final rnd = Random.secure();
  final salt = List<int>.generate(16, (_) => rnd.nextInt(256));
  final box = await AesGcm.with256bits().encrypt(
    utf8.encode(jsonEncode(content)),
    secretKey: await _key(passphrase, salt, iterations),
  );
  final env = {
    'kdf': 'pbkdf2-sha256',
    'iter': iterations,
    'salt': base64.encode(salt),
    'box': base64.encode(box.concatenation()),
  };
  return '$backupMagic\n${base64.encode(utf8.encode(jsonEncode(env)))}\n';
}

Future<Map<String, Object?>> openBackup(String file, String passphrase) async {
  final lines = file.trim().split('\n');
  if (lines.length < 2 || (lines.first.trim() != backupMagic && lines.first.trim() != legacyBackupMagic)) {
    throw const BackupException('not_backup');
  }
  final Map<String, dynamic> env;
  try {
    env = jsonDecode(utf8.decode(base64.decode(lines[1].trim()))) as Map<String, dynamic>;
  } on Object {
    throw const BackupException('broken');
  }
  final algo = AesGcm.with256bits();
  final box = SecretBox.fromConcatenation(
    base64.decode(env['box'] as String),
    nonceLength: algo.nonceLength,
    macLength: algo.macAlgorithm.macLength,
  );
  final List<int> plain;
  try {
    plain = await algo.decrypt(
      box,
      secretKey: await _key(passphrase, base64.decode(env['salt'] as String), env['iter'] as int),
    );
  } on SecretBoxAuthenticationError {
    throw const BackupException('wrong_passphrase');
  }
  final content = jsonDecode(utf8.decode(plain)) as Map<String, dynamic>;
  if ((content['v'] as int? ?? 0) > backupVersion) throw const BackupException('too_new');
  return content;
}

/// Builds the backup content from what is stored on this phone.
Future<Map<String, Object?>> collectBackup(ServerRepository repo, SettingsRepository settings) async {
  final all = await repo.exportAll();
  return {
    'v': backupVersion,
    'created': DateTime.now().toUtc().toIso8601String(),
    'settings': {
      for (final k in backupSettingKeys)
        if (settings.get(k) != null) k: settings.get(k),
    },
    'manual': all.manual,
    'subscriptions': [
      for (final s in all.subscriptions) {'url': s.url, 'autoUpdate': s.autoUpdate, 'userHours': s.userHours},
    ],
  };
}

/// Adds what the backup holds; existing servers and subscriptions are kept (duplicates skipped).
Future<RestoreReport> restoreBackup(
  Map<String, Object?> content,
  ServerRepository repo,
  SettingsRepository settings,
) async {
  var servers = 0, subs = 0, failed = 0;
  for (final m in (content['manual'] as List? ?? const []).cast<String>()) {
    try {
      await repo.addManual(specFromStored(m));
      servers++;
    } on Object {
      // an entry this version cannot read is skipped
    }
  }
  for (final s in (content['subscriptions'] as List? ?? const []).cast<Map<String, dynamic>>()) {
    final url = s['url'] as String? ?? '';
    if (url.isEmpty || await repo.findSubscription(url) != null) continue;
    try {
      final id = await repo.addSubscription(url);
      await repo.setAutoUpdate(id, enabled: s['autoUpdate'] as bool? ?? true, hours: s['userHours'] as int?);
      subs++;
    } on SubscriptionFetchException {
      failed++;
    }
  }
  final st = (content['settings'] as Map?)?.cast<String, Object?>() ?? const {};
  for (final k in backupSettingKeys) {
    final v = st[k];
    if (v is String) await settings.set(k, v);
  }
  return RestoreReport(servers: servers, subscriptions: subs, failedSubscriptions: failed);
}
