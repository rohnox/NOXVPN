import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show Random;

import '../brand/brand_config.g.dart';
import '../device/device_identity.dart';
import 'shop_config.dart';
import 'shop_models.dart';
import 'shop_session.dart';

/// A stable error from the account shop. The UI turns [code] into localized text (features/shop/shop_texts.dart);
/// nothing here carries a phone number, a token or a subscription link.
class ShopException implements Exception {
  const ShopException(this.code, {this.status = 0, this.retryAfter});

  /// network, bad_answer, not_configured, session_revoked, or a server code (docs/shop-api-contract.md section 9).
  final String code;
  final int status;

  /// Seconds the server asked us to wait (429).
  final int? retryAfter;

  @override
  String toString() => 'ShopException($code)';
}

class ShopResponse {
  const ShopResponse(this.status, this.body, [this.headers = const {}]);

  final int status;
  final List<int> body;

  /// Lower-case header names.
  final Map<String, String> headers;
}

/// HTTP for the shop. A separate interface so tests answer without a network.
abstract interface class ShopTransport {
  Future<ShopResponse> send(String method, Uri url, {Map<String, String> headers, List<int>? body});
}

class HttpShopTransport implements ShopTransport {
  HttpShopTransport({this.timeout = const Duration(seconds: 20)});

  final Duration timeout;

  @override
  Future<ShopResponse> send(String method, Uri url, {Map<String, String> headers = const {}, List<int>? body}) async {
    final client = HttpClient()
      ..connectionTimeout = timeout
      ..userAgent = '${BrandConfig.userAgentToken}-shop'
      ..findProxy = (_) => 'DIRECT';
    try {
      final req = await client.openUrl(method, url).timeout(timeout);
      headers.forEach(req.headers.set);
      if (body != null) {
        req.contentLength = body.length;
        req.add(body);
      }
      final res = await req.close().timeout(timeout);
      final bytes = await res.fold<List<int>>(<int>[], (a, b) => a..addAll(b)).timeout(timeout * 2);
      final h = <String, String>{};
      res.headers.forEach((n, v) => h[n.toLowerCase()] = v.join(', '));
      return ShopResponse(res.statusCode, bytes, h);
    } finally {
      client.close(force: true);
    }
  }
}

/// How the request is authorised.
enum _Auth { none, session, bearer }

/// The client of the account shop. It tries each base address in turn, retries once through the tunnel when it is up,
/// refreshes the access token by itself (once, even when several requests fail together) and never logs anything.
class ShopApi {
  ShopApi({
    required List<String> baseUrls,
    required this.identity,
    required this.session,
    this._endpoints = const ShopEndpoints(),
    ShopTransport? transport,
    String Function()? language,
    bool Function()? tunnelUp,
    DateTime Function()? clock,
    this._tunnelRetryDelay = const Duration(milliseconds: 500),
  }) : _bases = [for (final u in baseUrls) u.endsWith('/') ? u.substring(0, u.length - 1) : u],
       _transport = transport ?? HttpShopTransport(),
       _language = language ?? (() => 'en'),
       _tunnelUp = tunnelUp ?? (() => false),
       _now = clock ?? DateTime.now;

  final List<String> _bases;
  final ShopEndpoints _endpoints;
  final DeviceIdentity identity;
  final ShopSessionStore session;
  final ShopTransport _transport;
  final String Function() _language;
  final bool Function() _tunnelUp;
  final DateTime Function() _now;
  final Duration _tunnelRetryDelay;
  int _preferred = 0;
  Future<bool>? _refreshing;

  bool get configured => _bases.isNotEmpty;

  /// A new idempotency key (uuid v4 text) for one purchase attempt.
  static String newIdempotencyKey() => _uuid4();

  // ───────────────────────── request core ─────────────────────────

