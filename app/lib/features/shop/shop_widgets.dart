import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/settings/providers.dart';
import '../../core/shop/shop_api.dart';
import '../../core/shop/shop_models.dart';
import '../../core/shop/shop_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/widgets.dart';

/// A localized text for a shop error. Only the stable code is looked at: nothing the server wrote is shown.
String shopErrorText(AppLocalizations l, Object e) {
  final x = e is ShopException ? e : const ShopException('unknown');
  return switch (x.code) {
    'network' => l.storeErrNetwork,
    'unauthorized' || 'session_revoked' => l.shopErrSession,
    'invalid_credentials' => l.shopErrCredentials,
    'invalid_code' => l.shopErrCode,
    'code_expired' => l.shopErrCodeExpired,
    'rate_limited' => l.shopErrRate(x.retryAfter ?? 60),
    'limited_session' => l.shopErrLimited,
    'shop_disabled' => l.shopDevBody,
    'plan_unavailable' || 'method_unavailable' => l.storeErrUnavailable,
    'coupon_invalid' => l.shopErrCoupon,
    'insufficient_balance' => l.shopErrBalance,
    'order_closed' || 'order_expired' || 'order_not_found' => l.storeErrOrderClosed,
    'receipt_too_large' => l.storeErrReceipt,
    'validation_failed' => l.shopErrValidation,
    'not_configured' || 'bad_answer' => l.shopErrAnswer,
    _ => l.storeErrGeneric(x.code),
  };
}

String shopOrderStatusText(AppLocalizations l, ShopOrderStatus s) => switch (s) {
  ShopOrderStatus.pending => l.storeStPending,
  ShopOrderStatus.awaitingConfirmation => l.storeStReview,
  ShopOrderStatus.paid => l.storeStPaid,
  ShopOrderStatus.completed => l.storeStDone,
  ShopOrderStatus.rejected => l.storeStRejected,
  ShopOrderStatus.expired => l.storeStExpired,
};

BadgeTone shopStatusTone(ShopOrderStatus s) => switch (s) {
  ShopOrderStatus.completed => BadgeTone.ok,
  ShopOrderStatus.rejected || ShopOrderStatus.expired => BadgeTone.off,
  _ => BadgeTone.warn,
};

/// Helpers that need the language, the digit setting and the server's currency.
extension ShopFormat on WidgetRef {
  /// "250,000 Toman" with the app's digit style and the symbol the server names for its currency.
  String shopMoney(BuildContext context, int amount, [String? currency]) {
    final caps = watch(shopCapabilitiesProvider).value;
    final cur = caps?.currency;
    final lang = context.lang;
    final digits = watch(digitsProvider);
    final n = formatNumber(amount, lang: lang, digits: digits, decimals: cur?.decimals ?? 0);
    final sym = cur != null && (currency == null || currency.isEmpty || currency == cur.code)
        ? cur.symbol(lang)
        : (currency ?? '');
    return sym.isEmpty ? n : '$n $sym';
  }

  String shopNumber(BuildContext context, num v) => formatNumber(v, lang: context.lang, digits: watch(digitsProvider));

  String shopDate(BuildContext context, DateTime d) =>
      formatDate(d, lang: context.lang, calendar: watch(calendarProvider), digits: watch(digitsProvider));
}

/// "30 GB · 30 days · 2 devices"
String shopPlanSpecs(AppLocalizations l, ShopPlan p, {required String lang, required DigitStyle digits}) {
  String n(num v) => formatNumber(v, lang: lang, digits: digits, decimals: v == v.roundToDouble() ? 0 : 1);
  return [
    p.trafficGb > 0 ? l.storeGb(n(p.trafficGb)) : l.storeUnlimitedData,
    p.days > 0 ? l.storeDays(p.days, n(p.days)) : l.storeNoTimeLimit,
    if (p.deviceLimit > 0) l.storeUsers(n(p.deviceLimit)),
  ].join(' · ');
}

void shopSnack(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

void shopCopy(BuildContext context, String text) {
  Clipboard.setData(ClipboardData(text: text));
  shopSnack(context, context.l10n.storeCopied);
}

/// An icon + text box (notes, errors, "waiting").
class ShopNote extends StatelessWidget {
  const ShopNote({super.key, required this.icon, required this.text, this.tone, this.spinner = false});

  final IconData icon;
  final String text;
  final Color? tone;
  final bool spinner;

  @override
  Widget build(BuildContext context) {
    final c = tone ?? context.tokens.tx2;
    return AppCard(
      child: Row(
        children: [
          spinner
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(icon, color: c, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: TextStyle(color: c, height: 1.5)),
          ),
        ],
      ),
    );
  }
}

/// A rounded text field in the shop's look.
class ShopField extends StatefulWidget {
  const ShopField({
    super.key,
    required this.controller,
    required this.label,
    this.keyboard,
    this.obscure = false,
    this.maxLines = 1,
    this.ltr = false,
    this.onChanged,
    this.enabled = true,
    this.autofillHints,
    this.errorText,
    this.onSubmitted,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboard;
  final bool obscure, ltr, enabled;
  final int maxLines;
  final ValueChanged<String>? onChanged, onSubmitted;
  final Iterable<String>? autofillHints;
  final String? errorText;
  final TextInputAction? textInputAction;

  @override
  State<ShopField> createState() => _ShopFieldState();
}

class _ShopFieldState extends State<ShopField> {
  /// Only for a password field: the eye button shows the text for a moment.
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hidden = widget.obscure && !_shown;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: widget.controller,
        keyboardType: widget.keyboard,
        obscureText: hidden,
        // A password is never autocorrected, suggested or kept in the keyboard's dictionary.
        enableSuggestions: !widget.obscure,
        autocorrect: !widget.obscure,
        maxLines: widget.obscure ? 1 : widget.maxLines,
        enabled: widget.enabled,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        textInputAction: widget.textInputAction,
        autofillHints: widget.autofillHints,
        textDirection: widget.ltr ? TextDirection.ltr : null,
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: widget.errorText,
          filled: true,
          fillColor: context.tokens.card,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          suffixIcon: widget.obscure
              ? IconButton(
                  tooltip: _shown ? l.shopLoginHidePassword : l.shopLoginShowPassword,
                  icon: Icon(_shown ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: () => setState(() => _shown = !_shown),
                )
              : null,
        ),
      ),
    );
  }
}

/// An async shop value: spinner, an error with "Try again", or the data.
class ShopAsync<T> extends ConsumerWidget {
  const ShopAsync({super.key, required this.value, required this.onRetry, required this.builder});

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return value.when(
      data: builder,
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Column(
        children: [
          ShopNote(icon: Icons.cloud_off_rounded, text: shopErrorText(l, e), tone: ThemeTokens.err),
          const SizedBox(height: 10),
          GhostButton(label: l.storeRetry, icon: Icons.refresh_rounded, onPressed: onRetry),
        ],
      ),
    );
  }
}

/// One plan: title, specs, price, the "recommended" badge and a button.
class ShopPlanCard extends ConsumerWidget {
  const ShopPlanCard({super.key, required this.plan, required this.action, required this.onTap});

  final ShopPlan plan;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final digits = ref.watch(digitsProvider);
    return AppCard(
      highlighted: plan.recommended,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(plan.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
              if (plan.recommended) AppBadge(l.shopRecommended),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            shopPlanSpecs(l, plan, lang: context.lang, digits: digits),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (plan.note.isNotEmpty) Text(plan.note, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  ref.shopMoney(context, plan.price, plan.currency),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
              PrimaryButton(label: action, small: true, onPressed: onTap),
            ],
          ),
        ],
      ),
    );
  }
}
