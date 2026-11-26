import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/routing/net_settings.dart';
import 'package:vpn_app/core/routing/route_config.dart';
import 'package:vpn_app/core/scanner/clean_ip.dart';
import 'package:vpn_app/core/servers/failover.dart';
import 'package:vpn_app/core/servers/health_history.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/tunnel/singbox_config.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';
import 'package:vpn_app/core/tunnel/tunnel_state.dart';

import '../fakes.dart';
import '../helpers.dart';

const wsLink =
    'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@cdn.example.com:443?type=ws&security=tls'
    '&sni=cdn.example.com&path=%2Fws&host=cdn.example.com#CDN';
const trojanLink = 'trojan://pw@tr.example.com:443?security=tls&sni=tr.example.com#TR';

/// Lets the controller react to a native event (several async steps: checks, switches, saves).
Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 50));

Map<String, Object?> out(Map<String, Object?> c, String tag) =>
    ((c['outbounds'] as List).cast<Map<String, Object?>>()).firstWhere((o) => o['tag'] == tag);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('anti-censorship options', () {
    final reality = parseShareLink(sampleRealityLink);
    final trojan = parseShareLink(trojanLink);

    test('automatic = configs untouched', () {
      expect(identical(applyAntiCensor(reality.outbound, const AntiCensor()), reality.outbound), isTrue);
    });

    test('fragment and fingerprint go into TLS; mux only where it can work', () {
      const a = AntiCensor(fragment: true, fingerprint: 'firefox', mux: true);
      final r = applyAntiCensor(reality.outbound, a);
      final tls = r['tls']! as Map;
      expect(tls['fragment'], isTrue);
      expect(tls['record_fragment'], isTrue);
      expect(tls['utls'], {'enabled': true, 'fingerprint': 'firefox'});
      expect(tls['reality'], isNotNull); // REALITY kept
      expect(r.containsKey('multiplex'), isFalse); // vision flow + mux do not mix
      final t = applyAntiCensor(trojan.outbound, a);
      expect((t['multiplex']! as Map)['protocol'], 'h2mux');
      expect(identical(reality.outbound['tls'], r['tls']), isFalse); // the stored config is not changed
      expect((reality.outbound['tls']! as Map).containsKey('fragment'), isFalse);
    });

    test('applied to the tunnel and to the delay test alike', () {
      const anti = AntiCensor(fragment: true);
      final c = tunnelConfigMap([reality, trojan], net: const NetOptions(settings: NetSettings(anti: anti)));
      expect((out(c, 's1')['tls']! as Map)['fragment'], isTrue);
      final p = jsonDecode(buildProbeConfig([reality, trojan], anti: anti)) as Map<String, Object?>;
      expect((out(p, 's0')['tls']! as Map)['record_fragment'], isTrue);
    });

    test('saved with the settings; unknown fingerprint falls back to the config\'s', () {
      const s = NetSettings(anti: AntiCensor(fallback: false, mux: true, fingerprint: 'ios'));
      final back = NetSettings.decode(s.encode()).anti;
      expect((back.fallback, back.mux, back.fingerprint), (false, true, 'ios'));
      expect(AntiCensor.fromJson(const {'fingerprint': 'hack'}).fingerprint, 'link');
      expect(const AntiCensor().isAuto, isTrue);
    });
  });

  group('health history', () {
    test('recently working first, then fewer failures, then the given order; kept across restarts', () async {
      final settings = await memorySettings();
      ProviderContainer make() {
        final c = ProviderContainer(overrides: [settingsRepositoryProvider.overrideWithValue(settings)]);
        addTearDown(c.dispose);
        return c;
      }

      final c = make();
      final h = c.read(healthProvider.notifier);
      await h.recordOk(3, at: DateTime(2026, 11, 1));
      await h.recordOk(2, at: DateTime(2026, 11, 10));
      await h.recordFail(5);
      await h.recordFail(5);
      expect(h.rank([1, 5, 3, 2, 4]), [2, 3, 1, 4, 5]);
      expect(make().read(healthProvider)[5]!.fails, 2);
    });
  });

  group('automatic connection (failover), per subscription', () {
    late FakeTunnelPlatform platform;
    late FakeIpChecker checker;
    late ServerRepository repo;

    /// A subscription with 3 servers (the first one is chosen), or 3 manual configs.
    Future<(ProviderContainer, List<int>, int?)> make(
      List<IpInfo?> ip, {
      bool failover = true,
      bool manual = false,
      Map<String, String> settingsExtra = const {},
    }) async {
      platform = FakeTunnelPlatform();
      checker = FakeIpChecker(ip);
      final body = [sampleRealityLink, trojanLink, wsLink].join('\n');
      repo = await memoryRepo(
        fetcher: FakeFetcher([FetchedSubscription(decoded: decodeSubscription(body), title: 'Panel')]),
      );
      List<int> ids;
      int? subId;
      if (manual) {
        ids = [
          await repo.addManual(parseShareLink(sampleRealityLink)),
          await repo.addManual(parseShareLink(trojanLink)),
          await repo.addManual(parseShareLink(wsLink)),
        ];
      } else {
        subId = await repo.addSubscription('https://sub.example.com/sub/x');
        await repo.refresh(subId);
        ids = [for (final r in await repo.servers(subscriptionId: subId)) r.id];
        if (!failover) await repo.setFailover(subId, enabled: false);
      }
      final settings = await memorySettings({
        'server.group': manual ? 'manual' : SubscriptionGroup(subId!).key,
        'server.selected': '${ids[0]}',
        ...settingsExtra,
      });
      final c = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          serverRepositoryProvider.overrideWithValue(repo),
          tunnelPlatformProvider.overrideWithValue(platform),
          ipCheckerProvider.overrideWithValue(checker),
        ],
      );
      addTearDown(c.dispose);
      c.read(tunnelProvider);
      await c.read(serversProvider.notifier).reload();
      return (c, ids, subId);
    }

    Future<void> connect(ProviderContainer c) async {
      await c.read(tunnelProvider.notifier).connect();
      platform.emit('connected');
      await pump();
    }

    test('chosen server silent -> the others one by one, the one that works becomes the chosen server', () async {
      // before-tunnel lookup, then: chosen (silent), the one that worked recently (answers)
      final (c, ids, _) = await make(const [IpInfo('5.6.7.8', 'IR'), null, IpInfo('9.9.9.9', 'DE')]);
      await c.read(healthProvider.notifier).recordOk(ids[2]); // worked recently: tried first
      await connect(c);
      final s = c.read(tunnelProvider);
      expect(s.state, TunnelState.connected);
      expect(s.verified, isTrue);
      expect(s.ipAfter, '9.9.9.9');
      expect(platform.selects, ['proxy=s2']);
      expect(s.fallbackFrom, isNotNull);
      expect(c.read(serversProvider).selectedId, ids[2], reason: 'Home shows the server that actually connected');
      expect(c.read(serversProvider).selected!.id, ids[2]);
      expect(c.read(healthProvider)[ids[0]]!.fails, 1);
      expect(c.read(healthProvider)[ids[2]]!.okAt, isNotNull);
      expect(platform.calls, isNot(contains('stop')));
    });

    test('picking another server while connected: the exit IP / country of the NEW server is shown', () async {
      // before the tunnel, the first server's exit, then the exit after switching
      final (c, ids, _) = await make(const [IpInfo('5.6.7.8', 'IR'), IpInfo('1.1.1.1', 'NL'), IpInfo('2.2.2.2', 'DE')]);
      await connect(c);
      expect(c.read(tunnelProvider).countryAfter, 'NL');
      await c.read(serversProvider.notifier).selectServer(ids[1]);
      expect(platform.selects, ['proxy=s1']);
      await Future<void>.delayed(const Duration(milliseconds: 1000));
      final s = c.read(tunnelProvider);
      expect(s.ipAfter, '2.2.2.2', reason: 'not the old server\'s address');
      expect(s.countryAfter, 'DE');
    });

    test('the chosen server is tried first, and when it answers nothing else is touched', () async {
      final (c, ids, _) = await make(const [IpInfo('5.6.7.8', 'IR'), IpInfo('9.9.9.9', 'DE')]);
      await connect(c);
      expect(platform.selects, isEmpty);
      expect(c.read(tunnelProvider).verified, isTrue);
      expect(c.read(serversProvider).selectedId, ids[0]);
    });

    test('attempts are sequential: the chosen server waits 15 s, each fallback the setting (default 6 s)', () async {
      final (c, _, _) = await make(const [IpInfo('5.6.7.8', 'IR'), null, null, IpInfo('9.9.9.9', 'DE')]);
      await connect(c);
      // [0] is the lookup before the tunnel; the attempts follow, one at a time
      expect(checker.timeouts[1], const Duration(seconds: 15), reason: 'the server the user picked: patient');
      expect(checker.timeouts.sublist(2), everyElement(const Duration(seconds: 6)));
      expect(checker.timeouts.length, 4);
      expect(platform.selects, hasLength(2));
    });

    test('nobody answers -> failed with the number of servers tried, tunnel stopped', () async {
      final (c, _, _) = await make(const [IpInfo('5.6.7.8', 'IR'), null, null, null, null, null]);
      await connect(c);
      final s = c.read(tunnelProvider);
      expect(s.state, TunnelState.failed);
      expect(s.error, TunnelErrors.failoverFailed);
      expect(s.triedCount, 3);
      expect(platform.selects, hasLength(2));
      expect(platform.calls.last, 'stop');
    });

    test('the maximum number of attempts is a setting (here 2)', () async {
      final (c, _, _) = await make(
        const [IpInfo('5.6.7.8', 'IR'), null, null, null, null],
        settingsExtra: {'failover.attempts': '2'},
      );
      await connect(c);
      expect(c.read(tunnelProvider).triedCount, 2);
      expect(platform.selects, hasLength(1));
    });

    test('a server that failed is skipped for 2 minutes: the next try uses only the chosen one', () async {
      final (c, _, _) = await make(const [IpInfo('5.6.7.8', 'IR'), null, null, null, null, null, null, null, null]);
      await connect(c);
      expect(c.read(tunnelProvider).triedCount, 3);
      await c.read(tunnelProvider.notifier).disconnect(); // failed -> disconnected
      platform.selects.clear();
      await connect(c);
      expect(c.read(tunnelProvider).error, TunnelErrors.failoverFailed);
      expect(c.read(tunnelProvider).triedCount, 1, reason: 'the others failed a moment ago');
      expect(platform.selects, isEmpty);
    });

    test('toggle off for the subscription -> no switching', () async {
      final (c, _, _) = await make(const [IpInfo('5.6.7.8', 'IR'), null, null], failover: false);
      await connect(c);
      expect(platform.selects, isEmpty);
      expect(c.read(tunnelProvider).state, TunnelState.failed);
      expect(c.read(tunnelProvider).error, TunnelErrors.noResponse);
    });

    test('single custom configs never fail over, whatever the old global option said', () async {
      final (c, _, _) = await make(const [IpInfo('5.6.7.8', 'IR'), null, null], manual: true);
      await connect(c);
      expect(platform.selects, isEmpty);
      expect(c.read(tunnelProvider).error, TunnelErrors.noResponse);
    });
  });

  group('failover planning', () {
    ServerRow row(int id, {int? delay, int? tcp}) => ServerRow(
      id: id,
      name: 's$id',
      protocol: 'vless',
      label: 'VLESS',
      hostHint: 'h$id',
      lastDelayMs: delay,
      lastTcpMs: tcp,
    );
    final now = DateTime(2026, 11, 21, 12);

    test('chosen first; the rest by health (worked > unknown > failed), then latency, then order', () {
      final others = [row(1), row(2, delay: 300), row(3, delay: 90), row(4, delay: 50), row(5, tcp: 40), row(6)];
      final health = {
        1: ServerHealth(okAt: DateTime(2026, 11, 20)), // worked
        4: const ServerHealth(fails: 2), // failed since
        3: ServerHealth(okAt: DateTime(2026, 11, 21)), // worked more recently than 1
      };
      final order = planFailover(
        chosenId: 2,
        others: others,
        health: health,
        failures: FailureMemory(),
        now: now,
        maxAttempts: 10,
      );
      expect(order.first, 2);
      // worked: 3 (newer) then 1; unknown by latency: 5 (tcp only, after real delays) and 6; failed last: 4
      expect(order, [2, 3, 1, 5, 6, 4]);
    });

    test('measured latency orders servers of the same health class', () {
      final order = planFailover(
        chosenId: 1,
        others: [row(1), row(2, delay: 400), row(3, delay: 120), row(4, delay: 250), row(5)],
        health: const {},
        failures: FailureMemory(),
        now: now,
        maxAttempts: 10,
      );
      expect(order, [1, 3, 4, 2, 5]);
    });

    test('at most maxAttempts in total, the chosen one included', () {
      final others = [for (var i = 1; i <= 9; i++) row(i)];
      expect(
        planFailover(
          chosenId: 1,
          others: others,
          health: const {},
          failures: FailureMemory(),
          now: now,
          maxAttempts: 5,
        ),
        hasLength(5),
      );
      expect(
        planFailover(
          chosenId: 1,
          others: others,
          health: const {},
          failures: FailureMemory(),
          now: now,
          maxAttempts: 1,
        ),
        [1],
      );
    });

    test('servers that failed in the last 2 minutes are skipped, older failures are forgotten', () {
      final f = FailureMemory()
        ..fail(2, now.subtract(const Duration(seconds: 90)))
        ..fail(3, now.subtract(const Duration(minutes: 3)));
      final order = planFailover(
        chosenId: 1,
        others: [row(1), row(2), row(3), row(4)],
        health: const {},
        failures: f,
        now: now,
        maxAttempts: 10,
      );
      expect(order, [1, 3, 4]);
      f.ok(2);
      expect(f.skipped(2, now), isFalse);
    });

    test('the chosen server is tried even when it failed a moment ago (the user picked it)', () {
      final f = FailureMemory()..fail(1, now.subtract(const Duration(seconds: 10)));
      final order = planFailover(
        chosenId: 1,
        others: [row(1), row(2)],
        health: const {},
        failures: f,
        now: now,
        maxAttempts: 5,
      );
      expect(order.first, 1);
    });

    test('settings: defaults 5 attempts / 6 s, only listed values are accepted, saved', () async {
      final s = await memorySettings();
      final c = ProviderContainer(overrides: [settingsRepositoryProvider.overrideWithValue(s)]);
      addTearDown(c.dispose);
      expect(c.read(failoverSettingsProvider).maxAttempts, 5);
      expect(c.read(failoverSettingsProvider).attemptSeconds, 6);
      await c.read(failoverSettingsProvider.notifier).setAttempts(7);
      expect(c.read(failoverSettingsProvider).maxAttempts, 5, reason: '7 is not an offered value');
      await c.read(failoverSettingsProvider.notifier).setAttempts(8);
      await c.read(failoverSettingsProvider.notifier).setSeconds(10);
      final c2 = ProviderContainer(overrides: [settingsRepositoryProvider.overrideWithValue(s)]);
      addTearDown(c2.dispose);
      expect(c2.read(failoverSettingsProvider).maxAttempts, 8);
      expect(c2.read(failoverSettingsProvider).attemptTimeout, const Duration(seconds: 10));
    });
  });
  group('clean IP scanner', () {
    final ws = parseShareLink(wsLink);

    test('only CDN-style configs can be scanned', () {
      expect(cleanIpScannable(ws), isTrue);
      expect(cleanIpScannable(parseShareLink(sampleRealityLink)), isFalse); // REALITY / plain TCP
      expect(cleanIpScannable(parseShareLink(trojanLink)), isFalse); // no CDN transport
    });

    test('the copy keeps the name for TLS and the Host header', () {
      final s = specWithIp(ws, '104.16.1.2');
      expect(s.host, '104.16.1.2');
      expect(s.outbound['server'], '104.16.1.2');
      expect((s.outbound['tls']! as Map)['server_name'], 'cdn.example.com');
      expect(((s.outbound['transport']! as Map)['headers']! as Map)['Host'], 'cdn.example.com');
      expect(specFromStored(jsonEncode(s.outbound)).host, '104.16.1.2'); // storable without a link
      expect(ws.outbound['server'], 'cdn.example.com'); // original untouched
    });

    test('samples come from Cloudflare ranges only', () {
      final ips = sampleCloudflareIps(500, Random(1));
      expect(ips.toSet(), hasLength(500));
      bool inCf(String ip) => cloudflareV4.any((c) {
        final p = c.split('/');
        final bits = int.parse(p[1]);
        int n(String a) => a.split('.').map(int.parse).fold(0, (x, y) => (x << 8) | y);
        final mask = bits == 0 ? 0 : (0xFFFFFFFF << (32 - bits)) & 0xFFFFFFFF;
        return (n(ip) & mask) == (n(p[0]) & mask);
      });
      expect(ips.every(inCf), isTrue);
    });

    test('limited, parallel, sorted fastest first, can be stopped', () async {
      var running = 0, peak = 0, calls = 0;
      Future<CleanIpResult?> probe(String ip, int port, String sni) async {
        final k = ++calls;
        running++;
        peak = max(peak, running);
        expect((port, sni), (443, 'cdn.example.com'));
        await Future<void>.delayed(const Duration(milliseconds: 1));
        running--;
        return k.isEven ? CleanIpResult(ip, 1000 - k, 'FRA') : null;
      }

      final r = await scanCleanIps(ws, count: 40, parallel: 8, probe: probe, rnd: Random(2));
      expect(calls, 40);
      expect(peak, lessThanOrEqualTo(8));
      expect(r, hasLength(20));
      expect(r.first.ms, lessThan(r.last.ms));
      var n = 0;
      final stopped = await scanCleanIps(ws, count: 100, probe: probe, rnd: Random(3), cancelled: () => ++n > 10);
      expect(stopped.length, lessThan(50));
    });
  });
}
