/// What the account shop's API sends (docs/shop-api-contract.md). Parsing is tolerant: a missing or odd field falls
/// back to a harmless default instead of crashing the screen.
library;

int _i(Object? v, [int d = 0]) => v is num ? v.toInt() : (v is String ? int.tryParse(v) ?? d : d);
double _d(Object? v, [double d = 0]) => v is num ? v.toDouble() : (v is String ? double.tryParse(v) ?? d : d);
String _s(Object? v, [String d = '']) => v is String ? v : (v == null ? d : '$v');
bool _b(Object? v, [bool d = false]) => v is bool ? v : d;
Map<String, dynamic> _m(Object? v) => v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
List<Map<String, dynamic>> _l(Object? v) => [for (final e in (v is List ? v : const [])) _m(e)];
DateTime? _t(Object? v) {
  final n = _i(v);
  return n <= 0 ? null : DateTime.fromMillisecondsSinceEpoch(n * 1000);
}

/// Module ids the app has a native screen for. Any other id from the server is an "Open on the website" tile.
const knownModules = {'dashboard', 'plans', 'orders', 'wallet', 'tickets', 'referral', 'profile', 'devices'};

class ShopCurrency {
  const ShopCurrency({this.code = '', this.symbolByLang = const {}, this.decimals = 0});

  factory ShopCurrency.fromJson(Map<String, dynamic> j) => ShopCurrency(
    code: _s(j['code']),
    symbolByLang: {for (final e in _m(j['symbol']).entries) e.key: _s(e.value)},
    decimals: _i(j['decimals']).clamp(0, 4),
  );

  final String code;
  final Map<String, String> symbolByLang;
  final int decimals;

  String symbol(String lang) => symbolByLang[lang] ?? symbolByLang['en'] ?? symbolByLang.values.firstOrNull ?? code;
}

class ExtraModule {
  const ExtraModule({required this.id, required this.titleByLang, required this.path});

  final String id;
  final Map<String, String> titleByLang;
  final String path;

  String title(String lang) => titleByLang[lang] ?? titleByLang['en'] ?? titleByLang.values.firstOrNull ?? id;
}

class ShopCapabilities {
  const ShopCapabilities({
    this.enabled = true,
    this.message = '',
    this.modules = const [],
    this.extraModules = const [],
    this.loginMethods = const [],
    this.paymentMethods = const [],
    this.currency = const ShopCurrency(),
    this.supportUrl = '',
    this.supportTelegram = '',
    this.announcement = '',
    this.forgotPasswordUrl = '',
  });

  factory ShopCapabilities.fromJson(Map<String, dynamic> j) {
    final shop = _m(j['shop']);
    final support = _m(j['support']);
    return ShopCapabilities(
      enabled: _b(shop['enabled'], true),
      message: _s(shop['message']),
      modules: [for (final x in (j['modules'] as List? ?? const [])) _s(x)],
      extraModules: [
        for (final e in _l(j['extra_modules']))
          ExtraModule(
            id: _s(e['id']),
            titleByLang: {for (final t in _m(e['title']).entries) t.key: _s(t.value)},
            path: _s(e['path']),
          ),
      ],
      // Email + password is the default: an API that does not say which methods it enables gets exactly that one.
      loginMethods: j['login_methods'] is List
          ? [for (final x in (j['login_methods'] as List)) _s(x)]
          : const ['password'],
      paymentMethods: [for (final x in (j['payment_methods'] as List? ?? const [])) _s(x)],
      currency: ShopCurrency.fromJson(_m(j['currency'])),
      supportUrl: _s(support['url']),
      supportTelegram: _s(support['telegram']),
      announcement: _s(j['announcement']),
      forgotPasswordUrl: _s(j['forgot_password_url']),
    );
  }

  final bool enabled;
  final String message;
  final List<String> modules;
  final List<ExtraModule> extraModules;
  final List<String> loginMethods, paymentMethods;
  final ShopCurrency currency;
  final String supportUrl, supportTelegram, announcement;

