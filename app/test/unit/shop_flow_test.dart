// The account shop's flows: checkout (idempotency), orders, subscription sync, offline cache, logout, lock.
// Against the fake website API (test/support/fake_shop_server.dart); nothing here was checked against the real site.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/brand/brand_config.g.dart';
import 'package:vpn_app/core/security/device_security.dart' as sec;
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/shop/shop_api.dart';
import 'package:vpn_app/core/shop/shop_config.dart';
import 'package:vpn_app/core/shop/shop_flow.dart';
import 'package:vpn_app/core/shop/shop_models.dart';
import 'package:vpn_app/core/shop/shop_prefs.dart';
import 'package:vpn_app/core/shop/shop_session.dart';
import 'package:vpn_app/core/shop/shop_state.dart';
import 'package:vpn_app/core/store/store_controller.dart' show shopEnabledProvider;
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';

import '../fakes.dart';
import '../helpers.dart';
import '../support/fake_shop_server.dart';
import 'security_test.dart' show FakeDevice;
import 'store_test.dart' show sampleSub;

class ShopRig {
  ShopRig(this.c, this.server, this.secrets, this.fetcher, this.webCleared);

  final ProviderContainer c;
  final FakeShopServer server;
  final MemorySecretStore secrets;
  final FakeFetcher fetcher;
  final List<int> webCleared;
}

Future<ShopRig> rig({
  FakeShopServer? server,
  MemorySecretStore? secrets,
  FakeDevice? device,
  Map<String, String> settings = const {},
}) async {
  final s = server ?? FakeShopServer();
  final sec0 = secrets ?? MemorySecretStore();
  final fetcher = FakeFetcher([sampleSub()]);
  final repo = await memoryRepo(fetcher: fetcher);
  final webCleared = <int>[];
  final store = ShopSessionStore(sec0, clock: () => DateTime.fromMillisecondsSinceEpoch(s.now * 1000));
  final c = ProviderContainer(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(await memorySettings(settings)),
      secretStoreProvider.overrideWithValue(sec0),
      serverRepositoryProvider.overrideWithValue(repo),
      tunnelPlatformProvider.overrideWithValue(FakeTunnelPlatform()),
      ipCheckerProvider.overrideWithValue(FakeIpChecker(const [])),
      shopEnabledProvider.overrideWithValue(true),
      if (device != null) sec.devicePlatformProvider.overrideWithValue(device),
      shopWebCleanerProvider.overrideWithValue(() async => webCleared.add(1)),
      shopApiProvider.overrideWith(
        (ref) => ShopApi(
          baseUrls: const ['https://shop.example.com'],
          identity: testIdentity(),
          session: store,
          transport: s,
          clock: () => DateTime.fromMillisecondsSinceEpoch(s.now * 1000),
          tunnelRetryDelay: Duration.zero,
        ),
      ),
      shopSessionStoreProvider.overrideWithValue(store),
    ],
  );
  addTearDown(c.dispose);
  await c.read(serversProvider.notifier).reload();
  return ShopRig(c, s, sec0, fetcher, webCleared);
}

Future<void> login(ShopRig r) async {
  await r.c.read(shopApiProvider).loginPassword('sara@example.com', 'secret-pass');
  await r.c.read(shopSessionProvider.notifier).load();
}

