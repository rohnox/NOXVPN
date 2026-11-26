// A fake website API that follows docs/shop-api-contract.md. It is used by the tests (as a ShopTransport, in process) and,
// for hand-testing a debug build, over a loopback port:  dart run test/support/fake_shop_main.dart
//
// It is NOT the real website: nothing here proves anything about the real API.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:vpn_app/core/shop/shop_api.dart';

class FakeShopServer implements ShopTransport {
  FakeShopServer({this.now = 1800000000});

  /// "Now" in unix seconds (tests move it).
  int now;

  // ── switches the tests flip ──
  bool shopEnabled = true;
  String shopMessage = '';

  /// Email + password is the default login; tests turn the others on ('phone_code', 'telegram') when they need them.
  List<String> loginMethods = ['password', 'subscription'];

  /// The website's "forgot password" page the capabilities advertise ('' = none).
  String forgotPasswordUrl = 'https://example.com/forgot-password';

  /// After this many wrong passwords the login answers 429 rate_limited (null = never).
  int? loginRateLimitAfter;
  int loginFailures = 0;
  List<String> paymentMethods = ['card', 'gateway', 'crypto', 'wallet'];
  List<String> modules = [
    'dashboard',
    'plans',
    'orders',
    'wallet',
    'tickets',
    'referral',
    'profile',
    'devices',
    'invoices',
    'blog',
  ];
  final List<Map<String, dynamic>> extraModules = [
    {
      'id': 'invoices',
      'title': {'fa': 'فاکتورها', 'en': 'Invoices'},
      'path': '/panel/invoices',
    },
  ];

  /// Hosts that fail: 'down' (connection error) or an HTTP status.
  final hosts = <String, Object>{};
  int failNetworkTimes = 0;

  /// Every request seen: "POST https://a/v1/orders".
  final requests = <String>[];
  final headersSeen = <Map<String, String>>[];
  final bodiesSeen = <String>[];

  // ── data ──
  final plans = <Map<String, dynamic>>[
    {
      'id': 'p_30',
      'title': '30 GB / 30 days',
      'traffic_gb': 30,
      'days': 30,
      'device_limit': 2,
      'price': 250000,
      'currency': 'IRT',
      'recommended': true,
      'note': '',
      'kinds': ['new', 'renew'],
      'group': 'g1',
    },
    {
      'id': 'p_100',
      'title': '100 GB / 90 days',
      'traffic_gb': 100,
      'days': 90,
      'device_limit': 3,
      'price': 650000,
      'currency': 'IRT',
      'recommended': false,
      'note': '',
      'kinds': ['new', 'renew', 'addon'],
      'group': 'g1',
    },
  ];

  /// phone -> the code the "SMS" carries.
  String smsCode = '12345';
  final users = <String, Map<String, dynamic>>{
    // email (or, for the phone-code login, the phone number) -> {id, name, phone, password}
    'sara@example.com': {'id': 'c_1', 'name': 'Sara', 'phone': '0912•••6789', 'password': 'secret-pass'},
  };
  final subscriptions = <Map<String, dynamic>>[
    {
      'id': 's_1',
      'title': 'Main',
      'url': 'https://sub.example.com/sub/tok111',
      'plan_id': 'p_30',
      'group': 'g1',
      'expires_at': 1802592000,
      'total_bytes': 32212254720,
      'used_bytes': 5368709120,
      'status': 'active',
      'renewable': true,
    },
  ];
  int walletBalance = 120000;
  final transactions = <Map<String, dynamic>>[
    {'id': 't_1', 'kind': 'topup', 'amount': 120000, 'note': '', 'created_at': 1799000000},
  ];
  final tickets = <String, Map<String, dynamic>>{};
  final orders = <String, Map<String, dynamic>>{};
  final _idem = <String, String>{};
  final receipts = <String, int>{};
  String cardNumber = '6037990000000000';
  String gatewayUrl = 'https://pay.example.com/start/abc';
  int telegramPollsBeforeOk = 1;
  int _telegramPolls = 0;
  int _seq = 0;
  int unread = 1;

  // ── tokens ──
  final _access = <String, DateTime>{}; // token -> unused (valid set)
  final _expiredAccess = <String>{};
  final _refresh = <String, String>{}; // refresh -> customer id
  final _sessions = <String, Map<String, dynamic>>{}; // refresh token -> session info
  final _guestTokens = <String, String>{}; // token -> order id
  bool refreshFails = false;
  int refreshCalls = 0;

