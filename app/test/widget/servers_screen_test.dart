import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/features/flags/country_flag.dart';
import 'package:vpn_app/features/servers/servers_screen.dart';
import 'package:vpn_app/ui/widgets.dart';

import '../fakes.dart';
import '../helpers.dart';

const _uuid = '0b8a1f2c-1111-4a2b-9c3d-123456789abc';

String _pq(String name) =>
    'vless://$_uuid@pq.example.com:4060?type=tcp&security=none'
    '&encryption=mlkem768x25519plus.native.0rtt.${'A' * 1579}#${Uri.encodeComponent(name)}';

String _tr(String host, String name) => 'trojan://pw@$host:443?security=tls#${Uri.encodeComponent(name)}';

/// A subscription "NOX" (2 sing-box servers + 1 Xray-core server + 2 info entries) and 1 custom config.
Future<ServerRepository> _repo({bool withManual = true}) async {
  final body = [
    'vless://$_uuid@0.0.0.0:1?type=tcp&security=none#${Uri.encodeComponent('🔰 USER code: abc123')}',
    _tr('127.0.0.1', 'Remaining: 5 GB'),
    _tr('de.example.com', '🇩🇪 | Germany-1 🔰'),
    _tr('fi.example.com', 'Finland 2'),
    _pq('Netherlands-PQ'),
  ].join('\n');
  final r = await memoryRepo(
    fetcher: FakeFetcher([FetchedSubscription(decoded: decodeSubscription(body), title: 'NOX')]),
  );
  await r.addSubscription('https://sub.example.com/sub/x');
  if (withManual) {
    await r.addManual(parseShareLink(sampleRealityLink.replaceFirst(RegExp(r'#.*$'), '#My%20config')));
  }
  return r;
}

