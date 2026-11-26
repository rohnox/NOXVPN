import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import 'secret_store.dart';

/// Encrypts server configs and subscription URLs before they go into the database.
/// AES-256-GCM; the key is random and lives only in [SecretStore] (Android Keystore).
class ConfigCipher {
  ConfigCipher._(this._key);

  static const _keyName = 'db.key.v1';
  static final _algo = AesGcm.with256bits();
  final SecretKey _key;

  static Future<ConfigCipher> open(SecretStore secrets) async {
    var b64 = await secrets.read(_keyName);
    if (b64 == null) {
      final r = Random.secure();
      b64 = base64.encode(List<int>.generate(32, (_) => r.nextInt(256)));
      await secrets.write(_keyName, b64);
    }
    return ConfigCipher._(SecretKey(base64.decode(b64)));
  }

  /// "v1:" + base64(nonce | ciphertext | mac)
  Future<String> encrypt(String plain) async {
    final box = await _algo.encrypt(utf8.encode(plain), secretKey: _key);
    return 'v1:${base64.encode(box.concatenation())}';
  }

  Future<String> decrypt(String sealed) async {
    if (!sealed.startsWith('v1:')) throw const FormatException('unknown cipher version');
    final box = SecretBox.fromConcatenation(
      base64.decode(sealed.substring(3)),
      nonceLength: _algo.nonceLength,
      macLength: _algo.macAlgorithm.macLength,
    );
    return utf8.decode(await _algo.decrypt(box, secretKey: _key));
  }
}
