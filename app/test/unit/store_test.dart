import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/store/store_api.dart';
import 'package:vpn_app/core/store/store_controller.dart';
import 'package:vpn_app/core/store/store_models.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';

import '../fakes.dart';
import '../helpers.dart';
import '../store_fakes.dart';

void main() {
  late FakeShop shop;
  setUp(() async => shop = await FakeShop.create());

  group('StoreApi', () {
    test('reads the signed config', () async {
      final cfg = await shop.api().config();
      expect(cfg.enabled, isTrue);
      expect(cfg.methods, ['card', 'usdt']);
      expect(cfg.plans.map((p) => p.title), ['یک ماهه ۳۰ گیگ', 'سه ماهه ۱۰۰ گیگ']);
      expect(cfg.plans.first.priceUsdt, '2.50');
      expect(cfg.support, 'https://t.me/example');
    });

    test('rejects answers signed with another key or changed on the way', () async {
      final other = await FakeShop.create();
      final api = StoreApi(
        baseUrls: const ['https://shop.test'],
        publicKey: other.publicKey,
        identity: testIdentity(),
        transport: shop,
      );
      await expectLater(api.config(), throwsA(isA<StoreException>().having((e) => e.code, 'code', 'bad_signature')));

      final env = jsonDecode(utf8.decode((await shop.signed(shop.config)).body)) as Map<String, dynamic>;
      final data = jsonDecode(utf8.decode(base64.decode(env['payload'] as String))) as Map<String, dynamic>;
      data['announce'] = 'pay to my card';
      env['payload'] = base64.encode(utf8.encode(jsonEncode(data)));
      await expectLater(shop.api().verifyEnvelope(env), throwsA(isA<StoreException>()));
    });

    test('refuses an old answer replayed after a newer one', () async {
      final api = shop.api();
      await api.config();
      shop.iat -= 3600;
      await expectLater(api.config(), throwsA(isA<StoreException>().having((e) => e.code, 'code', 'bad_signature')));
    });

    test('falls back to the next address and remembers the one that works', () async {
      shop.hosts['ir.test'] = 'down';
      final api = shop.api(bases: const ['https://ir.test/', 'https://out.test']);
      await api.config();
      await api.config();
      expect(shop.requests, [
        'GET https://ir.test/v1/config',
        'GET https://out.test/v1/config',
        'GET https://out.test/v1/config',
      ]);
      shop.hosts['out.test'] = 502;
      shop.hosts.remove('ir.test');
      await api.config();
      expect(shop.requests.last, 'GET https://ir.test/v1/config');
    });

    test('all addresses down -> network error; server errors keep their code', () async {
      shop.hosts['shop.test'] = 'down';
      await expectLater(shop.api().config(), throwsA(isA<StoreException>().having((e) => e.code, 'code', 'network')));
      shop.hosts.clear();
      await expectLater(
        shop.api().order('NOPE000000'),
        throwsA(isA<StoreException>().having((e) => e.code, 'code', 'order_not_found')),
      );
    });

    test('not configured without addresses or key', () async {
      final api = StoreApi(baseUrls: const [], publicKey: '', identity: testIdentity());
      expect(api.configured, isFalse);
      await expectLater(api.config(), throwsA(isA<StoreException>().having((e) => e.code, 'code', 'not_configured')));
    });

    test('device token is random, long enough and kept', () async {
      final secrets = MemorySecretStore();
      final api = shop.api(secrets: secrets);
      final t1 = await api.deviceToken();
      expect(t1.length, greaterThanOrEqualTo(32));
      expect(RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(t1), isTrue);
      expect(await api.deviceToken(), t1);
      expect(await shop.api(secrets: MemorySecretStore()).deviceToken(), isNot(t1));
    });

    test('order with card details, receipt upload, cancel', () async {
      final api = shop.api();
      final o = await api.createOrder(planId: 1, method: 'card');
      expect(o.status, OrderStatus.pending);
      expect(o.cardNumber, '6037990000000000');
      final r = await api.uploadReceipt(o.id, [0xFF, 0xD8, 0xFF, 1, 2]);
      expect(r.status, OrderStatus.review);
      expect(shop.bodies[o.id], [0xFF, 0xD8, 0xFF, 1, 2]);
      final u = await api.createOrder(planId: 1, method: 'usdt');
      expect(u.amountUsdt, '2.5137');
      expect(u.wallet, startsWith('T'));
      expect((await api.cancel(u.id)).status, OrderStatus.canceled);
    });
  });

  group('OrdersController', () {
    Future<ProviderContainer> container({FakeFetcher? fetcher}) async {
      final settings = await memorySettings();
      final repo = await memoryRepo(fetcher: fetcher ?? FakeFetcher([sampleSub()]));
      final c = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
          serverRepositoryProvider.overrideWithValue(repo),
          tunnelPlatformProvider.overrideWithValue(FakeTunnelPlatform()),
          ipCheckerProvider.overrideWithValue(FakeIpChecker(const [])),
          shopEnabledProvider.overrideWithValue(true),
          storeApiProvider.overrideWithValue(shop.api()),
        ],
      );
      addTearDown(c.dispose);
      await c.read(serversProvider.notifier).reload();
      return c;
    }

    test('a finished purchase is added to the app once, and the order leaves the open list', () async {
      final c = await container();
      final orders = c.read(ordersProvider.notifier);
      final cfg = await c.read(storeApiProvider).config();
      final o = await orders.create(plan: cfg.plans.first, method: 'card');
      expect(orders.openIds, [o.id]);
      await orders.refreshOpen();
      expect(c.read(serversProvider).subscriptions, isEmpty);

      shop.finish(o.id, 'https://sub.test/sub/abc123def456');
      await orders.refreshOpen();
      expect(c.read(serversProvider).subscriptions, hasLength(1));
      expect(orders.openIds, isEmpty);
      expect(orders.applied(o.id), isTrue);
      // seeing it again adds nothing
      await orders.refresh(o.id);
      expect(c.read(serversProvider).subscriptions, hasLength(1));
      // the new subscription is offered for renewal
      final sub = c.read(serversProvider).subscriptions.single;
      expect(await c.read(renewableProvider.future), {sub.id: '1:3'});
    });

    test('a renewal updates the existing subscription instead of adding one', () async {
      final fetcher = FakeFetcher([sampleSub(), sampleSub()]);
      final c = await container(fetcher: fetcher);
      const url = 'https://sub.test/sub/abc123def456';
      await c.read(serversProvider.notifier).addSubscription(url);
      final cfg = await c.read(storeApiProvider).config();
      final orders = c.read(ordersProvider.notifier);
      final o = await orders.create(plan: cfg.plans.first, method: 'card', renewUrl: url);
      expect(o.isRenew, isTrue);
      shop.finish(o.id, url);
      final calls = fetcher.calls;
      await orders.refresh(o.id);
      expect(c.read(serversProvider).subscriptions, hasLength(1));
      expect(fetcher.calls, calls + 1); // refreshed
    });

    test('a vanished order is dropped from the open list', () async {
      final c = await container();
      await c.read(settingsRepositoryProvider).set('store.open', 'GONE000000');
      await c.read(ordersProvider.notifier).refreshOpen();
      expect(c.read(ordersProvider.notifier).openIds, isEmpty);
    });
  });
}

FetchedSubscription sampleSub() => FetchedSubscription(
  decoded: decodeSubscription('$sampleRealityLink\n'),
  title: 'NEXUS',
  updateHours: 12,
  usage: const SubscriptionUsage(upload: 0, download: 1 << 30, total: 30 << 30, expire: null),
);
