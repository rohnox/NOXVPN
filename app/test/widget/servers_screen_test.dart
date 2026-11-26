import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/features/flags/dot_flag.dart';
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
Future<ServerRepository> _repo() async {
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
  await r.addManual(parseShareLink(sampleRealityLink.replaceFirst(RegExp(r'#.*$'), '#My%20config')));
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
    await tester.pumpWidget(testApp(s!, platform: FakeTunnelPlatform(), repo: r!));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Servers').last);
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250))); // flag bitmaps
    await tester.pump();
  }

  testWidgets('no connect control on the servers tab: no slide bar, no connect button', (tester) async {
    await open(tester);
    expect(find.byType(ServersScreen), findsOneWidget);
    expect(find.textContaining('Slide to'), findsNothing);
    expect(find.text('Connect'), findsNothing);
    expect(find.textContaining('Connect to'), findsNothing);
  });

  testWidgets('row A: cores with real engine names and counts; row B: groups; list header: group + count', (
    tester,
  ) async {
    await open(tester, extra: {'server.group': 'all'});
    // All group = NOX (3 servers: 2 sing-box + 1 Xray-core) + My configs (1 sing-box)
    expect(find.byKey(const Key('core-all')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('core-all')), matching: find.text('4')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('core-sing-box')), matching: find.text('3')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('core-Xray')), matching: find.text('1')), findsOneWidget);
    // a sing-box config is never called Xray
    expect(find.byKey(const Key('core-xray')), findsNothing);

    // groups: one chip per subscription + my configs + files
    expect(find.text('NOX'), findsWidgets);
    expect(find.text('My configs'), findsWidgets);

    // list header
    final header = find.byKey(const Key('list-header'));
    expect(find.descendant(of: header, matching: find.text('All')), findsOneWidget);
    expect(find.descendant(of: header, matching: find.text('4 servers')), findsOneWidget);

    // filter by core
    await tester.tap(find.byKey(const Key('core-Xray')));
    await tester.pumpAndSettle();
    expect(find.text('Netherlands-PQ'), findsOneWidget);
    expect(find.text('Germany-1'), findsNothing);
    expect(find.descendant(of: header, matching: find.text('1 server')), findsOneWidget);
  });

  testWidgets('server cards: cleaned name on the flag of its country, core badge, protocol line, latency', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Germany-1'), findsOneWidget, reason: 'bars and shield are gone from the name');
    // the dot-matrix flag is the flag: no extra emoji in the name line
    expect(find.text('🇩🇪'), findsNothing);
    expect(find.textContaining('🔰'), findsNothing);
    final flags = tester.widgetList<DotFlag>(find.byType(DotFlag)).map((f) => f.country).toList();
    expect(flags, containsAll(['DE', 'FI']));
    expect(find.text('Not tested'), findsWidgets);
    expect(find.text('TROJAN · TLS'), findsWidgets);
  });

  testWidgets('a card only SELECTS: radio changes and a short toast appears', (tester) async {
    await open(tester);
    // nothing chosen yet: the Automatic card carries the (only) checked radio
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);
    expect(find.text('Automatic (fastest)'), findsOneWidget);
    await tester.tap(find.text('Germany-1'));
    await tester.pumpAndSettle();
    expect(find.text('Selected: Germany-1'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);
  });

  testWidgets('automatic connection toggle: only in a subscription group, saved per subscription', (tester) async {
    final repo = await tester.runAsync(_repo);
    await open(tester, repo: repo);
    // the open group of this test is the one the app chose; make sure we look at the subscription
    final subs = (await tester.runAsync(repo!.subscriptions))!;
    await tester.tap(find.byKey(Key('group-sub:${subs.single.id}')));
    await tester.pumpAndSettle();
    // the toggle lives in the ⋮ menu (a checked item)
    Future<void> openMenu() async {
      await tester.tap(find.byKey(const Key('servers-menu')));
      await tester.pumpAndSettle();
    }

    await openMenu();
    final toggle = find.byKey(const Key('failover-toggle'));
    expect(toggle, findsOneWidget);
    expect(find.text('Automatic connection'), findsOneWidget);
    expect(tester.widget<CheckedPopupMenuItem<String>>(toggle).checked, isTrue);

    await tester.tap(find.byKey(const Key('failover-toggle')));
    await tester.pumpAndSettle();
    await openMenu();
    expect(tester.widget<CheckedPopupMenuItem<String>>(find.byKey(const Key('failover-toggle'))).checked, isFalse);
    expect((await tester.runAsync(repo.subscriptions))!.single.failover, isFalse);
    await tester.tapAt(const Offset(5, 5)); // close the menu
    await tester.pumpAndSettle();

    // custom configs never get one
    await tester.tap(find.byKey(const Key('group-manual')));
    await tester.pumpAndSettle();
    await openMenu();
    expect(find.byKey(const Key('failover-toggle')), findsNothing);
  });

  testWidgets('layout: header, then the CORE group, then the configs/subs group, then the list', (tester) async {
    await open(tester, extra: {'server.group': 'all'});
    final core = tester.getTopLeft(find.text('Core')).dy;
    final coreChip = tester.getTopLeft(find.byKey(const Key('core-all'))).dy;
    final source = tester.getTopLeft(find.text('Configs & subscriptions')).dy;
    final groupChip = tester.getTopLeft(find.byKey(const Key('group-all'))).dy;
    final header = tester.getTopLeft(find.byKey(const Key('list-header'))).dy;
    final firstCard = tester.getTopLeft(find.byType(FlagCard).first).dy;
    expect(core, lessThan(coreChip));
    expect(coreChip, lessThan(source), reason: 'cores come first, as their own group');
    expect(source, lessThan(groupChip));
    expect(groupChip, lessThan(header));
    expect(header, lessThan(firstCard));
    // no big "connect fastest" button and no always-open search field any more
    expect(find.byType(PrimaryButton), findsNothing);
    expect(find.byKey(const Key('servers-search')), findsNothing);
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

  testWidgets('the ⋮ menu carries fastest, test all, update, manage, subscriptions', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('servers-menu')));
    await tester.pumpAndSettle();
    expect(find.text('Connect fastest'), findsOneWidget);
    expect(find.text('Test all'), findsOneWidget);
    expect(find.text('Subscriptions'), findsOneWidget);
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

  testWidgets('an unreachable server is dimmed and listed after the others', (tester) async {
    final repo = await tester.runAsync(_repo);
    final all = (await tester.runAsync(repo!.servers))!;
    final de = all.firstWhere((r) => r.name.contains('Germany'));
    final fi = all.firstWhere((r) => r.name.contains('Finland'));
    await tester.runAsync(() => repo.recordTest(de.id, delayMs: -1));
    await tester.runAsync(() => repo.recordTest(fi.id, delayMs: 120));
    await open(tester, repo: repo);
    expect(find.text('No answer'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Finland 2')).dy,
      lessThan(tester.getTopLeft(find.text('Germany-1')).dy),
      reason: 'the one that answered goes up, the dead one down',
    );
    final dim = tester.widget<Opacity>(find.ancestor(of: find.text('Germany-1'), matching: find.byType(Opacity)).first);
    expect(dim.opacity, lessThan(1));
  });

  testWidgets('the CORE row also lists WireGuard and OpenVPN once such files exist, and a tap jumps to them', (
    tester,
  ) async {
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
    await open(tester, repo: repo, extra: {'server.group': 'all'});
    expect(find.byKey(const Key('core-WireGuard')), findsOneWidget);
    expect(find.byKey(const Key('core-OpenVPN')), findsOneWidget);
    // not on the file side yet: the proxy cores are still counted
    expect(find.byKey(const Key('core-sing-box')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('core-WireGuard')));
    await tester.tap(find.byKey(const Key('core-WireGuard')));
    await tester.pumpAndSettle();
    // the files group is shown, only the WireGuard file in it
    expect(find.text('Home WireGuard'), findsOneWidget);
    expect(find.text('Office'), findsNothing);

    // from the file side, the proxy cores are still there and lead back to the servers
    expect(find.byKey(const Key('core-sing-box')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('core-sing-box')));
    await tester.tap(find.byKey(const Key('core-sing-box')));
    await tester.pumpAndSettle();
    expect(find.text('Home WireGuard'), findsNothing);
    expect(find.text('Germany-1'), findsOneWidget);
  });

  testWidgets('information entries are not listed as servers (default), and are in the subscription details', (
    tester,
  ) async {
    final repo = await tester.runAsync(_repo);
    await open(tester, repo: repo);
    final subs = (await tester.runAsync(repo!.subscriptions))!;
    expect(subs.single.infoEntries, ['🔰 USER code: abc123', 'Remaining: 5 GB']);
    expect(find.textContaining('USER code'), findsNothing);
    expect(find.textContaining('Remaining'), findsNothing);
  });

  testWidgets('setting "Show info entries" on: read-only rows above the servers, still not servers', (tester) async {
    final repo = await tester.runAsync(_repo);
    await open(tester, repo: repo, extra: {'servers.showInfo': '1'});
    final subs = (await tester.runAsync(repo!.subscriptions))!;
    await tester.tap(find.byKey(Key('group-sub:${subs.single.id}')));
    await tester.pumpAndSettle();
    expect(find.textContaining('USER code: abc123'), findsOneWidget);
    expect(find.textContaining('Remaining: 5 GB'), findsOneWidget);
    // three real servers, no radio on the info rows
    expect(find.text('3 servers'), findsOneWidget);
    await tester.tap(find.textContaining('USER code: abc123'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsNothing);
  });
}
