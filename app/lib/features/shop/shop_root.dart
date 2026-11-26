import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/settings/providers.dart';
import '../../core/shop/shop_api.dart' show ShopException;
import '../../core/shop/shop_models.dart';
import '../../core/shop/shop_prefs.dart';
import '../../core/shop/shop_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import '../store/shop_tab.dart' show ShopClosedPage;
import 'account_screens.dart';
import 'login_screen.dart';
import 'purchase_screens.dart';
import 'shop_widgets.dart';

void _push(BuildContext context, Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

/// The Shop tab when the account shop is open: it asks the server what is enabled (capabilities + kill switch), then
/// shows the public plans (no session) or the customer's home (session).
class ShopRoot extends ConsumerWidget {
  const ShopRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final caps = ref.watch(shopCapabilitiesProvider);
    final session = ref.watch(shopSessionProvider);
    return caps.when(
      loading: () => _frame(context, [
        const Padding(
          padding: EdgeInsets.all(40),
          child: Center(child: CircularProgressIndicator()),
        ),
      ]),
      error: (e, _) => _frame(context, [
        ShopNote(icon: Icons.cloud_off_rounded, text: shopErrorText(l, e), tone: ThemeTokens.err),
        const SizedBox(height: 10),
        GhostButton(
          label: l.storeRetry,
          icon: Icons.refresh_rounded,
          onPressed: () => ref.invalidate(shopCapabilitiesProvider),
        ),
      ]),
      data: (c) {
        if (!c.enabled) return ShopClosedPage(message: c.message);
        if (!session.loaded) {
          return _frame(context, [
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            ),
          ]);
        }
        return session.loggedIn ? ShopHome(caps: c) : ShopPublic(caps: c);
      },
    );
  }
}

Widget _frame(BuildContext context, List<Widget> children, {Widget? trailing}) => ListView(
  padding: EdgeInsets.fromLTRB(18, 8, 18, 24 + MediaQuery.paddingOf(context).bottom),
  children: [
    TopBar(title: context.l10n.navShop, showBack: false, trailing: trailing),
    ...children,
  ],
);

// ───────────────────────── not logged in ─────────────────────────

class ShopPublic extends ConsumerWidget {
  const ShopPublic({super.key, required this.caps});

