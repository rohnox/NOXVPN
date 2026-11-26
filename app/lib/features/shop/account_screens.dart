import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/device/device_providers.dart';
import '../../core/format/formatters.dart';
import '../../core/shop/shop_api.dart';
import '../../core/shop/shop_config.dart' show shopWebAllowed;
import '../../core/shop/shop_flow.dart';
import '../../core/shop/shop_models.dart';
import '../../core/shop/shop_state.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/widgets.dart';
import 'purchase_screens.dart';
import 'shop_secure_scope.dart';
import 'shop_webview.dart';
import 'shop_widgets.dart';

void _push(BuildContext context, Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

// ───────────────────────── orders ─────────────────────────

final _ordersListProvider = FutureProvider.autoDispose<List<ShopOrder>>((ref) async {
  final c = ref.read(shopOrdersProvider.notifier);
  await c.loadAll();
  return ref.read(shopOrdersProvider).values.toList()
    ..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
}, retry: shopNoRetry);

class ShopOrdersScreen extends ConsumerWidget {
  const ShopOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return SubPage(
      title: l.storeMyOrders,
      children: [
        ShopAsync<List<ShopOrder>>(
          value: ref.watch(_ordersListProvider),
          onRetry: () => ref.invalidate(_ordersListProvider),
          builder: (orders) {
            if (orders.isEmpty) return ShopNote(icon: Icons.receipt_long_outlined, text: l.storeNoOrders);
            return ListGroup(
              children: [
                for (final o in orders)
                  ListRow(
                    leading: Icons.receipt_long_rounded,
                    title: o.isTopup ? l.shopTopUp : o.planTitle,
                    subtitle:
                        '${ref.shopMoney(context, o.amount, o.currency)} · ${o.createdAt == null ? '' : ref.shopDate(context, o.createdAt!)}',
                    trailing: AppBadge(shopOrderStatusText(l, o.status), tone: shopStatusTone(o.status)),
                    onTap: () => _push(context, ShopOrderScreen(orderId: o.id)),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ───────────────────────── wallet ─────────────────────────

final _walletProvider = FutureProvider.autoDispose<WalletInfo>(
  (ref) => ref.read(shopApiProvider).wallet(),
  retry: shopNoRetry,
);

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return SubPage(
      title: l.shopWallet,
      children: [
        ShopAsync<WalletInfo>(
          value: ref.watch(_walletProvider),
          onRetry: () => ref.invalidate(_walletProvider),
          builder: (w) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                highlighted: true,
                child: Column(
                  children: [
                    Text(l.shopBalance, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      ref.shopMoney(context, w.balance, w.currency),
                      key: const Key('shop-balance'),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      icon: Icons.add_card_rounded,
                      label: l.shopTopUp,
                      onPressed: () => _topUp(context, ref),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionLabel(l.shopTransactions),
              if (w.transactions.isEmpty)
                ShopNote(icon: Icons.history_rounded, text: l.shopNoTransactions)
              else
                ListGroup(
                  children: [
                    for (final t in w.transactions)
                      ListRow(
                        leading: t.amount >= 0 ? Icons.south_west_rounded : Icons.north_east_rounded,
                        title: _txTitle(l, t),
                        subtitle: t.at == null ? null : ref.shopDate(context, t.at!),
                        chevron: false,
                        trailing: Text(
                          '${t.amount >= 0 ? '+' : '-'}${ref.shopMoney(context, t.amount.abs(), w.currency)}',
                          style: TextStyle(fontWeight: FontWeight.w700, color: t.amount >= 0 ? ThemeTokens.ok : null),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _txTitle(AppLocalizations l, WalletTx t) => switch (t.kind) {
    'topup' => l.shopTxTopup,
    'purchase' => l.shopTxPurchase,
    'refund' => l.shopTxRefund,
    'reward' => l.shopTxReward,
    _ => t.note.isNotEmpty ? t.note : l.shopTransactions,
  };

  Future<void> _topUp(BuildContext context, WidgetRef ref) async {
    final order = await Navigator.of(context).push<ShopOrder>(MaterialPageRoute(builder: (_) => const TopUpScreen()));
    if (order != null && context.mounted) {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ShopOrderScreen(orderId: order.id)));
      ref.invalidate(_walletProvider);
    }
  }
}

class TopUpScreen extends ConsumerStatefulWidget {
  const TopUpScreen({super.key});

  @override
  ConsumerState<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends ConsumerState<TopUpScreen> {
  final _amount = TextEditingController();
  String? _method;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final st = ref.watch(shopTopUpProvider);
    final caps = ref.watch(shopCapabilitiesProvider).value;
    final methods = [
      for (final m in caps?.paymentMethods ?? const <String>[])
        if (m != 'wallet' && const {'card', 'gateway', 'crypto'}.contains(m)) m,
    ];
    final method = _method ?? (methods.length == 1 ? methods.first : null);
    return ShopSecureScope(
      child: SubPage(
        title: l.shopTopUp,
        children: [
          ShopField(controller: _amount, label: l.shopTopUpAmount, keyboard: TextInputType.number, ltr: true),
          SectionLabel(l.storePayWith),
          for (final m in methods) ...[
            AppCard(
              highlighted: method == m,
              onTap: () => setState(() => _method = m),
              child: Text(switch (m) {
                'card' => l.shopMethodCard,
                'gateway' => l.shopMethodGateway,
                _ => l.shopMethodCrypto,
              }, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 8),
          ],
          if (st.errorCode != null)
            ShopNote(
              icon: Icons.error_outline_rounded,
              text: shopErrorText(l, ShopException(st.errorCode!)),
              tone: ThemeTokens.err,
            ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: l.shopPay,
            onPressed: st.submitting || method == null
                ? null
                : () async {
                    final amount = int.tryParse(normalizeDigits(_amount.text.trim())) ?? 0;
                    if (amount <= 0) {
                      shopSnack(context, l.shopErrValidation);
                      return;
                    }
                    final o = await ref.read(shopTopUpProvider.notifier).submit(amount: amount, method: method);
                    if (o != null && context.mounted) Navigator.of(context).pop(o);
                  },
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── tickets ─────────────────────────

final _ticketsProvider = FutureProvider.autoDispose<List<TicketSummary>>((ref) => ref.read(shopApiProvider).tickets());

class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return SubPage(
      title: l.shopTickets,
      trailing: IconBox(
        icon: Icons.add_rounded,
        tooltip: l.shopNewTicket,
        onTap: () async {
          await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NewTicketScreen()));
          ref.invalidate(_ticketsProvider);
        },
      ),
      children: [
        ShopAsync<List<TicketSummary>>(
          value: ref.watch(_ticketsProvider),
          onRetry: () => ref.invalidate(_ticketsProvider),
          builder: (tickets) {
            if (tickets.isEmpty) return ShopNote(icon: Icons.support_agent_rounded, text: l.shopNoTickets);
            return ListGroup(
              children: [
                for (final t in tickets)
                  ListRow(
                    leading: t.unread ? Icons.mark_email_unread_outlined : Icons.mail_outline_rounded,
                    title: t.subject,
                    subtitle: _status(l, t.status),
                    onTap: () async {
                      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TicketScreen(id: t.id)));
                      ref.invalidate(_ticketsProvider);
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

String _status(AppLocalizations l, String s) => switch (s) {
  'answered' => l.shopTicketAnswered,
  'closed' => l.shopTicketClosed,
  _ => l.shopTicketOpen,
};

class NewTicketScreen extends ConsumerStatefulWidget {
  const NewTicketScreen({super.key});

  @override
  ConsumerState<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends ConsumerState<NewTicketScreen> {
  final _subject = TextEditingController();
  final _message = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final t = await ref.read(shopApiProvider).newTicket(subject: _subject.text.trim(), message: _message.text.trim());
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => TicketScreen(id: t.id)));
    } on ShopException catch (e) {
      if (mounted) setState(() => _error = shopErrorText(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SubPage(
      title: l.shopNewTicket,
      children: [
        ShopField(controller: _subject, label: l.shopTicketSubject),
        ShopField(controller: _message, label: l.shopTicketMessage, maxLines: 6),
        if (_error != null) ShopNote(icon: Icons.error_outline_rounded, text: _error!, tone: ThemeTokens.err),
        const SizedBox(height: 8),
        PrimaryButton(label: l.shopTicketSend, onPressed: _busy ? null : _send),
      ],
    );
  }
}

class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  final _text = TextEditingController();
  Ticket? _ticket;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final t = await ref.read(shopApiProvider).ticket(widget.id);
      if (mounted) setState(() => _ticket = t);
    } on ShopException catch (e) {
      if (mounted) setState(() => _error = shopErrorText(context.l10n, e));
    }
  }

  Future<void> _reply() async {
    final msg = _text.text.trim();
    if (msg.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final t = await ref.read(shopApiProvider).reply(widget.id, msg);
      _text.clear();
      if (mounted) {
        setState(() {
          _ticket = t;
          _error = null;
        });
      }
    } on ShopException catch (e) {
      if (mounted) setState(() => _error = shopErrorText(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = _ticket;
    return SubPage(
      title: t?.subject ?? l.shopTickets,
      children: [
        if (t == null)
          _error == null
              ? const Center(
                  child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()),
                )
              : ShopNote(icon: Icons.cloud_off_rounded, text: _error!, tone: ThemeTokens.err)
        else ...[
          for (final m in t.messages) ...[
            Align(
              alignment: m.fromStaff ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .8),
                child: AppCard(
                  highlighted: !m.fromStaff,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.fromStaff ? l.shopFromStaff : l.shopFromYou, style: Theme.of(context).textTheme.bodySmall),
                      Text(m.text),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (_error != null) ShopNote(icon: Icons.error_outline_rounded, text: _error!, tone: ThemeTokens.err),
          if (t.closed)
            ShopNote(icon: Icons.lock_outline_rounded, text: l.shopTicketClosed)
          else ...[
            ShopField(controller: _text, label: l.shopTicketReply, maxLines: 4),
            PrimaryButton(label: l.shopTicketSend, onPressed: _busy ? null : _reply),
          ],
        ],
      ],
    );
  }
}

// ───────────────────────── referral ─────────────────────────

final _referralProvider = FutureProvider.autoDispose<ReferralInfo>(
  (ref) => ref.read(shopApiProvider).referral(),
  retry: shopNoRetry,
);

class ReferralScreen extends ConsumerWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return SubPage(
      title: l.shopReferral,
      children: [
        ShopAsync<ReferralInfo>(
          value: ref.watch(_referralProvider),
          onRetry: () => ref.invalidate(_referralProvider),
          builder: (r) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (r.text.isNotEmpty) ShopNote(icon: Icons.card_giftcard_rounded, text: r.text),
              const SizedBox(height: 10),
              ListGroup(
                children: [
                  ListRow(
                    leading: Icons.tag_rounded,
                    title: l.shopReferralCode,
                    subtitle: r.code,
                    chevron: false,
                    trailing: IconButton(
                      tooltip: l.storeCopy,
                      icon: const Icon(Icons.copy_rounded, size: 20),
                      onPressed: () => shopCopy(context, r.code),
                    ),
                  ),
                  if (r.link.isNotEmpty)
                    ListRow(
                      leading: Icons.link_rounded,
                      title: l.shopReferralLink,
                      subtitle: r.link,
                      chevron: false,
                      trailing: IconButton(
                        tooltip: l.storeCopy,
                        icon: const Icon(Icons.copy_rounded, size: 20),
                        onPressed: () => shopCopy(context, r.link),
                      ),
                    ),
                  ListRow(
                    leading: Icons.group_add_outlined,
                    title: l.shopReferralInvited(ref.shopNumber(context, r.invited)),
                    chevron: false,
                  ),
                  ListRow(
                    leading: Icons.savings_outlined,
                    title: l.shopReferralEarned(ref.shopMoney(context, r.rewardTotal, r.currency)),
                    chevron: false,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── profile ─────────────────────────

final _profileProvider = FutureProvider.autoDispose<ShopProfile>(
  (ref) => ref.read(shopApiProvider).profile(),
  retry: shopNoRetry,
);

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _current = TextEditingController();
  final _next = TextEditingController();
  bool _filled = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _email, _current, _next]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() f, {String? ok}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
      if (ok != null && mounted) shopSnack(context, ok);
    } on ShopException catch (e) {
      if (mounted) setState(() => _error = shopErrorText(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ShopSecureScope(
      child: SubPage(
        title: l.shopProfile,
        children: [
          ShopAsync<ShopProfile>(
            value: ref.watch(_profileProvider),
            onRetry: () => ref.invalidate(_profileProvider),
            builder: (p) {
              if (!_filled) {
                _filled = true;
                _name.text = p.name;
                _email.text = p.email;
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (p.phone.isNotEmpty)
                    ListGroup(
                      children: [
                        ListRow(
                          leading: Icons.phone_outlined,
                          title: l.shopLoginPhone,
                          subtitle: p.phone,
                          chevron: false,
                        ),
                      ],
                    ),
                  const SizedBox(height: 10),
                  ShopField(controller: _name, label: l.shopName),
                  ShopField(controller: _email, label: l.shopEmail, keyboard: TextInputType.emailAddress, ltr: true),
                  PrimaryButton(
                    label: l.commonSave,
                    onPressed: _busy
                        ? null
                        : () => _run(() async {
                            await ref
                                .read(shopApiProvider)
                                .updateProfile(name: _name.text.trim(), email: _email.text.trim());
                            ref.invalidate(_profileProvider);
                          }, ok: l.shopSaved),
                  ),
                  const SizedBox(height: 16),
                  SectionLabel(l.shopChangePassword),
                  if (p.hasPassword) ShopField(controller: _current, label: l.shopCurrentPassword, obscure: true),
                  ShopField(controller: _next, label: l.shopNewPassword, obscure: true),
                  GhostButton(
                    label: l.shopChangePassword,
                    onPressed: _busy
                        ? null
                        : () => _run(() async {
                            await ref
                                .read(shopApiProvider)
                                .changePassword(current: p.hasPassword ? _current.text : null, next: _next.text);
                            _current.clear();
                            _next.clear();
                            ref.invalidate(_profileProvider);
                          }, ok: l.shopSaved),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    ShopNote(icon: Icons.error_outline_rounded, text: _error!, tone: ThemeTokens.err),
                  ],
                  if (p.canDelete) ...[
                    const SizedBox(height: 16),
                    GhostButton(
                      icon: Icons.delete_outline_rounded,
                      label: l.shopDeleteAccount,
                      onPressed: _busy ? null : _confirmDelete,
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.shopDeleteAccount),
        content: Text(l.shopDeleteBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.commonCancel)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.commonDelete)),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _run(() => ref.read(shopApiProvider).requestDeletion(), ok: l.shopDeleteSent);
  }
}

// ───────────────────────── devices and sessions ─────────────────────────

final _sessionsProvider = FutureProvider.autoDispose<List<ShopSession>>((ref) => ref.read(shopApiProvider).sessions());

class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final me = ref.watch(deviceInfoProvider).value;
    return SubPage(
      title: l.shopDevices,
      children: [
        if (me != null)
          ListGroup(
            children: [
              ListRow(
                leading: Icons.smartphone_rounded,
                title: l.settingsThisDevice,
                subtitle: '${me.model} · ${me.osName} ${me.osVersion}',
                chevron: false,
              ),
            ],
          ),
        const SizedBox(height: 12),
        SectionLabel(l.shopSessions),
        ShopAsync<List<ShopSession>>(
          value: ref.watch(_sessionsProvider),
          onRetry: () => ref.invalidate(_sessionsProvider),
          builder: (sessions) {
            if (sessions.isEmpty) return ShopNote(icon: Icons.devices_other_rounded, text: l.shopNoSessions);
            return ListGroup(
              children: [
                for (final s in sessions)
                  ListRow(
                    leading: Icons.devices_rounded,
                    title: s.deviceModel.isEmpty ? s.os : s.deviceModel,
                    subtitle: s.lastSeenAt == null ? s.os : l.shopLastSeen(ref.shopDate(context, s.lastSeenAt!)),
                    chevron: false,
                    trailing: s.current
                        ? AppBadge(l.settingsThisDevice, tone: BadgeTone.ok)
                        : IconButton(
                            tooltip: l.shopEndSession,
                            icon: const Icon(Icons.logout_rounded, size: 20),
                            onPressed: () async {
                              try {
                                await ref.read(shopApiProvider).endSession(s.id);
                              } on ShopException catch (e) {
                                if (context.mounted) shopSnack(context, shopErrorText(l, e));
                              }
                              ref.invalidate(_sessionsProvider);
                            },
                          ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ───────────────────────── website (WebView) ─────────────────────────

/// A page of the website inside the app, opened with a one-time link from the API. Only the brand's web domains load.
class ShopWebScreen extends ConsumerStatefulWidget {
  const ShopWebScreen({super.key, required this.title, required this.path, this.url});

  final String title, path;

  /// A fixed public address (the website's "forgot password" page): opened as it is, without asking the API for a
  /// one-time link, and only if it is on one of the brand's web domains.
  final Uri? url;

  @override
  ConsumerState<ShopWebScreen> createState() => _ShopWebScreenState();
}

class _ShopWebScreenState extends ConsumerState<ShopWebScreen> {
  Uri? _start;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final fixed = widget.url;
    if (fixed != null) {
      if (!shopWebAllowed(fixed, ref.read(shopWebDomainsProvider))) {
        setState(() => _error = context.l10n.shopWebBlocked);
      } else {
        setState(() => _start = fixed);
      }
      return;
    }
    try {
      final link = await ref.read(shopApiProvider).webLink(widget.path);
      if (!mounted) return;
      final u = Uri.tryParse(link.url);
      if (u == null || !shopWebAllowed(u, ref.read(shopWebDomainsProvider))) {
        setState(() => _error = context.l10n.shopWebBlocked);
        return;
      }
      setState(() => _start = u);
    } on ShopException catch (e) {
      if (mounted) setState(() => _error = shopErrorText(context.l10n, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final build = ref.watch(shopWebBuilderProvider);
    return Scaffold(
      body: ThemedBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
                child: TopBar(title: widget.title),
              ),
              Expanded(
                child: _start != null
                    ? build(
                        context,
                        _start!,
                        (u) => shopWebAllowed(u, ref.read(shopWebDomainsProvider)),
                        (u) => unawaited(openExternalLink(u)),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(18),
                        child: _error != null
                            ? ShopNote(icon: Icons.block_rounded, text: _error!, tone: ThemeTokens.err)
                            : const Center(child: CircularProgressIndicator()),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
