// The account shop API client against the fake website API (test/support/fake_shop_server.dart). The fake follows
// docs/shop-api-contract.md; none of this was checked against the real website.
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/shop/shop_api.dart';
import 'package:vpn_app/core/shop/shop_models.dart';
import 'package:vpn_app/core/shop/shop_session.dart';

import '../fakes.dart';
import '../support/fake_shop_server.dart';

typedef Rig = ({ShopApi api, FakeShopServer server, MemorySecretStore secrets, ShopSessionStore session});

Rig rig({
  List<String> bases = const ['https://shop.example.com'],
  bool Function()? tunnelUp,
  FakeShopServer? server,
  MemorySecretStore? secrets,
  FakeDevicePlatform? phone,
}) {
  final s = server ?? FakeShopServer();
  final sec = secrets ?? MemorySecretStore();
  final session = ShopSessionStore(sec, clock: () => DateTime.fromMillisecondsSinceEpoch(s.now * 1000));
  final api = ShopApi(
    baseUrls: bases,
    identity: testIdentity(MemorySecretStore(), phone),
    session: session,
    transport: s,
    language: () => 'fa',
    tunnelUp: tunnelUp,
    clock: () => DateTime.fromMillisecondsSinceEpoch(s.now * 1000),
    tunnelRetryDelay: Duration.zero,
  );
  return (api: api, server: s, secrets: sec, session: session);
}

