// Starts the fake website API on http://127.0.0.1:8099 for hand-testing a DEBUG build:
//   dart run test/support/fake_shop_main.dart
//   flutter run --dart-define=SHOP_DEV_BASE_URL=http://127.0.0.1:8099        (phone: adb reverse tcp:8099 tcp:8099)
// Login: email sara@example.com with password secret-pass (phone-code and Telegram logins only when enabled). It is NOT the real website.
import 'fake_shop_server.dart';

Future<void> main() async {
  final s = await FakeShopServer().serve();
  // ignore: avoid_print
  print('fake shop on http://127.0.0.1:${s.port}  (email sara@example.com, password secret-pass)');
}
