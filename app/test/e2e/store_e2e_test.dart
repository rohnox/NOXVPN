// End-to-end: the app's real StoreApi (HTTP + Ed25519) against the real Python shop server
// (server/tests/dev_server.py, fake panel behind it). Checks that both sides agree on the
// protocol and the signatures. Not part of the normal test run:
//   python server/tests/dev_server.py 8780 <empty dir>
//   flutter test --tags e2e --dart-define=SHOP=http://127.0.0.1:8780 test/e2e/store_e2e_test.dart
@Tags(['e2e'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/store/store_api.dart';
import 'package:vpn_app/core/store/store_models.dart';

import '../fakes.dart';

const shopUrl = String.fromEnvironment('SHOP');

Future<Map<String, dynamic>> _http(String method, String path) async {
  final c = HttpClient();
  try {
    final req = await c.openUrl(method, Uri.parse('$shopUrl$path'));
    final res = await req.close();
    return jsonDecode(await res.transform(utf8.decoder).join()) as Map<String, dynamic>;
  } finally {
    c.close();
  }
}

void main() {
  test('buy with card, admin approves, subscription link comes back; renew; usdt; cancel', () async {
    if (shopUrl.isEmpty) {
      markTestSkipped('pass --dart-define=SHOP=http://127.0.0.1:8780');
      return;
    }
    final key = (await _http('GET', '/dev/pubkey'))['key'] as String;
    final secrets = MemorySecretStore();
    // the first address is dead: the app must fall back to the second one
    final api = StoreApi(baseUrls: ['http://127.0.0.1:9', shopUrl], publicKey: key, identity: testIdentity(secrets));

    final cfg = await api.config();
    expect(cfg.enabled, isTrue);
    expect(cfg.methods, containsAll(['card', 'usdt']));
    expect(cfg.plans, isNotEmpty);
    final plan = cfg.plans.first;

    final o = await api.createOrder(planId: plan.id, method: 'card');
    expect(o.status, OrderStatus.pending);
    expect(o.cardNumber, isNotNull);
    final jpeg = [0xFF, 0xD8, 0xFF, 0xE0, ...List<int>.filled(500, 7)];
    expect((await api.uploadReceipt(o.id, jpeg)).status, OrderStatus.review);

    expect((await _http('POST', '/dev/approve/${o.id}'))['status'], 'done');
    final done = await api.order(o.id);
    expect(done.status, OrderStatus.done);
    expect(done.subUrl, startsWith('https://'));

    final sold = await api.checkSubs([done.subUrl!, 'https://elsewhere.example/sub/zzzzzzzz']);
    expect(sold.keys, [done.subUrl]);
    final renew = await api.createOrder(planId: plan.id, method: 'card', renewUrl: done.subUrl);
    expect(renew.isRenew, isTrue);
    expect((await _http('POST', '/dev/approve/${renew.id}'))['status'], 'done');
    expect((await api.order(renew.id)).subUrl, done.subUrl);

    final u = await api.createOrder(planId: plan.id, method: 'usdt');
    expect(u.wallet, startsWith('T'));
    expect(double.parse(u.amountUsdt!), greaterThan(0));
    expect((await api.cancel(u.id)).status, OrderStatus.canceled);

    final mine = await api.orders();
    expect(mine.map((x) => x.id), containsAll([o.id, renew.id, u.id]));

    // another device sees nothing of this one
    final stranger = StoreApi(baseUrls: [shopUrl], publicKey: key, identity: testIdentity());
    await expectLater(
      stranger.order(o.id),
      throwsA(isA<StoreException>().having((e) => e.code, 'code', 'order_not_found')),
    );
  });
}