  /// Makes every access token handed out so far stop working (the server answers 401 "unauthorized").
  void expireAccessTokens() => _expiredAccess.addAll(_access.keys);

  /// The refresh token stops working too (the session is gone).
  void revokeAll() {
    _refresh.clear();
    _expiredAccess.addAll(_access.keys);
  }

  String _id(String p) => '${p}_${++_seq}';

  // ─────────────────────── transport ───────────────────────

  @override
  Future<ShopResponse> send(String method, Uri url, {Map<String, String> headers = const {}, List<int>? body}) async {
    requests.add('$method $url');
    headersSeen.add({for (final e in headers.entries) e.key.toLowerCase(): e.value});
    bodiesSeen.add(
      body == null
          ? ''
          : (headers['Content-Type']?.startsWith('image') ?? false)
          ? '<${body.length} bytes>'
          : utf8.decode(body),
    );
    if (failNetworkTimes > 0) {
      failNetworkTimes--;
      throw const SocketException('down');
    }
    final h = hosts[url.host];
    if (h == 'down') throw const SocketException('down');
    if (h is int) return ShopResponse(h, utf8.encode('<html>bad gateway</html>'));
    final json = body != null && (headers['Content-Type']?.contains('json') ?? false)
        ? (jsonDecode(utf8.decode(body)) as Map<String, dynamic>)
        : <String, dynamic>{};
    try {
      return _route(method, url.path, headers, json, body);
    } on _Err catch (e) {
      return ShopResponse(
        e.status,
        utf8.encode(
          jsonEncode({
            'error': {'code': e.code, 'message': e.code},
          }),
        ),
        {if (e.retryAfter != null) 'retry-after': '${e.retryAfter}'},
      );
    }
  }

  ShopResponse _ok(Object body, [int status = 200]) => ShopResponse(status, utf8.encode(jsonEncode(body)));

  Map<String, dynamic> _customer(String id) {
    final u = users.values.firstWhere((u) => u['id'] == id, orElse: () => users.values.first);
    return {'id': u['id'], 'name': u['name'], 'phone': u['phone']};
  }

  Map<String, dynamic> _auth(String customerId, {bool limited = false, Map<String, String> headers = const {}}) {
    final a = 'acc-${_id('t')}';
    final r = 'ref-${_id('t')}';
    _access[a] = DateTime.fromMillisecondsSinceEpoch(now * 1000);
    _refresh[r] = customerId;
    _sessions[r] = {
      'id': _id('ses'),
      'device_model': headers['x-device-model'] ?? 'Test phone',
      'os': 'Android',
      'created_at': now,
      'last_seen_at': now,
      'limited': limited,
    };
    return {
      'access_token': a,
      'expires_in': 900,
      'refresh_token': r,
      'limited': limited,
      'customer': _customer(customerId),
    };
  }

  String? _customerOf(Map<String, String> headers) {
    final a = (headers['Authorization'] ?? '').replaceFirst('Bearer ', '');
    if (a.isEmpty || !_access.containsKey(a) || _expiredAccess.contains(a)) return null;
    return 'c_1';
  }

  String _need(Map<String, String> headers) => _customerOf(headers) ?? (throw const _Err(401, 'unauthorized'));

  bool _limitedSession(Map<String, String> headers) {
    final a = (headers['Authorization'] ?? '').replaceFirst('Bearer ', '');
    return _limitedAccess.contains(a);
  }

  final _limitedAccess = <String>{};

  void _full(Map<String, String> headers) {
    if (_limitedSession(headers)) throw const _Err(403, 'limited_session');
  }

  // ─────────────────────── routes ───────────────────────

