import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/settings/providers.dart';
import '../../core/store/store_controller.dart';
import '../../core/store/store_models.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/widgets.dart';
import '../subscriptions/usage_card.dart' show AnnouncementBox;
import 'order_screen.dart';
import 'orders_screen.dart';
import 'store_texts.dart';

/// Design board 35: the plans on sale. With [renewUrl]: only plans that can extend that
/// subscription (same panel and inbound), and the order renews it instead of buying a new one.
class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key, this.renewUrl, this.renewGroup, this.renewName});

  final String? renewUrl;
  final String? renewGroup;
  final String? renewName;

  /// Opens the shop. With the shop closed this does nothing at all.
  static Future<void> open(BuildContext context, {String? renewUrl, String? renewGroup, String? renewName}) async {
    if (!ProviderScope.containerOf(context).read(shopEnabledProvider)) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoreScreen(renewUrl: renewUrl, renewGroup: renewGroup, renewName: renewName),
      ),
    );
  }

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  bool _busy = false;

  bool get _renew => widget.renewUrl != null;

  Future<void> _buy(StoreConfig cfg, StorePlan plan) async {
    final l = context.l10n;
    final methods = [
      for (final m in cfg.methods)
        if (m == 'card' || (m == 'usdt' && plan.priceUsdt != null)) m,
    ];
    if (methods.isEmpty) {
      _snack(l.storeErrUnavailable);
      return;
    }
    final method = methods.length == 1 ? methods.first : await _chooseMethod(plan, methods);
    if (method == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final o = await ref.read(ordersProvider.notifier).create(plan: plan, method: method, renewUrl: widget.renewUrl);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => OrderScreen(orderId: o.id)));
    } on Object catch (e) {
      if (mounted) _snack(storeErrorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<String?> _chooseMethod(StorePlan plan, List<String> methods) {
    final l = context.l10n;
    final lang = context.lang;
    final digits = ref.read(digitsProvider);
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.storePayWith, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 12),
              for (final m in methods) ...[
                AppCard(
                  onTap: () => Navigator.of(ctx).pop(m),
                  child: Row(
                    children: [
                      Icon(
                        m == 'card' ? Icons.credit_card_rounded : Icons.currency_bitcoin_rounded,
                        color: ctx.tokens.tx,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m == 'card' ? l.storeMethodCard : l.storeMethodUsdt,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              m == 'card' ? l.storeMethodCardHint : l.storeMethodUsdtHint,
                              style: Theme.of(ctx).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        m == 'card'
                            ? tomanText(l, plan.priceToman, lang: lang, digits: digits)
                            : l.storeUsdt(plan.priceUsdt!),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final api = ref.watch(storeApiProvider);
    final title = _renew ? l.storeRenewTitle(widget.renewName ?? '') : l.storeTitle;
    final orders = IconBox(
      icon: Icons.receipt_long_rounded,
      tooltip: l.storeMyOrders,
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const OrdersScreen())),
    );
    if (!api.configured) {
      return SubPage(
        title: title,
        children: [_Info(icon: Icons.storefront_outlined, text: l.storeNotSetUp)],
      );
    }
    final cfg = ref.watch(storeConfigProvider);
    return SubPage(
      title: title,
      trailing: orders,
      children: switch (cfg) {
        AsyncData(:final value) => _content(value),
        AsyncError(:final error) => [
          _Info(icon: Icons.cloud_off_rounded, text: storeErrorText(l, error)),
          GhostButton(
            label: l.storeRetry,
            icon: Icons.refresh_rounded,
            onPressed: () => ref.invalidate(storeConfigProvider),
          ),
        ],
        _ => [
          const Center(
            child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()),
          ),
        ],
      },
    );
  }

  List<Widget> _content(StoreConfig cfg) {
    final l = context.l10n;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final plans = [
      for (final p in cfg.plans)
        if (!_renew || (p.renewable && p.group == widget.renewGroup)) p,
    ];
    return [
      if (cfg.title.isNotEmpty || cfg.note.isNotEmpty || _renew)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (cfg.title.isNotEmpty && !_renew)
              Text(cfg.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            if (_renew || cfg.note.isNotEmpty)
              Text(_renew ? l.storeRenewHint : cfg.note, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      if (cfg.announce.isNotEmpty) AnnouncementBox(text: cfg.announce),
      if (!cfg.enabled)
        _Info(icon: Icons.storefront_outlined, text: l.storeClosed)
      else if (plans.isEmpty)
        _Info(icon: Icons.inventory_2_outlined, text: l.storeNoPlans)
      else
        for (final p in plans)
          _PlanCard(
            plan: p,
            specs: planSpecs(l, p, lang: lang, digits: digits),
            price: tomanText(l, p.priceToman, lang: lang, digits: digits),
            usdt: cfg.methods.contains('usdt') && p.priceUsdt != null ? l.storeUsdt(p.priceUsdt!) : null,
            busy: _busy,
            onBuy: () => _buy(cfg, p),
            action: _renew ? l.storeRenew : l.storeBuy,
          ),
      if (cfg.support.isNotEmpty)
        GhostButton(
          label: l.storeSupport,
          icon: Icons.support_agent_rounded,
          onPressed: () => launchUrl(Uri.parse(cfg.support), mode: LaunchMode.externalApplication),
        ),
    ];
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.specs,
    required this.price,
    required this.usdt,
    required this.busy,
    required this.onBuy,
    required this.action,
  });

  final StorePlan plan;
  final String specs;
  final String price;
  final String? usdt;
  final bool busy;
  final VoidCallback onBuy;
  final String action;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      highlighted: true,
      onTap: busy ? null : onBuy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(plan.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
              ),
              if (plan.note.isNotEmpty) AppBadge(plan.note, tone: BadgeTone.ok),
            ],
          ),
          const SizedBox(height: 2),
          Text(specs, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(price, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    if (usdt != null) Text(usdt!, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              SizedBox(
                width: 120,
                child: PrimaryButton(small: true, label: action, onPressed: busy ? null : onBuy),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        Icon(icon, color: context.tokens.tx, size: 26),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
