import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/features/home/announcement_banner.dart';
import 'package:vpn_app/features/home/config_box.dart';
import 'package:vpn_app/features/home/home_sizing.dart';
import 'package:vpn_app/features/shell/floating_button.dart';

import '../fakes.dart';
import '../helpers.dart';

/// The Home prompt's sizing rules, checked on the real screen: every required size, with and without the
/// banner, in LTR and RTL, at font scale 1.0 and 1.3. No RenderFlex overflow anywhere, globe and box are
/// proportionate (they match the sizing function), the box never touches the bottom menu and, unless the
/// page has to scroll, the free zone for the floating button is intact.
const homeTestSizes = <String, Size>{
  '320x568': Size(320, 568),
  '360x640': Size(360, 640),
  '360x780': Size(360, 780),
  '390x844': Size(390, 844),
  '412x915': Size(412, 915),
  'tablet 800x1280': Size(800, 1280),
  'landscape 780x360': Size(780, 360),
  'foldable 673x841': Size(673, 841),
};

const _trojan = 'trojan://pw@tr.example.com:443?security=tls#Netherlands-1';
const _announcement = 'Maintenance tonight at 02:00 (UTC+3). Connections may drop for a minute.';

Future<ServerRepository> repoWith({required bool banner}) async {
  final r = await memoryRepo(
    fetcher: FakeFetcher([
      FetchedSubscription(
        decoded: decodeSubscription(_trojan),
        title: 'Panel',
        announce: banner ? _announcement : null,
        announceUrl: null,
      ),
    ]),
  );
  await r.addSubscription('https://sub.example.com/sub/x');
  return r;
}

void main() {
  for (final e in homeTestSizes.entries) {
    for (final banner in [false, true]) {
      for (final lang in ['en', 'fa']) {
        for (final scale in [1.0, 1.3]) {
          testWidgets('home ${e.key} ${banner ? 'banner' : 'no banner'} $lang x$scale', (tester) async {
            tester.view.physicalSize = e.value;
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.reset);
            addTearDown(tester.platformDispatcher.clearAllTestValues);
            final s = await tester.runAsync(
              () => memorySettings({SettingsRepository.kLocale: lang, SettingsRepository.kOnboarded: '1'}),
            );
            final repo = await tester.runAsync(() => repoWith(banner: banner));
            await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: repo!));
            await tester.pumpAndSettle();

            // any RenderFlex overflow would be reported as a test exception
            expect(tester.takeException(), isNull);
            expect(find.byType(AnnouncementBanner), banner ? findsOneWidget : findsNothing);

            final box = tester.getRect(find.byType(ConfigBox));
            final globe = tester.getRect(find.byKey(const Key('home-globe')));
            expect(find.byType(FloatingConnectButton), findsOneWidget);
            expect(globe.overlaps(box), isFalse, reason: 'globe $globe vs box $box');
            expect(box.top, greaterThanOrEqualTo(0));

            final landscape = e.value.width > e.value.height;
            if (!landscape) {
              // the globe is the hero: never smaller than the minimum, never bigger than its cap; the box
              // between 150 and 190 (x1.25 for big text) and never the bigger of the two on a normal screen
              expect(globe.height, inInclusiveRange(160, 300));
              expect(box.height, inInclusiveRange(150, 190 * 1.25 + .5));
              if (e.value.height >= 780) {
                expect(box.height, lessThanOrEqualTo(globe.height), reason: 'the box must not look bigger');
              }
              // the content column is capped and centred
              expect(box.width, lessThanOrEqualTo(homeMaxContentWidth - 36 + .5));
              expect(box.center.dx, closeTo(e.value.width / 2, 1));
              // the box is not pinned to the bottom menu: when nothing scrolls, the free zone under it holds
              // the button, its gap, the Ping pill and 10 dp
              final menuTop = e.value.height - 64 - 8 - 10;
              if (e.value.height >= 780) {
                expect(menuTop - box.bottom, greaterThanOrEqualTo(homeButtonZone - 1), reason: 'free zone');
              }
            }
          });
        }
      }
    }
  }

  testWidgets('the button zone: the default floating button sits under the config box, at the physical left', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    final repo = await tester.runAsync(() => repoWith(banner: true));
    await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: repo!));
    await tester.pumpAndSettle();
    final box = tester.getRect(find.byType(ConfigBox));
    final fab = tester.getRect(find.byKey(const Key('floating-connect')));
    expect(fab.left, closeTo(14, 1));
    expect(fab.top, greaterThanOrEqualTo(box.bottom - 1));
  });
}