void main() {
  group('pure helpers', () {
    test('polling backoff: quick at first, never faster than 3 s, never slower than 30 s', () {
      final b = ShopBackoff();
      final steps = [for (var i = 0; i < 10; i++) b.next().inSeconds];
      expect(steps.first, 3);
      expect(steps.every((s) => s >= 3 && s <= 30), isTrue);
      expect(steps, [3, 3, 5, 8, 13, 20, 30, 30, 30, 30]);
      b.reset();
      expect(b.next().inSeconds, 3);
    });

    test('the gateway return link carries the order id and only our own scheme counts', () {
      const id = BrandConfig.applicationId; // the brand's id, never typed in a test
      final url = shopReturnUrl();
      expect(url, startsWith('$id://shop-return?order='));
      expect(shopReturnOrderId('$id://shop-return?order=o_7'), 'o_7');
      expect(shopReturnOrderId('$id://shop-return?order={order_id}'), isNull);
      expect(shopReturnOrderId('https://evil.example.com/shop-return?order=o_7'), isNull);
      expect(shopReturnOrderId('vless://abc@host:443'), isNull);
    });

    test('the web view opens only the brand domains over https (and their subdomains)', () {
      const domains = ['example.com'];
      expect(shopWebAllowed(Uri.parse('https://example.com/panel'), domains), isTrue);
      expect(shopWebAllowed(Uri.parse('https://pay.example.com/x'), domains), isTrue);
      expect(shopWebAllowed(Uri.parse('http://example.com/'), domains), isFalse);
      expect(shopWebAllowed(Uri.parse('https://evilexample.com/'), domains), isFalse);
      expect(shopWebAllowed(Uri.parse('https://example.com.evil.net/'), domains), isFalse);
      expect(shopWebAllowed(Uri.parse('javascript:alert(1)'), domains), isFalse);
      expect(shopWebAllowed(Uri.parse('https://example.com/'), const []), isFalse);
    });

    test('the subscription token is the last path segment, nothing else', () {
      expect(ShopSync.tokenOf('https://sub.example.com/sub/abc123'), 'abc123');
      expect(ShopSync.tokenOf('https://sub.example.com/sub/abc123/'), 'abc123');
      expect(ShopSync.tokenOf('https://sub.example.com/'), isNull);
    });

    test('endpoints: defaults, overrides, and the {id} placeholder is escaped', () {
      const e = ShopEndpoints({'plans': '/api/plans'});
      expect(e.path('plans'), '/api/plans');
      expect(e.path('capabilities'), '/v1/capabilities');
      expect(e.path('order', id: 'o 1/2'), '/v1/orders/o%201%2F2');
      expect(() => e.path('nope'), throwsArgumentError);
    });
  });

  group('checkout', () {
    test('tapping Pay twice creates exactly one order', () async {
      final r = await rig();
      await login(r);
      final co = r.c.read(shopCheckoutProvider.notifier);
      await co.start(planId: 'p_30', kind: 'new');
      final first = co.submit(method: 'card');
      final second = co.submit(method: 'card'); // the double tap, while the first is still running
      final results = await Future.wait([first, second]);
      expect(r.server.orders, hasLength(1));
      expect(results.whereType<ShopOrder>(), hasLength(1));
      expect(r.c.read(shopCheckoutProvider).order!.id, r.server.orders.keys.single);
    });

    test('a retry after a network error uses the same idempotency key, a changed coupon a new one', () async {
      final r = await rig();
      await login(r);
      final co = r.c.read(shopCheckoutProvider.notifier);
      await co.start(planId: 'p_30', kind: 'new');
      r.server.hosts['shop.example.com'] = 'down';
      expect(await co.submit(method: 'card'), isNull);
      expect(r.c.read(shopCheckoutProvider).errorCode, 'network');
      r.server.hosts.clear();
      final o = (await co.submit(method: 'card'))!;
      String? keyOf(int i) =>
          r.server.headersSeen.where((h) => h.containsKey('idempotency-key')).elementAt(i)['idempotency-key'];
      expect(keyOf(0), keyOf(1), reason: 'same inputs, same key');
      expect(r.server.orders, hasLength(1));
      // another coupon = another purchase = a new key
      await co.applyCoupon('SPRING');
      final o2 = await co.submit(method: 'card');
      expect(o2!.id, isNot(o.id));
      expect(keyOf(2), isNot(keyOf(0)));
    });

    test('a plan that cannot be bought this way says so, and no order is made', () async {
      final r = await rig();
      await login(r);
      final co = r.c.read(shopCheckoutProvider.notifier);
      await co.start(planId: 'p_30', kind: 'addon'); // p_30 has no add-on
      expect(await co.submit(method: 'card'), isNull);
      expect(r.c.read(shopCheckoutProvider).errorCode, 'plan_unavailable');
      expect(r.server.orders, isEmpty);
    });

    test('top-up: same machinery, one order for a double tap', () async {
      final r = await rig();
      await login(r);
      final t = r.c.read(shopTopUpProvider.notifier);
      await Future.wait([t.submit(amount: 100000, method: 'card'), t.submit(amount: 100000, method: 'card')]);
      expect(r.server.orders.values.where((o) => o['kind'] == 'topup'), hasLength(1));
      final id = r.server.orders.keys.single;
      r.server.complete(id);
      await r.c.read(shopOrdersProvider.notifier).refresh(id);
      expect(r.server.walletBalance, 220000);
    });
  });

  group('subscriptions in the Servers screen', () {
    test('the dashboard puts the account subscriptions in once, never twice', () async {
      final r = await rig();
      await login(r);
      await r.c.read(dashboardProvider.notifier).load();
      expect(r.c.read(serversProvider).subscriptions, hasLength(1));
      await r.c.read(dashboardProvider.notifier).load();
      await r.c.read(dashboardProvider.notifier).load();
      expect(r.c.read(serversProvider).subscriptions, hasLength(1));
      expect(r.fetcher.calls, 1, reason: 'a known subscription is not downloaded again');
    });

    test('a bought plan appears once the order is completed, and a second check changes nothing', () async {
      final r = await rig();
      await login(r);
      await r.c.read(dashboardProvider.notifier).load();
      final co = r.c.read(shopCheckoutProvider.notifier);
      await co.start(planId: 'p_100', kind: 'new');
      final o = (await co.submit(method: 'card'))!;
      expect(r.c.read(serversProvider).subscriptions, hasLength(1));
      r.server.complete(o.id);
      final done = await r.c.read(shopOrdersProvider.notifier).refresh(o.id);
      expect(done.status, ShopOrderStatus.completed);
      expect(r.c.read(serversProvider).subscriptions, hasLength(2));
      await r.c.read(shopOrdersProvider.notifier).refresh(o.id);
      await r.c.read(dashboardProvider.notifier).load();
      expect(r.c.read(serversProvider).subscriptions, hasLength(2));
    });

    test('a renewal refreshes the subscription that is already there (no duplicate)', () async {
      final r = await rig();
      await login(r);
      await r.c.read(dashboardProvider.notifier).load();
      final calls = r.fetcher.calls;
      final co = r.c.read(shopCheckoutProvider.notifier);
      await co.start(planId: 'p_30', kind: 'renew', subscriptionId: 's_1');
      final o = (await co.submit(method: 'card'))!;
      r.server.complete(o.id);
      await r.c.read(shopOrdersProvider.notifier).refresh(o.id);
      expect(r.c.read(serversProvider).subscriptions, hasLength(1));
      expect(r.fetcher.calls, calls + 1);
      expect(
        r.c.read(dashboardProvider).dashboard!.subscriptions.single.expiresAt!.millisecondsSinceEpoch ~/ 1000,
        1802592000 + 30 * 86400,
      );
    });

    test(
      'a new customer: the guest order brings the account, it becomes the session and the subscription is added',
      () async {
        final r = await rig();
        expect(r.c.read(shopSessionProvider).loggedIn, isFalse);
        final co = r.c.read(shopCheckoutProvider.notifier);
        await co.start(planId: 'p_30', kind: 'new');
        final o = (await co.submit(method: 'card', guest: (type: 'phone', contact: '09120000000')))!;
        expect(o.guestToken, isNotNull);
        expect(r.c.read(shopSessionProvider).loggedIn, isFalse);
        r.server.complete(o.id);
        await r.c.read(shopOrdersProvider.notifier).refresh(o.id);
        await r.c.read(shopSessionProvider.notifier).recheck();
        expect(r.c.read(shopSessionProvider).loggedIn, isTrue);
        expect(r.c.read(serversProvider).subscriptions, hasLength(2)); // s_1 of the account + the new one
      },
    );

    test('the "I have a subscription" shortcut finds a token among the subscriptions in the app', () async {
      final r = await rig();
      await r.c.read(serversProvider.notifier).addSubscription('https://sub.example.com/sub/tok111');
      final tokens = await r.c.read(shopSyncProvider).localTokens();
      expect(tokens, ['tok111']);
      final a = await r.c.read(shopApiProvider).loginWithSubscription(tokens.single);
      expect(a.limited, isTrue);
    });
  });

  group('offline cache, logout, lock', () {
    test('without a connection the saved dashboard is shown with "last updated", and it survives a restart', () async {
      final secrets = MemorySecretStore();
      final r = await rig(secrets: secrets);
      await login(r);
      await r.c.read(dashboardProvider.notifier).load();
      final at = r.c.read(dashboardProvider).updatedAt;
      r.server.hosts['shop.example.com'] = 'down';
      await r.c.read(dashboardProvider.notifier).load();
      final off = r.c.read(dashboardProvider);
      expect(off.fromCache, isTrue);
      expect(off.errorCode, 'network');
      expect(off.dashboard!.customer.name, 'Sara');
      expect(off.updatedAt, at);

      // a new start of the app: nothing in memory, only the secret store
      final r2 = await rig(secrets: secrets, server: r.server);
      await r2.c.read(shopSessionProvider.notifier).load();
      await r2.c.read(dashboardProvider.notifier).load();
      expect(r2.c.read(dashboardProvider).fromCache, isTrue);
      expect(r2.c.read(dashboardProvider).dashboard!.subscriptions, hasLength(1));
    });

    test('the saved dashboard is in the secret store, never in the settings database', () async {
      final r = await rig();
      await login(r);
      await r.c.read(dashboardProvider.notifier).load();
      expect(r.secrets.values.keys, containsAll(['shop.session.v1', 'shop.dashboard.v1']));
      final settings = r.c.read(settingsRepositoryProvider);
      for (final k in ['shop.session.v1', 'shop.dashboard.v1']) {
        expect(settings.get(k), isNull);
      }
    });

    test('logout forgets the tokens and the saved dashboard and clears the web view', () async {
      final r = await rig();
      await login(r);
      await r.c.read(dashboardProvider.notifier).load();
      await r.c.read(shopSessionProvider.notifier).logout();
      expect(r.c.read(shopSessionProvider).loggedIn, isFalse);
      expect(r.c.read(dashboardProvider).dashboard, isNull);
      expect(r.secrets.values, isEmpty);
      expect(r.webCleared, hasLength(1));
    });

    test('the account lock asks the phone once per run, and cannot be turned on without a screen lock', () async {
      final dev = FakeDevice();
      final r = await rig(device: dev);
      final lock = r.c.read(shopAccountLockProvider.notifier);
      dev.secure = false;
      expect(await lock.set(on: true, title: 't'), isFalse);
      expect(r.c.read(shopAccountLockProvider), isFalse);
      dev.secure = true;
      expect(await lock.set(on: true, title: 't'), isTrue);
      dev.calls.clear();
      final unlock = r.c.read(shopUnlockedProvider.notifier);
      dev.answer = false;
      expect(await unlock.ensure('open'), isFalse);
      dev.answer = true;
      expect(await unlock.ensure('open'), isTrue);
      expect(await unlock.ensure('open'), isTrue);
      expect(
        dev.calls.where((c) => c == 'auth'),
        hasLength(2),
        reason: 'a failed try and one success, then remembered',
      );
    });

    test('with the lock off nothing is asked', () async {
      final dev = FakeDevice();
      final r = await rig(device: dev);
      expect(await r.c.read(shopUnlockedProvider.notifier).ensure('open'), isTrue);
      expect(dev.calls, isEmpty);
    });
  });
}
