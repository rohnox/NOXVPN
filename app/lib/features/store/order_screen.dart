import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format/formatters.dart';
import '../../core/settings/providers.dart';
import '../../core/store/store_controller.dart';
import '../../core/store/store_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import 'store_screen.dart';
import 'store_texts.dart';

/// Reads the receipt photo (overridden in tests).
typedef ReceiptPicker = Future<List<int>?> Function();

final receiptPickerProvider = Provider<ReceiptPicker>(
  (ref) => () async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2000, imageQuality: 85);
    return f?.readAsBytes();
  },
);

/// Design boards 36 (card), 36b (USDT) and 37 (done): one order, refreshed every few seconds
/// while it is still open.
class OrderScreen extends ConsumerStatefulWidget {
  const OrderScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  Timer? _poll, _tick;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
    _poll = Timer.periodic(const Duration(seconds: 5), (_) {
      final o = ref.read(ordersProvider)[widget.orderId];
      if (o == null || o.status.open) _refresh();
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      final o = ref.read(ordersProvider)[widget.orderId];
      if (mounted && o?.status == OrderStatus.pending) setState(() {});
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      await ref.read(ordersProvider.notifier).refresh(widget.orderId);
      if (mounted && _error != null) setState(() => _error = null);
    } on Object catch (e) {
      if (mounted) setState(() => _error = storeErrorText(context.l10n, e));
    }
  }

