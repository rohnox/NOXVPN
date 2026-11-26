import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show max;

import 'package:cryptography/cryptography.dart';

import '../brand/brand_config.g.dart';
import '../device/device_identity.dart';
import 'store_models.dart';

/// Stable error codes; the UI turns them into text (see features/store/store_texts.dart).
class StoreException implements Exception {
  const StoreException(this.code);

  /// network, bad_signature, bad_answer, not_configured, or a server code
  /// (store_closed, method_unavailable, plan_unavailable, too_many_orders, order_closed, ...).
  final String code;

  @override
  String toString() => 'StoreException($code)';
}

class StoreResponse {
  const StoreResponse(this.status, this.body);

  final int status;
  final List<int> body;
}

/// HTTP for the shop. Separate interface so tests can answer without a network.
abstract interface class StoreTransport {
  Future<StoreResponse> send(String method, Uri url, {Map<String, String> headers, List<int>? body});
}

class HttpStoreTransport implements StoreTransport {
  HttpStoreTransport({this.timeout = const Duration(seconds: 20)});

  final Duration timeout;

  @override
  Future<StoreResponse> send(String method, Uri url, {Map<String, String> headers = const {}, List<int>? body}) async {
    final client = HttpClient()
      ..connectionTimeout = timeout
      ..userAgent = '${BrandConfig.userAgentToken}-store';
    try {
      final req = await client.openUrl(method, url).timeout(timeout);
      headers.forEach(req.headers.set);
      if (body != null) {
        req.contentLength = body.length;
        req.add(body);
      }
      final res = await req.close().timeout(timeout);
      final bytes = await res.fold<List<int>>(<int>[], (a, b) => a..addAll(b)).timeout(timeout * 2);
      return StoreResponse(res.statusCode, bytes);
    } finally {
      client.close(force: true);
    }
  }
}

/// Talks to the shop server: tries each address in turn (Iran relay first, then the foreign
/// one) and accepts only answers signed with the brand's public key, so a relay or a
/// hijacked domain cannot change prices, the card number or the wallet address.
class StoreApi {
  StoreApi({
    required List<String> baseUrls,
    required String publicKey,
    required this.identity,
    StoreTransport? transport,
  }) : _bases = [for (final u in baseUrls) u.endsWith('/') ? u.substring(0, u.length - 1) : u],
       _publicKey = publicKey.isEmpty ? const <int>[] : base64.decode(publicKey),
       _transport = transport ?? HttpStoreTransport();

  final List<String> _bases;
  final List<int> _publicKey;
  final DeviceIdentity identity;
  final StoreTransport _transport;
  int _preferred = 0;
  int _lastIat = 0;

  bool get configured => _bases.isNotEmpty && _publicKey.length == 32;

  /// The installation id (random, no account, no personal data); the server keeps only its hash. One
  /// source for the whole app: [DeviceIdentity.installId] (it adopted the shop's old id once, so sessions
  /// that existed before survive).
  Future<String> deviceToken() => identity.installId();

  Future<Map<String, dynamic>> _call(
    String method,
    String path, {
    Object? json,
    List<int>? raw,
    bool auth = true,
  }) async {
    if (!configured) throw const StoreException('not_configured');
    final headers = <String, String>{'Accept': 'application/json'};
    if (auth) headers['Authorization'] = 'Bearer ${await deviceToken()}';
    List<int>? body;
    if (json != null) {
      headers['Content-Type'] = 'application/json';
      body = utf8.encode(jsonEncode(json));
    } else if (raw != null) {
      headers['Content-Type'] = 'application/octet-stream';
      body = raw;
    }
    StoreResponse? res;
    for (var n = 0; n < _bases.length; n++) {
      final i = (_preferred + n) % _bases.length;
      try {
        final r = await _transport.send(method, Uri.parse('${_bases[i]}$path'), headers: headers, body: body);
        // a relay that cannot reach the server answers 502/503/504: try the next address
        if (r.status == 502 || r.status == 504 || (r.status == 503 && !_isJson(r.body))) continue;
        _preferred = i;
        res = r;
        break;
      } on Object catch (e) {
        if (e is! IOException && e is! TimeoutException && e is! HandshakeException) rethrow;
      }
    }
    if (res == null) throw const StoreException('network');
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(res.body));
    } on FormatException {
      throw const StoreException('bad_answer');
    }
    if (decoded is! Map<String, dynamic>) throw const StoreException('bad_answer');
    if (res.status >= 400) throw StoreException(decoded['error'] as String? ?? 'http_${res.status}');
    return verifyEnvelope(decoded);
  }

  static bool _isJson(List<int> b) => b.isNotEmpty && (b.first == 0x7B || b.first == 0x5B);

  /// Checks the Ed25519 signature and returns the signed payload.
  Future<Map<String, dynamic>> verifyEnvelope(Map<String, dynamic> env) async {
    final List<int> data, sig;
    try {
      data = base64.decode(env['payload'] as String);
      sig = base64.decode(env['sig'] as String);
    } on Object {
      throw const StoreException('bad_signature');
    }
    final ok = await Ed25519().verify(
      data,
      signature: Signature(sig, publicKey: SimplePublicKey(_publicKey, type: KeyPairType.ed25519)),
    );
    if (!ok) throw const StoreException('bad_signature');
    final payload = jsonDecode(utf8.decode(data)) as Map<String, dynamic>;
    // An old signed answer replayed by someone in the middle (e.g. an old card number).
    final iat = payload['iat'] as int? ?? 0;
    if (iat < _lastIat - 300) throw const StoreException('bad_signature');
    _lastIat = max(_lastIat, iat);
    return payload;
  }

  Future<StoreConfig> config() async => StoreConfig.fromJson(await _call('GET', '/v1/config', auth: false));

  Future<StoreOrder> createOrder({required int planId, required String method, String? renewUrl}) async =>
      StoreOrder.fromJson(
        await _call('POST', '/v1/orders', json: {'plan_id': planId, 'method': method, 'renew_url': ?renewUrl}),
      );

  Future<StoreOrder> order(String id) async => StoreOrder.fromJson(await _call('GET', '/v1/orders/$id'));

  Future<List<StoreOrder>> orders() async {
    final j = await _call('GET', '/v1/orders');
    return [for (final o in j['orders'] as List) StoreOrder.fromJson(o as Map<String, dynamic>)];
  }

  Future<StoreOrder> uploadReceipt(String id, List<int> image) async =>
      StoreOrder.fromJson(await _call('PUT', '/v1/orders/$id/receipt', raw: image));

  Future<StoreOrder> cancel(String id) async => StoreOrder.fromJson(await _call('POST', '/v1/orders/$id/cancel'));

  /// Which of these subscription links were sold by this shop (url -> plan group).
  Future<Map<String, String>> checkSubs(List<String> urls) async {
    if (urls.isEmpty) return const {};
    final j = await _call('POST', '/v1/subs/check', json: {'urls': urls});
    return {for (final s in j['subs'] as List) (s as Map)['url'] as String: s['group'] as String};
  }
}
