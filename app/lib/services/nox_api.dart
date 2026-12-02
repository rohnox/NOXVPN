import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/brand/brand_config.g.dart';
import '../core/profiles/vpn_file.dart';
import '../core/security/secret_store.dart';
import '../core/servers/servers_controller.dart';
import '../core/settings/providers.dart';

const noxApiBaseUrlKey = 'nox.apiBaseUrl';
const _noxJwtKey = 'nox.jwt';

/// Structured error returned by [NoxApi].
class NoxApiException implements Exception {
  const NoxApiException(this.message, {this.statusCode = 0, this.code = 'network'});

  final String message;
  final int statusCode;
  final String code;

  @override
  String toString() => 'NoxApiException($code, $statusCode): $message';
}

/// Authenticated user profile returned by `/api/v1/auth/login` and `/api/v1/auth/me`.
class NoxUser {
  const NoxUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.username,
    required this.role,
    required this.walletBalance,
    required this.isBlocked,
    required this.miniStoreToken,
    required this.referralCode,
  });

  factory NoxUser.fromJson(Map<String, dynamic> j) => NoxUser(
    uid: '${j['uid'] ?? ''}',
    email: '${j['email'] ?? ''}',
    displayName: '${j['displayName'] ?? ''}',
    username: '${j['username'] ?? ''}',
    role: '${j['role'] ?? 'user'}',
    walletBalance: (j['walletBalance'] as num?)?.toInt() ?? 0,
    isBlocked: j['isBlocked'] == true,
    miniStoreToken: '${j['miniStoreToken'] ?? ''}',
    referralCode: '${j['referralCode'] ?? ''}',
  );

  final String uid;
  final String email;
  final String displayName;
  final String username;
  final String role;
  final int walletBalance;
  final bool isBlocked;
  final String miniStoreToken;
  final String referralCode;
}

/// Subscription record returned by `/api/v1/subscriptions`.
class NoxSubscription {
  const NoxSubscription({
    required this.id,
    required this.planName,
    required this.status,
    required this.deliveryType,
    required this.configFileName,
    required this.configFileContent,
    required this.isTrial,
    required this.trafficLimitGb,
    required this.usedTrafficGb,
    required this.expiresAt,
    required this.subscriptionUrl,
  });

  factory NoxSubscription.fromJson(Map<String, dynamic> j) => NoxSubscription(
    id: '${j['id'] ?? ''}',
    planName: '${j['planName'] ?? ''}',
    status: '${j['status'] ?? ''}',
    deliveryType: '${j['deliveryType'] ?? 'subscription'}',
    configFileName: '${j['configFileName'] ?? ''}',
    configFileContent: '${j['configFileContent'] ?? ''}',
    isTrial: j['isTrial'] == true,
    trafficLimitGb: (j['trafficLimitGb'] as num?)?.toDouble() ?? 0,
    usedTrafficGb: (j['usedTrafficGb'] as num?)?.toDouble() ?? 0,
    expiresAt: (j['expiresAt'] as num?)?.toInt() ?? 0,
    subscriptionUrl: '${j['subscriptionUrl'] ?? ''}',
  );

  final String id;
  final String planName;
  final String status;
  final String deliveryType;
  final String configFileName;
  final String configFileContent;
  final bool isTrial;
  final double trafficLimitGb;
  final double usedTrafficGb;
  final int expiresAt;
  final String subscriptionUrl;

  bool get isActive => status.toLowerCase() == 'active';
}

class NoxAuthResult {
  const NoxAuthResult({required this.token, required this.user});

  final String token;
  final NoxUser user;
}

class NoxHttpResponse {
  const NoxHttpResponse(this.statusCode, this.body);

  final int statusCode;
  final String body;
}

/// Pluggable HTTP transport for [NoxApi] (mocked in unit tests).
abstract interface class NoxHttpTransport {
  Future<NoxHttpResponse> send(String method, Uri uri, {Map<String, String> headers, String? body});
}

class IoNoxHttpTransport implements NoxHttpTransport {
  IoNoxHttpTransport({this.timeout = const Duration(seconds: 15)});

