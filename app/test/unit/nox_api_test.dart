import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/services/nox_api.dart';

class _FakeNoxTransport implements NoxHttpTransport {
  final requests = <({String method, Uri uri, Map<String, String> headers, String? body})>[];
  late Future<NoxHttpResponse> Function(String method, Uri uri, Map<String, String> headers, String? body) handler;

  @override
  Future<NoxHttpResponse> send(String method, Uri uri, {Map<String, String> headers = const {}, String? body}) {
    requests.add((method: method, uri: uri, headers: headers, body: body));
    return handler(method, uri, headers, body);
  }
}

void main() {
  group('NoxApi', () {
    test('login stores JWT securely, me and subscriptions send Bearer header, logout clears token', () async {
      final secrets = MemorySecretStore();
      final transport = _FakeNoxTransport()
        ..handler = (method, uri, headers, body) async {
          if (method == 'POST' && uri.path == '/api/v1/auth/login') {
            return NoxHttpResponse(
              200,
              jsonEncode({
                'ok': true,
                'token': 'jwt-abc-123',
                'user': {
                  'uid': 'u1',
                  'email': 'alice@nox.test',
                  'displayName': 'Alice',
                  'username': 'alice',
                  'role': 'user',
                  'walletBalance': 250000,
                  'isBlocked': false,
                  'miniStoreToken': 'mst-999',
                  'referralCode': 'NOX123',
                },
              }),
            );
          }
          if (method == 'GET' && uri.path == '/api/v1/auth/me') {
            expect(headers['Authorization'], 'Bearer jwt-abc-123');
            return NoxHttpResponse(
              200,
              jsonEncode({
                'ok': true,
                'user': {
                  'uid': 'u1',
                  'email': 'alice@nox.test',
                  'displayName': 'Alice',
                  'username': 'alice',
                  'role': 'user',
                  'walletBalance': 250000,
                  'isBlocked': false,
                  'miniStoreToken': 'mst-999',
                  'referralCode': 'NOX123',
                },
              }),
            );
          }
          if (method == 'GET' && uri.path == '/api/v1/subscriptions') {
            expect(headers['Authorization'], 'Bearer jwt-abc-123');
            return NoxHttpResponse(
              200,
              jsonEncode({
                'ok': true,
                'subscriptions': [
                  {
                    'id': 'sub1',
                    'planName': 'Pro 50GB',
                    'status': 'active',
                    'deliveryType': 'subscription',
                    'configFileName': '',
                    'configFileContent': '',
                    'isTrial': false,
                    'trafficLimitGb': 50,
                    'usedTrafficGb': 4.5,
                    'expiresAt': 1893456000000,
                    'subscriptionUrl': 'https://panel.nox.test/sub/token1',
                  },
                ],
              }),
            );
          }
          return const NoxHttpResponse(404, '{"ok":false,"error":"not found"}');
        };

      final api = NoxApi(baseUrl: 'https://panel.nox.test/', secrets: secrets, transport: transport);
      final auth = await api.login(identifier: 'alice@nox.test', password: 'secret');
      expect(auth.token, 'jwt-abc-123');
      expect(auth.user.miniStoreToken, 'mst-999');
      expect(await api.readToken(), 'jwt-abc-123');

      final profile = await api.me();
      expect(profile.displayName, 'Alice');
      expect(profile.walletBalance, 250000);

      final subs = await api.listSubscriptions();
      expect(subs, hasLength(1));
      expect(subs.single.isActive, isTrue);
      expect(subs.single.subscriptionUrl, 'https://panel.nox.test/sub/token1');

      await api.logout();
      expect(await api.readToken(), isNull);
    });

    test('miniStoreUri attaches miniStoreToken and enforces strict domain allowlist', () {
      final api = NoxApi(baseUrl: 'https://panel.nox.test', secrets: MemorySecretStore());
      final uri = api.miniStoreUri(miniStoreToken: 'tok-42')!;
      expect(uri.toString(), 'https://panel.nox.test/mini-store?token=tok-42&mini=1');

      expect(NoxApi.isAllowedStoreUri(uri, 'https://panel.nox.test'), isTrue);
      expect(
        NoxApi.isAllowedStoreUri(Uri.parse('https://pay.panel.nox.test/checkout'), 'https://panel.nox.test'),
        isTrue,
      );
      expect(NoxApi.isAllowedStoreUri(Uri.parse('https://evil.example/phish'), 'https://panel.nox.test'), isFalse);
      expect(
        NoxApi.isAllowedStoreUri(Uri.parse('http://panel.nox.test/mini-store'), 'https://panel.nox.test'),
        isFalse,
      );
      expect(NoxApi.isAllowedStoreUri(Uri.parse('http://127.0.0.1:3000/mini-store'), 'http://127.0.0.1:3000'), isTrue);

      final fromTemplate = NoxApi(
        baseUrl: 'https://my.noxapp.ir/mini-store?token={MINI_STORE_TOKEN}',
        secrets: MemorySecretStore(),
      );
      expect(fromTemplate.baseUrl, 'https://my.noxapp.ir');
      expect(
        fromTemplate.miniStoreUri(miniStoreToken: 'tok-99').toString(),
        'https://my.noxapp.ir/mini-store?token=tok-99&mini=1',
      );
    });

    test('validateNoxApiBaseUrl accepts empty, https, and http URLs and rejects invalid input', () {
      expect(validateNoxApiBaseUrl(''), isNull);
      expect(validateNoxApiBaseUrl('https://panel.noxvpn.example'), isNull);
      expect(validateNoxApiBaseUrl('http://192.168.1.10:3000'), isNull);
      expect(validateNoxApiBaseUrl('ftp://panel.noxvpn.example'), 'scheme');
      expect(validateNoxApiBaseUrl('https://bad host.com'), 'spaces');
    });
  });
}
