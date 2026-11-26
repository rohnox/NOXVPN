import 'dart:convert';

import '../security/secret_store.dart';
import 'shop_models.dart';

/// The login of the account shop: access token + refresh token, kept ONLY in the secret store (Android Keystore). They
/// never reach the settings database, a log or a backup. [clear] forgets everything (logout).
class ShopSessionData {
  const ShopSessionData({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.limited,
    required this.customer,
  });

  final String accessToken, refreshToken;

  /// When the access token stops working (the app refreshes a little earlier).
  final DateTime expiresAt;

  /// From the "I have a subscription" shortcut.
  final bool limited;
  final ShopCustomer customer;

  /// Never prints a token.
  @override
  String toString() => 'ShopSessionData(limited: $limited)';
}

class ShopSessionStore {
  ShopSessionStore(this._secrets, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final SecretStore _secrets;
  final DateTime Function() _now;

  static const _key = 'shop.session.v1';
  ShopSessionData? _cache;
  bool _loaded = false;

  Future<ShopSessionData?> read() async {
    if (_loaded) return _cache;
    final raw = await _secrets.read(_key);
    _loaded = true;
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _cache = ShopSessionData(
        accessToken: j['a'] as String,
        refreshToken: j['r'] as String,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(j['e'] as int),
        limited: j['l'] == true,
        customer: ShopCustomer.fromJson((j['c'] as Map).cast<String, dynamic>()),
      );
    } on Object {
      _cache = null;
      await _secrets.delete(_key);
    }
    return _cache;
  }

  Future<ShopSessionData> save(AuthResult r) async {
    final d = ShopSessionData(
      accessToken: r.accessToken,
      refreshToken: r.refreshToken,
      expiresAt: _now().add(Duration(seconds: r.expiresIn)),
      limited: r.limited,
      customer: r.customer,
    );
    await _secrets.write(
      _key,
      jsonEncode({
        'a': d.accessToken,
        'r': d.refreshToken,
        'e': d.expiresAt.millisecondsSinceEpoch,
        'l': d.limited,
        'c': d.customer.toJson(),
      }),
    );
    _cache = d;
    _loaded = true;
    return d;
  }

  Future<void> clear() async {
    _cache = null;
    _loaded = true;
    await _secrets.delete(_key);
  }
}