  Future<void> _run(Future<void> Function() f) async {
    setState(() => _busy = true);
    try {
      await f();
      if (mounted) setState(() => _error = null);
    } on Object catch (e) {
      if (mounted) setState(() => _error = storeErrorText(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendReceipt() async {
    final bytes = await ref.read(receiptPickerProvider)();
    if (bytes == null || !mounted) return;
    await _run(() => ref.read(ordersProvider.notifier).uploadReceipt(widget.orderId, bytes));
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.storeCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final o = ref.watch(ordersProvider)[widget.orderId];
    return SubPage(
      title: l.storeOrderTitle(widget.orderId),
      children: [
        if (o == null)
          _error == null
              ? const Center(
                  child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()),
                )
              : _Note(icon: Icons.cloud_off_rounded, text: _error!, tone: ThemeTokens.err)
        else ...[
          ..._body(o),
          if (_error != null) Text(_error!, style: const TextStyle(color: ThemeTokens.err)),
        ],
      ],
    );
  }

  List<Widget> _body(StoreOrder o) {
    final l = context.l10n;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    String n(String s) => localizeDigits(s, lang, digits);
    final summary = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(o.plan.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              AppBadge(
                orderStatusText(l, o.status),
                tone: switch (o.status) {
                  OrderStatus.done => BadgeTone.ok,
                  OrderStatus.rejected || OrderStatus.expired || OrderStatus.canceled => BadgeTone.off,
                  _ => BadgeTone.warn,
                },
              ),
            ],
          ),
          Text(
            planSpecs(l, o.plan, lang: lang, digits: digits),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(
            '${l.storeOrderLabel}: ${o.id}',
            style: Theme.of(context).textTheme.bodySmall,
            textDirection: TextDirection.ltr,
          ),
        ],
      ),
    );
    return switch (o.status) {
      OrderStatus.pending when o.method == 'card' => [summary, ..._card(o, n)],
      OrderStatus.pending => [summary, ..._usdt(o, n)],
      OrderStatus.review => [summary, _Note(icon: Icons.hourglass_top_rounded, text: l.storeReview, spinner: true)],
      OrderStatus.paid => [summary, _Note(icon: Icons.build_circle_outlined, text: l.storePaid, spinner: true)],
      OrderStatus.failed => [
        summary,
        _Note(icon: Icons.build_circle_outlined, text: l.storeFailed, tone: ThemeTokens.warn),
      ],
      OrderStatus.done => _done(o),
      OrderStatus.rejected => [
        summary,
        _Note(icon: Icons.block_rounded, text: l.storeRejected(rejectReasonText(l, o.reason)), tone: ThemeTokens.err),
        ..._support(),
      ],
      OrderStatus.expired || OrderStatus.canceled => [
        summary,
        _Note(icon: Icons.timer_off_outlined, text: o.status == OrderStatus.expired ? l.storeExpired : l.storeCanceled),
        PrimaryButton(
          label: l.storeNewOrder,
          onPressed: () =>
              Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const StoreScreen())),
        ),
      ],
    };
  }

  String _left(StoreOrder o, String Function(String) n) {
    final d = o.expiresAt.difference(ref.read(clockProvider)());
    if (d.isNegative) return n('0:00');
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    final t = h > 0
        ? '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'
        : '$m:${s.toString().padLeft(2, '0')}';
    return n(t);
  }

  List<Widget> _card(StoreOrder o, String Function(String) n) {
    final l = context.l10n;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final card = o.cardNumber ?? '';
    final grouped = [for (var i = 0; i < card.length; i += 4) card.substring(i, (i + 4).clamp(0, card.length))]
        .join(' ');
    return [
      Text(l.storeCardStep),
      _CopyBox(
        label: l.storeAmount,
        value: tomanText(l, o.amountToman, lang: lang, digits: digits),
        onCopy: () => _copy('${o.amountToman}'),
        big: true,
      ),
      _CopyBox(
        label: l.storeCardNumber,
        value: grouped,
        ltr: true,
        onCopy: () => _copy(card),
        extra: [
          if (o.cardHolder != null) l.storeCardHolder(o.cardHolder!),
          if (o.cardBank != null) l.storeCardBank(o.cardBank!),
        ],
      ),
      Text(l.storeTimeLeft(_left(o, n)), style: Theme.of(context).textTheme.bodySmall),
      PrimaryButton(
        label: _busy ? l.storeSending : l.storeSendReceipt,
        icon: Icons.photo_library_outlined,
        onPressed: _busy ? null : _sendReceipt,
      ),
      GhostButton(
        label: l.storeCancel,
        onPressed: _busy ? null : () => _run(() => ref.read(ordersProvider.notifier).cancel(o.id)),
      ),
    ];
  }

  List<Widget> _usdt(StoreOrder o, String Function(String) n) {
    final l = context.l10n;
    final t = context.tokens;
    final wallet = o.wallet ?? '';
    return [
      Text(l.storeUsdtStep),
      _CopyBox(
        label: l.storeAmount,
        value: '${o.amountUsdt} USDT',
        ltr: true,
        big: true,
        onCopy: () => _copy(o.amountUsdt ?? ''),
      ),
      _CopyBox(label: l.storeWallet, value: wallet, ltr: true, onCopy: () => _copy(wallet)),
      if (wallet.isNotEmpty)
        Center(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: QrImageView(data: wallet, size: 170, backgroundColor: Colors.white),
          ),
        ),
      Row(
        children: [
          SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: t.tx)),
          const SizedBox(width: 10),
          Expanded(child: Text(l.storeWaitingPayment)),
          Text(l.storeTimeLeft(_left(o, n)), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      GhostButton(
        label: l.storeCancel,
        onPressed: _busy ? null : () => _run(() => ref.read(ordersProvider.notifier).cancel(o.id)),
      ),
    ];
  }

  List<Widget> _done(StoreOrder o) {
    final l = context.l10n;
    final t = context.tokens;
    final applied = ref.read(ordersProvider.notifier).applied(o.id);
    return [
      const SizedBox(height: 10),
      Icon(Icons.verified_rounded, size: 72, color: t.tx),
      Text(
        o.isRenew ? l.storeRenewDone : l.storeDone,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      ),
      Text(o.isRenew ? l.storeRenewDoneBody : l.storeDoneBody, textAlign: TextAlign.center),
      if (!applied) _Note(icon: Icons.sync_problem_rounded, text: l.storeNotAddedYet, tone: ThemeTokens.warn),
      if (o.subUrl != null)
        _CopyBox(label: l.storeYourLink, value: o.subUrl!, ltr: true, onCopy: () => _copy(o.subUrl!)),
      PrimaryButton(label: l.storeGoHome, onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst)),
    ];
  }

  List<Widget> _support() {
    final l = context.l10n;
    final cfg = ref.watch(storeConfigProvider).value;
    final url = cfg?.support ?? '';
    return [
      if (url.isNotEmpty)
        GhostButton(
          label: l.storeSupport,
          icon: Icons.support_agent_rounded,
          onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        ),
    ];
  }
}

class _CopyBox extends StatelessWidget {
  const _CopyBox({
    required this.label,
    required this.value,
    required this.onCopy,
    this.ltr = false,
    this.big = false,
    this.extra = const [],
  });

  final String label;
  final String value;
  final VoidCallback onCopy;
  final bool ltr;
  final bool big;
  final List<String> extra;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      highlighted: big,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                SelectableText(
                  value,
                  textDirection: ltr ? TextDirection.ltr : null,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: big ? 20 : 15, letterSpacing: ltr ? .5 : 0),
                ),
                for (final e in extra) Text(e, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconBox(icon: Icons.copy_rounded, tooltip: l.storeCopy, onTap: onCopy),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text, this.tone, this.spinner = false});

  final IconData icon;
  final String text;
  final Color? tone;
  final bool spinner;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      child: Row(
        children: [
          if (spinner)
            SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: t.tx))
          else
            Icon(icon, color: tone ?? t.tx, size: 26),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