  ShopResponse _route(String m, String p, Map<String, String> h, Map<String, dynamic> j, List<int>? raw) {
    if (!shopEnabled && p != '/v1/capabilities') throw const _Err(503, 'shop_disabled');
    // public
    if (m == 'GET' && p == '/v1/capabilities') {
      return _ok({
        'shop': {'enabled': shopEnabled, 'message': shopMessage},
        'modules': modules,
        'extra_modules': extraModules,
        'login_methods': loginMethods,
        'payment_methods': paymentMethods,
        'currency': {
          'code': 'IRT',
          'symbol': {'fa': 'تومان', 'en': 'Toman'},
          'decimals': 0,
        },
        'support': {'url': 'https://example.com/support', 'telegram': ''},
        'announcement': '',
        'forgot_password_url': forgotPasswordUrl,
      });
    }
    if (m == 'GET' && p == '/v1/plans') return _ok({'plans': plans});

    // login
    if (m == 'POST' && p == '/v1/auth/code') {
      final phone = j['phone'] as String? ?? '';
      if (!RegExp(r'^09\d{9}$').hasMatch(phone)) throw const _Err(422, 'validation_failed');
      return _ok({'sent': true, 'resend_in': 60, 'length': smsCode.length});
    }
    if (m == 'POST' && p == '/v1/auth/verify') {
      if (j['code'] != smsCode) throw const _Err(400, 'invalid_code');
      final phone = j['phone'] as String;
      users.putIfAbsent(
        phone,
        () => {
          'id': 'c_1',
          'name': 'Sara',
          'phone': '${phone.substring(0, 4)}•••${phone.substring(7)}',
          'password': '',
        },
      );
      return _ok(_login('c_1', h));
    }
    if (m == 'POST' && p == '/v1/auth/login') {
      final limit = loginRateLimitAfter;
      if (limit != null && loginFailures >= limit) throw const _Err(429, 'rate_limited', retryAfter: 30);
      final email = (j['email'] as String? ?? '').trim().toLowerCase();
      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) throw const _Err(422, 'validation_failed');
      final u = users[email];
      if (u == null || u['password'] != j['password'] || (u['password'] as String).isEmpty) {
        loginFailures++;
        throw const _Err(401, 'invalid_credentials');
      }
      loginFailures = 0;
      return _ok(_login(u['id'] as String, h));
    }
    if (m == 'POST' && p == '/v1/auth/telegram/start') {
      _telegramPolls = 0;
      return _ok({'url': 'https://t.me/example_bot?start=st1', 'state': 'st1'});
    }
    if (m == 'POST' && p == '/v1/auth/telegram/poll') {
      if (++_telegramPolls <= telegramPollsBeforeOk) return _ok({'pending': true});
      return _ok(_login('c_1', h));
    }
    if (m == 'POST' && p == '/v1/auth/subscription') {
      final known = subscriptions.any((s) => (s['url'] as String).endsWith('/${j['token']}'));
      if (!known) throw const _Err(401, 'invalid_credentials');
      final r = _login('c_1', h, limited: true);
      return _ok(r);
    }
    if (m == 'POST' && p == '/v1/auth/refresh') {
      refreshCalls++;
      final r = j['refresh_token'] as String?;
      if (refreshFails || r == null || !_refresh.containsKey(r)) throw const _Err(401, 'session_revoked');
      final c = _refresh.remove(r)!;
      final limited = (_sessions.remove(r)?['limited'] as bool?) ?? false;
      return _ok(_login(c, h, limited: limited));
    }
    if (m == 'POST' && p == '/v1/auth/logout') {
      _need(h);
      return _ok({'ok': true});
    }

    // order of a guest (new customer): the order-scoped token
    final om = RegExp(r'^/v1/orders/([^/]+)(/[a-z]+)?$').firstMatch(p);
    if (om != null && om.group(1) != 'quote') {
      final id = om.group(1)!;
      final tok = (h['Authorization'] ?? '').replaceFirst('Bearer ', '');
      if (_guestTokens[tok] == id) return _orderRoute(m, om.group(2), id, j, raw, guest: true);
    }

    // a new customer buys without a session (the order carries a guest contact)
    if (m == 'POST' && p == '/v1/orders' && j['guest'] != null && _customerOf(h) == null) {
      return _createOrder(h, j);
    }

