import '../security/secret_store.dart';
import 'vless.dart';

/// The active server profile. The full link (with the UUID) lives only in [SecretStore].
class ProfileStore {
  ProfileStore(this._secrets);

  static const _key = 'profile.active.link';
  final SecretStore _secrets;

  VlessProfile? _current;
  VlessProfile? get current => _current;

  Future<void> load() async {
    final link = await _secrets.read(_key);
    if (link == null) return;
    try {
      _current = parseVless(link);
    } on VlessParseException {
      _current = null;
    }
  }

  /// Validates and stores a link. Throws [VlessParseException] for bad links.
  Future<VlessProfile> save(String link) async {
    final profile = parseVless(link);
    await _secrets.write(_key, link.trim());
    _current = profile;
    return profile;
  }

  Future<void> clear() async {
    await _secrets.delete(_key);
    _current = null;
  }
}
