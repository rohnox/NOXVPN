// Everything a widget test needs to run the app with the shop open against the fake website API.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/shop/shop_api.dart';
import 'package:vpn_app/core/shop/shop_session.dart';
import 'package:vpn_app/core/shop/shop_state.dart';
import 'package:vpn_app/features/shop/purchase_screens.dart' show receiptPickerProvider;
import 'package:vpn_app/features/shop/shop_webview.dart';

import '../fakes.dart';
import 'fake_shop_server.dart';

class ShopHarness {
  ShopHarness({FakeShopServer? server, this.webDomains = const ['example.com']}) : server = server ?? FakeShopServer() {
    store = ShopSessionStore(secrets, clock: () => DateTime.fromMillisecondsSinceEpoch(this.server.now * 1000));
    api = ShopApi(
      baseUrls: const ['https://shop.example.com'],
      identity: testIdentity(),
      session: store,
      transport: this.server,
      language: () => 'en',
      clock: () => DateTime.fromMillisecondsSinceEpoch(this.server.now * 1000),
      tunnelRetryDelay: Duration.zero,
    );
  }

  final FakeShopServer server;
  final secrets = MemorySecretStore();
  late final ShopSessionStore store;
  late final ShopApi api;
  final List<String> webDomains;

  /// What the WebView stub was asked to open.
  final webStarts = <Uri>[];
  bool Function(Uri)? webAllowed;

  /// The receipt photo the picker returns.
  List<int>? receipt = List.filled(2000, 7);

  /// A session before the app starts (already logged in).
  Future<void> signIn() async {
    await api.loginPassword('sara@example.com', 'secret-pass');
  }

  List<Override> get overrides => [
    shopSessionStoreProvider.overrideWithValue(store),
    shopApiProvider.overrideWithValue(api),
    shopWebDomainsProvider.overrideWithValue(webDomains),
    shopWebCleanerProvider.overrideWithValue(() async {}),
    shopClockProvider.overrideWithValue(() => DateTime.fromMillisecondsSinceEpoch(server.now * 1000)),
    receiptPickerProvider.overrideWithValue(() async => receipt),
    shopWebBuilderProvider.overrideWithValue((context, start, allowed, external) {
      webStarts.add(start);
      webAllowed = allowed;
      return Center(key: const Key('web-stub'), child: Text('WEB ${start.host}'));
    }),
  ];
}