  final Duration timeout;

  @override
  Future<NoxHttpResponse> send(String method, Uri uri, {Map<String, String> headers = const {}, String? body}) async {
    final client = HttpClient()
      ..connectionTimeout = timeout
      ..userAgent = '${BrandConfig.userAgentToken}-client';
    try {
      final req = await client.openUrl(method, uri).timeout(timeout);
      headers.forEach(req.headers.set);
      if (body != null) {
        final bytes = utf8.encode(body);
        req.contentLength = bytes.length;
        req.add(bytes);
      }
      final res = await req.close().timeout(timeout);
      final text = await res.transform(utf8.decoder).join().timeout(timeout);
      return NoxHttpResponse(res.statusCode, text);
    } on SocketException catch (e) {
      throw NoxApiException(e.message, code: 'network');
    } on TimeoutException {
      throw const NoxApiException('Request timed out', code: 'timeout');
    } finally {
      client.close(force: true);
    }
  }
}

/// Validates an API base URL entered in developer settings. Returns null when valid (or empty to reset).
String? validateNoxApiBaseUrl(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.contains(' ')) return 'spaces';
  final uri = Uri.tryParse(trimmed);
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) return 'scheme';
  if (uri.host.isEmpty) return 'host';
  return null;
}

/// Clean client for the NOX Go Fiber backend (`/api/v1/*`) and embedded Mini-Store (`/mini-store`).
class NoxApi {
  NoxApi({required String baseUrl, required SecretStore secrets, NoxHttpTransport? transport})
    : _baseUrl = _normalizeBase(baseUrl),
      _secrets = secrets,
      _transport = transport ?? IoNoxHttpTransport();

  final String _baseUrl;
  final SecretStore _secrets;
  final NoxHttpTransport _transport;

  String get baseUrl => _baseUrl;
  bool get configured => _baseUrl.isNotEmpty;

  static String _normalizeBase(String raw) {
    var v = raw.trim();
    while (v.endsWith('/')) {
      v = v.substring(0, v.length - 1);
    }
    return v;
  }

  /// Authenticates with email, username, or Telegram ID and persists the JWT in secure storage.
  Future<NoxAuthResult> login({required String identifier, required String password}) async {
    final data = await _requestJson(
      'POST',
      '/api/v1/auth/login',
      body: {'identifier': identifier.trim(), 'password': password},
      auth: false,
    );
    final token = '${data['token'] ?? ''}'.trim();
    final rawUser = data['user'];
    if (token.isEmpty || rawUser is! Map<String, dynamic>) {
      throw const NoxApiException('Invalid login response', code: 'bad_answer');
    }
    await _secrets.write(_noxJwtKey, token);
    return NoxAuthResult(token: token, user: NoxUser.fromJson(rawUser));
  }

  /// Fetches the authenticated user's current profile from `/api/v1/auth/me`.
  Future<NoxUser> me() async {
    final data = await _requestJson('GET', '/api/v1/auth/me');
    final rawUser = data['user'];
    if (rawUser is! Map<String, dynamic>) {
      throw const NoxApiException('Invalid profile response', code: 'bad_answer');
    }
    return NoxUser.fromJson(rawUser);
  }

  /// Fetches all subscriptions belonging to the authenticated user from `/api/v1/subscriptions`.
  Future<List<NoxSubscription>> listSubscriptions() async {
    final data = await _requestJson('GET', '/api/v1/subscriptions');
    final raw = data['subscriptions'];
    if (raw is! List) return const [];
    return [for (final item in raw.whereType<Map<String, dynamic>>()) NoxSubscription.fromJson(item)];
  }

  Future<String?> readToken() => _secrets.read(_noxJwtKey);

  Future<void> logout() => _secrets.delete(_noxJwtKey);

  /// Builds the embedded Mini-Store URL with automatic user token handoff (`/mini-store?token=...`).
  Uri? miniStoreUri({String? miniStoreToken}) {
    if (!configured) return null;
    final base = Uri.tryParse(_baseUrl);
    if (base == null || base.host.isEmpty) return null;
    final tok = (miniStoreToken ?? '').trim();
    return base.replace(
      path: '/mini-store',
      queryParameters: tok.isEmpty ? const {'mini': '1'} : {'token': tok, 'mini': '1'},
    );
  }