  final ShopCapabilities caps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final plans = ref.watch(shopPlansProvider);
    final hasLogin = caps.loginMethods.any((m) => m != 'subscription');
    return _frame(context, [
      const SizedBox(height: 8),
      if (caps.announcement.isNotEmpty) ...[
        ShopNote(icon: Icons.campaign_outlined, text: caps.announcement),
        const SizedBox(height: 10),
      ],
      AppCard(
        highlighted: true,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
        child: Column(
          children: [
            Icon(Icons.storefront_rounded, size: 40, color: t.tx),
            const SizedBox(height: 8),
            Text(l.shopPublicTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(l.shopPublicBody, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            if (hasLogin)
              PrimaryButton(icon: Icons.login_rounded, label: l.shopLogin, onPressed: () => LoginScreen.open(context)),
            if (caps.loginMethods.contains('subscription')) ...[
              const SizedBox(height: 8),
              GhostButton(
                icon: Icons.vpn_key_outlined,
                label: l.shopHaveSub,
                onPressed: () => LoginScreen.open(context, shortcut: true),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 14),
      SectionLabel(l.shopPlansTitle),
      ShopAsync<List<ShopPlan>>(
        value: plans,
        onRetry: () => ref.invalidate(shopPlansProvider),
        builder: (all) {
          final shown = [
            for (final p in all)
              if (p.allows('new')) p,
          ];
          if (shown.isEmpty) return ShopNote(icon: Icons.inventory_2_outlined, text: l.storeNoPlans);
          return Column(
            children: [
              for (final p in shown) ...[
                ShopPlanCard(plan: p, action: l.storeBuy, onTap: () => startPurchase(context, ref, p)),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    ]);
  }
}

// ───────────────────────── logged in ─────────────────────────

class ShopHome extends ConsumerStatefulWidget {
  const ShopHome({super.key, required this.caps});

  final ShopCapabilities caps;

  @override
  ConsumerState<ShopHome> createState() => _ShopHomeState();
}

class _ShopHomeState extends ConsumerState<ShopHome> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final ok = await ref.read(shopUnlockedProvider.notifier).ensure(context.l10n.shopLockPrompt);
      if (ok && mounted) unawaited(ref.read(dashboardProvider.notifier).load());
    });
  }

  bool _locked() => ref.watch(shopAccountLockProvider) && !ref.watch(shopUnlockedProvider);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final caps = widget.caps;
    if (_locked()) {
      return _frame(context, [
        const SizedBox(height: 30),
        ShopNote(icon: Icons.lock_outline_rounded, text: l.shopLockedBody),
        const SizedBox(height: 12),
        PrimaryButton(
          icon: Icons.fingerprint_rounded,
          label: l.shopUnlock,
          onPressed: () async {
            final ok = await ref.read(shopUnlockedProvider.notifier).ensure(l.shopLockPrompt);
            if (ok && mounted) unawaited(ref.read(dashboardProvider.notifier).load());
          },
        ),
      ]);
    }
    final dash = ref.watch(dashboardProvider);
    final d = dash.dashboard;
    final session = ref.watch(shopSessionProvider);
    final modules = caps.nativeModules;
    final canBuy = modules.contains('plans') && !session.limited;
    return _frame(
      context,
      trailing: IconBox(
        icon: Icons.refresh_rounded,
        tooltip: l.storeRetry,
        onTap: () => ref.read(dashboardProvider.notifier).load(),
      ),
      [
        if (session.limited) ...[
          ShopNote(icon: Icons.info_outline_rounded, text: l.shopLimitedBanner, tone: ThemeTokens.warn),
          const SizedBox(height: 10),
        ],
        if (dash.fromCache && dash.updatedAt != null) ...[
          ShopNote(icon: Icons.history_rounded, text: l.shopLastUpdated(ref.shopDate(context, dash.updatedAt!))),
          const SizedBox(height: 10),
        ] else if (dash.errorCode != null && d == null) ...[
          ShopNote(
            icon: Icons.cloud_off_rounded,
            text: shopErrorText(l, ShopException(dash.errorCode!)),
            tone: ThemeTokens.err,
          ),
          const SizedBox(height: 10),
        ],
        if (dash.loading && d == null)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (d != null) ..._home(context, d, modules, canBuy),
        const SizedBox(height: 16),
        GhostButton(icon: Icons.logout_rounded, label: l.shopLogout, onPressed: () => _logout(context)),
      ],
    );
  }

  List<Widget> _home(BuildContext context, ShopDashboard d, List<String> modules, bool canBuy) {
    final l = context.l10n;
    final announce = d.announcement.isNotEmpty ? d.announcement : widget.caps.announcement;
    return [
      if (announce.isNotEmpty) ...[ShopNote(icon: Icons.campaign_outlined, text: announce), const SizedBox(height: 10)],
      AppCard(
        highlighted: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              d.customer.name.isEmpty ? d.customer.phone : l.shopHello(d.customer.name),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            if (modules.contains('wallet')) ...[
              const SizedBox(height: 6),
              Text(l.shopBalance, style: Theme.of(context).textTheme.bodySmall),
              Text(
                ref.shopMoney(context, d.walletBalance, d.walletCurrency),
                key: const Key('shop-home-balance'),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (canBuy) _Quick(Icons.shopping_bag_outlined, l.shopActBuy, () => _push(context, const PlansScreen())),
          if (modules.contains('wallet') && !ref.read(shopSessionProvider).limited)
            _Quick(Icons.add_card_rounded, l.shopTopUp, () => _push(context, const WalletScreen())),
          if (modules.contains('orders'))
            _Quick(Icons.receipt_long_rounded, l.storeMyOrders, () => _push(context, const ShopOrdersScreen())),
          if (modules.contains('tickets'))
            _Quick(Icons.support_agent_rounded, l.storeSupport, () => _push(context, const TicketsScreen())),
          if (modules.contains('referral'))
            _Quick(Icons.group_add_outlined, l.shopActInvite, () => _push(context, const ReferralScreen())),
        ],
      ),
      const SizedBox(height: 14),
      SectionLabel(l.shopSubsTitle),
      if (d.subscriptions.isEmpty) ShopNote(icon: Icons.vpn_key_off_outlined, text: l.shopNoSubs),
      for (final s in d.subscriptions) ...[_SubCard(sub: s, canRenew: canBuy), const SizedBox(height: 10)],
      const SizedBox(height: 6),
      SectionLabel(l.shopMore),
      ListGroup(
        children: [
          if (modules.contains('orders'))
            ListRow(
              leading: Icons.receipt_long_rounded,
              title: l.storeMyOrders,
              onTap: () => _push(context, const ShopOrdersScreen()),
            ),
          if (modules.contains('wallet'))
            ListRow(
              leading: Icons.account_balance_wallet_outlined,
              title: l.shopWallet,
              onTap: () => _push(context, const WalletScreen()),
            ),
          if (modules.contains('tickets'))
            ListRow(
              leading: Icons.support_agent_rounded,
              title: l.shopTickets,
              trailing: d.unreadTickets > 0 ? AppBadge(ref.shopNumber(context, d.unreadTickets)) : null,
              onTap: () => _push(context, const TicketsScreen()),
            ),
          if (modules.contains('referral'))
            ListRow(
              leading: Icons.group_add_outlined,
              title: l.shopReferral,
              onTap: () => _push(context, const ReferralScreen()),
            ),
          if (modules.contains('profile'))
            ListRow(
              leading: Icons.person_outline_rounded,
              title: l.shopProfile,
              onTap: () => _push(context, const ProfileScreen()),
            ),
          if (modules.contains('devices'))
            ListRow(
              leading: Icons.devices_rounded,
              title: l.shopDevices,
              onTap: () => _push(context, const DevicesScreen()),
            ),
          for (final m in widget.caps.webModules)
            ListRow(
              leading: Icons.open_in_browser_rounded,
              title: m.title(context.lang).isEmpty || m.title(context.lang) == m.id
                  ? l.shopOpenWeb
                  : m.title(context.lang),
              subtitle: m.title(context.lang) == m.id || m.title(context.lang).isEmpty ? m.id : l.shopOpenWeb,
              onTap: () =>
                  _push(context, ShopWebScreen(title: m.title(context.lang), path: m.path.isEmpty ? '/' : m.path)),
            ),
        ],
      ),
    ];
  }

  Future<void> _logout(BuildContext context) async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.shopLogout),
        content: Text(l.shopLogoutBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.commonCancel)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.shopLogout)),
        ],
      ),
    );
    if (yes == true) await ref.read(shopSessionProvider.notifier).logout();
  }
}