  Future<Map<String, dynamic>> _call(
    String method,
    String endpoint, {
    String? id,
    Object? json,
    List<int>? raw,
    String? rawType,
    _Auth auth = _Auth.session,
    String? bearer,
    String? idempotencyKey,
    bool sendHwid = false,
  }) async {
    if (!configured) throw const ShopException('not_configured');
    final path = _endpoints.path(endpoint, id: id);
    var attempt = 0;
    while (true) {
      final headers = <String, String>{
        'Accept': 'application/json',
        'Accept-Language': _language(),
        shopInstallHeader: await identity.installId(),
        if (sendHwid) shopHwidHeader: await identity.hwid(),
        'Idempotency-Key': ?idempotencyKey,
      };
      var proactive = false;
      if (auth == _Auth.session) {
        final s = await session.read();
        if (s == null) throw const ShopException('unauthorized', status: 401);
        // refresh a little before the token ends (not after the server already said no)
        if (_now().isAfter(s.expiresAt.subtract(const Duration(seconds: 30)))) {
          if (await _refreshOnce()) {
            proactive = true;
          } else {
            throw const ShopException('session_revoked', status: 401);
          }
        }
        headers['Authorization'] = 'Bearer ${(await session.read())!.accessToken}';
      } else if (auth == _Auth.bearer && bearer != null) {
        headers['Authorization'] = 'Bearer $bearer';
      }
      List<int>? body;
      if (json != null) {
        headers['Content-Type'] = 'application/json; charset=utf-8';
        body = utf8.encode(jsonEncode(json));
      } else if (raw != null) {
        headers['Content-Type'] = rawType ?? 'application/octet-stream';
        body = raw;
      }
      final res = await _send(method, path, headers, body);
      final decoded = _decode(res);
      if (res.status < 400) return decoded;
      final err = _m(decoded['error']);
      final code = (err['code'] as String?) ?? 'http_${res.status}';
      if (code == 'unauthorized' && auth == _Auth.session && attempt == 0 && !proactive) {
        attempt++;
        if (await _refreshOnce()) continue;
        throw const ShopException('session_revoked', status: 401);
      }
      final ra = int.tryParse(res.headers['retry-after'] ?? '');
      throw ShopException(code, status: res.status, retryAfter: ra);
    }
  }

  static Map<String, dynamic> _m(Object? v) => v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

  Map<String, dynamic> _decode(ShopResponse res) {
    if (res.body.isEmpty) {
      if (res.status >= 400) return {};
      return {};
    }
    try {
      final d = jsonDecode(utf8.decode(res.body));
      if (d is Map) return Map<String, dynamic>.from(d);
    } on FormatException {
      // fall through
    }
    if (res.status >= 400) return {};
    throw const ShopException('bad_answer');
  }

  /// Tries every base address; if all fail and the tunnel is up, once more after a short pause.
  Future<ShopResponse> _send(String method, String path, Map<String, String> headers, List<int>? body) async {
    for (var round = 0; round < 2; round++) {
      for (var n = 0; n < _bases.length; n++) {
        final i = (_preferred + n) % _bases.length;
        try {
          final r = await _transport.send(method, Uri.parse('${_bases[i]}$path'), headers: headers, body: body);
          // a relay that cannot reach the server answers 502/504 (or a non-JSON 503): try the next address
          if (r.status == 502 || r.status == 504 || (r.status == 503 && !_isJson(r.body))) continue;
          _preferred = i;
          return r;
        } on Object catch (e) {
          if (e is! IOException && e is! TimeoutException && e is! HandshakeException) rethrow;
        }
      }
      if (round == 0 && _tunnelUp()) {
        await Future<void>.delayed(_tunnelRetryDelay);
        continue;
      }
      break;
    }
    throw const ShopException('network');
  }

  static bool _isJson(List<int> b) => b.isNotEmpty && (b.first == 0x7B || b.first == 0x5B);

  /// One refresh at a time: requests that fail together wait for the same answer.
  Future<bool> _refreshOnce() => _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<bool> _doRefresh() async {
    final s = await session.read();
    if (s == null) return false;
    try {
      final r = await _call(
        'POST',
        'refresh',
        json: {'refresh_token': s.refreshToken},
        auth: _Auth.none,
        sendHwid: true,
      );
      final a = AuthResult.fromJson(r);
      if (!a.valid) {
        await session.clear();
        return false;
      }
      await session.save(
        AuthResult(
          accessToken: a.accessToken,
          refreshToken: a.refreshToken,
          expiresIn: a.expiresIn,
          limited: a.limited || s.limited,
          customer: a.customer.id.isEmpty ? s.customer : a.customer,
        ),
      );
      return true;
    } on ShopException catch (e) {
      if (e.code == 'network') return false; // keep the session: the network may just be down
      await session.clear();
      return false;
    }
  }