  /// https page of the website where a password is reset (opened in the restricted in-app browser); empty = no link.
  final String forgotPasswordUrl;

  bool has(String module) => modules.contains(module);

  /// Native modules the app knows AND the server enabled.
  List<String> get nativeModules => [
    for (final m in modules)
      if (knownModules.contains(m)) m,
  ];

  /// Enabled ids the app has no screen for: shown as "Open on the website".
  List<ExtraModule> get webModules => [
    for (final m in modules)
      if (!knownModules.contains(m))
        extraModules.where((e) => e.id == m).firstOrNull ?? ExtraModule(id: m, titleByLang: const {}, path: ''),
  ];

  String get support => supportTelegram.isNotEmpty ? supportTelegram : supportUrl;
}

class ShopPlan {
  const ShopPlan({
    required this.id,
    required this.title,
    required this.trafficGb,
    required this.days,
    required this.deviceLimit,
    required this.price,
    required this.currency,
    required this.recommended,
    required this.note,
    required this.kinds,
    required this.group,
  });

  factory ShopPlan.fromJson(Map<String, dynamic> j) => ShopPlan(
    id: _s(j['id']),
    title: _s(j['title']),
    trafficGb: _d(j['traffic_gb']),
    days: _i(j['days']),
    deviceLimit: _i(j['device_limit']),
    price: _i(j['price']),
    currency: _s(j['currency']),
    recommended: _b(j['recommended']),
    note: _s(j['note']),
    kinds: [
      for (final x in (j['kinds'] as List? ?? const ['new', 'renew'])) _s(x),
    ],
    group: _s(j['group']),
  );

  final String id, title, currency, note, group;

  /// 0 = unlimited.
  final double trafficGb;

  /// 0 = no time limit.
  final int days;
  final int deviceLimit;
  final int price;
  final bool recommended;
  final List<String> kinds;

  bool allows(String kind) => kinds.contains(kind);
}

class ShopCustomer {
  const ShopCustomer({this.id = '', this.name = '', this.phone = ''});

  factory ShopCustomer.fromJson(Map<String, dynamic> j) =>
      ShopCustomer(id: _s(j['id']), name: _s(j['name']), phone: _s(j['phone']));

  final String id, name, phone;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone};
}

/// A login answer: tokens + who. `limited` = came from the "I have a subscription" shortcut.
class AuthResult {
  const AuthResult({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.limited,
    required this.customer,
  });

  factory AuthResult.fromJson(Map<String, dynamic> j) => AuthResult(
    accessToken: _s(j['access_token']),
    refreshToken: _s(j['refresh_token']),
    expiresIn: _i(j['expires_in'], 900),
    limited: _b(j['limited']),
    customer: ShopCustomer.fromJson(_m(j['customer'])),
  );

  final String accessToken, refreshToken;
  final int expiresIn;
  final bool limited;
  final ShopCustomer customer;

  bool get valid => accessToken.isNotEmpty && refreshToken.isNotEmpty;
}

class CodeRequested {
  const CodeRequested({required this.resendIn, required this.length});

  factory CodeRequested.fromJson(Map<String, dynamic> j) =>
      CodeRequested(resendIn: _i(j['resend_in'], 60), length: _i(j['length'], 5));

  final int resendIn, length;
}

class TelegramStart {
  const TelegramStart({required this.url, required this.state});

  factory TelegramStart.fromJson(Map<String, dynamic> j) => TelegramStart(url: _s(j['url']), state: _s(j['state']));

  final String url, state;
}

class AccountSubscription {
  const AccountSubscription({
    required this.id,
    required this.title,
    required this.url,
    required this.planId,
    required this.group,
    required this.expiresAt,
    required this.totalBytes,
    required this.usedBytes,
    required this.status,
    required this.renewable,
  });