    // everything below needs a session
    final who = _need(h);
    if (m == 'GET' && p == '/v1/auth/sessions') {
      return _ok({
        'sessions': [
          for (final e in _sessions.entries) {...e.value, 'current': false}..remove('limited'),
        ],
      });
    }
    if (m == 'DELETE' && p.startsWith('/v1/auth/sessions/')) {
      final id = p.split('/').last;
      final key = _sessions.entries.where((e) => e.value['id'] == id).map((e) => e.key).firstOrNull;
      if (key == null) throw const _Err(404, 'not_found');
      _sessions.remove(key);
      _refresh.remove(key);
      return _ok({'ok': true});
    }
    if (m == 'GET' && p == '/v1/me/dashboard') {
      return _ok({
        'customer': _customer(who),
        'wallet': {'balance': walletBalance, 'currency': 'IRT'},
        'subscriptions': subscriptions,
        'unread_tickets': unread,
        'announcement': '',
      });
    }
    if (m == 'GET' && p == '/v1/me') {
      final c = _customer(who);
      return _ok({...c, 'email': profileEmail, 'username': '', 'has_password': hasPassword, 'can_delete': true});
    }
    if (m == 'PATCH' && p == '/v1/me') {
      _full(h);
      users.values.first['name'] = j['name'];
      profileEmail = j['email'] as String? ?? '';
      final c = _customer(who);
      return _ok({...c, 'email': profileEmail, 'username': '', 'has_password': hasPassword, 'can_delete': true});
    }
    if (m == 'POST' && p == '/v1/me/password') {
      _full(h);
      if (hasPassword && j['current'] != users.values.first['password']) throw const _Err(401, 'invalid_credentials');
      if ((j['new'] as String? ?? '').length < 8) throw const _Err(422, 'validation_failed');
      users.values.first['password'] = j['new'];
      hasPassword = true;
      return _ok({'ok': true});
    }
    if (m == 'POST' && p == '/v1/me/delete-request') {
      _full(h);
      deletionRequested = true;
      return _ok({'ok': true});
    }
    if (m == 'POST' && p == '/v1/me/web-link') {
      return _ok({
        'url': 'https://example.com/auto-login?t=once-123&to=${Uri.encodeComponent(j['path'] as String? ?? '/')}',
        'expires_in': 60,
      });
    }
    if (m == 'POST' && p == '/v1/orders/quote') return _quote(j);
    if (m == 'POST' && p == '/v1/orders') return _createOrder(h, j);
    if (m == 'GET' && p == '/v1/orders') return _ok({'orders': orders.values.toList()});
    if (om != null) return _orderRoute(m, om.group(2), om.group(1)!, j, raw);

