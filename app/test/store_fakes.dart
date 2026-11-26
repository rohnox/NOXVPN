import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/store/store_api.dart';

import 'fakes.dart';

/// A shop server in memory: answers like server/salesd and signs with a real Ed25519 key.
class FakeShop implements StoreTransport {
  FakeShop._(this._key, this.publicKey);

  static Future<FakeShop> create() async {
    final key = await Ed25519().newKeyPair();
    final pub = await key.extractPublicKey();
    return FakeShop._(key, base64.encode(pub.bytes));
  }

  final SimpleKeyPair _key;
  final String publicKey;
  int iat = 1_800_000_000;

  /// Requests seen: "GET https://a/v1/config".
  final requests = <String>[];
  final bodies = <String, List<int>>{};

  /// host -> what to do instead of answering ('down' = connection error, or an HTTP status).
  final hosts = <String, Object>{};

  Map<String, dynamic> config = {
    'v': 1,
    'store': {
      'enabled': true,
      'methods': ['card', 'usdt'],
      'title': 'فروشگاه',
      'note': '',
    },
    'plans': [
      plan(1, 'یک ماهه ۳۰ گیگ', 30, 30, 250000, '2.50', note: 'پرفروش'),
      plan(2, 'سه ماهه ۱۰۰ گیگ', 100, 90, 650000, '6.50'),
    ],
    'support': {'telegram': 'https://t.me/example', 'url': ''},
    'announce': 'تخفیف ویژه‌ی این هفته',
  };

  final orders = <String, Map<String, dynamic>>{};
  final subs = <String, String>{}; // sub url -> group

  static Map<String, dynamic> plan(
    int id,
    String title,
    num gb,
    int days,
    int toman,
    String? usdt, {
    String note = '',
  }) => {
    'id': id,
    'title': title,
    'gb': gb,
    'days': days,
    'ip_limit': 2,
    'price_toman': toman,
    'price_usdt': usdt,
    'renewable': true,
    'note': note,
    'group': '1:3',
  };

  Map<String, dynamic> order(
    String id, {
    String status = 'pending',
    String method = 'card',
    String kind = 'new',
    String? subUrl,
  }) {
    final p = (config['plans'] as List).first as Map<String, dynamic>;
    return {
      'id': id,
      'status': status,
      'reason': null,
      'kind': kind,
      'method': method,
      'plan': p,
      'amount_toman': p['price_toman'],
      'amount_usdt': method == 'usdt' ? '2.5137' : null,
      'created_at': 1_800_000_000,
      'expires_at': 1_800_000_000 + 1800,
      'receipt': false,
      if (status == 'pending' && method == 'card')
        'pay': {'card_number': '6037990000000000', 'card_holder': 'نام آزمایشی', 'card_bank': 'بانک آزمایشی'},
      if (status == 'pending' && method == 'usdt')
        'pay': {'wallet': 'TQn9Y2khEsLJW1ChVWFMSMeRDow5KcbLSE', 'network': 'TRC20', 'amount': '2.5137'},
      'sub_url': ?subUrl,
    };
  }

  Future<StoreResponse> signed(Map<String, dynamic> obj, [int status = 200]) async {
    final data = utf8.encode(jsonEncode({...obj, 'iat': iat}));
    final sig = await Ed25519().sign(data, keyPair: _key);
    return StoreResponse(
      status,
      utf8.encode(jsonEncode({'payload': base64.encode(data), 'sig': base64.encode(sig.bytes), 'kid': 'test'})),
    );
  }

  StoreResponse error(String code, int status) => StoreResponse(status, utf8.encode(jsonEncode({'error': code})));

  @override
  Future<StoreResponse> send(String method, Uri url, {Map<String, String> headers = const {}, List<int>? body}) async {
    requests.add('$method $url');
    final h = hosts[url.host];
    if (h == 'down') throw const SocketException('down');
    if (h is int) return StoreResponse(h, utf8.encode('<html>bad gateway</html>'));
    final path = url.path;
    if (path == '/v1/config') return signed(config);
    if (!(headers['Authorization'] ?? '').startsWith('Bearer ')) return error('bad_device', 401);
    if (path == '/v1/orders' && method == 'POST') {
      final req = jsonDecode(utf8.decode(body!)) as Map<String, dynamic>;
      final id = 'ORDER${orders.length + 1}AAAAA'.substring(0, 10);
      orders[id] = order(id, method: req['method'] as String, kind: req['renew_url'] == null ? 'new' : 'renew');
      return signed(orders[id]!, 201);
    }
    final m = RegExp(r'^/v1/orders/(\w+)(/(receipt|cancel))?$').firstMatch(path);
    if (m != null) {
      final o = orders[m[1]];
      if (o == null) return error('order_not_found', 404);
      if (m[3] == 'receipt') {
        bodies[m[1]!] = body!;
        o['status'] = 'review';
        o.remove('pay');
      } else if (m[3] == 'cancel') {
        o['status'] = 'canceled';
        o.remove('pay');
      }
      return signed(o);
    }
    if (path == '/v1/orders') return signed({'orders': orders.values.toList()});
    if (path == '/v1/subs/check') {
      final urls = (jsonDecode(utf8.decode(body!)) as Map)['urls'] as List;
      return signed({
        'subs': [
          for (final u in urls)
            if (subs.containsKey(u)) {'url': u, 'group': subs[u]},
        ],
      });
    }
    return error('not_found', 404);
  }

  /// Marks an order as done with a subscription link (what the admin's approval does).
  void finish(String id, String subUrl) {
    orders[id]!
      ..['status'] = 'done'
      ..['sub_url'] = subUrl
      ..remove('pay');
    subs[subUrl] = '1:3';
  }

  StoreApi api({List<String> bases = const ['https://shop.test'], SecretStore? secrets}) => StoreApi(
    baseUrls: bases,
    publicKey: publicKey,
    identity: testIdentity(secrets ?? MemorySecretStore()),
    transport: this,
  );
}
