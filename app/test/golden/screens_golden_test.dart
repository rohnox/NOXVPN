// Golden (screenshot) tests. Images are rendered with the real Vazirmatn font.
//   update:  flutter test --update-goldens --tags golden
//   check:   flutter test --tags golden
// Font rendering differs slightly between operating systems, so CI (Linux) skips
// this tag; goldens are checked on the Windows build machine.
@Tags(['golden'])
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/theme/tokens.dart';

import '../fakes.dart';
import '../helpers.dart';

/// Decodes asset images for real (outside fake async) so goldens show the logo.
Future<void> precacheImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> shoot(
    WidgetTester tester,
    Map<String, String> settings,
    String name, {
    List<String> taps = const [],
    Future<ServerRepository> Function()? repo,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(() => memorySettings(settings));
    await tester.pumpWidget(testApp(s!, repo: (await tester.runAsync(repo ?? memoryRepo))!));
    await tester.pumpAndSettle();
    await precacheImages(tester);
    // the globe's land data and the flags are real async work: let them finish before the picture
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump();
    for (final text in taps) {
      // "tip:…" = an icon-only button, found by its tooltip
      final f = text.startsWith('tip:') ? find.byTooltip(text.substring(4)) : find.text(text);
      if (f.evaluate().isEmpty) {
        // further down a lazy list (not built yet): scroll the visible list until it shows
        await tester.dragUntilVisible(f, find.byType(Scrollable).hitTestable().first, const Offset(0, -200));
      }
      // built but below the visible area: bring it into view first
      await tester.ensureVisible(f.last);
      await tester.pumpAndSettle();
      await tester.tap(f.last);
      await tester.pumpAndSettle();
      await precacheImages(tester);
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  for (final t in ThemeTokens.all) {
    testWidgets('home ${t.id} fa', (tester) async {
      await shoot(tester, {
        SettingsRepository.kLocale: 'fa',
        SettingsRepository.kOnboarded: '1',
        SettingsRepository.kTheme: t.id,
      }, 'home_${t.id}_fa');
    });
  }

  testWidgets('home softPurple en', (tester) async {
    await shoot(tester, {SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}, 'home_softPurple_en');
  });

  testWidgets('welcome fa', (tester) async {
    await shoot(tester, {SettingsRepository.kLocale: 'fa'}, 'welcome_fa');
  });

  testWidgets('settings fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
      'settings_fa',
      taps: ['تنظیمات'],
    );
  });

  testWidgets('theme picker fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
      'themes_fa',
      taps: ['تنظیمات', 'ظاهر و زبان', 'تم'],
    );
  });

  testWidgets('appearance fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
      'appearance_fa',
      taps: ['تنظیمات', 'ظاهر و زبان'],
    );
  });

  // A manual server + one subscription (2 servers, usage, announcement), some tested.
  Future<ServerRepository> withServers() async {
    final r = await memoryRepo(
      fetcher: FakeFetcher([
        FetchedSubscription(
          decoded: decodeSubscription(
            'trojan://pw@tr.example.com:443?security=tls#Netherlands-1\n'
            'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@pq.example.com:4060?type=tcp&security=none'
            '&encryption=mlkem768x25519plus.native.0rtt.${'A' * 1579}#Netherlands-PQ',
          ),
          title: 'NEXUS Gold',
          updateHours: 12,
          usage: const SubscriptionUsage(upload: 1 << 28, download: 3 << 30, total: 20 << 30, expire: null),
          announce: 'سرورهای جدید اضافه شد. برای تمدید: https://t.me/example',
        ),
      ]),
    );
    final manual = await r.addManual(parseShareLink(sampleRealityLink));
    final sub = await r.addSubscription('https://sub.example.com/sub/x');
    final subs = await r.servers(subscriptionId: sub);
    await r.recordTest(manual, tcpMs: 60, delayMs: 410);
    await r.recordTest(subs[0].id, tcpMs: 45, delayMs: 180);
    await r.recordTest(subs[1].id, tcpMs: 48, delayMs: 230);
    return r;
  }

  testWidgets('servers all fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
      'servers_all_fa',
      taps: ['سرورها'],
      repo: withServers,
    );
  });

  testWidgets('home with subscription fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
      'home_subscription_fa',
      repo: withServers,
    );
  });

  // Two subscriptions ("All" group): "Manage" opens the list with Edit / Delete under each one
  // (the list shows no clock time, so the image does not change from minute to minute).
  testWidgets('subscription manage fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
      'subscription_manage_fa',
      taps: ['تنظیمات', 'حساب و اشتراک', 'اشتراک‌ها'],
      repo: () async {
        final r = await withServers();
        final second = await r.addSubscription('https://sub2.example.com/sub/y');
        await r.renameSubscription(second, 'اشتراک خانواده');
        return r;
      },
    );
  });

  // One OpenVPN profile (MikroTik style, login entered) and one WireGuard profile (in use).
  Future<ServerRepository> withProfiles() async {
    final r = await memoryRepo();
    final ovpn = VpnFile.parse(
      'client\ndev tun\nproto tcp-client\nremote ovpn.example.com 1194\ncipher AES-256-CBC\nauth-user-pass\n'
      '<ca>\nCA\n</ca>\n',
      fileName: 'دفتر تهران.ovpn',
    ).copyWith(username: 'u', password: 'p');
    await r.addProfile(ovpn.toSpec());
    final wg = VpnFile.parse(
      '[Interface]\nPrivateKey = ${base64.encode(List.filled(32, 1))}\nAddress = 10.7.0.2/32\n'
      '[Peer]\nPublicKey = ${base64.encode(List.filled(32, 2))}\nEndpoint = 5.6.7.8:51820\n',
      fileName: 'Home WireGuard.conf',
    );
    await r.addProfile(wg.toSpec());
    return r;
  }

  testWidgets('profiles fa', (tester) async {
    await shoot(
      tester,
      {
        SettingsRepository.kLocale: 'fa',
        SettingsRepository.kOnboarded: '1',
        'server.group': 'profiles',
        'server.selected': '2',
      },
      'profiles_fa',
      taps: ['سرورها', 'فایل‌های WG/OVPN'],
      repo: withProfiles,
    );
  });

  testWidgets('advanced fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1', 'adv.motion': 'saver'},
      'advanced_fa',
      taps: ['تنظیمات', 'پیشرفته', 'اتصال'],
    );
  });

  for (final (name, taps) in [
    ('protocols_fa', ['پیشرفته', 'هسته‌ها و پروتکل‌ها', 'تنظیمات پروتکل‌ها']),
    ('share_fa', ['پیشرفته', 'اتصال', 'اشتراک‌گذاری پراکسی']),
    ('settings_full_fa', ['پیشرفته']),
    ('test_urls_fa', ['پیشرفته', 'اتصال', 'آدرس تست تأخیر واقعی']),
  ]) {
    testWidgets(name, (tester) async {
      await shoot(
        tester,
        {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
        name,
        taps: ['تنظیمات', ...taps],
      );
    });
  }

  // revision 4: shop placeholder (no shop server yet), the "+" sheet, the manual builder,
  // and the servers tab showing one subscription with the protocol filter
  testWidgets('shop fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
      'shop_fa',
      taps: ['فروشگاه'],
    );
  });

  testWidgets('add sheet fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
      'add_sheet_fa',
      taps: ['سرورها', 'tip:افزودن اشتراک یا کانفیگ'],
      repo: withServers,
    );
  });

  testWidgets('manual config fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
      'manual_config_fa',
      taps: ['سرورها', 'tip:افزودن اشتراک یا کانفیگ', 'ساخت دستی کانفیگ', 'REALITY'],
    );
  });

  testWidgets('servers subscription fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
      'servers_subscription_fa',
      taps: ['سرورها', 'NEXUS Gold'],
      repo: withServers,
    );
  });

  testWidgets('about fa', (tester) async {
    await shoot(
      tester,
      {SettingsRepository.kLocale: 'fa', SettingsRepository.kOnboarded: '1'},
      'about_fa',
      taps: ['تنظیمات', 'پشتیبانی و درباره', 'درباره'],
    );
  });
}