  /// Security check for the embedded store WebView: permits only the configured host (and its subdomains).
  static bool isAllowedStoreUri(Uri uri, String baseUrl) {
    final base = Uri.tryParse(_normalizeBase(baseUrl));
    if (base == null || base.host.isEmpty) return false;
    final host = uri.host.toLowerCase();
    final target = base.host.toLowerCase();
    if (host.isEmpty) return false;
    final isLocalDev = base.scheme == 'http' && _isPrivateHost(target);
    final allowedScheme = uri.scheme == 'https' || (isLocalDev && uri.scheme == 'http');
    if (!allowedScheme) return false;
    return host == target || host.endsWith('.$target');
  }

  static bool _isPrivateHost(String host) =>
      host == 'localhost' ||
      host == '127.0.0.1' ||
      host == '10.0.2.2' ||
      host.startsWith('192.168.') ||
      host.startsWith('10.');

  Future<Map<String, dynamic>> _requestJson(
    String method,
    String path, {
    Map<String, Object?>? body,
    bool auth = true,
  }) async {
    if (!configured) {
      throw const NoxApiException('NOX API base URL is not configured', code: 'not_configured');
    }
    final headers = <String, String>{'Accept': 'application/json'};
    if (auth) {
      final token = await readToken();
      if (token == null || token.isEmpty) {
        throw const NoxApiException('Not authenticated', statusCode: 401, code: 'unauthorized');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    String? encoded;
    if (body != null) {
      headers['Content-Type'] = 'application/json; charset=utf-8';
      encoded = jsonEncode(body);
    }
    final uri = Uri.parse('$_baseUrl$path');
    final res = await _transport.send(method, uri, headers: headers, body: encoded);
    Map<String, dynamic> decoded;
    try {
      final parsed = jsonDecode(res.body);
      if (parsed is! Map<String, dynamic>) throw const FormatException('not object');
      decoded = parsed;
    } on Object {
      throw NoxApiException('Unexpected server response', statusCode: res.statusCode, code: 'bad_answer');
    }
    if (res.statusCode == 401) {
      if (auth) await logout();
      throw NoxApiException(
        '${decoded['error'] ?? 'Session expired'}',
        statusCode: res.statusCode,
        code: 'unauthorized',
      );
    }
    if (res.statusCode < 200 || res.statusCode >= 300 || decoded['ok'] == false) {
      throw NoxApiException(
        '${decoded['error'] ?? 'Request failed (${res.statusCode})'}',
        statusCode: res.statusCode,
        code: 'server_error',
      );
    }
    return decoded;
  }
}

/// Controls the active NOX Go API base URL (developer setting override -> brand.yaml `api_base_url`).
class NoxApiBaseUrlController extends Notifier<String> {
  @override
  String build() {
    final override = ref.read(settingsRepositoryProvider).get(noxApiBaseUrlKey)?.trim() ?? '';
    return override.isNotEmpty ? override : BrandConfig.apiBaseUrl;
  }

  Future<void> setUrl(String raw) async {
    final trimmed = raw.trim();
    final err = validateNoxApiBaseUrl(trimmed);
    if (err != null) throw ArgumentError('invalid_url:$err');
    await ref.read(settingsRepositoryProvider).set(noxApiBaseUrlKey, trimmed);
    state = trimmed.isNotEmpty ? trimmed : BrandConfig.apiBaseUrl;
  }

  Future<void> reset() => setUrl('');
}

final noxApiBaseUrlProvider = NotifierProvider<NoxApiBaseUrlController, String>(NoxApiBaseUrlController.new);

final noxApiProvider = Provider<NoxApi>(
  (ref) => NoxApi(baseUrl: ref.watch(noxApiBaseUrlProvider), secrets: ref.watch(secretStoreProvider)),
);

/// Current NOX account session state for the embedded store & subscription sync.
class NoxSessionState {
  const NoxSessionState({
    this.initialized = false,
    this.busy = false,
    this.user,
    this.subscriptions = const [],
    this.error,
    this.syncedCount = 0,
  });

  final bool initialized;
  final bool busy;
  final NoxUser? user;
  final List<NoxSubscription> subscriptions;
  final String? error;
  final int syncedCount;

  bool get authenticated => user != null;

  NoxSessionState copyWith({
    bool? initialized,
    bool? busy,
    NoxUser? user,
    bool clearUser = false,
    List<NoxSubscription>? subscriptions,
    String? error,
    bool clearError = false,
    int? syncedCount,
  }) => NoxSessionState(
    initialized: initialized ?? this.initialized,
    busy: busy ?? this.busy,
    user: clearUser ? null : (user ?? this.user),
    subscriptions: subscriptions ?? this.subscriptions,
    error: clearError ? null : (error ?? this.error),
    syncedCount: syncedCount ?? this.syncedCount,
  );
}

class NoxSessionController extends Notifier<NoxSessionState> {
  @override
  NoxSessionState build() => const NoxSessionState();

  NoxApi get _api => ref.read(noxApiProvider);

  /// Restores an existing JWT session (if saved) on screen open.
  Future<void> restore() async {
    if (state.initialized || !_api.configured) {
      state = state.copyWith(initialized: true);
      return;
    }
    final token = await _api.readToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(initialized: true, clearUser: true);
      return;
    }
    state = state.copyWith(busy: true, clearError: true);
    try {
      final user = await _api.me();
      final subs = await _api.listSubscriptions();
      state = state.copyWith(initialized: true, busy: false, user: user, subscriptions: subs);
    } on NoxApiException catch (e) {
      state = state.copyWith(
        initialized: true,
        busy: false,
        clearUser: e.statusCode == 401,
        error: e.statusCode == 401 ? null : e.message,
      );
    }
  }

  /// Signs in against `/api/v1/auth/login` and automatically syncs active subscriptions.
  Future<bool> login({required String identifier, required String password}) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final res = await _api.login(identifier: identifier, password: password);
      final subs = await _api.listSubscriptions();
      state = state.copyWith(initialized: true, busy: false, user: res.user, subscriptions: subs);
      await syncSubscriptions();
      return true;
    } on NoxApiException catch (e) {
      state = state.copyWith(initialized: true, busy: false, error: e.message);
      return false;
    }
  }

  /// Pulls fresh user profile + subscriptions and imports active URLs/files into [ServersController].
  Future<int> syncSubscriptions() async {
    if (!state.authenticated) return 0;
    state = state.copyWith(busy: true, clearError: true);
    try {
      final user = await _api.me();
      final subs = await _api.listSubscriptions();
      final servers = ref.read(serversProvider.notifier);
      var synced = 0;
      for (final sub in subs.where((s) => s.isActive)) {
        final url = sub.subscriptionUrl.trim();
        if (url.startsWith('http://') || url.startsWith('https://')) {
          try {
            await servers.addSubscription(url);
            synced++;
          } on Object {
            // Keep syncing remaining subscriptions even if one link fails temporarily.
          }
          continue;
        }
        if (sub.deliveryType == 'file' && sub.configFileContent.trim().isNotEmpty) {
          try {
            final parsed = VpnFile.parse(
              sub.configFileContent,
              fileName: sub.configFileName.isNotEmpty ? sub.configFileName : sub.planName,
            );
            await servers.addProfile(parsed.toSpec());
            synced++;
          } on Object {
            // Skip malformed file payloads safely.
          }
        }
      }
      state = state.copyWith(busy: false, user: user, subscriptions: subs, syncedCount: synced);
      return synced;
    } on NoxApiException catch (e) {
      state = state.copyWith(busy: false, error: e.message, clearUser: e.statusCode == 401);
      return 0;
    }
  }

  Future<void> logout() async {
    await _api.logout();
    state = const NoxSessionState(initialized: true);
  }
}

final noxSessionProvider = NotifierProvider<NoxSessionController, NoxSessionState>(NoxSessionController.new);