void main() {
  group('public data', () {
    test('capabilities: kill switch, native modules and "open on the website" modules', () async {
      final r = rig();
      final c = await r.api.capabilities();
      expect(c.enabled, isTrue);
      expect(
        c.nativeModules,
        containsAll(['dashboard', 'plans', 'orders', 'wallet', 'tickets', 'referral', 'profile', 'devices']),
      );
      expect(c.nativeModules, isNot(contains('invoices')));
      final web = c.webModules;
      expect(web.map((m) => m.id), ['invoices', 'blog']);
      expect(web.first.title('fa'), 'فاکتورها');
      expect(web.last.path, isEmpty); // no extra_modules entry: shown as a plain "open on the website" tile
      expect(c.currency.symbol('fa'), 'تومان');
      expect(c.loginMethods, contains('subscription'));

      r.server
        ..shopEnabled = false
        ..shopMessage = 'back soon';
      final off = await r.api.capabilities();
      expect(off.enabled, isFalse);
      expect(off.message, 'back soon');
    });

    test('plans need no login and send no Authorization header', () async {
      final r = rig();
      final plans = await r.api.plans();
      expect(plans.map((p) => p.id), ['p_30', 'p_100']);
      expect(plans.first.recommended, isTrue);
      expect(plans.first.allows('renew'), isTrue);
      expect(plans.first.allows('addon'), isFalse);
      expect(r.server.headersSeen.single.containsKey('authorization'), isFalse);
    });

    test('a closed shop answers shop_disabled and an unconfigured client never touches the network', () async {
      final r = rig();
      r.server.shopEnabled = false;
      await expectLater(r.api.plans(), throwsA(isA<ShopException>().having((e) => e.code, 'code', 'shop_disabled')));
      final none = rig(bases: const []);
      expect(none.api.configured, isFalse);
      await expectLater(
        none.api.plans(),
        throwsA(isA<ShopException>().having((e) => e.code, 'code', 'not_configured')),
      );
      expect(none.server.requests, isEmpty);
    });
  });

  group('login', () {
    test('phone + code: a session is saved in the secret store only', () async {
      final r = rig();
      final sent = await r.api.requestCode('09123456789');
      expect(sent.length, 5);
      final a = await r.api.verifyCode('09123456789', '12345');
      expect(a.valid, isTrue);
      expect(a.limited, isFalse);
      final saved = await r.session.read();
      expect(saved!.accessToken, a.accessToken);
      expect(r.secrets.values.keys, contains('shop.session.v1'));
    });

    test('a wrong code and a wrong password give stable error codes, and no session', () async {
      final r = rig();
      await expectLater(
        r.api.verifyCode('09123456789', '00000'),
        throwsA(isA<ShopException>().having((e) => e.code, 'code', 'invalid_code')),
      );
      await expectLater(
        r.api.loginPassword('sara@example.com', 'nope'),
        throwsA(isA<ShopException>().having((e) => e.code, 'code', 'invalid_credentials')),
      );
      expect(await r.session.read(), isNull);
      await expectLater(
        r.api.requestCode('123'),
        throwsA(isA<ShopException>().having((e) => e.code, 'code', 'validation_failed')),
      );
    });

    test(
      'email login: the body carries the email and the password, the session lives in the secret store only',
      () async {
        final r = rig();
        final a = await r.api.loginPassword('  Sara@Example.com ', 'secret-pass');
        expect(a.valid, isTrue);
        final body = r.server.bodiesSeen.last;
        expect(body, contains('"email":"Sara@Example.com"'));
        expect(body, isNot(contains('identifier')));
        // Nothing about the password or the email is kept (the tokens are).
        final stored = r.secrets.values.values.join();
        expect(stored, isNot(contains('secret-pass')));
        expect(stored.toLowerCase(), isNot(contains('sara@example.com')));
      },
    );

    test('a malformed email is refused with validation_failed, a wrong password with invalid_credentials', () async {
      final r = rig();
      await expectLater(
        r.api.loginPassword('not-an-email', 'x'),
        throwsA(isA<ShopException>().having((e) => e.code, 'code', 'validation_failed')),
      );
      await expectLater(
        r.api.loginPassword('sara@example.com', 'wrong'),
        throwsA(isA<ShopException>().having((e) => e.code, 'code', 'invalid_credentials')),
      );
      expect(await r.session.read(), isNull);
    });

    test('too many wrong passwords: rate_limited carries the wait time', () async {
      final r = rig();
      r.server.loginRateLimitAfter = 2;
      for (var i = 0; i < 2; i++) {
        await expectLater(r.api.loginPassword('sara@example.com', 'x'), throwsA(isA<ShopException>()));
      }
      await expectLater(
        r.api.loginPassword('sara@example.com', 'secret-pass'),
        throwsA(
          isA<ShopException>()
              .having((e) => e.code, 'code', 'rate_limited')
              .having((e) => e.retryAfter, 'retryAfter', 30),
        ),
      );
    });

    test('capabilities: email + password is the default when the server names no method; others only when listed', () {
      expect(ShopCapabilities.fromJson(const {}).loginMethods, ['password']);
      expect(
        ShopCapabilities.fromJson(const {
          'login_methods': ['password', 'telegram'],
        }).loginMethods,
        ['password', 'telegram'],
      );
      expect(ShopCapabilities.fromJson(const {'login_methods': <String>[]}).loginMethods, isEmpty);
      expect(
        ShopCapabilities.fromJson(const {'forgot_password_url': 'https://example.com/f'}).forgotPasswordUrl,
        'https://example.com/f',
      );
    });

    test('password login', () async {
      final r = rig();
      final a = await r.api.loginPassword('sara@example.com', 'secret-pass');
      expect(a.customer.name, 'Sara');
      expect((await r.session.read())!.limited, isFalse);
    });

    test('telegram: polls until the server confirms', () async {
      final r = rig();
      final t = await r.api.telegramStart();
      expect(t.url, startsWith('https://t.me/'));
      expect(await r.api.telegramPoll(t.state), isNull);
      final a = await r.api.telegramPoll(t.state);
      expect(a!.valid, isTrue);
    });

    test('"I have a subscription": a limited session, token = last path segment of a known link', () async {
      final r = rig();
      final a = await r.api.loginWithSubscription('tok111');
      expect(a.limited, isTrue);
      expect((await r.session.read())!.limited, isTrue);
      await expectLater(
        rig().api.loginWithSubscription('unknown'),
        throwsA(isA<ShopException>().having((e) => e.code, 'code', 'invalid_credentials')),
      );
      // limited sessions cannot change the profile
      await expectLater(
        r.api.updateProfile(name: 'X', email: ''),
        throwsA(isA<ShopException>().having((e) => e.code, 'code', 'limited_session')),
      );
    });

    test('logout forgets the tokens even when the server cannot be reached', () async {
      final r = rig();
      await r.api.loginPassword('sara@example.com', 'secret-pass');
      r.server.hosts['shop.example.com'] = 'down';
      await r.api.logout();
      expect(await r.session.read(), isNull);
      expect(r.secrets.values, isEmpty);
    });
  });

  group('device identity on requests', () {
    test('install id on every request, hwid only on login/refresh, never the raw Android id', () async {
      final phone = FakeDevicePlatform(rawId: 'a1b2c3d4e5f60718');
      final r = rig(phone: phone);
      final id = testIdentity(MemorySecretStore(), phone);
      await r.api.plans();
      await r.api.loginPassword('sara@example.com', 'secret-pass');
      await r.api.dashboard();
      for (final h in r.server.headersSeen) {
        expect(h['x-install-id'], isNotEmpty);
        expect(h.values.join(' '), isNot(contains('a1b2c3d4e5f60718')));
      }
      expect(r.server.headersSeen[0].containsKey('x-hwid'), isFalse); // plans
      expect(r.server.headersSeen[1]['x-hwid'], await id.hwid()); // login
      expect(r.server.headersSeen[2].containsKey('x-hwid'), isFalse); // dashboard
      expect(r.server.headersSeen[0]['accept-language'], 'fa');
    });
  });

  group('tokens', () {
    test('an expired access token is refreshed once, even when requests fail together', () async {
      final r = rig();
      await r.api.loginPassword('sara@example.com', 'secret-pass');
      r.server.expireAccessTokens();
      final results = await Future.wait([r.api.dashboard(), r.api.wallet(), r.api.referral()]);
      expect(results, hasLength(3));
      expect(r.server.refreshCalls, 1);
      // the refresh token rotated: a later expiry works again
      r.server.expireAccessTokens();
      await r.api.dashboard();
      expect(r.server.refreshCalls, 2);
    });

    test('a token that is about to end is refreshed before the call (no 401 round trip)', () async {
      final r = rig();
      await r.api.loginPassword('sara@example.com', 'secret-pass');
      r.server.now += 880; // 20 s left of 900
      r.server.requests.clear();
      await r.api.dashboard();
      expect(r.server.requests.first, contains('/v1/auth/refresh'));
      expect(r.server.requests.where((q) => q.contains('dashboard')), hasLength(1));
    });

    test('when refresh fails the session ends and the error says so', () async {
      final r = rig();
      await r.api.loginPassword('sara@example.com', 'secret-pass');
      r.server.revokeAll();
      await expectLater(
        r.api.dashboard(),
        throwsA(isA<ShopException>().having((e) => e.code, 'code', 'session_revoked')),
      );
      expect(await r.session.read(), isNull);
    });

    test('a network failure during refresh keeps the session', () async {
      final r = rig();
      await r.api.loginPassword('sara@example.com', 'secret-pass');
      r.server.expireAccessTokens();
      r.server.hosts['shop.example.com'] = 'down';
      await expectLater(r.api.dashboard(), throwsA(isA<ShopException>()));
      expect(await r.session.read(), isNotNull);
    });

    test('nothing sensitive in toString of errors or the session', () async {
      final r = rig();
      final a = await r.api.loginPassword('sara@example.com', 'secret-pass');
      final s = (await r.session.read())!;
      expect('$s', isNot(contains(a.accessToken)));
      expect('$s', isNot(contains(a.refreshToken)));
      try {
        await r.api.loginPassword('sara@example.com', 'wrong');
      } on ShopException catch (e) {
        expect('$e', isNot(contains('sara@example.com')));
        expect('$e', isNot(contains('wrong')));
      }
    });
  });

  group('addresses and tunnel', () {
    test('falls back to the next address when the first is down or a relay answers 502', () async {
      final r = rig(bases: const ['https://a.example.com', 'https://b.example.com', 'https://c.example.com']);
      r.server.hosts['a.example.com'] = 'down';
      r.server.hosts['b.example.com'] = 502;
      await r.api.plans();
      expect(r.server.requests.where((q) => q.contains('c.example.com')), hasLength(1));
      r.server.requests.clear();
      await r.api.plans(); // the working address is remembered
      expect(r.server.requests, ['GET https://c.example.com/v1/plans']);
    });

    test('every address down: network error', () async {
      final r = rig(bases: const ['https://a.example.com', 'https://b.example.com']);
      r.server.hosts['a.example.com'] = 'down';
      r.server.hosts['b.example.com'] = 'down';
      await expectLater(r.api.plans(), throwsA(isA<ShopException>().having((e) => e.code, 'code', 'network')));
    });

    test('with the tunnel up, one more round is tried after the direct round failed', () async {
      final r = rig(tunnelUp: () => true);
      r.server.failNetworkTimes = 1; // the direct try fails, the retry (through the tunnel) works
      expect(await r.api.plans(), isNotEmpty);
      expect(r.server.requests, hasLength(2)); // the direct try, then the retry
    });

    test('without the tunnel there is no second round', () async {
      final r = rig();
      r.server.failNetworkTimes = 1;
      await expectLater(r.api.plans(), throwsA(isA<ShopException>().having((e) => e.code, 'code', 'network')));
    });
  });

  group('orders', () {
    Future<Rig> loggedIn() async {
      final r = rig();
      await r.api.loginPassword('sara@example.com', 'secret-pass');
      return r;
    }

    test('the same idempotency key returns the same order', () async {
      final r = await loggedIn();
      final key = ShopApi.newIdempotencyKey();
      expect(key, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
      Future<ShopOrder> make() => r.api.createOrder(
        planId: 'p_30',
        kind: 'new',
        method: 'card',
        returnUrl: 'x://shop-return',
        idempotencyKey: key,
      );
      final a = await make();
      final b = await make();
      expect(b.id, a.id);
      expect(r.server.orders, hasLength(1));
      expect(a.payment.cardNumber, '6037990000000000');
      expect(a.status, ShopOrderStatus.pending);
      expect(ShopApi.newIdempotencyKey(), isNot(key));
    });

    test('a guest buys without a session and polls with the order token', () async {
      final r = rig();
      final o = await r.api.createOrder(
        planId: 'p_30',
        kind: 'new',
        method: 'card',
        returnUrl: 'x://shop-return',
        idempotencyKey: ShopApi.newIdempotencyKey(),
        guest: (type: 'phone', contact: '09120000000'),
      );
      expect(o.guestToken, isNotNull);
      expect(await r.session.read(), isNull);
      r.server.complete(o.id);
      final done = await r.api.order(o.id, guestToken: o.guestToken);
      expect(done.status, ShopOrderStatus.completed);
      expect(done.account!.valid, isTrue);
      expect(done.subscriptionUrl, isNotNull);
    });

    test('receipt, cancel, quote and coupon', () async {
      final r = await loggedIn();
      final q = await r.api.quote(planId: 'p_30', kind: 'new', coupon: 'spring');
      expect(q.discount, 25000);
      expect(q.total, 225000);
      expect(q.couponValid, isTrue);
      await expectLater(
        r.api.quote(planId: 'p_30', kind: 'new', coupon: 'nope'),
        throwsA(isA<ShopException>().having((e) => e.code, 'code', 'coupon_invalid')),
      );
      final o = await r.api.createOrder(
        planId: 'p_30',
        kind: 'new',
        method: 'card',
        returnUrl: 'x://r',
        idempotencyKey: 'k1',
        coupon: 'SPRING',
      );
      expect(o.amount, 225000);
      final up = await r.api.uploadReceipt(o.id, List.filled(1000, 1));
      expect(up.status, ShopOrderStatus.awaitingConfirmation);
      expect(up.payment.receiptUploaded, isTrue);
      r.server.complete(o.id);
      expect((await r.api.order(o.id)).status, ShopOrderStatus.completed);
      expect((await r.api.orders()).single.id, o.id);
    });

    test(
      'wallet payment: too little says insufficient_balance, enough completes at once and spends the balance',
      () async {
        final r = await loggedIn();
        Future<ShopOrder> pay(String key) =>
            r.api.createOrder(planId: 'p_30', kind: 'new', method: 'wallet', returnUrl: 'x://r', idempotencyKey: key);
        await expectLater(
          pay('w0'),
          throwsA(isA<ShopException>().having((e) => e.code, 'code', 'insufficient_balance')),
        );
        r.server.walletBalance = 300000;
        final ok = await pay('w1');
        expect(ok.status, ShopOrderStatus.completed);
        expect(ok.subscriptionUrl, isNotNull);
        expect((await r.api.wallet()).balance, 50000);
      },
    );
  });
}
