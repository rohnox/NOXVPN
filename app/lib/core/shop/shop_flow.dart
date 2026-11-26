import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../brand/brand_config.g.dart';
import 'shop_api.dart';
import 'shop_models.dart';
import 'shop_state.dart';

/// The deep link a payment gateway returns to: `<applicationId>://shop-return?order=<id>` (see AndroidManifest and
/// docs/shop-api-contract.md). The application id comes from the brand, so changing it there is enough.
String shopReturnUrl() => '${BrandConfig.applicationId}://shop-return?order={order_id}';

/// The order id inside a return link, or null when [link] is not one.
String? shopReturnOrderId(String link) {
  final u = Uri.tryParse(link.trim());
  if (u == null || u.scheme != BrandConfig.applicationId || u.host != 'shop-return') return null;
  final id = u.queryParameters['order'];
  return id == null || id.isEmpty || id == '{order_id}' ? null : id;
}

/// How long the order screen waits before asking again: quick at first, then slower, never faster than every 3 s and
/// never slower than every 30 s. Used only while the screen is open (nothing polls in the background).
class ShopBackoff {
  int _n = 0;

  Duration next() {
    const steps = [3, 3, 5, 8, 13, 20, 30];
    final s = steps[_n.clamp(0, steps.length - 1)];
    _n++;
    return Duration(seconds: s);
  }

  void reset() => _n = 0;
}

// ───────────────────────── orders ─────────────────────────

/// Order-scoped tokens of new customers who bought without a login (memory only).
class GuestTokens extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  void put(String orderId, String token) => state = {...state, orderId: token};
}

final shopGuestTokensProvider = NotifierProvider<GuestTokens, Map<String, String>>(GuestTokens.new);

/// Orders seen in this run. A finished order is added to the app exactly once.
class ShopOrdersController extends Notifier<Map<String, ShopOrder>> {
  @override
  Map<String, ShopOrder> build() => const {};

  final _applied = <String>{};

  ShopApi get _api => ref.read(shopApiProvider);

  String? _guest(String id) => ref.read(shopGuestTokensProvider)[id];

  Future<ShopOrder> refresh(String id) async => _update(await _api.order(id, guestToken: _guest(id)));

  Future<ShopOrder> uploadReceipt(String id, List<int> image) async =>
      _update(await _api.uploadReceipt(id, image, guestToken: _guest(id)));

  Future<ShopOrder> cancel(String id) async => _update(await _api.cancelOrder(id, guestToken: _guest(id)));

  Future<void> loadAll() async {
    final all = await _api.orders();
    state = {for (final o in all) o.id: o};
  }

  Future<ShopOrder> put(ShopOrder o) => _update(o);

  Future<ShopOrder> _update(ShopOrder o) async {
    state = {...state, o.id: o};
    if (o.status == ShopOrderStatus.completed && _applied.add(o.id)) await _apply(o);
    return o;
  }

  /// A finished order: a new customer's account becomes the session, the wallet and the subscriptions are refreshed, and
  /// the new (or renewed) subscription is in the Servers screen without a duplicate.
  Future<void> _apply(ShopOrder o) async {
    try {
      final session = ref.read(shopSessionProvider);
      if (!session.loggedIn && o.account != null && o.account!.valid) {
        await ref.read(shopSessionProvider.notifier).adopt(o.account!);
      }
      if (!ref.read(shopSessionProvider).loggedIn) return;
      await ref.read(dashboardProvider.notifier).load(activate: !o.isRenew && !o.isTopup, refreshExisting: o.isRenew);
    } on Object {
      _applied.remove(o.id); // try again on the next refresh
    }
  }
}

final shopOrdersProvider = NotifierProvider<ShopOrdersController, Map<String, ShopOrder>>(ShopOrdersController.new);

// ───────────────────────── checkout ─────────────────────────

class CheckoutState {
  const CheckoutState({
    this.planId = '',
    this.kind = 'new',
    this.subscriptionId,
    this.coupon = '',
    this.quote,
    this.couponError,
    this.method,
    this.submitting = false,
    this.order,
    this.errorCode,
    this.loadingQuote = false,
  });

  final String planId, kind, coupon;
  final String? subscriptionId, method, couponError, errorCode;
  final Quote? quote;
  final bool submitting, loadingQuote;
  final ShopOrder? order;