  factory AccountSubscription.fromJson(Map<String, dynamic> j) => AccountSubscription(
    id: _s(j['id']),
    title: _s(j['title']),
    url: _s(j['url']),
    planId: _s(j['plan_id']),
    group: _s(j['group']),
    expiresAt: _t(j['expires_at']),
    totalBytes: _i(j['total_bytes']),
    usedBytes: _i(j['used_bytes']),
    status: _s(j['status'], 'active'),
    renewable: _b(j['renewable']),
  );

  final String id, title, url, planId, group, status;
  final DateTime? expiresAt;

  /// 0 = unlimited.
  final int totalBytes, usedBytes;
  final bool renewable;

  bool get unlimited => totalBytes <= 0;
  bool get active => status == 'active';
  double get usedFraction => unlimited ? 0 : (usedBytes / totalBytes).clamp(0.0, 1.0);

  int? daysLeft(DateTime now) => expiresAt?.difference(now).inDays.clamp(0, 100000);

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'url': url,
    'plan_id': planId,
    'group': group,
    'expires_at': (expiresAt?.millisecondsSinceEpoch ?? 0) ~/ 1000,
    'total_bytes': totalBytes,
    'used_bytes': usedBytes,
    'status': status,
    'renewable': renewable,
  };
}

class ShopDashboard {
  const ShopDashboard({
    required this.customer,
    required this.walletBalance,
    required this.walletCurrency,
    required this.subscriptions,
    required this.unreadTickets,
    required this.announcement,
  });

  factory ShopDashboard.fromJson(Map<String, dynamic> j) {
    final w = _m(j['wallet']);
    return ShopDashboard(
      customer: ShopCustomer.fromJson(_m(j['customer'])),
      walletBalance: _i(w['balance']),
      walletCurrency: _s(w['currency']),
      subscriptions: [for (final s in _l(j['subscriptions'])) AccountSubscription.fromJson(s)],
      unreadTickets: _i(j['unread_tickets']),
      announcement: _s(j['announcement']),
    );
  }

  final ShopCustomer customer;
  final int walletBalance;
  final String walletCurrency;
  final List<AccountSubscription> subscriptions;
  final int unreadTickets;
  final String announcement;

  /// The cached copy is written in the server's own shape so it parses with [ShopDashboard.fromJson].
  Map<String, dynamic> toJson() => {
    'customer': customer.toJson(),
    'wallet': {'balance': walletBalance, 'currency': walletCurrency},
    'subscriptions': [for (final s in subscriptions) s.toJson()],
    'unread_tickets': unreadTickets,
    'announcement': announcement,
  };
}

class Quote {
  const Quote({
    required this.amount,
    required this.discount,
    required this.total,
    required this.currency,
    required this.couponValid,
    required this.couponCode,
    required this.methods,
  });

  factory Quote.fromJson(Map<String, dynamic> j) {
    final c = _m(j['coupon']);
    return Quote(
      amount: _i(j['amount']),
      discount: _i(j['discount']),
      total: _i(j['total'], _i(j['amount'])),
      currency: _s(j['currency']),
      couponValid: c.isEmpty ? null : _b(c['valid']),
      couponCode: _s(c['code']),
      methods: [for (final x in (j['methods'] as List? ?? const [])) _s(x)],
    );
  }

  final int amount, discount, total;
  final String currency;

  /// null = no coupon was sent.
  final bool? couponValid;
  final String couponCode;
  final List<String> methods;
}

