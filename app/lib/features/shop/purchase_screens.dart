import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format/formatters.dart';
import '../../core/settings/providers.dart';
import '../../core/shop/shop_api.dart';
import '../../core/shop/shop_flow.dart';
import '../../core/shop/shop_models.dart';
import '../../core/shop/shop_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/widgets.dart';
import '../settings/appearance_screen.dart' show Segmented;
import 'login_screen.dart';
import 'shop_secure_scope.dart';
import 'shop_widgets.dart';

/// Reads the receipt photo (overridden in tests).
typedef ReceiptPicker = Future<List<int>?> Function();

final receiptPickerProvider = Provider<ReceiptPicker>(
  (ref) => () async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2000, imageQuality: 85);
    return f?.readAsBytes();
  },
);

void _push(BuildContext context, Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

/// Starts a purchase of [plan]. Logged in: straight to checkout. Not logged in: choose to log in, use the subscription
/// shortcut, or continue as a new customer.
Future<void> startPurchase(
  BuildContext context,
  WidgetRef ref,
  ShopPlan plan, {
  String kind = 'new',
  AccountSubscription? subscription,
}) async {
  if (ref.read(shopSessionProvider).loggedIn) {
    _push(context, CheckoutScreen(plan: plan, kind: kind, subscription: subscription));
    return;
  }
  final l = context.l10n;
  final caps = ref.read(shopCapabilitiesProvider).value;
  final methods = caps?.loginMethods ?? const <String>[];
  final choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.shopBuyAsk, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),
            if (methods.any((m) => m != 'subscription')) ...[
              _Choice(Icons.login_rounded, l.shopLogin, l.shopLoginBody, () => Navigator.of(ctx).pop('login')),
              const SizedBox(height: 10),
            ],
            if (methods.contains('subscription')) ...[
              _Choice(Icons.vpn_key_outlined, l.shopHaveSub, l.shopHaveSubBody, () => Navigator.of(ctx).pop('sub')),
              const SizedBox(height: 10),
            ],
            _Choice(
              Icons.person_add_alt_1_rounded,
              l.shopNewCustomer,
              l.shopNewCustomerBody,
              () => Navigator.of(ctx).pop('new'),
            ),
          ],
        ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  if (choice == 'new') {
    _push(context, CheckoutScreen(plan: plan, kind: kind, subscription: subscription));
    return;
  }
  final ok = await LoginScreen.open(context, shortcut: choice == 'sub');
  if (ok && context.mounted) _push(context, CheckoutScreen(plan: plan, kind: kind, subscription: subscription));
}

class _Choice extends StatelessWidget {
  const _Choice(this.icon, this.title, this.body, this.onTap);

