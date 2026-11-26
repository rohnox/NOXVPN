// The Shop tab as a mini-app of the website's customer area, against the fake website API (docs/shop-api-contract.md).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/security/device_security.dart' as sec;
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/ui/widgets.dart';

import '../fakes.dart';
import '../helpers.dart';
import '../support/shop_harness.dart';
import '../unit/security_test.dart' show FakeDevice;
import '../unit/store_test.dart' show sampleSub;

/// pumpAndSettle never ends while a spinner or a clock turns: pump fixed times instead.
Future<void> settle(WidgetTester tester, [int rounds = 5]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  late ShopHarness h;

  setUp(() => h = ShopHarness());

  Future<void> boot(
    WidgetTester tester, {
    bool signedIn = false,
    String lang = 'en',
    Map<String, String> settings = const {},
    FakeDevice? device,
    bool subscriptionInApp = false,
  }) async {
    tester.view.physicalSize = const Size(1080, 6400); // tall, so a whole page is built
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    if (signedIn) await tester.runAsync(h.signIn);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: lang, SettingsRepository.kOnboarded: '1', ...settings}),
    );
    final repo = (await tester.runAsync(() => memoryRepo(fetcher: FakeFetcher([sampleSub()]))))!;
    if (subscriptionInApp) await tester.runAsync(() => repo.addSubscription('https://sub.example.com/sub/tok111'));
    await tester.pumpWidget(
      testApp(
        s!,
        repo: repo,
        shopOpen: true,
        secrets: h.secrets,
        overrides: [...h.overrides, if (device != null) sec.devicePlatformProvider.overrideWithValue(device)],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(lang == 'fa' ? 'فروشگاه' : 'Shop').last);
    await settle(tester);
  }

  /// A long list builds only what is near the screen: reveal scrolls a page that is taller than the (tall) test window.
  Future<void> reveal(WidgetTester tester, String text) async {
    final f = find.text(text);
    if (f.evaluate().isEmpty) {
      await tester.drag(find.byType(ListView).hitTestable().first, const Offset(0, -600));
      await tester.pump();
    }
  }

  Future<void> tapText(WidgetTester tester, String text, {bool last = false}) async {
    final f = find.text(text);
    await reveal(tester, text);
    expect(f, findsWidgets, reason: 'no "$text" on screen');
    await tester.tap(last ? f.last : f.first);
    await settle(tester);
  }

  Future<void> enter(WidgetTester tester, String label, String text) async {
    await tester.enterText(find.widgetWithText(TextField, label), text);
    await tester.pump();
  }

  group('kill switch and public home', () {
    testWidgets('the server can close the shop: the "Under development" page with its message', (tester) async {
      h.server
        ..shopEnabled = false
        ..shopMessage = 'Back at nine';
      await boot(tester);
      expect(find.byKey(const Key('shop-dev-title')), findsOneWidget);
      expect(find.text('Back at nine'), findsOneWidget);
      expect(find.text('Buy a subscription'), findsNothing);
    });

    testWidgets('without a login: public plans, a login entry and the subscription shortcut', (tester) async {
      await boot(tester);
      expect(find.text('Buy a subscription'), findsOneWidget);
      expect(find.text('30 GB / 30 days'), findsOneWidget);
      expect(find.text('Recommended'), findsOneWidget);
      expect(find.text('250,000 Toman'), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);
      expect(find.text('I already have a subscription'), findsOneWidget);
      expect(
        h.server.requests.any((r) => r.contains('/me/')),
        isFalse,
        reason: 'nothing private asked without a login',
      );
    });

    testWidgets('a method the server does not enable is not offered', (tester) async {
      h.server.loginMethods = ['password'];
      await boot(tester);
      expect(find.text('I already have a subscription'), findsNothing);
      expect(find.text('Log in'), findsOneWidget);
    });

    testWidgets('an unreachable server says so and offers "Try again"', (tester) async {
      h.server.hosts['shop.example.com'] = 'down';
      await boot(tester);
      expect(find.textContaining('Could not reach the shop'), findsOneWidget);
      h.server.hosts.clear();
      await tapText(tester, 'Try again');
      expect(find.text('Buy a subscription'), findsOneWidget);
    });
  });

  group('login', () {
    Future<void> signInForm(
      WidgetTester tester, {
      String email = 'sara@example.com',
      String password = 'secret-pass',
    }) async {
      await tapText(tester, 'Log in');
      await enter(tester, 'Email', email);
      await enter(tester, 'Password', password);
    }

    testWidgets('the default login is email + password: no phone, no Telegram, no method switch', (tester) async {
      await boot(tester);
      await tapText(tester, 'Log in');
      expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);
      expect(find.text('Phone number'), findsNothing);
      expect(find.text('SMS code'), findsNothing);
      expect(find.text('Log in with Telegram'), findsNothing);
    });

    testWidgets('email + password opens the customer home with name, balance and subscription', (tester) async {
      await boot(tester);
      await signInForm(tester);
      await tester.tap(find.widgetWithText(PrimaryButton, 'Log in'));
      await settle(tester, 8);
      expect(find.text('Hello, Sara'), findsOneWidget);
      expect(find.byKey(const Key('shop-home-balance')), findsOneWidget);
      expect(find.text('120,000 Toman'), findsOneWidget);
      expect(find.text('Main'), findsOneWidget);
      // The server got the email and the password in the request body, nothing else identifies the customer.
      expect(
        h.server.bodiesSeen.any((b) => b.contains('"email":"sara@example.com"') && b.contains('"password"')),
        isTrue,
      );
    });

    testWidgets('the password is not kept: not in the secret store', (tester) async {
      await boot(tester);
      await signInForm(tester);
      await tester.tap(find.widgetWithText(PrimaryButton, 'Log in'));
      await settle(tester, 8);
      expect(h.secrets.values.values.join(), isNot(contains('secret-pass')));
      expect(h.secrets.values.values.join(), isNot(contains('sara@example.com')));
    });

    testWidgets('a malformed email or an empty password is caught before anything is sent', (tester) async {
      await boot(tester);
      await signInForm(tester, email: 'not-an-email', password: '');
      await tester.tap(find.widgetWithText(PrimaryButton, 'Log in'));
      await settle(tester);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);
      expect(h.server.requests.any((r) => r.contains('/auth/login')), isFalse);
    });

    testWidgets('a wrong password shows a localized message, not the server text, and no customer data', (
      tester,
    ) async {
      await boot(tester);
      await signInForm(tester, password: 'nope');
      await tester.tap(find.widgetWithText(PrimaryButton, 'Log in'));
      await settle(tester);
      expect(find.text('Wrong email or password.'), findsOneWidget);
      expect(find.text('Hello, Sara'), findsNothing);
    });

    testWidgets('too many wrong tries: the rate-limit message with the wait time', (tester) async {
      h.server.loginRateLimitAfter = 1;
      await boot(tester);
      await signInForm(tester, password: 'nope');
      await tester.tap(find.widgetWithText(PrimaryButton, 'Log in'));
      await settle(tester);
      await tester.tap(find.widgetWithText(PrimaryButton, 'Log in'));
      await settle(tester);
      expect(find.text('Too many tries. Wait 30 seconds and try again.'), findsOneWidget);
    });

    testWidgets('an unreachable server says so on the login page', (tester) async {
      await boot(tester);
      await signInForm(tester);
      h.server.hosts['shop.example.com'] = 'down';
      await tester.tap(find.widgetWithText(PrimaryButton, 'Log in'));
      await settle(tester);
      expect(find.textContaining('Could not reach the shop'), findsOneWidget);
    });

    testWidgets('the eye button shows and hides the password', (tester) async {
      await boot(tester);
      await signInForm(tester);
      bool hidden() => tester.widget<TextField>(find.widgetWithText(TextField, 'Password')).obscureText;
      expect(hidden(), isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(hidden(), isFalse);
      await tester.tap(find.byTooltip('Hide password'));
      await tester.pump();
      expect(hidden(), isTrue);
    });

    testWidgets('"Forgot your password?" opens the website page inside the allowed domains only', (tester) async {
      await boot(tester);
      await tapText(tester, 'Log in');
      await tapText(tester, 'Forgot your password?');
      expect(find.byKey(const Key('web-stub')), findsOneWidget);
      expect(h.webStarts.single.toString(), 'https://example.com/forgot-password');
    });

    testWidgets('a forgot-password address outside the brand web domains is never opened', (tester) async {
      h.server.forgotPasswordUrl = 'https://evil.example.org/reset';
      await boot(tester);
      await tapText(tester, 'Log in');
      await tapText(tester, 'Forgot your password?');
      expect(find.byKey(const Key('web-stub')), findsNothing);
      expect(h.webStarts, isEmpty);
    });

    testWidgets('no forgot-password link when the website does not give one', (tester) async {
      h.server.forgotPasswordUrl = '';
      await boot(tester);
      await tapText(tester, 'Log in');
      expect(find.text('Forgot your password?'), findsNothing);
    });

    testWidgets('phone + SMS code only appears when the server enables it, next to email + password', (tester) async {
      h.server.loginMethods = ['password', 'phone_code'];
      await boot(tester);
      await tapText(tester, 'Log in');
      await tapText(tester, 'SMS code');
      await enter(tester, 'Phone number', '09123456789');
      await tapText(tester, 'Send code');
      await enter(tester, 'Code', '12345');
      await tester.tap(find.widgetWithText(PrimaryButton, 'Log in'));
      await settle(tester, 8);
      expect(find.text('Hello, Sara'), findsOneWidget);
    });

    testWidgets('a wrong SMS code shows a localized message, not the server text', (tester) async {
      h.server.loginMethods = ['password', 'phone_code'];
      await boot(tester);
      await tapText(tester, 'Log in');
      await tapText(tester, 'SMS code');
      await enter(tester, 'Phone number', '09123456789');
      await tapText(tester, 'Send code');
      await enter(tester, 'Code', '99999');
      await tester.tap(find.widgetWithText(PrimaryButton, 'Log in'));
      await settle(tester);
      expect(find.text('The code is wrong.'), findsOneWidget);
      expect(find.text('Hello, Sara'), findsNothing);
    });

    testWidgets('the subscription shortcut gives a limited session: a banner and no buy button', (tester) async {
      await boot(tester, subscriptionInApp: true);
      await tapText(tester, 'I already have a subscription');
      await settle(tester, 8);
      expect(find.textContaining('Limited sign-in'), findsOneWidget);
      expect(find.text('Buy'), findsNothing);
    });

    testWidgets('the shortcut with no subscription in the app says so', (tester) async {
      await boot(tester);
      await tapText(tester, 'I already have a subscription');
      expect(find.text('There is no subscription in this app yet.'), findsOneWidget);
    });
  });

  group('customer home', () {
    testWidgets('shows only the modules the server enables; unknown ones are "Open on the website"', (tester) async {
      await boot(tester, signedIn: true);
      expect(find.text('Wallet'), findsWidgets);
      expect(find.text('Support tickets'), findsOneWidget);
      expect(find.text('Invite friends'), findsWidgets);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Devices and sessions'), findsOneWidget);
      await reveal(tester, 'Invoices');
      expect(find.text('Invoices'), findsOneWidget);
      expect(find.text('blog'), findsOneWidget);
      expect(find.text('Open on the website'), findsWidgets);
    });

    testWidgets('a module the server does not list is not shown', (tester) async {
      h.server.modules = ['dashboard', 'plans'];
      await boot(tester, signedIn: true);
      expect(find.text('Support tickets'), findsNothing);
      expect(find.text('Profile'), findsNothing);
      expect(find.text('Invoices'), findsNothing);
      expect(find.text('Buy'), findsOneWidget);
    });

    testWidgets('the account subscription is in the Servers screen, and logout asks first', (tester) async {
      await boot(tester, signedIn: true);
      expect(find.byKey(const Key('shop-days-left')), findsOneWidget);
      await tapText(tester, 'Log out');
      expect(
        find.text('You will be logged out of your account. Subscriptions already added to the app stay in the app.'),
        findsOneWidget,
      );
      await tapText(tester, 'Log out', last: true);
      await settle(tester, 8);
      expect(find.text('Buy a subscription'), findsOneWidget);
    });

    testWidgets('offline: the saved dashboard with "last updated"', (tester) async {
      await boot(tester, signedIn: true);
      expect(find.text('Hello, Sara'), findsOneWidget);
      h.server.hosts['shop.example.com'] = 'down';
      await tester.tap(find.byIcon(Icons.refresh_rounded).first);
      await settle(tester, 8);
      expect(find.text('Hello, Sara'), findsOneWidget);
      expect(find.textContaining('The server could not be reached'), findsOneWidget);
    });
  });

  group('buying', () {
    testWidgets('plans -> checkout -> card to card -> receipt -> done, subscription added once', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Buy');
      expect(find.text('Plans'), findsWidgets);
      await tapText(tester, 'Buy', last: true);
      expect(find.text('Checkout'), findsOneWidget);
      await tapText(tester, 'Card to card');
      await tapText(tester, 'Pay');
      expect(h.server.orders, hasLength(1));
      expect(find.text('6037 9900 0000 0000'), findsOneWidget);
      expect(find.text('Choose the receipt photo'), findsOneWidget);
      await tapText(tester, 'Choose the receipt photo');
      expect(find.textContaining('Receipt received'), findsOneWidget);
      h.server.complete(h.server.orders.keys.single);
      await tester.pump(const Duration(seconds: 4)); // the screen asks again by itself
      await settle(tester, 8);
      expect(find.byKey(const Key('shop-success-title')), findsOneWidget);
      expect(find.text('Your subscription is active!'), findsOneWidget);
      expect(find.byKey(const Key('shop-success-expiry')), findsOneWidget);
    });

    testWidgets('a coupon changes the total', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Buy');
      await tester.tap(find.widgetWithText(PrimaryButton, 'Buy').first);
      await settle(tester);
      await enter(tester, 'Coupon code', 'SPRING');
      await tapText(tester, 'Apply');
      expect(find.text('225,000 Toman'), findsWidgets);
      expect(find.textContaining('Coupon applied'), findsOneWidget);
      await enter(tester, 'Coupon code', 'WRONG');
      await tapText(tester, 'Apply');
      expect(find.text('This coupon is not valid.'), findsOneWidget);
    });

    testWidgets('renewing offers the plans of the same group and says which subscription', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Renew');
      expect(find.text('Renew Main'), findsOneWidget);
      expect(find.text('30 GB / 30 days'), findsOneWidget);
    });

    testWidgets('a new customer buys without an account: contact asked, no wallet method', (tester) async {
      await boot(tester);
      await tapText(tester, 'Buy');
      await tapText(tester, 'I am a new customer');
      expect(find.text('Checkout'), findsOneWidget);
      expect(find.text('Wallet balance'), findsNothing);
      await tapText(tester, 'Card to card');
      await tapText(tester, 'Pay'); // the contact is missing
      expect(h.server.orders, isEmpty);
      await enter(tester, 'Phone number', '09120000000');
      await tapText(tester, 'Pay');
      expect(h.server.orders, hasLength(1));
      expect(find.text('Choose the receipt photo'), findsOneWidget);
    });

    testWidgets('a gateway order opens only an https page and checks again on "I paid"', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Buy');
      await tapText(tester, 'Buy', last: true);
      await tapText(tester, 'Online payment');
      await tapText(tester, 'Pay');
      expect(find.text('Open the payment page'), findsOneWidget);
      h.server.complete(h.server.orders.keys.single);
      await tapText(tester, 'I paid: check now');
      await settle(tester, 8);
      expect(find.byKey(const Key('shop-success-title')), findsOneWidget);
    });

    testWidgets('a crypto order shows the exact amount, the address and a countdown', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Buy');
      await tapText(tester, 'Buy', last: true);
      await tapText(tester, 'Crypto');
      await tapText(tester, 'Pay');
      expect(find.textContaining('2.5137'), findsWidgets);
      expect(find.text('TQn9Y2khEsLJW1ChVWFMSMeRDow5KcbLSE'), findsOneWidget);
      expect(find.textContaining('Time left'), findsWidgets);
    });

    testWidgets('a rejected order says why, and the shop text is localized', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Buy');
      await tapText(tester, 'Buy', last: true);
      await tapText(tester, 'Card to card');
      await tapText(tester, 'Pay');
      h.server.reject(h.server.orders.keys.single, 'receipt');
      await tester.pump(const Duration(seconds: 4));
      await settle(tester, 6);
      expect(find.textContaining('The payment was not accepted'), findsOneWidget);
    });

    testWidgets('paying from the wallet needs enough balance', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Buy');
      await tapText(tester, 'Buy', last: true);
      await tapText(tester, 'Wallet balance');
      await tapText(tester, 'Pay');
      expect(find.text('Your wallet balance is not enough.'), findsOneWidget);
      expect(h.server.orders, isEmpty);
    });
  });

  group('wallet, tickets, referral, profile, devices', () {
    testWidgets('wallet: balance, transactions, top-up order', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Wallet', last: true);
      expect(find.byKey(const Key('shop-balance')), findsOneWidget);
      expect(find.text('Top-up'), findsOneWidget);
      await tapText(tester, 'Top up wallet', last: true);
      await enter(tester, 'Amount to add', '100000');
      await tapText(tester, 'Card to card');
      await tapText(tester, 'Pay');
      expect(h.server.orders.values.single['kind'], 'topup');
      expect(find.text('Choose the receipt photo'), findsOneWidget);
    });

    testWidgets('tickets: write one, read the staff answer', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Support tickets');
      expect(find.text('No tickets yet.'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add_rounded));
      await settle(tester);
      await enter(tester, 'Subject', 'Cannot connect');
      await enter(tester, 'Your message', 'It stops after a minute');
      await tapText(tester, 'Send');
      expect(find.text('It stops after a minute'), findsOneWidget);
      h.server.staffReply(h.server.tickets.keys.single, 'Please update the app');
      await tester.pageBack();
      await settle(tester);
      await tapText(tester, 'Cannot connect');
      expect(find.text('Please update the app'), findsOneWidget);
      expect(find.text('Support'), findsWidgets);
    });

    testWidgets('referral shows the code and the numbers', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Invite friends', last: true);
      expect(find.text('SARA10'), findsOneWidget);
      expect(find.text('Invited friends: 3'), findsOneWidget);
      expect(find.textContaining('Earned: 50,000'), findsOneWidget);
    });

    testWidgets('profile: save the name; a short new password is refused by the server text we map', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Profile');
      await enter(tester, 'Name', 'Sara K');
      await tapText(tester, 'Save');
      expect(find.text('Saved'), findsOneWidget);
      expect(h.server.users.values.first['name'], 'Sara K');
      await enter(tester, 'Current password', 'secret-pass');
      await enter(tester, 'New password (at least 8 characters)', 'short');
      await tester.tap(find.widgetWithText(GhostButton, 'Change password'));
      await settle(tester);
      expect(find.text('Please check the fields and try again.'), findsOneWidget);
    });

    testWidgets('devices and sessions: this device and the logged-in sessions', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Devices and sessions');
      expect(find.text('This device'), findsWidgets);
      expect(find.text('Logged-in devices'), findsOneWidget);
    });
  });

  group('website pages (WebView)', () {
    testWidgets('an extra module opens through a one-time link, only on a brand domain', (tester) async {
      await boot(tester, signedIn: true);
      await tapText(tester, 'Invoices');
      expect(find.byKey(const Key('web-stub')), findsOneWidget);
      expect(h.webStarts.single.host, 'example.com');
      expect(h.webStarts.single.queryParameters['to'], '/panel/invoices');
      expect(h.webAllowed!(Uri.parse('https://example.com/x')), isTrue);
      expect(h.webAllowed!(Uri.parse('https://evil.net/x')), isFalse);
      expect(h.webAllowed!(Uri.parse('http://example.com/x')), isFalse);
    });

    testWidgets('a link to another domain is refused and never loaded', (tester) async {
      h = ShopHarness(webDomains: const ['other.org']);
      await boot(tester, signedIn: true);
      await tapText(tester, 'Invoices');
      expect(find.byKey(const Key('web-stub')), findsNothing);
      expect(find.text('This address is not allowed here, so it was not opened.'), findsOneWidget);
      expect(h.webStarts, isEmpty);
    });
  });

  group('privacy settings', () {
    testWidgets('screenshots are blocked on the login screen only while it is open, then the global setting returns', (
      tester,
    ) async {
      final dev = FakeDevice();
      await boot(tester, settings: {'shop.secure': '1'}, device: dev);
      await tapText(tester, 'Log in');
      expect(dev.calls, contains('screen:true'));
      await tester.pageBack();
      await settle(tester);
      expect(dev.calls.last, 'screen:false');
    });

    testWidgets('with the setting off the login screen leaves the window alone', (tester) async {
      final dev = FakeDevice();
      await boot(tester, device: dev);
      await tapText(tester, 'Log in');
      expect(dev.calls.where((c) => c.startsWith('screen')), isEmpty);
    });

    testWidgets('the locked account area asks the phone before showing anything', (tester) async {
      final dev = FakeDevice()..answer = false;
      await boot(tester, signedIn: true, settings: {'shop.lock': '1'}, device: dev);
      expect(find.textContaining('The account area is locked'), findsOneWidget);
      expect(find.text('Hello, Sara'), findsNothing);
      dev.answer = true;
      await tapText(tester, 'Unlock');
      await settle(tester, 8);
      expect(find.text('Hello, Sara'), findsOneWidget);
    });
  });
}
