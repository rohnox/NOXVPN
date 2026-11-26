import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/routing/net_controller.dart';
import 'package:vpn_app/core/routing/net_settings.dart';
import 'package:vpn_app/core/routing/rule_lists.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';
import 'package:vpn_app/core/tunnel/tunnel_state.dart';

import '../fakes.dart';
import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // rule lists come from the asset bundle
  late FakeTunnelPlatform platform;

  Future<ProviderContainer> make({List<IpInfo?> ip = const [], bool withProfile = true}) async {
    platform = FakeTunnelPlatform();
    final repo = withProfile ? await repoWithSample() : await memoryRepo();
    final c = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(await memorySettings()),
        serverRepositoryProvider.overrideWithValue(repo),
        tunnelPlatformProvider.overrideWithValue(platform),
        ipCheckerProvider.overrideWithValue(FakeIpChecker(ip)),
      ],
    );
    addTearDown(c.dispose);
    c.read(tunnelProvider); // start listening
    await c.read(serversProvider.notifier).reload();
    await pump();
    return c;
  }

  test('happy path: prepare -> start -> connected -> health check -> verified', () async {
    final c = await make(ip: const [IpInfo('5.6.7.8', 'IR'), IpInfo('185.113.10.60', 'DE')]);
    await c.read(tunnelProvider.notifier).connect();
    expect(platform.calls, ['prepare', 'start']);
    expect(platform.lastConfig, contains('"type": "vless"'));
    expect(c.read(tunnelProvider).state, TunnelState.connecting);
    expect(c.read(tunnelProvider).ipBefore, '5.6.7.8');

    platform.emit('connected');
    await pump();
    final s = c.read(tunnelProvider);
    expect(s.state, TunnelState.connected);
    expect(s.verified, isTrue);
    expect(s.shown, TunnelState.connected);
    expect(s.ipAfter, '185.113.10.60');
    expect(s.countryAfter, 'DE');
  });

  test('a slow "IP before" lookup does not hold the core back', () async {
    platform = FakeTunnelPlatform();
    final slow = Completer<IpInfo?>();
    final checker = _SlowFirstIp(slow.future, const [IpInfo('185.113.10.60', 'DE')]);
    final c = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(await memorySettings()),
        serverRepositoryProvider.overrideWithValue(await repoWithSample()),
        tunnelPlatformProvider.overrideWithValue(platform),
        ipCheckerProvider.overrideWithValue(checker),
      ],
    );
    addTearDown(c.dispose);
    c.read(tunnelProvider);
    await c.read(serversProvider.notifier).reload();
    await pump();

    final started = DateTime.now();
    await c.read(tunnelProvider.notifier).connect();
    // the core was started although the first lookup is still pending (it waits a moment, not the 4 s timeout)
    expect(platform.calls, ['prepare', 'start']);
    expect(DateTime.now().difference(started), lessThan(const Duration(seconds: 3)));
    expect(c.read(tunnelProvider).ipBefore, isNull);

    // the answer arrives while still connecting: it is recorded
    slow.complete(const IpInfo('5.6.7.8', 'IR'));
    await pump();
    expect(c.read(tunnelProvider).ipBefore, '5.6.7.8');
  });

  test('a late "IP before" answer after the tunnel is up is ignored (it could be the tunnel\'s address)', () async {
    platform = FakeTunnelPlatform();
    final slow = Completer<IpInfo?>();
    final checker = _SlowFirstIp(slow.future, const [IpInfo('185.113.10.60', 'DE')]);
    final c = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(await memorySettings()),
        serverRepositoryProvider.overrideWithValue(await repoWithSample()),
        tunnelPlatformProvider.overrideWithValue(platform),
        ipCheckerProvider.overrideWithValue(checker),
      ],
    );
    addTearDown(c.dispose);
    c.read(tunnelProvider);
    await c.read(serversProvider.notifier).reload();
    await pump();

    await c.read(tunnelProvider.notifier).connect();
    platform.emit('connected');
    await pump();
    expect(c.read(tunnelProvider).state, TunnelState.connected);
    slow.complete(const IpInfo('185.113.10.60', 'DE'));
    await pump();
    expect(c.read(tunnelProvider).ipBefore, isNull);
  });

  test('no answer through the tunnel -> failed + tunnel stopped (never a fake "connected")', () async {
    final c = await make(ip: const [IpInfo('5.6.7.8', 'IR'), null, null]);
    await c.read(tunnelProvider.notifier).connect();
    platform.emit('connected');
    await pump();
    final s = c.read(tunnelProvider);
    expect(s.state, TunnelState.failed);
    expect(s.error, TunnelErrors.noResponse);
    expect(platform.calls.last, 'stop');
    // the following native "disconnected" keeps the failure visible
    platform.emit('disconnected');
    await pump();
    expect(c.read(tunnelProvider).state, TunnelState.failed);
  });

  test('kill switch: no answer -> tunnel kept up and traffic blocked; tap disconnects it', () async {
    final c = await make(ip: const [IpInfo('5.6.7.8', 'IR'), null, null]);
    await c.read(netSettingsProvider.notifier).update((s) => s.copyWith(conn: s.conn.copyWith(killSwitch: true)));
    await c.read(tunnelProvider.notifier).connect();
    platform.emit('connected');
    await pump();
    final s = c.read(tunnelProvider);
    expect(s.state, TunnelState.failed);
    expect(s.error, TunnelErrors.blocked);
    expect(platform.calls, isNot(contains('stop'))); // the tunnel stays: nothing leaks around it
    await c.read(tunnelProvider.notifier).toggle();
    expect(platform.calls.last, 'stop');
    expect(c.read(tunnelProvider).state, TunnelState.disconnected);
  });

  test('settings used for the running tunnel are remembered ("reconnect to apply")', () async {
    final c = await make(ip: const [IpInfo('5.6.7.8', 'IR'), IpInfo('185.113.10.60', 'DE')]);
    await c.read(tunnelProvider.notifier).connect();
    platform.emit('connected');
    await pump();
    expect(c.read(appliedNetProvider), c.read(netSettingsProvider).encode());
    await c.read(netSettingsProvider.notifier).updateProfile((p) => p.copyWith(mode: RoutingMode.smart));
    expect(c.read(appliedNetProvider), isNot(c.read(netSettingsProvider).encode()));
    expect(platform.lastConfig, isNot(contains('geosite-ir'))); // still the old one until reconnect
    platform.emit('disconnecting');
    platform.emit('disconnected');
    await pump();
    expect(c.read(appliedNetProvider), isNull);
  });

  test('smart mode: the config carries the Iran lists from the files folder', () async {
    final c = await make(ip: const [IpInfo('5.6.7.8', 'IR')]);
    final dir = await Directory.systemTemp.createTemp('rules');
    addTearDown(() => dir.delete(recursive: true));
    platform.files = dir.path;
    await c.read(netSettingsProvider.notifier).updateProfile((p) => p.copyWith(mode: RoutingMode.smart));
    await c.read(tunnelProvider.notifier).connect();
    expect(platform.lastConfig, contains('${dir.path}/rules/geosite-ir.json'.replaceAll(r'\', r'\\')));
    expect(File('${dir.path}/rules/geosite-ir.json').lengthSync(), greaterThan(100000));
    expect(File('${dir.path}/rules/VERSION').readAsStringSync(), ruleListsVersion);
  });

  test('VPN permission refused -> nothing starts', () async {
    final c = await make();
    platform.allowVpn = false;
    await c.read(tunnelProvider.notifier).connect();
    expect(platform.calls, ['prepare']);
    expect(c.read(tunnelProvider).state, TunnelState.disconnected);
    expect(c.read(tunnelProvider).error, TunnelErrors.permissionDenied);
  });

  test('no profile -> asks for a config, nothing starts', () async {
    final c = await make(withProfile: false);
    await c.read(tunnelProvider.notifier).connect();
    expect(platform.calls, isEmpty);
    expect(c.read(tunnelProvider).error, TunnelErrors.noProfile);
  });

  test('core reports a start error -> failed with the detail', () async {
    final c = await make();
    await c.read(tunnelProvider.notifier).connect();
    platform.emit('failed', error: 'reality: handshake failed');
    await pump();
    final s = c.read(tunnelProvider);
    expect(s.state, TunnelState.failed);
    expect(s.error, TunnelErrors.startFailed);
    expect(s.errorDetail, 'reality: handshake failed');
  });

  test('traffic counters come from the core, disconnect goes through disconnecting', () async {
    final c = await make(ip: const [null, IpInfo('185.113.10.60', 'DE')]);
    await c.read(tunnelProvider.notifier).connect();
    platform.emit('connected');
    await pump();
    platform.emit('connected', up: 1000, down: 50000);
    await pump();
    expect(c.read(tunnelProvider).downlinkTotal, 50000);
    expect(c.read(tunnelProvider).ipBefore, isNull, reason: 'unknown stays unknown');

    await c.read(tunnelProvider.notifier).disconnect();
    expect(c.read(tunnelProvider).state, TunnelState.disconnecting);
    expect(platform.calls.last, 'stop');
    platform.emit('disconnected');
    await pump();
    expect(c.read(tunnelProvider).state, TunnelState.disconnected);
  });
}

Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 10));

/// The first lookup (the one before the tunnel) is answered when the test says so; later ones come from [rest].
class _SlowFirstIp implements IpChecker {
  _SlowFirstIp(this.first, this.rest);

  final Future<IpInfo?> first;
  final List<IpInfo?> rest;
  int calls = 0;

  @override
  Future<IpInfo?> lookup({Duration timeout = const Duration(seconds: 8)}) {
    final n = calls++;
    if (n == 0) return first;
    final i = n - 1;
    return Future.value(i < rest.length ? rest[i] : null);
  }
}
