import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/fab/fab_settings.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/features/home/announcement_banner.dart';
import 'package:vpn_app/features/home/connect_pill_button.dart';
import 'package:vpn_app/features/home/connection_hero_card.dart';
import 'package:vpn_app/features/home/data_ring_card.dart';
import 'package:vpn_app/features/shell/floating_button.dart';

import '../fakes.dart';
import '../helpers.dart';

/// Home layout checks across all required screen sizes, with and without banner, in LTR and RTL,
/// at font scales 1.0 and 1.3: zero RenderFlex overflow, Hero + Data Ring + Primary Connect Pill
/// cleanly stacked without overlap.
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

            expect(tester.takeException(), isNull);
            expect(find.byType(AnnouncementBanner), banner ? findsOneWidget : findsNothing);
            expect(find.byType(ConnectionHeroCard), findsOneWidget);
            expect(find.byType(DataRingCard), findsOneWidget);
            expect(find.byType(PrimaryConnectPill), findsOneWidget);
            expect(find.byType(FloatingConnectButton), findsNothing);

            final hero = tester.getRect(find.byType(ConnectionHeroCard));
            final ring = tester.getRect(find.byType(DataRingCard));
            expect(hero.overlaps(ring), isFalse, reason: 'hero $hero vs ring $ring');
            expect(hero.height, closeTo(252, 1));
          });
        }
      }
    }
  }

  testWidgets('floating mode toggle shows the draggable orb instead of the capsule button', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({
        SettingsRepository.kLocale: 'en',
        SettingsRepository.kOnboarded: '1',
        'fab.v1': const FabSettings(useFloating: true).encode(),
      }),
    );
    final repo = await tester.runAsync(() => repoWith(banner: false));
    await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: repo!));
    await tester.pumpAndSettle();
    expect(find.byType(PrimaryConnectPill), findsNothing);
    expect(find.byType(FloatingConnectButton), findsOneWidget);
    final hero = tester.getRect(find.byType(ConnectionHeroCard));
    final fab = tester.getRect(find.byKey(const Key('floating-connect')));
    expect(fab.center.dx, closeTo(180, 1));
    expect(fab.top, greaterThanOrEqualTo(hero.bottom - 1));
  });
}