void main() {
  Future<void> open(WidgetTester tester, {Map<String, String> extra = const {}, ServerRepository? repo}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1', ...extra}),
    );
    final r = repo ?? await tester.runAsync(_repo);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: r!));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Servers').last);
    await tester.pumpAndSettle();
  }

  testWidgets('no connect button on servers tab; quick action pills sit above core cards and unified panel', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(ServersScreen), findsOneWidget);
    expect(find.text('Connect'), findsNothing);
    expect(find.byType(PrimaryButton), findsNothing);
    expect(find.byKey(const Key('servers-search')), findsNothing);

    final fastestY = tester.getTopLeft(find.byKey(const Key('connect-fastest'))).dy;
    final coreY = tester.getTopLeft(find.byKey(const Key('core-all'))).dy;
    final panelY = tester.getTopLeft(find.byKey(const Key('selected-core-panel'))).dy;
    expect(fastestY, lessThan(coreY));
    expect(coreY, lessThan(panelY));
  });

  testWidgets('core cards show real engine counts and filter the unified panel', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('core-all')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('core-all')), matching: find.text('4 configs')), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('core-sing-box')), matching: find.text('3 configs')),
      findsOneWidget,
    );
    expect(find.descendant(of: find.byKey(const Key('core-Xray')), matching: find.text('1 configs')), findsOneWidget);
    expect(find.byKey(const Key('core-xray')), findsNothing);

    // Filter by Xray core: only Netherlands-PQ remains
    await tester.tap(find.byKey(const Key('core-Xray')));
    await tester.pumpAndSettle();
    expect(find.text('Netherlands-PQ'), findsOneWidget);
    expect(find.text('Germany-1'), findsNothing);
    // Manual group has 0 Xray configs so it disappears completely
    expect(find.byKey(const Key('group-manual')), findsNothing);
  });

  testWidgets('local configs group is completely hidden when manual count is 0', (tester) async {
    final repo = await tester.runAsync(() => _repo(withManual: false));
    await open(tester, repo: repo);
    expect(find.byKey(const Key('group-manual')), findsNothing);
    expect(find.text('Germany-1'), findsOneWidget);
    expect(find.text('Finland 2'), findsOneWidget);
  });

  testWidgets('horizontal group tabs sit side-by-side and tapping a tab shows its configs below', (tester) async {
    await open(tester);
    final subTab = find.byKey(const Key('group-sub:1'));
    final manualTab = find.byKey(const Key('group-manual'));
    expect(subTab, findsOneWidget);
    expect(manualTab, findsOneWidget);
    expect(tester.getTopLeft(subTab).dy, closeTo(tester.getTopLeft(manualTab).dy, 2));
    expect(find.text('Germany-1'), findsOneWidget);

    await tester.tap(manualTab);
    await tester.pumpAndSettle();
    expect(find.text('My config'), findsOneWidget);
    expect(find.text('Germany-1'), findsNothing);

    await tester.tap(subTab);
    await tester.pumpAndSettle();
    expect(find.text('Germany-1'), findsOneWidget);
  });

  testWidgets('location rows show cleaned names, country codes, protocol subtitles, and select cleanly', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Germany-1'), findsOneWidget);
    expect(find.text('🇩🇪'), findsNothing);
    expect(find.textContaining('🔰'), findsNothing);
    expect(find.byType(CountryFlagTile), findsWidgets);
    expect(find.text('DE'), findsOneWidget);
    expect(find.text('FI'), findsOneWidget);
    expect(find.text('TROJAN · TLS'), findsWidgets);

    await tester.tap(find.text('Germany-1'));
    await tester.pumpAndSettle();
    expect(find.text('Selected: Germany-1'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets('automatic connection toggle lives in the ⋮ menu and persists per subscription', (tester) async {
    final repo = await tester.runAsync(_repo);
    await open(tester, repo: repo);
    Future<void> openMenu() async {
      await tester.tap(find.byKey(const Key('servers-menu')));
      await tester.pumpAndSettle();
    }

    await openMenu();
    final toggle = find.byKey(const Key('failover-toggle'));
    expect(toggle, findsOneWidget);
    expect(tester.widget<CheckedPopupMenuItem<String>>(toggle).checked, isTrue);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await openMenu();
    expect(tester.widget<CheckedPopupMenuItem<String>>(toggle).checked, isFalse);
    expect((await tester.runAsync(repo!.subscriptions))!.single.failover, isFalse);
  });

  testWidgets('search opens from the magnifier and filters; closing it clears the filter', (tester) async {
    await open(tester);
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('servers-search')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('servers-search')), 'finland');
    await tester.pumpAndSettle();
    expect(find.text('Finland 2'), findsOneWidget);
    expect(find.text('Germany-1'), findsNothing);
    await tester.tap(find.byIcon(Icons.search_off_rounded));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('servers-search')), findsNothing);
    expect(find.text('Germany-1'), findsOneWidget);
  });

  test('sort by ping: answered fast to slow, untested next, unreachable last; favourites lead their class', () {
    ServerRow row(int id, {int? ms, bool fav = false}) =>
        ServerRow(id: id, name: 's$id', protocol: 'trojan', label: 'x', hostHint: 'h', favorite: fav, lastDelayMs: ms);
    final rows = [
      row(1, ms: -1),
      row(2),
      row(3, ms: 300),
      row(4, ms: 90),
      row(5, fav: true),
      row(6, ms: 90, fav: true),
    ];
    expect([for (final r in sortServersByPing(rows)) r.id], [6, 4, 3, 5, 2, 1]);
    expect([for (final r in sortServersByPing(rows, enabled: false)) r.id], [1, 2, 3, 4, 5, 6]);
  });

  testWidgets('an unreachable server is dimmed and listed after the answered ones', (tester) async {
    final repo = await tester.runAsync(_repo);
    final all = (await tester.runAsync(repo!.servers))!;
    final de = all.firstWhere((r) => r.name.contains('Germany'));
    final fi = all.firstWhere((r) => r.name.contains('Finland'));
    await tester.runAsync(() => repo.recordTest(de.id, delayMs: -1));
    await tester.runAsync(() => repo.recordTest(fi.id, delayMs: 120));
    await open(tester, repo: repo);
    expect(
      tester.getTopLeft(find.text('Finland 2')).dy,
      lessThan(tester.getTopLeft(find.text('Germany-1')).dy),
      reason: 'answered servers sort above unreachable ones',
    );
    final dim = tester.widget<Opacity>(find.ancestor(of: find.text('Germany-1'), matching: find.byType(Opacity)).first);
    expect(dim.opacity, lessThan(1));
  });

  testWidgets('core row lists WireGuard and OpenVPN when such files exist and switches cleanly', (tester) async {
    final repo = await tester.runAsync(() async {
      final r = await _repo();
      await r.addProfile(
        VpnFile.parse(
          'client\ndev tun\nproto tcp-client\nremote ovpn.example.com 1194\nauth-user-pass\n<ca>\nCA\n</ca>\n',
          fileName: 'Office.ovpn',
        ).copyWith(username: 'u', password: 'p').toSpec(),
      );
      await r.addProfile(
        VpnFile.parse(
          '[Interface]\nPrivateKey = ${base64.encode(List.filled(32, 1))}\nAddress = 10.7.0.2/32\n'
          '[Peer]\nPublicKey = ${base64.encode(List.filled(32, 2))}\nEndpoint = 5.6.7.8:51820\n',
          fileName: 'Home WireGuard.conf',
        ).toSpec(),
      );
      return r;
    });
    await open(tester, repo: repo);
    expect(find.byKey(const Key('core-WireGuard')), findsOneWidget);
    expect(find.byKey(const Key('core-OpenVPN')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('core-WireGuard')));
    await tester.tap(find.byKey(const Key('core-WireGuard')));
    await tester.pumpAndSettle();
    expect(find.text('Home WireGuard'), findsOneWidget);
    expect(find.text('Office'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('core-sing-box')));
    await tester.tap(find.byKey(const Key('core-sing-box')));
    await tester.pumpAndSettle();
    expect(find.text('Home WireGuard'), findsNothing);
    expect(find.text('Germany-1'), findsOneWidget);
  });

  testWidgets('information entries are hidden by default and shown read-only when enabled', (tester) async {
    final repo = await tester.runAsync(_repo);
    await open(tester, repo: repo);
    final subs = (await tester.runAsync(repo!.subscriptions))!;
    expect(subs.single.infoEntries, ['🔰 USER code: abc123', 'Remaining: 5 GB']);
    expect(find.textContaining('USER code'), findsNothing);

    await open(tester, repo: repo, extra: {'servers.showInfo': '1'});
    expect(find.textContaining('USER code: abc123'), findsOneWidget);
    expect(find.textContaining('Remaining: 5 GB'), findsOneWidget);
  });
}
