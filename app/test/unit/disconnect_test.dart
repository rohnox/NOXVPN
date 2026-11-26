// Bug 0.12.1 (user: "disconnecting crashes and the connect button locks"):
// pressing disconnect while the app was still preparing (VPN permission, IP check, rule files)
// sent "stop" to a service that had not started, so no "disconnected" ever came back; the app
// then started the core anyway and stayed "disconnecting" with a dead button.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/advanced/logs.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';
import 'package:vpn_app/core/tunnel/tunnel_state.dart';

import '../fakes.dart';
import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  wireGuardDiagnosisTests();
  late FakeTunnelPlatform platform;

  Future<ProviderContainer> make({List<IpInfo?> ip = const [], String? files}) async {
    platform = FakeTunnelPlatform()..files = files;
    final c = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(await memorySettings()),
        serverRepositoryProvider.overrideWithValue(await repoWithSample()),
        tunnelPlatformProvider.overrideWithValue(platform),
        ipCheckerProvider.overrideWithValue(FakeIpChecker(ip)),
      ],
    );
    addTearDown(c.dispose);
    c.read(tunnelProvider);
    await c.read(serversProvider.notifier).reload();
    await pump();
    return c;
  }

  test('disconnect while still preparing cancels the attempt: nothing starts, the button works', () async {
    final c = await make(ip: const [IpInfo('5.6.7.8', 'IR')]);
    final ctl = c.read(tunnelProvider.notifier);
    platform.holdPrepare = Completer<void>();
    final connecting = ctl.connect();
    await pump();
    expect(c.read(tunnelProvider).state, TunnelState.connecting);
    await ctl.toggle(); // the user presses again ("disconnect")
    expect(c.read(tunnelProvider).state, TunnelState.disconnected);
    platform.holdPrepare!.complete();
    await connecting;
    expect(platform.calls, isNot(contains('start')));
    expect(platform.calls, isNot(contains('stop')));
    expect(c.read(tunnelProvider).state, TunnelState.disconnected);
    // and the next tap connects normally
    platform.holdPrepare = null;
    await ctl.toggle();
    expect(platform.calls, contains('start'));
  });

  test('"disconnecting" that never ends: a second tap reads the real state and frees the button', () async {
    final c = await make(ip: const [IpInfo('5.6.7.8', 'IR'), IpInfo('9.9.9.9', 'NL')]);
    final ctl = c.read(tunnelProvider.notifier);
    await ctl.connect();
    platform.emit('connected');
    await pump();
    await ctl.toggle(); // disconnect; the service never answers
    expect(c.read(tunnelProvider).state, TunnelState.disconnecting);
    platform.nativeState = 'disconnected'; // the tunnel is in fact gone
    await ctl.toggle();
    expect(c.read(tunnelProvider).state, TunnelState.disconnected);
  });

  test('stuck "disconnecting" while the tunnel still runs: asks it to stop again', () async {
    final c = await make(ip: const [IpInfo('5.6.7.8', 'IR'), IpInfo('9.9.9.9', 'NL')]);
    final ctl = c.read(tunnelProvider.notifier);
    await ctl.connect();
    platform.emit('connected');
    await pump();
    await ctl.toggle();
    platform.nativeState = 'connected';
    final stops = platform.calls.where((x) => x == 'stop').length;
    await ctl.toggle();
    expect(platform.calls.where((x) => x == 'stop').length, stops + 1);
    expect(c.read(tunnelProvider).state, TunnelState.disconnecting);
    platform.emit('disconnected');
    await pump();
    expect(c.read(tunnelProvider).state, TunnelState.disconnected);
  });

  test('a failed connection shows what the core said (its error lines since this connect)', () async {
    final tmp = Directory.systemTemp.createTempSync('nexus-core');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final logs = AppLogs('${tmp.path}/logs');
    await Directory(logs.dir).create(recursive: true);
    // an error from an EARLIER connection must not be shown
    File(logs.corePath).writeAsStringSync('+0330 2026-11-18 10:00:00 ERROR old problem\n');
    final c = await make(ip: const [IpInfo('5.6.7.8', 'IR'), null, null], files: tmp.path);
    await c.read(tunnelProvider.notifier).connect();
    File(logs.corePath).writeAsStringSync(
      '+0330 2026-11-18 11:00:00 INFO started\n'
      '+0330 2026-11-18 11:00:01 \x1b[31mERROR\x1b[0m [123456 5ms] endpoint/wireguard[s0]: handshake did not complete\n',
      mode: FileMode.append,
    );
    platform.emit('connected');
    await Future<void>.delayed(const Duration(seconds: 1));
    final s = c.read(tunnelProvider);
    expect(s.state, TunnelState.failed);
    expect(s.errorDetail, 'endpoint/wireguard[s0]: handshake did not complete');
  });

  test('a WireGuard profile that gets no answer says so (not just "server does not answer")', () async {
    final tmp = Directory.systemTemp.createTempSync('nexus-wg');
    addTearDown(() => tmp.deleteSync(recursive: true));
    platform = FakeTunnelPlatform()..files = tmp.path;
    final repo = await memoryRepo();
    final wg = VpnFile.parse(
      '[Interface]\nPrivateKey = ${base64.encode(List.filled(32, 1))}\nAddress = 10.0.0.2/32\n'
      '[Peer]\nPublicKey = ${base64.encode(List.filled(32, 2))}\nEndpoint = wg.example.com:51820\n',
    );
    final id = await repo.addProfile(wg.toSpec());
    final c = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          await memorySettings({'server.group': 'profiles', 'server.selected': '$id'}),
        ),
        serverRepositoryProvider.overrideWithValue(repo),
        tunnelPlatformProvider.overrideWithValue(platform),
        ipCheckerProvider.overrideWithValue(FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), null, null])),
      ],
    );
    addTearDown(c.dispose);
    c.read(tunnelProvider);
    await c.read(serversProvider.notifier).reload();
    await c.read(tunnelProvider.notifier).connect();
    final logs = AppLogs('${tmp.path}/logs');
    File(logs.corePath).writeAsStringSync(
      '+0330 2026-11-18 15:12:35 DEBUG endpoint/wireguard[s0]: peer(ab) - sending handshake initiation\n'
      '+0330 2026-11-18 15:12:43 ERROR [1 8s] connection: open connection to 1.1.1.1:443 using outbound/wireguard[s0]: context canceled\n',
      mode: FileMode.append,
    );
    platform.emit('connected');
    await Future<void>.delayed(const Duration(seconds: 1));
    final s = c.read(tunnelProvider);
    expect(s.state, TunnelState.failed);
    expect(s.error, TunnelErrors.wgNoHandshake);
    expect(s.errorDetail, contains('context canceled'));
  });
}

// The user's log (2026-11-18): WireGuard connections all ended with "context canceled" and the
// normal log level could not tell a silent server from a broken tunnel.
void wireGuardDiagnosisTests() {
  test('WireGuard diagnosis from the core log (phrases checked against the real core)', () {
    expect(
      wireGuardDiagnosis(
        'DEBUG endpoint/wireguard[s0]: peer(LNIo…H+gc) - sending handshake initiation\n'
        'DEBUG endpoint/wireguard[s0]: peer(LNIo…H+gc) - handshake did not complete after 5 seconds, retrying (try 2)',
      ),
      TunnelErrors.wgNoHandshake,
    );
    expect(
      wireGuardDiagnosis(
        'DEBUG endpoint/wireguard[s0]: peer(x) - sending handshake initiation\n'
        'DEBUG endpoint/wireguard[s0]: peer(x) - received handshake response',
      ),
      TunnelErrors.wgNoTraffic,
    );
    expect(
      wireGuardDiagnosis(
        'ERROR connection: open connection to 1.1.1.1:443 using outbound/wireguard[s0]: context canceled',
      ),
      TunnelErrors.wgNeedDetail,
    );
  });
}

Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 10));
