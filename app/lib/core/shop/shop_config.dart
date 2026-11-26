import 'package:flutter/foundation.dart' show kReleaseMode;

import '../brand/brand_config.g.dart';

/// The endpoint paths of the account shop API (docs/shop-api-contract.md). `{id}` is a placeholder. Everything can be
/// remapped in brand/brand.yaml `shop_api.paths`; nothing else in the app knows a path.
class ShopEndpoints {
  const ShopEndpoints([this.overrides = BrandConfig.shopPaths]);

  final Map<String, String> overrides;

  static const defaults = <String, String>{
    'capabilities': '/v1/capabilities',
    'plans': '/v1/plans',
    'codeRequest': '/v1/auth/code',
    'codeVerify': '/v1/auth/verify',
    'login': '/v1/auth/login',
    'telegramStart': '/v1/auth/telegram/start',
    'telegramPoll': '/v1/auth/telegram/poll',
    'subscriptionLogin': '/v1/auth/subscription',
    'refresh': '/v1/auth/refresh',
    'logout': '/v1/auth/logout',
    'sessions': '/v1/auth/sessions',
    'sessionDelete': '/v1/auth/sessions/{id}',
    'dashboard': '/v1/me/dashboard',
    'me': '/v1/me',
    'password': '/v1/me/password',
    'deleteRequest': '/v1/me/delete-request',
    'webLink': '/v1/me/web-link',
    'quote': '/v1/orders/quote',
    'orders': '/v1/orders',
    'order': '/v1/orders/{id}',
    'receipt': '/v1/orders/{id}/receipt',
    'cancel': '/v1/orders/{id}/cancel',
    'wallet': '/v1/wallet',
    'topup': '/v1/wallet/topup',
    'tickets': '/v1/tickets',
    'ticket': '/v1/tickets/{id}',
    'ticketMessage': '/v1/tickets/{id}/messages',
    'referral': '/v1/referral',
  };

  /// The path for [name], with `{id}` filled in. Unknown names are a programming error.
  String path(String name, {String? id}) {
    final p = overrides[name] ?? defaults[name] ?? (throw ArgumentError('unknown shop endpoint: $name'));
    return id == null ? p : p.replaceAll('{id}', Uri.encodeComponent(id));
  }
}

/// Developer-only way to open the shop against a local fake server (never in a release build):
///   flutter run --dart-define=SHOP_DEV_BASE_URL=http://127.0.0.1:8099   (server: dart run test/support/fake_shop_main.dart)
/// A release build ignores the value, so there is no hidden address in what is shipped.
const _devBase = String.fromEnvironment('SHOP_DEV_BASE_URL');

/// True only in a debug/profile build started with SHOP_DEV_BASE_URL.
bool get shopDevOpen => !kReleaseMode && _devBase.isNotEmpty;

/// The API addresses: the brand's list, or the developer address in a debug build.
List<String> get shopBaseUrls => shopDevOpen ? const [_devBase] : BrandConfig.shopApiBaseUrls;

/// Web domains the in-app WebView may open (brand list; the developer host is added in a debug build).
List<String> get shopWebDomains => [...BrandConfig.shopWebDomains, if (shopDevOpen) ?Uri.tryParse(_devBase)?.host];

/// Header names carrying the device ids (docs/shop-api-contract.md section 0).
const shopInstallHeader = 'X-Install-Id';
const shopHwidHeader = 'X-Hwid';

/// May the in-app browser open [u]? Only https (or the developer's own http host in a debug build) and only the brand's
/// web domains or their subdomains. Anything else is blocked (external links go to the system browser instead).
bool shopWebAllowed(Uri u, List<String> domains) {
  final host = u.host.toLowerCase();
  if (host.isEmpty) return false;
  final okScheme = u.scheme == 'https' || (shopDevOpen && u.scheme == 'http');
  if (!okScheme) return false;
  return domains.any((d) {
    final x = d.toLowerCase();
    return host == x || host.endsWith('.$x');
  });
}