class _Quick extends StatelessWidget {
  const _Quick(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 104,
    child: AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        children: [
          Icon(icon, color: context.tokens.tx, size: 24),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}

class _SubCard extends ConsumerWidget {
  const _SubCard({required this.sub, required this.canRenew});

  final AccountSubscription sub;
  final bool canRenew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final digits = ref.watch(digitsProvider);
    final now = ref.watch(shopClockProvider)();
    final days = sub.daysLeft(now);
    String bytes(int b) => formatBytes(b, lang: context.lang, digits: digits);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(sub.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              AppBadge(
                sub.active ? l.shopSubActive : l.shopSubExpired,
                tone: sub.active ? BadgeTone.ok : BadgeTone.off,
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (sub.unlimited)
            Text(l.storeUnlimitedData, style: Theme.of(context).textTheme.bodySmall)
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: sub.usedFraction, minHeight: 6),
            ),
            const SizedBox(height: 4),
            Text(
              l.shopUsage(bytes(sub.usedBytes), bytes(sub.totalBytes)),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          if (days != null)
            Text(
              days > 0 ? l.shopDaysLeft(ref.shopNumber(context, days)) : l.shopSubExpired,
              key: const Key('shop-days-left'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (canRenew) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (sub.renewable)
                  Expanded(
                    child: PrimaryButton(
                      label: l.storeRenew,
                      small: true,
                      onPressed: () => _push(context, PlansScreen(kind: 'renew', subscription: sub)),
                    ),
                  ),
                if (sub.renewable) const SizedBox(width: 8),
                Expanded(
                  child: GhostButton(
                    label: l.shopUpgrade,
                    onPressed: () => _push(context, PlansScreen(kind: 'addon', subscription: sub)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