  // ───────────────────────── public ─────────────────────────

  Future<ShopCapabilities> capabilities() async =>
      ShopCapabilities.fromJson(await _call('GET', 'capabilities', auth: _Auth.none));

  Future<List<ShopPlan>> plans() async {
    final j = await _call('GET', 'plans', auth: _Auth.none);
    return [for (final p in (j['plans'] as List? ?? const [])) ShopPlan.fromJson(_m(p))];
  }

  // ───────────────────────── login ─────────────────────────

  Future<CodeRequested> requestCode(String phone) async =>
      CodeRequested.fromJson(await _call('POST', 'codeRequest', json: {'phone': phone}, auth: _Auth.none));

  Future<AuthResult> verifyCode(String phone, String code) async =>
      _login(await _call('POST', 'codeVerify', json: {'phone': phone, 'code': code}, auth: _Auth.none, sendHwid: true));

  /// Email + password login. The password is only ever in this request body: it is not stored, not logged and not part of
  /// any error text.
  Future<AuthResult> loginPassword(String email, String password) async => _login(
    await _call('POST', 'login', json: {'email': email.trim(), 'password': password}, auth: _Auth.none, sendHwid: true),
  );

  Future<TelegramStart> telegramStart() async =>
      TelegramStart.fromJson(await _call('POST', 'telegramStart', json: const {}, auth: _Auth.none));

  /// null = still waiting.
  Future<AuthResult?> telegramPoll(String state) async {
    final j = await _call('POST', 'telegramPoll', json: {'state': state}, auth: _Auth.none, sendHwid: true);
    if (j['pending'] == true) return null;
    return _login(j);
  }

  /// The "I have a subscription" shortcut: [token] is the last path segment of a subscription link already in the app.
  Future<AuthResult> loginWithSubscription(String token) async =>
      _login(await _call('POST', 'subscriptionLogin', json: {'token': token}, auth: _Auth.none, sendHwid: true));

  Future<AuthResult> _login(Map<String, dynamic> j) async {
    final a = AuthResult.fromJson(j);
    if (!a.valid) throw const ShopException('bad_answer');
    await session.save(a);
    return a;
  }

  /// The tokens are always forgotten, even when the server cannot be reached.
  Future<void> logout() async {
    try {
      if (await session.read() != null) await _call('POST', 'logout', json: const {});
    } on ShopException {
      // best effort
    } finally {
      await session.clear();
    }
  }

  Future<List<ShopSession>> sessions() async {
    final j = await _call('GET', 'sessions');
    return [for (final s in (j['sessions'] as List? ?? const [])) ShopSession.fromJson(_m(s))];
  }

  Future<void> endSession(String id) => _call('DELETE', 'sessionDelete', id: id);

  // ───────────────────────── account ─────────────────────────

  Future<ShopDashboard> dashboard() async => ShopDashboard.fromJson(await _call('GET', 'dashboard'));

  Future<ShopProfile> profile() async => ShopProfile.fromJson(await _call('GET', 'me'));

  Future<ShopProfile> updateProfile({required String name, required String email}) async =>
      ShopProfile.fromJson(await _call('PATCH', 'me', json: {'name': name, 'email': email}));

  Future<void> changePassword({String? current, required String next}) =>
      _call('POST', 'password', json: {'current': ?current, 'new': next});

  Future<void> requestDeletion() => _call('POST', 'deleteRequest', json: const {});

  Future<WebLink> webLink(String path) async => WebLink.fromJson(await _call('POST', 'webLink', json: {'path': path}));

  // ───────────────────────── buying ─────────────────────────

  Future<Quote> quote({required String planId, required String kind, String? subscriptionId, String? coupon}) async =>
      Quote.fromJson(
        await _call(
          'POST',
          'quote',
          json: {
            'plan_id': planId,
            'kind': kind,
            'subscription_id': ?subscriptionId,
            if (coupon != null && coupon.isNotEmpty) 'coupon': coupon,
          },
        ),
      );