    if (m == 'GET' && p == '/v1/wallet') {
      return _ok({'balance': walletBalance, 'currency': 'IRT', 'transactions': transactions});
    }
    if (m == 'POST' && p == '/v1/wallet/topup') {
      _full(h);
      final key = h['Idempotency-Key'] ?? '';
      if (_idem.containsKey(key)) return _ok(orders[_idem[key]]!);
      final amount = j['amount'] as int? ?? 0;
      if (amount < 10000) throw const _Err(422, 'validation_failed');
      final o = _makeOrder(kind: 'topup', planId: '', planTitle: '', amount: amount, method: j['method'] as String);
      _idem[key] = o['id'] as String;
      return _ok(o, 201);
    }
    if (m == 'GET' && p == '/v1/tickets') {
      return _ok({
        'tickets': [
          for (final t in tickets.values)
            {
              'id': t['id'],
              'subject': t['subject'],
              'status': t['status'],
              'updated_at': now,
              'unread': t['unread'] ?? false,
            },
        ],
      });
    }
    if (m == 'POST' && p == '/v1/tickets') {
      if ((j['subject'] as String? ?? '').trim().isEmpty || (j['message'] as String? ?? '').trim().isEmpty) {
        throw const _Err(422, 'validation_failed');
      }
      final id = _id('k');
      tickets[id] = {
        'id': id,
        'subject': j['subject'],
        'status': 'open',
        'messages': [_msg('customer', j['message'] as String)],
      };
      return _ok(tickets[id]!, 201);
    }
    final tm = RegExp(r'^/v1/tickets/([^/]+)(/messages)?$').firstMatch(p);
    if (tm != null) {
      final t = tickets[tm.group(1)] ?? (throw const _Err(404, 'not_found'));
      if (m == 'GET' && tm.group(2) == null) {
        t['unread'] = false;
        return _ok(t);
      }
      if (m == 'POST' && tm.group(2) != null) {
        if (t['status'] == 'closed') throw const _Err(409, 'order_closed');
        (t['messages'] as List).add(_msg('customer', j['text'] as String));
        return _ok(t);
      }
    }
    if (m == 'GET' && p == '/v1/referral') {
      return _ok({
        'code': 'SARA10',
        'link': 'https://example.com/r/SARA10',
        'invited': 3,
        'reward_total': 50000,
        'currency': 'IRT',
        'text': 'Invite friends',
      });
    }
    throw const _Err(404, 'not_found');
  }

  String profileEmail = '';
  bool hasPassword = true;
  bool deletionRequested = false;

  Map<String, dynamic> _msg(String from, String text) => {
    'id': _id('m'),
    'from': from,
    'text': text,
    'created_at': now,
  };

  Map<String, dynamic> _login(String customerId, Map<String, String> h, {bool limited = false}) {
    final r = _auth(customerId, limited: limited, headers: h);
    if (limited) _limitedAccess.add(r['access_token'] as String);
    return r;
  }

  // ─────────────────────── orders ───────────────────────

  Map<String, dynamic>? _plan(Object? id) => plans.where((p) => p['id'] == id).firstOrNull;

  ShopResponse _quote(Map<String, dynamic> j) {
    final plan = _plan(j['plan_id']) ?? (throw const _Err(409, 'plan_unavailable'));
    if (!(plan['kinds'] as List).contains(j['kind'])) throw const _Err(409, 'plan_unavailable');
    final amount = plan['price'] as int;
    var discount = 0;
    Map<String, dynamic>? coupon;
    final code = (j['coupon'] as String? ?? '').toUpperCase();
    if (code.isNotEmpty) {
      if (code == 'SPRING') {
        discount = amount ~/ 10;
        coupon = {'valid': true, 'code': code};
      } else {
        throw const _Err(400, 'coupon_invalid');
      }
    }
    return _ok({
      'amount': amount,
      'discount': discount,
      'total': amount - discount,
      'currency': 'IRT',
      'coupon': ?coupon,
      'methods': paymentMethods,
    });
  }

  Map<String, dynamic> _makeOrder({
    required String kind,
    required String planId,
    required String planTitle,
    required int amount,
    required String method,
    int discount = 0,
    String? subscriptionId,
  }) {
    final id = _id('o');
    final total = amount;
    final o = <String, dynamic>{
      'id': id,
      'status': 'pending',
      'kind': kind,
      'plan': {'id': planId, 'title': planTitle},
      'amount': total,
      'discount': discount,
      'currency': 'IRT',
      'method': method,
      'created_at': now,
      'expires_at': now + 1800,
      'reason': null,
      'payment': switch (method) {
        'card' => {
          'type': 'card',
          'card_number': cardNumber,
          'holder': 'Test Holder',
          'bank': 'Test Bank',
          'tracking_code': 'TRK-$id',
          'amount': '$total',
          'receipt_uploaded': false,
        },
        'gateway' => {'type': 'gateway', 'url': gatewayUrl},
        'crypto' => {
          'type': 'crypto',
          'address': 'TQn9Y2khEsLJW1ChVWFMSMeRDow5KcbLSE',
          'network': 'TRC20',
          'asset': 'USDT',
          'amount': '2.5137',
          'expires_at': now + 1800,
        },
        _ => {'type': 'wallet'},
      },
      'subscription_id': subscriptionId,
      'subscription_url': null,
      'guest_token': null,
      'account': null,
    };
    orders[id] = o;
    return o;
  }

  ShopResponse _createOrder(Map<String, String> h, Map<String, dynamic> j) {
    final key = h['Idempotency-Key'] ?? '';
    if (key.isEmpty) throw const _Err(422, 'validation_failed');
    if (_idem.containsKey(key)) return _ok(orders[_idem[key]]!);
    return _build(h, j, key);
  }

  ShopResponse _build(Map<String, String> h, Map<String, dynamic> j, String key) {
    final plan = _plan(j['plan_id']) ?? (throw const _Err(409, 'plan_unavailable'));
    final kind = j['kind'] as String;
    if (!(plan['kinds'] as List).contains(kind)) throw const _Err(409, 'plan_unavailable');
    final method = j['method'] as String;
    if (!paymentMethods.contains(method)) throw const _Err(409, 'method_unavailable');
    var amount = plan['price'] as int;
    var discount = 0;
    if ((j['coupon'] as String? ?? '').toUpperCase() == 'SPRING') discount = amount ~/ 10;
    amount -= discount;
    if (method == 'wallet') {
      if (walletBalance < amount) throw const _Err(402, 'insufficient_balance');
    }
    final o = _makeOrder(
      kind: kind,
      planId: plan['id'] as String,
      planTitle: plan['title'] as String,
      amount: amount,
      method: method,
      discount: discount,
      subscriptionId: j['subscription_id'] as String?,
    );
    _idem[key] = o['id'] as String;
    if (method == 'wallet') {
      walletBalance -= amount;
      transactions.insert(0, {'id': _id('t'), 'kind': 'purchase', 'amount': -amount, 'note': '', 'created_at': now});
      complete(o['id'] as String);
    }
    if (j['guest'] != null) {
      final t = 'guest-${_id('g')}';
      _guestTokens[t] = o['id'] as String;
      o['guest_token'] = t;
      o['guest'] = j['guest'];
    }
    return _ok(o, 201);
  }

  ShopResponse _orderRoute(
    String m,
    String? sub,
    String id,
    Map<String, dynamic> j,
    List<int>? raw, {
    bool guest = false,
  }) {
    final o = orders[id] ?? (throw const _Err(404, 'order_not_found'));
    if (m == 'GET' && sub == null) {
      if ((o['expires_at'] as int) < now && o['status'] == 'pending') o['status'] = 'expired';
      return _ok(o);
    }
    if (m == 'POST' && sub == '/receipt') {
      if (o['status'] != 'pending') throw const _Err(409, 'order_closed');
      if ((raw?.length ?? 0) > 5 * 1024 * 1024) throw const _Err(413, 'receipt_too_large');
      receipts[id] = raw?.length ?? 0;
      o['status'] = 'awaiting_confirmation';
      (o['payment'] as Map)['receipt_uploaded'] = true;
      return _ok(o);
    }
    if (m == 'POST' && sub == '/cancel') {
      if (!(o['status'] == 'pending' || o['status'] == 'awaiting_confirmation')) throw const _Err(409, 'order_closed');
      o['status'] = 'expired';
      return _ok(o);
    }
    throw const _Err(404, 'not_found');
  }

  // ─────────────────────── test helpers ───────────────────────

  /// The admin confirms: the order is completed and gets its subscription (a renewal extends the old one).
  void complete(String id) {
    final o = orders[id]!;
    o['status'] = 'completed';
    if (o['kind'] == 'topup') {
      walletBalance += o['amount'] as int;
      transactions.insert(0, {'id': _id('t'), 'kind': 'topup', 'amount': o['amount'], 'note': '', 'created_at': now});
      return;
    }
    if (o['kind'] == 'renew' && o['subscription_id'] != null) {
      final s = subscriptions.firstWhere((s) => s['id'] == o['subscription_id']);
      s['expires_at'] = (s['expires_at'] as int) + 30 * 86400;
      o['subscription_url'] = s['url'];
      return;
    }
    final plan = o['plan'] as Map<String, dynamic>;
    final sid = _id('s');
    final url = 'https://sub.example.com/sub/new${_seq}x';
    subscriptions.add({
      'id': sid,
      'title': plan['title'],
      'url': url,
      'plan_id': plan['id'],
      'group': 'g1',
      'expires_at': now + 30 * 86400,
      'total_bytes': 32212254720,
      'used_bytes': 0,
      'status': 'active',
      'renewable': true,
    });
    o['subscription_id'] = sid;
    o['subscription_url'] = url;
    if (o['guest'] != null) {
      users.putIfAbsent('0900000000', () => {'id': 'c_1', 'name': 'Sara', 'phone': '0900•••0000', 'password': ''});
      o['account'] = _login('c_1', const {});
    }
  }

  void reject(String id, String reason) {
    final o = orders[id]!;
    o['status'] = 'rejected';
    o['reason'] = reason;
  }

  void staffReply(String ticketId, String text) {
    final t = tickets[ticketId]!;
    (t['messages'] as List).add(_msg('staff', text));
    t['status'] = 'answered';
    t['unread'] = true;
  }

  // ─────────────────────── loopback server (hand testing) ───────────────────────

  /// Serves this fake over http://127.0.0.1:[port] (debug builds only: flutter run --dart-define=SHOP_DEV_BASE_URL=...).
  Future<HttpServer> serve({int port = 8099}) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    unawaited(() async {
      await for (final req in server) {
        final body = await req.fold<List<int>>(<int>[], (a, b) => a..addAll(b));
        final headers = <String, String>{};
        req.headers.forEach((n, v) => headers[n.toLowerCase() == 'authorization' ? 'Authorization' : n] = v.join(', '));
        headers['Content-Type'] = req.headers.contentType?.mimeType ?? '';
        if (req.headers.value('idempotency-key') != null) {
          headers['Idempotency-Key'] = req.headers.value('idempotency-key')!;
        }
        final r = await send(req.method, req.requestedUri, headers: headers, body: body.isEmpty ? null : body);
        req.response
          ..statusCode = r.status
          ..headers.contentType = ContentType.json
          ..add(r.body);
        r.headers.forEach(req.response.headers.set);
        await req.response.close();
      }
    }());
    return server;
  }
}

class _Err implements Exception {
  const _Err(this.status, this.code, {this.retryAfter});

  final int status;
  final String code;
  final int? retryAfter;
}