  CheckoutState copyWith({
    String? coupon,
    Quote? quote,
    bool clearQuote = false,
    String? couponError,
    bool clearCouponError = false,
    String? method,
    bool? submitting,
    ShopOrder? order,
    String? errorCode,
    bool clearError = false,
    bool? loadingQuote,
  }) => CheckoutState(
    planId: planId,
    kind: kind,
    subscriptionId: subscriptionId,
    coupon: coupon ?? this.coupon,
    quote: clearQuote ? null : (quote ?? this.quote),
    couponError: clearCouponError ? null : (couponError ?? this.couponError),
    method: method ?? this.method,
    submitting: submitting ?? this.submitting,
    order: order ?? this.order,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
    loadingQuote: loadingQuote ?? this.loadingQuote,
  );
}

/// One purchase (or top-up). The idempotency key lives as long as the inputs stay the same, so tapping "Pay" twice - or
/// retrying after a network error - can never create two orders; the server also returns the same order for the same key.
class CheckoutController extends Notifier<CheckoutState> {
  @override
  CheckoutState build() => const CheckoutState();

  String? _key;
  String _fingerprint = '';

  ShopApi get _api => ref.read(shopApiProvider);

  /// Starts a purchase: [kind] new / renew / addon. Loads the quote when there is a session.
  Future<void> start({required String planId, required String kind, String? subscriptionId}) async {
    _key = null;
    _fingerprint = '';
    state = CheckoutState(planId: planId, kind: kind, subscriptionId: subscriptionId);
    await refreshQuote();
  }

  Future<void> refreshQuote() async {
    if (!ref.read(shopSessionProvider).loggedIn) return; // a guest sees the plan price; the server quotes at checkout
    state = state.copyWith(loadingQuote: true, clearCouponError: true);
    try {
      final q = await _api.quote(
        planId: state.planId,
        kind: state.kind,
        subscriptionId: state.subscriptionId,
        coupon: state.coupon,
      );
      state = state.copyWith(quote: q, loadingQuote: false);
    } on ShopException catch (e) {
      state = state.copyWith(
        loadingQuote: false,
        couponError: e.code == 'coupon_invalid' ? e.code : null,
        errorCode: e.code == 'coupon_invalid' ? null : e.code,
        clearQuote: e.code == 'coupon_invalid',
      );
    }
  }

  Future<void> applyCoupon(String code) async {
    state = state.copyWith(coupon: code.trim());
    await refreshQuote();
  }

  void chooseMethod(String m) => state = state.copyWith(method: m);

  /// Creates the order. A second call while the first is running (a double tap) returns the same future's result.
  Future<ShopOrder?> submit({required String method, ({String type, String contact})? guest}) async {
    if (state.submitting) return state.order;
    final fp = '${state.planId}|${state.kind}|${state.subscriptionId}|${state.coupon}|$method';
    if (fp != _fingerprint || _key == null) {
      _fingerprint = fp;
      _key = ShopApi.newIdempotencyKey();
    }
    state = state.copyWith(submitting: true, method: method, clearError: true);
    try {
      final o = await _api.createOrder(
        planId: state.planId,
        kind: state.kind,
        method: method,
        returnUrl: shopReturnUrl(),
        idempotencyKey: _key!,
        subscriptionId: state.subscriptionId,
        coupon: state.coupon,
        guest: guest,
      );
      if (o.guestToken != null) ref.read(shopGuestTokensProvider.notifier).put(o.id, o.guestToken!);
      await ref.read(shopOrdersProvider.notifier).put(o);
      state = state.copyWith(submitting: false, order: o);
      return o;
    } on ShopException catch (e) {
      state = state.copyWith(submitting: false, errorCode: e.code);
      return null;
    }
  }
}

final shopCheckoutProvider = NotifierProvider.autoDispose<CheckoutController, CheckoutState>(CheckoutController.new);

/// A wallet top-up goes through the same machinery.
class TopUpController extends Notifier<CheckoutState> {
  @override
  CheckoutState build() => const CheckoutState();

  String? _key;
  String _fingerprint = '';

  Future<ShopOrder?> submit({required int amount, required String method}) async {
    if (state.submitting) return state.order;
    final fp = '$amount|$method';
    if (fp != _fingerprint || _key == null) {
      _fingerprint = fp;
      _key = ShopApi.newIdempotencyKey();
    }
    state = state.copyWith(submitting: true, clearError: true);
    try {
      final o = await ref
          .read(shopApiProvider)
          .topUp(amount: amount, method: method, returnUrl: shopReturnUrl(), idempotencyKey: _key!);
      await ref.read(shopOrdersProvider.notifier).put(o);
      state = state.copyWith(submitting: false, order: o);
      return o;
    } on ShopException catch (e) {
      state = state.copyWith(submitting: false, errorCode: e.code);
      return null;
    }
  }
}

final shopTopUpProvider = NotifierProvider.autoDispose<TopUpController, CheckoutState>(TopUpController.new);
