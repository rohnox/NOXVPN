import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/features/flags/dot_flag.dart';

import '../fakes.dart';
import '../helpers.dart';
import 'home_layout_test.dart' show homeTestSizes;

const _uuid = '0b8a1f2c-1111-4a2b-9c3d-123456789abc';

String _tr(String host, String name) => 'trojan://pw@$host:443?security=tls#${Uri.encodeComponent(name)}';

String _pq(String name) =>
    'vless://$_uuid@pq.example.com:4060?type=tcp&security=none'
    '&encryption=mlkem768x25519plus.native.0rtt.${'A' * 1579}#${Uri.encodeComponent(name)}';

/// One subscription "Panel" with six servers on both cores (some measured, one unreachable, one favourite)
/// plus one custom config: the shape of a real Servers screen.
Future<ServerRepository> serversRepoForLayout() async {
  final body = [
    _tr('de.example.com', 'Germany Frankfurt'),
    _tr('tr.example.com', 'Turkey Istanbul'),
    _tr('us.example.com', 'United States Los Angeles'),
    _tr('at.example.com', 'Austria Vienna'),
    _pq('Netherlands-PQ'),
    _tr('jp.example.com', 'Japan Tokyo'),
  ].join('\n');
  final r = await memoryRepo(
    fetcher: FakeFetcher([FetchedSubscription(decoded: decodeSubscription(body), title: 'Panel')]),
  );
  await r.addSubscription('https://sub.example.com/sub/x');
  await r.addManual(parseShareLink(sampleRealityLink.replaceFirst(RegExp(r'#.*$'), '#My%20config')));
  final all = await r.servers();
  int idOf(String part) => all.firstWhere((s) => s.name.contains(part)).id;
  await r.recordTest(idOf('Germany'), delayMs: 139);
  await r.recordTest(idOf('Turkey'), delayMs: 206);
  await r.recordTest(idOf('United'), delayMs: 304);
  await r.recordTest(idOf('Austria'), delayMs: -1);
  await r.setFavorite(idOf('Germany'), true);
  return r;
}

Future<void> openServers(WidgetTester tester, Size size, String lang, double scale) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final s = await tester.runAsync(
    () => memorySettings({SettingsRepository.kLocale: lang, SettingsRepository.kOnboarded: '1'}),
  );
  final repo = await tester.runAsync(serversRepoForLayout);
  await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: repo!));
  await tester.pumpAndSettle();
  await tester.tap(find.text(lang == 'fa' ? 'سرورها' : 'Servers').last);
  await tester.pumpAndSettle();
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250))); // flag bitmaps
  await tester.pump();
}

/// The Servers screen on every required size, in LTR and RTL, at font scale 1.0 and 1.3: no RenderFlex
/// overflow, the configs/subs group sits above the core filter row, the cards are at least 72 dp high,
/// and the last card can be scrolled clear of the floating button and the bottom menu.
void main() {
  for (final e in homeTestSizes.entries) {
    for (final lang in ['en', 'fa']) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('servers ${e.key} $lang x$scale', (tester) async {
          await openServers(tester, e.value, lang, scale);
          _noError(tester);

          final groupTop = tester.getTopLeft(find.byKey(const Key('group-all'))).dy;
          final coreTop = tester.getTopLeft(find.byKey(const Key('core-all'))).dy;
          expect(groupTop, lessThan(coreTop), reason: 'configs/subs group first, core filter below it');
          // the chips of both groups are fully inside the screen horizontally (they scroll, never overflow)
          expect(tester.getRect(find.byKey(const Key('core-all'))).left, greaterThanOrEqualTo(0));

          // every card is a full flag card of 72 dp or more, and none overflows the screen sideways
          // (on a very short screen the cards start below the fold: scroll them in)
          for (var i = 0; i < 6 && find.byType(FlagCard).evaluate().isEmpty; i++) {
            await tester.drag(find.byType(ListView).first, const Offset(0, -150));
            await tester.pumpAndSettle();
          }
          expect(find.byType(FlagCard), findsWidgets);
          final first = tester.getRect(find.byType(FlagCard).first);
          expect(first.height, greaterThanOrEqualTo(72 - .5));
          expect(first.left, greaterThanOrEqualTo(0));
          expect(first.right, lessThanOrEqualTo(e.value.width + .5));

          // scroll to the end: the last card ends above the bottom menu and the floating button zone
          await tester.drag(find.byType(ListView).first, const Offset(0, -3000));
          await tester.pumpAndSettle();
          _noError(tester);
          final last = tester.getRect(find.byType(FlagCard).last);
          expect(last.bottom, lessThanOrEqualTo(e.value.height - 64 - 8 - 10 + .5), reason: 'clear of the menu');
        });
      }
    }
  }
}

/// No exception, and when there is one (RenderFlex overflow) its full report names the widget.
void _noError(WidgetTester tester) {
  final ex = tester.takeException();
  if (ex != null) fail(ex is FlutterError ? ex.toStringDeep() : '$ex');
}