/// How to pay an order. [type] is card / gateway / crypto / wallet.
class PaymentInfo {
  const PaymentInfo({
    required this.type,
    this.cardNumber = '',
    this.holder = '',
    this.bank = '',
    this.trackingCode = '',
    this.amount = '',
    this.receiptUploaded = false,
    this.url = '',
    this.address = '',
    this.network = '',
    this.asset = '',
    this.expiresAt,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> j) => PaymentInfo(
    type: _s(j['type']),
    cardNumber: _s(j['card_number']),
    holder: _s(j['holder']),
    bank: _s(j['bank']),
    trackingCode: _s(j['tracking_code']),
    amount: _s(j['amount']),
    receiptUploaded: _b(j['receipt_uploaded']),
    url: _s(j['url']),
    address: _s(j['address']),
    network: _s(j['network']),
    asset: _s(j['asset']),
    expiresAt: _t(j['expires_at']),
  );

  final String type;
  final String cardNumber, holder, bank, trackingCode;

  /// Exact amount text (card: the integer amount; crypto: e.g. "2.5137").
  final String amount;
  final bool receiptUploaded;
  final String url;
  final String address, network, asset;
  final DateTime? expiresAt;
}

enum ShopOrderStatus {
  pending,
  awaitingConfirmation,
  paid,
  completed,
  expired,
  rejected;

  static ShopOrderStatus parse(String s) => switch (s) {
    'pending' => pending,
    'awaiting_confirmation' => awaitingConfirmation,
    'paid' => paid,
    'completed' => completed,
    'expired' => expired,
    'rejected' => rejected,
    _ => pending,
  };

  /// Still moving: the order screen keeps asking while it is open.
  bool get open => this == pending || this == awaitingConfirmation || this == paid;

  /// A state the server will not change any more (only these are ever shown as final).
  bool get final_ => !open;
}

class ShopOrder {
  const ShopOrder({
    required this.id,
    required this.status,
    required this.kind,
    required this.planId,
    required this.planTitle,
    required this.amount,
    required this.discount,
    required this.currency,
    required this.method,
    required this.createdAt,
    required this.expiresAt,
    required this.reason,
    required this.payment,
    required this.subscriptionId,
    required this.subscriptionUrl,
    required this.guestToken,
    required this.account,
  });

  factory ShopOrder.fromJson(Map<String, dynamic> j) {
    final plan = _m(j['plan']);
    final acc = _m(j['account']);
    return ShopOrder(
      id: _s(j['id']),
      status: ShopOrderStatus.parse(_s(j['status'])),
      kind: _s(j['kind'], 'new'),
      planId: _s(plan['id']),
      planTitle: _s(plan['title']),
      amount: _i(j['amount']),
      discount: _i(j['discount']),
      currency: _s(j['currency']),
      method: _s(j['method']),
      createdAt: _t(j['created_at']),
      expiresAt: _t(j['expires_at']),
      reason: j['reason'] is String ? j['reason'] as String : null,
      payment: PaymentInfo.fromJson(_m(j['payment'])),
      subscriptionId: j['subscription_id'] is String ? j['subscription_id'] as String : null,
      subscriptionUrl: j['subscription_url'] is String && (j['subscription_url'] as String).isNotEmpty
          ? j['subscription_url'] as String
          : null,
      guestToken: j['guest_token'] is String && (j['guest_token'] as String).isNotEmpty
          ? j['guest_token'] as String
          : null,
      account: acc.isEmpty ? null : AuthResult.fromJson(acc),
    );
  }

  final String id, kind, planId, planTitle, currency, method;
  final ShopOrderStatus status;
  final int amount, discount;
  final DateTime? createdAt, expiresAt;
  final String? reason;
  final PaymentInfo payment;
  final String? subscriptionId, subscriptionUrl, guestToken;
  final AuthResult? account;

  bool get isRenew => kind == 'renew';
  bool get isTopup => kind == 'topup';
}

class WalletTx {
  const WalletTx({required this.id, required this.kind, required this.amount, required this.note, required this.at});

  factory WalletTx.fromJson(Map<String, dynamic> j) => WalletTx(
    id: _s(j['id']),
    kind: _s(j['kind']),
    amount: _i(j['amount']),
    note: _s(j['note']),
    at: _t(j['created_at']),
  );

  final String id, kind, note;
  final int amount;
  final DateTime? at;
}

class WalletInfo {
  const WalletInfo({required this.balance, required this.currency, required this.transactions});

