import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/servers/announcement.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/features/home/announcement_banner.dart';

import '../fakes.dart';
import '../helpers.dart';

const _trojan = 'trojan://pw@tr.example.com:443?security=tls#Netherlands-1';

Future<ServerRepository> _repo(String? text, String? url) async {
  final r = await memoryRepo(
    fetcher: FakeFetcher([
      FetchedSubscription(decoded: decodeSubscription(_trojan), title: 'Panel', announce: text, announceUrl: url),
    ]),
  );
  await r.addSubscription('https://sub.example.com/sub/x');
  return r;
}

void main() {
  group('announcement helpers', () {
    test('announce-url: plain or base64, http(s) only', () {
      expect(decodeAnnounceUrl('https://t.me/x'), 'https://t.me/x');
      expect(decodeAnnounceUrl('base64:aHR0cHM6Ly90Lm1lL3g='), 'https://t.me/x');
      expect(decodeAnnounceUrl('javascript:alert(1)'), isNull);
      expect(decodeAnnounceUrl('tg://resolve?domain=x'), isNull);
      expect(decodeAnnounceUrl('https://'), isNull);
      expect(decodeAnnounceUrl(''), isNull);
      expect(decodeAnnounceUrl(null), isNull);
    });

    test('the hash is stable and changes with the text or the link', () {
      expect(announcementHash('hello', null), announcementHash('hello', null));
      expect(announcementHash('hello', null), isNot(announcementHash('hello!', null)));
      expect(announcementHash('hello', null), isNot(announcementHash('hello', 'https://a.example')));
      expect(announcementHash('x', null), hasLength(16));
    });

    test('text direction follows the text', () {
      expect(isRtlText('سرورهای جدید'), isTrue);
      expect(isRtlText('12:00 سرورهای جدید'), isTrue);
      expect(isRtlText('New servers'), isFalse);
      expect(isRtlText('امشب update'), isTrue);
      expect(isRtlText('update امشب'), isFalse);
      expect(isRtlText('123'), isFalse);
    });
  });

  group('announcement banner on Home', () {
    Future<void> phone(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
    }

    testWidgets('shows, follows the text direction, expands, has no dismiss button', (tester) async {
      await phone(tester);
      final s = await tester.runAsync(
        () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
      );
      const text = 'سرورهای جدید اضافه شد. برای تمدید با ما در تماس باشید و از تخفیف ویژه‌ی این هفته استفاده کنید.';
      final repo = await tester.runAsync(() => _repo(text, 'https://t.me/example'));
      await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: repo!));
      await tester.pumpAndSettle();

      expect(find.byType(AnnouncementBanner), findsOneWidget);
      // English app, Persian text: the banner itself is right-to-left
      final dir = tester.widget<Directionality>(
        find.descendant(of: find.byType(AnnouncementBanner), matching: find.byType(Directionality)).first,
      );
      expect(dir.textDirection, TextDirection.rtl);

      // two lines collapsed, everything once expanded
      final collapsed = tester.getSize(find.byType(AnnouncementBanner)).height;
      await tester.tap(find.byIcon(Icons.expand_more_rounded));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnnouncementBanner)).height, greaterThan(collapsed));

      // the link button asks first; Cancel opens nothing
      await tester.tap(find.byTooltip('Open the link'));
      await tester.pumpAndSettle();
      expect(find.text('Open this link?'), findsOneWidget);
      expect(find.text('https://t.me/example'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Open this link?'), findsNothing);

      // there is no way to dismiss it
      expect(find.byTooltip('Dismiss'), findsNothing);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
      expect(find.byType(AnnouncementBanner), findsOneWidget);

      // a fresh start with the same announcement: still there
      final again = await tester.runAsync(() => _repo(text, 'https://t.me/example'));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(testApp(s, platform: FakeTunnelPlatform(), repo: again!));
      await tester.pumpAndSettle();
      expect(find.byType(AnnouncementBanner), findsOneWidget);
    });

    testWidgets('no announcement: nothing is shown and the page starts with the next element', (tester) async {
      await phone(tester);
      final s = await tester.runAsync(
        () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
      );
      final repo = await tester.runAsync(() => _repo(null, null));
      await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: repo!));
      await tester.pumpAndSettle();
      expect(find.byType(AnnouncementBanner), findsNothing);
    });
  });
}
