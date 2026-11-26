import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../brand/brand_config.g.dart';
import '../device/device_providers.dart';
import '../servers/servers_controller.dart';
import '../settings/providers.dart';
import '../shop/shop_config.dart' show shopDevOpen;
import 'store_api.dart';
import 'store_models.dart';

/// The shop feature flag (brand.yaml `shop_enabled`). Closed = no shop screen can be reached, no
/// order or receipt path runs and the shop server is never contacted. Overridden in tests.
final shopEnabledProvider = Provider<bool>((ref) => BrandConfig.shopEnabled || shopDevOpen);

/// Overridden in tests. While the shop is closed it has NO address at all, so even a stray call
/// fails before any network is touched.
final storeApiProvider = Provider<StoreApi>(
  (ref) => StoreApi(
    baseUrls: ref.watch(shopEnabledProvider) ? BrandConfig.storeApiUrls : const [],
    publicKey: ref.watch(shopEnabledProvider) ? BrandConfig.storePublicKey : '',
    identity: ref.watch(deviceIdentityProvider),
  ),
);

/// Current time (fixed in screenshot tests, where the countdown must not move).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Plans, payment methods and texts, fresh from the server each time the shop opens.
final storeConfigProvider = FutureProvider.autoDispose<StoreConfig>((ref) => ref.read(storeApiProvider).config());

/// The customer's subscriptions that were sold by our shop and can be renewed (id -> plan group).
final renewableProvider = FutureProvider<Map<int, String>>((ref) async {
  final api = ref.read(storeApiProvider);
  final subs = ref.watch(serversProvider.select((s) => [for (final x in s.subscriptions) x.id].join(',')));
  if (!ref.watch(shopEnabledProvider) || !api.configured || subs.isEmpty) return const {};
  final repo = ref.read(serverRepositoryProvider);
  final byUrl = <String, int>{};
  for (final id in subs.split(',').map(int.parse)) {
    final url = await repo.subscriptionUrl(id);
    if (url != null) byUrl[url] = id;
  }
  try {
    final sold = await api.checkSubs(byUrl.keys.toList());
    return {for (final e in sold.entries) byUrl[e.key]!: e.value};
  } on StoreException {
    return const {}; // shop unreachable: simply no renew buttons
  }
});

const _kOpen = 'store.open';
const _kApplied = 'store.applied';

/// Orders of this device that still need attention. Their ids are saved, so a purchase
/// continues after the app was closed; a finished one is added to the app exactly once.
class OrdersController extends Notifier<Map<String, StoreOrder>> {
  @override
  Map<String, StoreOrder> build() => const {};

  StoreApi get _api => ref.read(storeApiProvider);

  List<String> _ids(String key) =>
      (ref.read(settingsRepositoryProvider).get(key) ?? '').split(',').where((s) => s.isNotEmpty).toList();

  Future<void> _saveIds(String key, List<String> ids) =>
      ref.read(settingsRepositoryProvider).set(key, ids.take(50).join(','));

  List<String> get openIds => _ids(_kOpen);

  Future<StoreOrder> create({required StorePlan plan, required String method, String? renewUrl}) async {
    final o = await _api.createOrder(planId: plan.id, method: method, renewUrl: renewUrl);
    await _saveIds(_kOpen, [o.id, ...openIds.where((i) => i != o.id)]);
    state = {...state, o.id: o};
    return o;
  }

  Future<StoreOrder> refresh(String id) async => _update(await _api.order(id));

  Future<StoreOrder> uploadReceipt(String id, List<int> image) async => _update(await _api.uploadReceipt(id, image));

  Future<StoreOrder> cancel(String id) async => _update(await _api.cancel(id));

  /// Checks every saved open order (on start / resume). Network errors are ignored.
  Future<void> refreshOpen() async {
    for (final id in openIds) {
      try {
        await refresh(id);
      } on StoreException catch (e) {
        if (e.code == 'order_not_found') await _saveIds(_kOpen, openIds.where((i) => i != id).toList());
      }
    }
  }

  Future<StoreOrder> _update(StoreOrder o) async {
    if (o.status == OrderStatus.done) await _apply(o);
    if (!o.status.open) await _saveIds(_kOpen, openIds.where((i) => i != o.id).toList());
    state = {...state, o.id: o}; // after _apply, so the screen sees whether it was added
    return o;
  }

  /// A finished order: add the new subscription (or update the renewed one) in the app.
  Future<void> _apply(StoreOrder o) async {
    final applied = _ids(_kApplied);
    if (applied.contains(o.id) || o.subUrl == null) return;
    final servers = ref.read(serversProvider.notifier);
    final existing = await ref.read(serverRepositoryProvider).findSubscription(o.subUrl!);
    try {
      if (existing != null) {
        await servers.refresh(existing);
      } else {
        await servers.addSubscription(o.subUrl!);
      }
    } on Object {
      return; // panel not reachable right now: try again on the next check
    }
    await _saveIds(_kApplied, [o.id, ...applied]);
    ref.invalidate(renewableProvider);
  }

  /// Was this order's subscription already added to the app?
  bool applied(String id) => _ids(_kApplied).contains(id);
}

final ordersProvider = NotifierProvider<OrdersController, Map<String, StoreOrder>>(OrdersController.new);