  factory WalletInfo.fromJson(Map<String, dynamic> j) => WalletInfo(
    balance: _i(j['balance']),
    currency: _s(j['currency']),
    transactions: [for (final t in _l(j['transactions'])) WalletTx.fromJson(t)],
  );

  final int balance;
  final String currency;
  final List<WalletTx> transactions;
}

class TicketSummary {
  const TicketSummary({
    required this.id,
    required this.subject,
    required this.status,
    required this.updatedAt,
    required this.unread,
  });

  factory TicketSummary.fromJson(Map<String, dynamic> j) => TicketSummary(
    id: _s(j['id']),
    subject: _s(j['subject']),
    status: _s(j['status'], 'open'),
    updatedAt: _t(j['updated_at']),
    unread: _b(j['unread']),
  );

  final String id, subject, status;
  final DateTime? updatedAt;
  final bool unread;
}

class TicketMessage {
  const TicketMessage({required this.id, required this.fromStaff, required this.text, required this.at});

  factory TicketMessage.fromJson(Map<String, dynamic> j) =>
      TicketMessage(id: _s(j['id']), fromStaff: _s(j['from']) == 'staff', text: _s(j['text']), at: _t(j['created_at']));

  final String id, text;
  final bool fromStaff;
  final DateTime? at;
}

class Ticket {
  const Ticket({required this.id, required this.subject, required this.status, required this.messages});

  factory Ticket.fromJson(Map<String, dynamic> j) => Ticket(
    id: _s(j['id']),
    subject: _s(j['subject']),
    status: _s(j['status'], 'open'),
    messages: [for (final m in _l(j['messages'])) TicketMessage.fromJson(m)],
  );

  final String id, subject, status;
  final List<TicketMessage> messages;

  bool get closed => status == 'closed';
}

class ReferralInfo {
  const ReferralInfo({
    required this.code,
    required this.link,
    required this.invited,
    required this.rewardTotal,
    required this.currency,
    required this.text,
  });

  factory ReferralInfo.fromJson(Map<String, dynamic> j) => ReferralInfo(
    code: _s(j['code']),
    link: _s(j['link']),
    invited: _i(j['invited']),
    rewardTotal: _i(j['reward_total']),
    currency: _s(j['currency']),
    text: _s(j['text']),
  );

  final String code, link, currency, text;
  final int invited, rewardTotal;
}

class ShopProfile {
  const ShopProfile({
    required this.name,
    required this.phone,
    required this.email,
    required this.username,
    required this.hasPassword,
    required this.canDelete,
  });

  factory ShopProfile.fromJson(Map<String, dynamic> j) => ShopProfile(
    name: _s(j['name']),
    phone: _s(j['phone']),
    email: _s(j['email']),
    username: _s(j['username']),
    hasPassword: _b(j['has_password']),
    canDelete: _b(j['can_delete']),
  );

  final String name, phone, email, username;
  final bool hasPassword, canDelete;
}

class ShopSession {
  const ShopSession({
    required this.id,
    required this.deviceModel,
    required this.os,
    required this.createdAt,
    required this.lastSeenAt,
    required this.current,
  });

  factory ShopSession.fromJson(Map<String, dynamic> j) => ShopSession(
    id: _s(j['id']),
    deviceModel: _s(j['device_model']),
    os: _s(j['os']),
    createdAt: _t(j['created_at']),
    lastSeenAt: _t(j['last_seen_at']),
    current: _b(j['current']),
  );

  final String id, deviceModel, os;
  final DateTime? createdAt, lastSeenAt;
  final bool current;
}

class WebLink {
  const WebLink({required this.url, required this.expiresIn});

  factory WebLink.fromJson(Map<String, dynamic> j) => WebLink(url: _s(j['url']), expiresIn: _i(j['expires_in'], 60));

  final String url;
  final int expiresIn;
}