  /// [guest] (contact type + contact) only without a session. [idempotencyKey]: the same key = the same order.
  Future<ShopOrder> createOrder({
    required String planId,
    required String kind,
    required String method,
    required String returnUrl,
    required String idempotencyKey,
    String? subscriptionId,
    String? coupon,
    ({String type, String contact})? guest,
  }) async {
    final hasSession = await session.read() != null;
    return ShopOrder.fromJson(
      await _call(
        'POST',
        'orders',
        auth: hasSession ? _Auth.session : _Auth.none,
        idempotencyKey: idempotencyKey,
        sendHwid: !hasSession,
        json: {
          'plan_id': planId,
          'kind': kind,
          'method': method,
          'return_url': returnUrl,
          'subscription_id': ?subscriptionId,
          if (coupon != null && coupon.isNotEmpty) 'coupon': coupon,
          if (!hasSession && guest != null) 'guest': {'contact_type': guest.type, 'contact': guest.contact},
        },
      ),
    );
  }

  Future<List<ShopOrder>> orders() async {
    final j = await _call('GET', 'orders');
    return [for (final o in (j['orders'] as List? ?? const [])) ShopOrder.fromJson(_m(o))];
  }

  /// [guestToken]: the order-scoped token of a new customer who has no session yet.
  Future<ShopOrder> order(String id, {String? guestToken}) async => ShopOrder.fromJson(
    await _call('GET', 'order', id: id, auth: guestToken != null ? _Auth.bearer : _Auth.session, bearer: guestToken),
  );

  Future<ShopOrder> uploadReceipt(String id, List<int> image, {String? guestToken}) async => ShopOrder.fromJson(
    await _call(
      'POST',
      'receipt',
      id: id,
      raw: image,
      rawType: 'image/jpeg',
      auth: guestToken != null ? _Auth.bearer : _Auth.session,
      bearer: guestToken,
    ),
  );

  Future<ShopOrder> cancelOrder(String id, {String? guestToken}) async => ShopOrder.fromJson(
    await _call(
      'POST',
      'cancel',
      id: id,
      json: const {},
      auth: guestToken != null ? _Auth.bearer : _Auth.session,
      bearer: guestToken,
    ),
  );

  // ───────────────────────── wallet, tickets, referral ─────────────────────────

  Future<WalletInfo> wallet() async => WalletInfo.fromJson(await _call('GET', 'wallet'));

  Future<ShopOrder> topUp({
    required int amount,
    required String method,
    required String returnUrl,
    required String idempotencyKey,
  }) async => ShopOrder.fromJson(
    await _call(
      'POST',
      'topup',
      idempotencyKey: idempotencyKey,
      json: {'amount': amount, 'method': method, 'return_url': returnUrl},
    ),
  );

  Future<List<TicketSummary>> tickets() async {
    final j = await _call('GET', 'tickets');
    return [for (final t in (j['tickets'] as List? ?? const [])) TicketSummary.fromJson(_m(t))];
  }

  Future<Ticket> ticket(String id) async => Ticket.fromJson(await _call('GET', 'ticket', id: id));

  Future<Ticket> newTicket({required String subject, required String message}) async =>
      Ticket.fromJson(await _call('POST', 'tickets', json: {'subject': subject, 'message': message}));

  Future<Ticket> reply(String id, String text) async =>
      Ticket.fromJson(await _call('POST', 'ticketMessage', id: id, json: {'text': text}));

  Future<ReferralInfo> referral() async => ReferralInfo.fromJson(await _call('GET', 'referral'));
}

String _uuid4() {
  final r = Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0F) | 0x40;
  b[8] = (b[8] & 0x3F) | 0x80;
  String h(int i) => b[i].toRadixString(16).padLeft(2, '0');
  return '${h(0)}${h(1)}${h(2)}${h(3)}-${h(4)}${h(5)}-${h(6)}${h(7)}-${h(8)}${h(9)}-'
      '${h(10)}${h(11)}${h(12)}${h(13)}${h(14)}${h(15)}';
}
