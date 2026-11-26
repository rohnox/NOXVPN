import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

import '../fakes.dart';
import '../helpers.dart';

Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 10));

const _trojan = 'trojan://pw@tr.example.com:443?security=tls#TR';
const _hy2 = 'hysteria2://pw@hy.example.com:8443?sni=hy.example.com#HY';

FetchedSubscription _sub(String body, {String? announce}) =>
    FetchedSubscription(decoded: decodeSubscription(body), title: 'Panel', updateHours: 12, announce: announce);

void main() {
  late FakeTunnelPlatform platform;
  late FakeFetcher fetcher;
  late ServerRepository repo;
  late ProviderContainer c;
  late int manualId, subId;

  ServersController ctl() => c.read(serversProvider.notifier);
  ServersState st() => c.read(serversProvider);
  int idOf(String protocol) => st().allServers.firstWhere((s) => s.protocol == protocol).id;

  setUp(() async {
    platform = FakeTunnelPlatform();
    fetcher = FakeFetcher([_sub('$_trojan\n$_hy2', announce: 'Server maintenance tonight')]);
    repo = await memoryRepo(fetcher: fetcher);
    manualId = await repo.addManual(parseShareLink(sampleRealityLink));
    subId = await repo.addSubscription('https://sub.example.com/sub/x');
    c = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(await memorySettings()),
        serverRepositoryProvider.overrideWithValue(repo),
        tunnelPlatformProvider.overrideWithValue(platform),
        ipCheckerProvider.overrideWithValue(FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('9.9.9.9', 'NL')])),
      ],
    );
    addTearDown(c.dispose);
    c.read(tunnelProvider);
    await ctl().reload();
    await pump();
  });

  Future<void> connect() async {
    await c.read(tunnelProvider.notifier).connect();
    platform.emit('connected');
    await pump();
    expect(c.read(tunnelProvider).verified, isTrue);
  }

  test('with servers in several groups, "All" is the default and auto covers every server', () {
    expect(st().group, isA<AllGroup>());
    expect(st().groupServers.map((s) => s.protocol), ['vless', 'trojan', 'hysteria2']);
    expect(st().isAuto, isTrue);
    expect(st().groupSubscriptions.single.id, subId);
  });

  test('automatic plan: the fastest of the last test comes first (good from the first second)', () async {
    await repo.recordTest(manualId, tcpMs: 40, delayMs: 400);
    await repo.recordTest(idOf('trojan'), tcpMs: 50, delayMs: 90);
    await repo.recordTest(idOf('hysteria2'), delayMs: -1);
    await ctl().reload();
    expect(st().bestTested!.protocol, 'trojan');
    final plan = (await ctl().tunnelPlan())!;
    expect(plan.selectedIndex, isNull);
    expect(plan.specs.map((s) => s.protocol), ['trojan', 'vless', 'hysteria2']);
  });

  test('while connected, choosing a server or "automatic" switches the running core (no reconnect)', () async {
    await connect();
    final before = platform.calls.length;
    await ctl().selectServer(idOf('hysteria2'));
    expect(platform.selects.last, 'proxy=s2');
    await ctl().selectServer(null);
    expect(platform.selects.last, 'proxy=auto');
    expect(platform.calls.skip(before).where((x) => x == 'stop' || x == 'start'), isEmpty);
  }, tags: 'ci-unstable'); // known race: "failed after test completion" in a full run, passes alone

  test('while connected, the server automatic mode uses is shown', () async {
    await connect();
    platform.liveSelected = 's1'; // live order: vless, trojan, hysteria2 (none tested yet)
    await ctl().refreshLiveAuto();
    expect(st().liveAuto!.protocol, 'trojan');
    // after the tunnel stops, nothing is claimed any more
    await c.read(tunnelProvider.notifier).disconnect();
    platform.emit('disconnected');
    await pump();
    expect(st().liveAuto, isNull);
  });

  test('changing the group while connected reconnects with that group', () async {
    await connect();
    await ctl().selectGroup(SubscriptionGroup(subId));
    expect(platform.calls.last, 'stop');
    platform.emit('disconnected');
    await pump();
    await pump();
    expect(platform.calls.where((x) => x == 'start'), hasLength(2));
    expect(platform.lastConfig, contains('tr.example.com'));
    expect(platform.lastConfig, isNot(contains('vl.example.com')));
  });

  test('update button: updates the group\'s subscriptions, keeps ids and test results', () async {
    final trojanId = idOf('trojan');
    await repo.recordTest(trojanId, tcpMs: 70, delayMs: 120);
    await ctl().selectGroup(SubscriptionGroup(subId));
    await ctl().selectServer(trojanId);
    final results = await ctl().refreshGroup();
    expect(results.single.ok, isTrue);
    expect(idOf('trojan'), trojanId);
    expect(st().selected!.id, trojanId);
    expect(st().selected!.lastDelayMs, 120);
  });

  test('automatic update: only when due, never when switched off', () async {
    final calls = fetcher.calls;
    await ctl().refreshDue(); // just added: not due yet
    expect(fetcher.calls, calls);
    await ctl().refreshDue(now: DateTime.now().add(const Duration(hours: 13)));
    expect(fetcher.calls, calls + 1);
    await ctl().setAutoUpdate(subId, enabled: false);
    await ctl().refreshDue(now: DateTime.now().add(const Duration(days: 3)));
    expect(fetcher.calls, calls + 1);
    // the user's own interval wins over the panel's 12 h
    await ctl().setAutoUpdate(subId, enabled: true, hours: 1);
    await ctl().refreshDue(now: DateTime.now().add(const Duration(minutes: 70)));
    expect(fetcher.calls, calls + 2);
  });

  test("the panel's announcement is kept with the subscription", () {
    expect(st().subscriptions.single.announce, 'Server maintenance tonight');
  });

  test("a subscription's own name wins over the panel's; empty gives the panel's back", () async {
    await ctl().renameSubscription(subId, '  My plan ');
    expect(st().subscriptions.single.name, 'My plan');
    expect(st().subscriptions.single.panelName, 'Panel');
    await repo.refresh(subId); // the panel's title does not overwrite it
    await ctl().reload();
    expect(st().subscriptions.single.name, 'My plan');
    await ctl().renameSubscription(subId, '');
    expect(st().subscriptions.single.name, 'Panel');
  });

  test('a new subscription link is used only when it downloads; servers keep their ids', () async {
    final trojanId = idOf('trojan');
    final r = await ctl().changeSubscriptionUrl(subId, 'https://new.example.com/sub/y');
    expect(r.ok, isTrue);
    expect(await repo.subscriptionUrl(subId), 'https://new.example.com/sub/y');
    expect(idOf('trojan'), trojanId);

    final failing = await memoryRepo(
      fetcher: FakeFetcher([_sub(_trojan), const SubscriptionFetchException('timeout')]),
    );
    final id = await failing.addSubscription('https://old.example.com/s');
    await expectLater(
      failing.changeSubscriptionUrl(id, 'https://new.example.com/s'),
      throwsA(isA<SubscriptionFetchException>()),
    );
    expect(await failing.subscriptionUrl(id), 'https://old.example.com/s');
    // the link of another subscription is refused
    await repo.addSubscription('https://other.example.com/s');
    await expectLater(
      ctl().changeSubscriptionUrl(subId, 'https://other.example.com/s'),
      throwsA(isA<SubscriptionFetchException>().having((e) => e.code, 'code', 'duplicate')),
    );
  });

  test('a manual server can be renamed (its stored link too)', () async {
    await ctl().renameServer(manualId, 'Home');
    expect(st().manual.single.name, 'Home');
    expect((await repo.spec(manualId)).name, 'Home');
  });

  group('WireGuard / OpenVPN profiles', () {
    final wg =
        '[Interface]\nPrivateKey = ${base64.encode(List.filled(32, 1))}\nAddress = 10.7.0.2/32\n'
        '[Peer]\nPublicKey = ${base64.encode(List.filled(32, 2))}\nEndpoint = wg.example.com:51820\n';
    String ovpnFor(String host) =>
        'client\ndev tun\nproto udp\nremote $host 1194\n<ca>\nCA\n</ca>\n<cert>\nC\n</cert>\n<key>\nK\n</key>\n';

    test('live in their own group, apart from "All"; adding one selects it', () async {
      final id = await ctl().addProfile(VpnFile.parse(wg, fileName: 'home.conf').toSpec());
      expect(st().profiles.single.name, 'home');
      expect(st().profiles.single.label, 'WireGuard');
      expect(st().manual.map((r) => r.protocol), ['vless']);
      expect(st().allServers.map((r) => r.protocol), isNot(contains('wireguard')));
      expect(st().group, isA<ProfilesGroup>());
      expect(st().selected!.id, id);
    });

    test('only the chosen profile goes to the core (two OpenVPN logins would collide)', () async {
      final a = await ctl().addProfile(VpnFile.parse(ovpnFor('a.example.com')).toSpec());
      await ctl().addProfile(VpnFile.parse(ovpnFor('b.example.com')).toSpec());
      await ctl().selectProfile(a);
      final plan = (await ctl().tunnelPlan())!;
      expect(plan.specs.single.host, 'a.example.com');
      expect(plan.selectedIndex, 0);
      await connect();
      expect(platform.lastConfig, contains('"endpoints"'));
      expect(platform.lastConfig, contains('openvpn-client'));
      expect(platform.lastConfig, isNot(contains('b.example.com')));
    });

    test('a new login replaces the stored one; deleting the last profile falls back to "All"', () async {
      const login = 'client\ndev tun\nremote o.example.com 1194\nauth-user-pass\n<ca>\nCA\n</ca>\n';
      final file = VpnFile.parse(login);
      expect(file.needsLogin, isTrue);
      final id = await ctl().addProfile(file.copyWith(username: 'u', password: 'p').toSpec());
      await ctl().replaceProfile(id, file.copyWith(username: 'u2', password: 'p2').toSpec());
      expect((await repo.profileFile(id))!.username, 'u2');
      expect((await repo.spec(id)).outbound['password'], 'p2');
      await ctl().renameServer(id, 'Office');
      expect((await repo.profileFile(id))!.name, 'Office');
      await ctl().deleteServer(id);
      expect(st().profiles, isEmpty);
      expect(st().group, isA<AllGroup>());
    });
  });
}
