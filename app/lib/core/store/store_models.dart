/// What the shop server sends (see server/salesd/orders.py). Everything here arrived signed.
library;

class StorePlan {
  const StorePlan({
    required this.id,
    required this.title,
    required this.gb,
    required this.days,
    required this.ipLimit,
    required this.priceToman,
    required this.priceUsdt,
    required this.renewable,
    required this.note,
    required this.group,
  });

  factory StorePlan.fromJson(Map<String, dynamic> j) => StorePlan(
    id: j['id'] as int,
    title: j['title'] as String,
    gb: (j['gb'] as num).toDouble(),
    days: j['days'] as int,
    ipLimit: j['ip_limit'] as int? ?? 0,
    priceToman: j['price_toman'] as int,
    priceUsdt: j['price_usdt'] as String?,
    renewable: j['renewable'] as bool? ?? false,
    note: j['note'] as String? ?? '',
    group: j['group'] as String? ?? '',
  );

  final int id;
  final String title;

  /// 0 = unlimited.
  final double gb;

  /// 0 = no time limit.
  final int days;
  final int ipLimit;
  final int priceToman;

  /// Exact text like "2.50"; null when the plan cannot be paid in USDT.
  final String? priceUsdt;
  final bool renewable;
  final String note;

  /// Panel + inbound; a subscription can only be renewed with a plan of the same group.
  final String group;
}

class StoreConfig {
  const StoreConfig({
    required this.enabled,
    required this.methods,
    required this.title,
    required this.note,
    required this.plans,
    required this.supportTelegram,
    required this.supportUrl,
    required this.announce,
  });

  factory StoreConfig.fromJson(Map<String, dynamic> j) {
    final store = j['store'] as Map<String, dynamic>;
    final support = (j['support'] as Map<String, dynamic>?) ?? const {};
    return StoreConfig(
      enabled: store['enabled'] as bool? ?? false,
      methods: [for (final m in store['methods'] as List? ?? const []) m as String],
      title: store['title'] as String? ?? '',
      note: store['note'] as String? ?? '',
      plans: [for (final p in j['plans'] as List? ?? const []) StorePlan.fromJson(p as Map<String, dynamic>)],
      supportTelegram: support['telegram'] as String? ?? '',
      supportUrl: support['url'] as String? ?? '',
      announce: j['announce'] as String? ?? '',
    );
  }

  final bool enabled;

  /// 'card' and/or 'usdt' — only methods the admin has set up.
  final List<String> methods;
  final String title;
  final String note;
  final List<StorePlan> plans;
  final String supportTelegram;
  final String supportUrl;
  final String announce;

  String get support => supportTelegram.isNotEmpty ? supportTelegram : supportUrl;
}

enum OrderStatus {
  pending,
  review,
  paid,
  done,
  failed,
  rejected,
  canceled,
  expired;

  static OrderStatus parse(String s) => OrderStatus.values.firstWhere((v) => v.name == s, orElse: () => failed);

  /// Still waiting for the customer or the admin.
  bool get open => this == pending || this == review || this == paid || this == failed;
}

class StoreOrder {
  const StoreOrder({
    required this.id,
    required this.status,
    required this.reason,
    required this.kind,
    required this.method,
    required this.plan,
    required this.amountToman,
    required this.amountUsdt,
    required this.createdAt,
    required this.expiresAt,
    required this.hasReceipt,
    this.cardNumber,
    this.cardHolder,
    this.cardBank,
    this.wallet,
    this.network,
    this.subUrl,
    this.renewUrl,
  });

  factory StoreOrder.fromJson(Map<String, dynamic> j) {
    final pay = (j['pay'] as Map<String, dynamic>?) ?? const {};
    DateTime t(Object? v) => DateTime.fromMillisecondsSinceEpoch(((v as int?) ?? 0) * 1000);
    String? s(Object? v) {
      final x = v as String?;
      return x == null || x.isEmpty ? null : x;
    }

    return StoreOrder(
      id: j['id'] as String,
      status: OrderStatus.parse(j['status'] as String),
      reason: j['reason'] as String?,
      kind: j['kind'] as String? ?? 'new',
      method: j['method'] as String,
      plan: StorePlan.fromJson(j['plan'] as Map<String, dynamic>),
      amountToman: j['amount_toman'] as int,
      amountUsdt: j['amount_usdt'] as String?,
      createdAt: t(j['created_at']),
      expiresAt: t(j['expires_at']),
      hasReceipt: j['receipt'] as bool? ?? false,
      cardNumber: s(pay['card_number']),
      cardHolder: s(pay['card_holder']),
      cardBank: s(pay['card_bank']),
      wallet: s(pay['wallet']),
      network: s(pay['network']),
      subUrl: s(j['sub_url']),
      renewUrl: s(j['renew_url']),
    );
  }

  final String id;
  final OrderStatus status;

  /// Why it was rejected: receipt / amount / other.
  final String? reason;

  /// new / renew
  final String kind;

  /// card / usdt
  final String method;
  final StorePlan plan;
  final int amountToman;

  /// The exact USDT amount to send (unique per order), e.g. "2.5137".
  final String? amountUsdt;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool hasReceipt;
  final String? cardNumber, cardHolder, cardBank;
  final String? wallet, network;

  /// The bought subscription, once done.
  final String? subUrl;

  /// For renewals: the subscription being renewed.
  final String? renewUrl;

  bool get isRenew => kind == 'renew';
}
