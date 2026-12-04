import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';

import '../fakes.dart';
import '../helpers.dart';
import 'home_layout_test.dart' show homeTestSizes;

const _uuid = '0b8a1f2c-1111-4a2b-9c3d-123456789abc';

String _tr(String host, String name) => 'trojan://pw@$host:443?security=tls#${Uri.encodeComponent(name)}';

String _pq(String name) =>
    'vless://$_uuid@pq.example.com:4060?type=tcp&security=none'
    '&encryption=mlkem768x25519plus.native.0rtt.${'A' * 1579}#${Uri.encodeComponent(name)}';

/// One subscription "Panel" with six servers on both cores plus one manual config.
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
}

/// The redesigned Servers screen on every required size, in LTR and RTL, at font scale 1.0 and 1.3:
/// zero RenderFlex overflow, quick actions above core cards, unified core panel below.
void main() {
  for (final e in homeTestSizes.entries) {
    for (final lang in ['en', 'fa']) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('servers ${e.key} $lang x$scale', (tester) async {
          await openServers(tester, e.value, lang, scale);
          _noError(tester);

          final fastestTop = tester.getTopLeft(find.byKey(const Key('connect-fastest'))).dy;
          final coreTop = tester.getTopLeft(find.byKey(const Key('core-all'))).dy;
          final panelTop = tester.getTopLeft(find.byKey(const Key('selected-core-panel'))).dy;
          expect(fastestTop, lessThan(coreTop));
          expect(coreTop, lessThan(panelTop));
          expect(tester.getRect(find.byKey(const Key('core-all'))).left, greaterThanOrEqualTo(0));

          await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
          await tester.pumpAndSettle();
          _noError(tester);
        });
      }
    }
  }
}

void _noError(WidgetTester tester) {
  final ex = tester.takeException();
  if (ex != null) fail(ex is FlutterError ? ex.toStringDeep() : '$ex');
}
