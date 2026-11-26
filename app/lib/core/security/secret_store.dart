import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Storage for secrets (subscription URLs, passwords, private keys).
/// On Android it is backed by the Keystore; never by plain preferences or the database.
abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class KeystoreSecretStore implements SecretStore {
  KeystoreSecretStore([FlutterSecureStorage? storage]) : _s = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _s;

  @override
  Future<String?> read(String key) => _s.read(key: key);

  @override
  Future<void> write(String key, String value) => _s.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _s.delete(key: key);
}

/// In-memory store for tests.
class MemorySecretStore implements SecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Hides secrets in anything that may end up in a log or a problem report.
String redact(String text) {
  var s = text;
  // URLs with userinfo or query/path tokens, and share links like vless://uuid@host
  s = s.replaceAllMapped(
    RegExp(r'\b(vless|vmess|trojan|ss|ssr|hysteria2?|hy2|tuic|wireguard|https?)://\S+', caseSensitive: false),
    (m) => '${m[1]}://[redacted]',
  );
  // UUIDs
  s = s.replaceAll(RegExp(r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}'), '[uuid]');
  // IPv4 addresses
  s = s.replaceAll(RegExp(r'\b\d{1,3}(\.\d{1,3}){3}\b'), '[ip]');
  return s;
}
