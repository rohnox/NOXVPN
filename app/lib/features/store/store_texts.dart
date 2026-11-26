import '../../core/format/formatters.dart';
import '../../core/store/store_api.dart';
import '../../core/store/store_models.dart';
import '../../l10n/gen/app_localizations.dart';

String storeErrorText(AppLocalizations l, Object e) {
  final code = e is StoreException ? e.code : 'unknown';
  return switch (code) {
    'network' => l.storeErrNetwork,
    'bad_signature' || 'bad_answer' => l.storeErrSignature,
    'not_configured' => l.storeNotSetUp,
    'store_closed' => l.storeClosed,
    'too_many_orders' || 'rate_limited' => l.storeErrTooMany,
    'method_unavailable' || 'plan_unavailable' || 'not_renewable' => l.storeErrUnavailable,
    'receipt_too_big' || 'receipt_not_image' => l.storeErrReceipt,
    'order_closed' || 'order_expired' => l.storeErrOrderClosed,
    'blocked' => l.storeErrBlocked,
    _ => l.storeErrGeneric(code),
  };
}

String orderStatusText(AppLocalizations l, OrderStatus s) => switch (s) {
  OrderStatus.pending => l.storeStPending,
  OrderStatus.review => l.storeStReview,
  OrderStatus.paid => l.storeStPaid,
  OrderStatus.done => l.storeStDone,
  OrderStatus.failed => l.storeStFailed,
  OrderStatus.rejected => l.storeStRejected,
  OrderStatus.canceled => l.storeStCanceled,
  OrderStatus.expired => l.storeStExpired,
};

String rejectReasonText(AppLocalizations l, String? r) => switch (r) {
  'receipt' => l.storeReasonReceipt,
  'amount' => l.storeReasonAmount,
  _ => l.storeReasonOther,
};

/// "30 GB · 30 days · 2 devices"
String planSpecs(AppLocalizations l, StorePlan p, {required String lang, required DigitStyle digits}) {
  String n(num v) => formatNumber(v, lang: lang, digits: digits, decimals: v == v.roundToDouble() ? 0 : 1);
  return [
    p.gb > 0 ? l.storeGb(n(p.gb)) : l.storeUnlimitedData,
    p.days > 0 ? l.storeDays(p.days, n(p.days)) : l.storeNoTimeLimit,
    if (p.ipLimit > 0) l.storeUsers(n(p.ipLimit)),
  ].join(' · ');
}

String tomanText(AppLocalizations l, int amount, {required String lang, required DigitStyle digits}) =>
    l.storeToman(formatNumber(amount, lang: lang, digits: digits));