  final IconData icon;
  final String title, body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Row(
      children: [
        Icon(icon, color: context.tokens.tx),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(body, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    ),
  );
}

/// The plans on sale. For [kind] renew / addon only the plans of the subscription's group are offered.
class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key, this.kind = 'new', this.subscription});

  final String kind;
  final AccountSubscription? subscription;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final plans = ref.watch(shopPlansProvider);
    return SubPage(
      title: kind == 'renew' ? l.storeRenewTitle(subscription?.title ?? '') : l.shopPlansTitle,
      children: [
        if (kind == 'renew') ...[
          ShopNote(icon: Icons.info_outline_rounded, text: l.storeRenewHint),
          const SizedBox(height: 10),
        ],
        ShopAsync<List<ShopPlan>>(
          value: plans,
          onRetry: () => ref.invalidate(shopPlansProvider),
          builder: (all) {
            final shown = [
              for (final p in all)
                if (p.allows(kind) && (kind == 'new' || subscription == null || p.group == subscription!.group)) p,
            ];
            if (shown.isEmpty) return ShopNote(icon: Icons.inventory_2_outlined, text: l.storeNoPlans);
            return Column(
              children: [
                for (final p in shown) ...[
                  ShopPlanCard(
                    plan: p,
                    action: kind == 'renew' ? l.storeRenew : l.storeBuy,
                    onTap: () => startPurchase(context, ref, p, kind: kind, subscription: subscription),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Checkout: summary, coupon, a new customer's contact, the payment method and "Pay".
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.plan, this.kind = 'new', this.subscription});

  final ShopPlan plan;
  final String kind;
  final AccountSubscription? subscription;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _coupon = TextEditingController();
  final _contact = TextEditingController();
  String _contactType = 'phone';
  String? _method;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(shopCheckoutProvider.notifier)
          .start(planId: widget.plan.id, kind: widget.kind, subscriptionId: widget.subscription?.id),
    );
  }

  @override
  void dispose() {
    _coupon.dispose();
    _contact.dispose();
    super.dispose();
  }

  List<String> _methods(bool guest) {
    final caps = ref.read(shopCapabilitiesProvider).value;
    final q = ref.read(shopCheckoutProvider).quote;
    final base = (q != null && q.methods.isNotEmpty) ? q.methods : (caps?.paymentMethods ?? const <String>[]);
    return [
      for (final m in base)
        if (const {'card', 'gateway', 'crypto', 'wallet'}.contains(m) && !(guest && m == 'wallet')) m,
    ];
  }

  Future<void> _pay(bool guest) async {
    final l = context.l10n;
    final methods = _methods(guest);
    final method = _method ?? (methods.length == 1 ? methods.first : null);
    if (method == null) {
      shopSnack(context, l.shopChooseMethod);
      return;
    }
    ({String type, String contact})? g;
    if (guest) {
      final c = normalizeDigits(_contact.text.trim());
      if (c.isEmpty) {
        shopSnack(context, l.shopErrValidation);
        return;
      }
      g = (type: _contactType, contact: c);
    }
    final o = await ref.read(shopCheckoutProvider.notifier).submit(method: method, guest: g);
    if (o != null && mounted) {
      await Navigator.of(context)
          .pushReplacement(MaterialPageRoute<void>(builder: (_) => ShopOrderScreen(orderId: o.id)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final st = ref.watch(shopCheckoutProvider);
    final session = ref.watch(shopSessionProvider);
    final guest = !session.loggedIn;
    final digits = ref.watch(digitsProvider);
    final methods = _methods(guest);
    final q = st.quote;
    final amount = q?.amount ?? widget.plan.price;
    final discount = q?.discount ?? 0;
    final total = q?.total ?? widget.plan.price;
    return ShopSecureScope(
      child: SubPage(
        title: l.shopCheckoutTitle,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.plan.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                  shopPlanSpecs(l, widget.plan, lang: context.lang, digits: digits),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (widget.subscription != null)
                  Text(widget.subscription!.title, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (!guest) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ShopField(controller: _coupon, label: l.shopCoupon, ltr: true),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: GhostButton(
                    label: l.shopCouponApply,
                    small: true,
                    onPressed: st.loadingQuote
                        ? null
                        : () => ref.read(shopCheckoutProvider.notifier).applyCoupon(_coupon.text),
                  ),
                ),
              ],
            ),
            if (st.couponError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(l.shopErrCoupon, style: const TextStyle(color: ThemeTokens.err)),
              )
            else if (q?.couponValid == true)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l.shopCouponOk(ref.shopMoney(context, discount, q?.currency)),
                  style: const TextStyle(color: ThemeTokens.ok),
                ),
              ),
          ],
          if (guest) ...[
            const SizedBox(height: 12),
            ShopNote(icon: Icons.person_add_alt_1_rounded, text: l.shopGuestNote),
            const SizedBox(height: 10),
            Segmented<String>(
              value: _contactType,
              options: {'phone': l.shopGuestPhone, 'telegram': l.shopGuestTelegram},
              onChanged: (v) => setState(() => _contactType = v),
            ),
            const SizedBox(height: 10),
            ShopField(
              controller: _contact,
              label: _contactType == 'phone' ? l.shopGuestPhone : l.shopGuestTelegram,
              ltr: true,
            ),
          ],
          const SizedBox(height: 6),
          AppCard(
            child: Column(
              children: [
                _line(l.shopAmount, ref.shopMoney(context, amount, q?.currency ?? widget.plan.currency)),
                if (discount > 0) _line(l.shopDiscount, '-${ref.shopMoney(context, discount, q?.currency)}'),
                const Divider(),
                _line(l.shopTotal, ref.shopMoney(context, total, q?.currency ?? widget.plan.currency), bold: true),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionLabel(l.storePayWith),
          if (methods.isEmpty)
            ShopNote(icon: Icons.block_rounded, text: l.storeErrUnavailable, tone: ThemeTokens.err)
          else
            for (final m in methods) ...[
              AppCard(
                highlighted: (_method ?? (methods.length == 1 ? m : null)) == m,
                onTap: () => setState(() => _method = m),
                child: Row(
                  children: [
                    Icon(_methodIcon(m), color: context.tokens.tx),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_methodTitle(l, m), style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text(_methodHint(l, m), style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          if (st.errorCode != null) ...[
            const SizedBox(height: 4),
            ShopNote(
              icon: Icons.error_outline_rounded,
              text: shopErrorText(l, ShopException(st.errorCode!)),
              tone: ThemeTokens.err,
            ),
          ],
          const SizedBox(height: 10),
          PrimaryButton(label: l.shopPay, onPressed: st.submitting || methods.isEmpty ? null : () => _pay(guest)),
        ],
      ),
    );
  }

  Widget _line(String a, String b, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(a, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
        ),
        Text(b, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
      ],
    ),
  );
}

IconData _methodIcon(String m) => switch (m) {
  'card' => Icons.credit_card_rounded,
  'gateway' => Icons.language_rounded,
  'crypto' => Icons.currency_bitcoin_rounded,
  _ => Icons.account_balance_wallet_outlined,
};

String _methodTitle(AppLocalizations l, String m) => switch (m) {
  'card' => l.shopMethodCard,
  'gateway' => l.shopMethodGateway,
  'crypto' => l.shopMethodCrypto,
  _ => l.shopMethodWallet,
};

String _methodHint(AppLocalizations l, String m) => switch (m) {
  'card' => l.storeMethodCardHint,
  'gateway' => l.shopMethodGatewayHint,
  'crypto' => l.storeMethodUsdtHint,
  _ => l.shopMethodWalletHint,
};

// ───────────────────────── one order ─────────────────────────

/// An order: how to pay, then status. It asks the server again only while it is open (3 s, then slower up to 30 s), when
/// the app comes back from the browser, and when the customer taps "check".
class ShopOrderScreen extends ConsumerStatefulWidget {
  const ShopOrderScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<ShopOrderScreen> createState() => _ShopOrderScreenState();
}

class _ShopOrderScreenState extends ConsumerState<ShopOrderScreen> with WidgetsBindingObserver {
  Timer? _poll, _tick;
  final _backoff = ShopBackoff();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refresh());
    _schedule();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      final o = ref.read(shopOrdersProvider)[widget.orderId];
      if (mounted && o != null && o.status == ShopOrderStatus.pending) setState(() {});
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _backoff.reset();
      unawaited(_refresh());
      _schedule();
    }
  }

  void _schedule() {
    _poll?.cancel();
    _poll = Timer(_backoff.next(), () async {
      if (!mounted) return;
      final o = ref.read(shopOrdersProvider)[widget.orderId];
      if (o == null || o.status.open) {
        await _refresh();
        if (mounted) _schedule();
      }
    });
  }

  Future<void> _refresh() async {
    try {
      await ref.read(shopOrdersProvider.notifier).refresh(widget.orderId);
      if (mounted && _error != null) setState(() => _error = null);
    } on ShopException catch (e) {
      if (mounted) setState(() => _error = shopErrorText(context.l10n, e));
    }
  }

  Future<void> _run(Future<void> Function() f) async {
    setState(() => _busy = true);
    try {
      await f();
      if (mounted) setState(() => _error = null);
    } on ShopException catch (e) {
      if (mounted) setState(() => _error = shopErrorText(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _receipt() async {
    final bytes = await ref.read(receiptPickerProvider)();
    if (bytes == null || !mounted) return;
    await _run(() async {
      await ref.read(shopOrdersProvider.notifier).uploadReceipt(widget.orderId, bytes);
    });
  }

  Future<void> _openGateway(String url) async {
    final u = Uri.tryParse(url);
    if (u == null || u.scheme != 'https') return;
    await launchUrl(u, mode: LaunchMode.externalApplication);
  }

  String _left(ShopOrder o, DateTime? end) {
    if (end == null) return '';
    final d = end.difference(ref.read(shopClockProvider)());
    if (d.isNegative) return localizeDigits('0:00', context.lang, ref.read(digitsProvider));
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    final t = h > 0
        ? '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'
        : '$m:${s.toString().padLeft(2, '0')}';
    return localizeDigits(t, context.lang, ref.read(digitsProvider));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final o = ref.watch(shopOrdersProvider)[widget.orderId];
    return ShopSecureScope(
      child: SubPage(
        title: l.storeOrderTitle(widget.orderId),
        children: [
          if (o == null)
            _error == null
                ? const Center(
                    child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()),
                  )
                : ShopNote(icon: Icons.cloud_off_rounded, text: _error!, tone: ThemeTokens.err)
          else ...[
            ..._body(o),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: const TextStyle(color: ThemeTokens.err)),
              ),
          ],
        ],
      ),
    );
  }

  List<Widget> _body(ShopOrder o) {
    final l = context.l10n;
    final summary = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(o.isTopup ? l.shopTopUp : o.planTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              AppBadge(shopOrderStatusText(l, o.status), tone: shopStatusTone(o.status)),
            ],
          ),
          Text(ref.shopMoney(context, o.amount, o.currency), style: Theme.of(context).textTheme.bodySmall),
          Text(
            '${l.storeOrderLabel}: ${o.id}',
            style: Theme.of(context).textTheme.bodySmall,
            textDirection: TextDirection.ltr,
          ),
        ],
      ),
    );
    switch (o.status) {
      case ShopOrderStatus.pending:
        return [summary, const SizedBox(height: 10), ..._pay(o)];
      case ShopOrderStatus.awaitingConfirmation:
        return [
          summary,
          const SizedBox(height: 10),
          ShopNote(icon: Icons.hourglass_top_rounded, text: l.storeReview, spinner: true),
        ];
      case ShopOrderStatus.paid:
        return [
          summary,
          const SizedBox(height: 10),
          ShopNote(icon: Icons.build_circle_outlined, text: l.storePaid, spinner: true),
        ];
      case ShopOrderStatus.completed:
        return [summary, const SizedBox(height: 10), ..._done(o)];
      case ShopOrderStatus.rejected:
        return [
          summary,
          const SizedBox(height: 10),
          ShopNote(icon: Icons.block_rounded, text: l.storeRejected(_reason(l, o.reason)), tone: ThemeTokens.err),
        ];
      case ShopOrderStatus.expired:
        return [summary, const SizedBox(height: 10), ShopNote(icon: Icons.timer_off_outlined, text: l.storeExpired)];
    }
  }

  String _reason(AppLocalizations l, String? r) => switch (r) {
    'receipt' => l.storeReasonReceipt,
    'amount' => l.storeReasonAmount,
    _ => l.storeReasonOther,
  };

  List<Widget> _pay(ShopOrder o) {
    final l = context.l10n;
    final p = o.payment;
    final left = _left(o, o.expiresAt);
    final timer = left.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l.storeTimeLeft(left), style: Theme.of(context).textTheme.bodySmall),
          );
    switch (p.type) {
      case 'card':
        final grouped = [
          for (var i = 0; i < p.cardNumber.length; i += 4)
            p.cardNumber.substring(i, (i + 4).clamp(0, p.cardNumber.length)),
        ].join(' ');
        return [
          ShopNote(icon: Icons.credit_card_rounded, text: l.storeCardStep),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _copyRow(l.storeAmount, _cardAmount(o, p), copy: p.amount),
                const Divider(),
                _copyRow(
                  l.storeCardNumber,
                  localizeDigits(grouped, context.lang, ref.read(digitsProvider)),
                  copy: p.cardNumber,
                ),
                if (p.holder.isNotEmpty)
                  Text(l.storeCardHolder(p.holder), style: Theme.of(context).textTheme.bodySmall),
                if (p.bank.isNotEmpty) Text(l.storeCardBank(p.bank), style: Theme.of(context).textTheme.bodySmall),
                if (p.trackingCode.isNotEmpty) ...[
                  const Divider(),
                  _copyRow(l.storeOrderLabel, p.trackingCode, copy: p.trackingCode),
                ],
                timer,
              ],
            ),
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            icon: Icons.photo_outlined,
            label: _busy ? l.storeSending : l.storeSendReceipt,
            onPressed: _busy ? null : _receipt,
          ),
          const SizedBox(height: 8),
          GhostButton(
            label: l.storeCancel,
            onPressed: _busy
                ? null
                : () => _run(() async {
                    await ref.read(shopOrdersProvider.notifier).cancel(o.id);
                  }),
          ),
        ];
      case 'gateway':
        return [
          ShopNote(icon: Icons.language_rounded, text: l.shopGatewayStep),
          const SizedBox(height: 10),
          PrimaryButton(
            icon: Icons.open_in_new_rounded,
            label: l.shopGatewayOpen,
            onPressed: p.url.isEmpty ? null : () => _openGateway(p.url),
          ),
          const SizedBox(height: 8),
          GhostButton(
            label: l.shopGatewayCheck,
            icon: Icons.refresh_rounded,
            onPressed: _busy ? null : () => _run(_refresh),
          ),
          timer,
        ];
      case 'crypto':
        return [
          ShopNote(icon: Icons.currency_bitcoin_rounded, text: l.shopCryptoStep(p.amount, p.asset, p.network)),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              children: [
                if (p.address.isNotEmpty)
                  Center(
                    child: QrImageView(data: p.address, size: 160, backgroundColor: const Color(0xFFFFFFFF)),
                  ),
                const SizedBox(height: 10),
                _copyRow(
                  l.storeAmount,
                  '${localizeDigits(p.amount, context.lang, ref.read(digitsProvider))} ${p.asset}',
                  copy: p.amount,
                ),
                const Divider(),
                _copyRow(l.shopCryptoAddress, p.address, copy: p.address, ltr: true),
                _left(o, p.expiresAt ?? o.expiresAt).isEmpty
                    ? const SizedBox.shrink()
                    : Text(
                        l.storeTimeLeft(_left(o, p.expiresAt ?? o.expiresAt)),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ShopNote(icon: Icons.hourglass_top_rounded, text: l.storeWaitingPayment, spinner: true),
        ];
      default:
        return [ShopNote(icon: Icons.hourglass_top_rounded, text: l.storeWaitingPayment, spinner: true)];
    }
  }

  /// The exact card amount as money (the server's integer text); anything else is shown as the server wrote it.
  String _cardAmount(ShopOrder o, PaymentInfo p) {
    final n = int.tryParse(p.amount);
    return n == null
        ? localizeDigits(p.amount, context.lang, ref.read(digitsProvider))
        : ref.shopMoney(context, n, o.currency);
  }

  Widget _copyRow(String label, String value, {required String copy, bool ltr = false}) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(
              value,
              textDirection: ltr ? TextDirection.ltr : null,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      IconButton(
        tooltip: context.l10n.storeCopy,
        icon: const Icon(Icons.copy_rounded, size: 20),
        onPressed: () => shopCopy(context, copy),
      ),
    ],
  );

  List<Widget> _done(ShopOrder o) {
    final l = context.l10n;
    final dash = ref.watch(dashboardProvider).dashboard;
    final sub = dash?.subscriptions.where((s) => s.id == o.subscriptionId).firstOrNull;
    return [
      AppCard(
        highlighted: true,
        child: Column(
          children: [
            const Icon(Icons.check_circle_rounded, size: 46, color: ThemeTokens.ok),
            const SizedBox(height: 8),
            Text(
              o.isTopup ? l.shopTopUpDone : (o.isRenew ? l.storeRenewDone : l.storeDone),
              key: const Key('shop-success-title'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            if (sub?.expiresAt != null) ...[
              const SizedBox(height: 4),
              Text(l.shopSuccessExpiry(ref.shopDate(context, sub!.expiresAt!)), key: const Key('shop-success-expiry')),
            ],
            if (!o.isTopup) ...[
              const SizedBox(height: 4),
              Text(l.shopSuccessAdded, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
      const SizedBox(height: 10),
      PrimaryButton(label: l.storeGoHome, onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst)),
    ];
  }
}
