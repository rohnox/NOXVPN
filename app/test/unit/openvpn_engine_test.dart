import 'dart:convert';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/routing/net_settings.dart';
import 'package:vpn_app/core/routing/route_config.dart';
import 'package:vpn_app/core/servers/openvpn_core.dart';
import 'package:vpn_app/core/servers/server_tester.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/tunnel/openvpn_engine.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';
import 'package:vpn_app/core/tunnel/tunnel_state.dart';
import 'package:vpn_app/features/home/home_screen.dart' show tunnelErrorText;
import 'package:vpn_app/l10n/gen/app_localizations.dart';

import '../fakes.dart';
import '../helpers.dart';
import 'vpn_file_test.dart' show mikrotik;

/// Revision 4.1, step 9: the OpenVPN 3 engine behind the `openvpn_enabled` flag. Native code cannot run here, so
/// these tests cover everything Dart decides: which engine runs a plan, what it is told, how its failures are named,
/// and that with the flag off nothing changes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ServerSpec ovpnSpec([String text = mikrotik]) =>
      VpnFile.parse(text, fileName: 'office.ovpn').copyWith(username: 'user1', password: 'pw1').toSpec();
  ServerSpec vlessSpec() => parseShareLink(sampleRealityLink);

  group('engine selection', () {
    test('flag on + native part present + one OpenVPN file: the OpenVPN 3 engine', () {
      expect(selectEngine([ovpnSpec()], flag: true, available: true), engineOpenVpn);
      expect(whyNotOpenVpn3([ovpnSpec()], flag: true, available: true), isNull);
    });

    test('flag off: always sing-box, whatever else is true', () {
      expect(selectEngine([ovpnSpec()], flag: false, available: true), engineSingBox);
      expect(whyNotOpenVpn3([ovpnSpec()], flag: false, available: true), 'flag_off');
    });

    test('flag on but the build has no native engine: sing-box', () {
      expect(whyNotOpenVpn3([ovpnSpec()], flag: true, available: false), 'engine_missing');
    });

    test('only OpenVPN files, only one at a time', () {
      expect(whyNotOpenVpn3([vlessSpec()], flag: true, available: true), 'not_openvpn');
      expect(whyNotOpenVpn3([ovpnSpec(), ovpnSpec()], flag: true, available: true), 'not_single');
      expect(whyNotOpenVpn3([ovpnSpec(), vlessSpec()], flag: true, available: true), 'not_single');
      expect(selectEngine([vlessSpec()], flag: true, available: true), engineSingBox);
    });

    test('files the OpenVPN 3 core cannot run stay on sing-box', () {
      expect(openVpn3Unsupported(mikrotik), isNull);
      final staticKey = '${mikrotik.replaceFirst('client\n', '')}<secret>\nAAAA\n</secret>\n';
      expect(openVpn3Unsupported(staticKey), 'static_key');
      expect(openVpn3Unsupported(mikrotik.replaceFirst('verb 3\n', 'verb 3\nfragment 1300\n')), 'fragment');
      expect(openVpn3Unsupported(mikrotik.replaceFirst('verb 3\n', 'verb 3\ncomp-lzo yes\n')), 'lzo');
      expect(openVpn3Unsupported(mikrotik.replaceFirst('verb 3\n', 'verb 3\ncomp-lzo\n')), 'lzo');
      expect(openVpn3Unsupported(mikrotik.replaceFirst('verb 3\n', 'verb 3\ncompress lzo\n')), 'lzo');
      // "no compression" spelled out is fine
      expect(openVpn3Unsupported(mikrotik.replaceFirst('verb 3\n', 'verb 3\ncomp-lzo no\n')), isNull);
      expect(openVpn3Unsupported(mikrotik.replaceFirst('verb 3\n', 'verb 3\ncompress lz4-v2\n')), isNull);
      // the spec built from such a file: the file itself is what decides
      final lzoSpec = VpnFile.parse(mikrotik.replaceFirst('verb 3\n', 'verb 3\ncomp-lzo yes\n')).toSpec();
      expect(whyNotOpenVpn3([lzoSpec], flag: true, available: true), 'lzo');
    });

    test('withEngine only changes the engine', () {
      final s = ovpnSpec();
      final t = s.withEngine(engineOpenVpn);
      expect(t.engine, engineOpenVpn);
      expect(s.engine, engineSingBox);
      expect(t.dedupKey, s.dedupKey);
      expect(t.link, s.link);
    });
  });

  group('what the engine is told', () {
    NetOptions opts([NetSettings? s]) => NetOptions(settings: s ?? const NetSettings());

    test('profile text, login, name and defaults', () {
      final j = jsonDecode(buildOpenVpnRequest(ovpnSpec(), net: opts(), name: 'Office')) as Map<String, dynamic>;
      expect(j['ovpn'], contains('remote ovpn.example.com 1194'));
      expect(j['ovpn'], contains('proto tcp-client'));
      expect(j['username'], 'user1');
      expect(j['password'], 'pw1');
      expect(j['name'], 'Office');
      expect(j['mtu'], 0, reason: 'the default 9000 is "automatic": the core chooses');
      expect(j['include'], isEmpty);
      expect(j['exclude'], isEmpty);
      expect(j['dns'], ['1.1.1.1']);
      expect(j['detailed'], isFalse);
      expect(j['connTimeout'], 30);
    });

    test('the app\'s per-app split, MTU and DNS choice are carried over', () {
      final s = const NetSettings().copyWith(
        appMode: AppSplitMode.exclude,
        apps: const ['com.bank.app', 'com.example.game'],
        conn: const NetSettings().conn.copyWith(mtu: 1380),
        dns: const NetSettings().dns.copyWith(remote: 'quad9-doh'),
      );
      final j = jsonDecode(buildOpenVpnRequest(ovpnSpec(), net: opts(s), detailed: true)) as Map<String, dynamic>;
      expect(j['exclude'], ['com.bank.app', 'com.example.game']);
      expect(j['include'], isEmpty);
      expect(j['mtu'], 1380);
      expect(j['dns'], ['9.9.9.9']);
      expect(j['detailed'], isTrue);
      final inc = const NetSettings().copyWith(appMode: AppSplitMode.include, apps: const ['org.only.this']);
      final k = jsonDecode(buildOpenVpnRequest(ovpnSpec(), net: opts(inc))) as Map<String, dynamic>;
      expect(k['include'], ['org.only.this']);
      expect(k['exclude'], isEmpty);
    });
  });

  group('failure names', () {
    test('the core\'s events become the clear reasons', () {
      expect(openVpnFailureCode('AUTH_FAILED'), TunnelErrors.ovpnAuthFailed);
      expect(openVpnFailureCode('NEED_CREDS'), TunnelErrors.ovpnAuthFailed);
      // a server that cannot agree on a cipher says AUTH_FAILED too (seen with the lab MikroTik server): the text decides
      expect(
        openVpnFailureCode('AUTH_FAILED', 'Data channel cipher negotiation failed (no shared cipher)'),
        TunnelErrors.ovpnCipher,
      );
      expect(openVpnFailureCode('AUTH_FAILED', 'user name or password is wrong'), TunnelErrors.ovpnAuthFailed);
      expect(openVpnFailureCode('CONNECTION_TIMEOUT'), TunnelErrors.ovpnNoResponse);
      expect(openVpnFailureCode('INACTIVE_TIMEOUT'), TunnelErrors.ovpnNoResponse);
      expect(openVpnFailureCode('CERT_VERIFY_FAIL'), TunnelErrors.ovpnTls);
      expect(openVpnFailureCode('TLS_ALERT_UNKNOWN_CA'), TunnelErrors.ovpnTls);
      expect(openVpnFailureCode('TLS_VERSION_MIN'), TunnelErrors.ovpnTls);
      expect(openVpnFailureCode('SSL_CA_MD_TOO_WEAK'), TunnelErrors.ovpnTls);
      expect(openVpnFailureCode('TUN_SETUP_FAILED'), TunnelErrors.ovpnTun);
      expect(openVpnFailureCode('CONFIG'), TunnelErrors.ovpnConfig);
      expect(openVpnFailureCode('ENGINE_MISSING'), TunnelErrors.ovpnEngineMissing);
      expect(openVpnFailureCode('SOMETHING_NEW'), TunnelErrors.startFailed);
      expect(openVpnFailureCode(null), TunnelErrors.startFailed);
    });
  });

  test('every OpenVPN failure has its own text in all 8 languages', () {
    const codes = [
      TunnelErrors.ovpnAuthFailed,
      TunnelErrors.ovpnNoResponse,
      TunnelErrors.ovpnTls,
      TunnelErrors.ovpnTun,
      TunnelErrors.ovpnCipher,
      TunnelErrors.ovpnConfig,
      TunnelErrors.ovpnEngineMissing,
    ];
    for (final lang in ['en', 'fa', 'ar', 'tr', 'de', 'ru', 'fr', 'zh']) {
      final l = lookupAppLocalizations(Locale(lang));
      final seen = <String>{};
      for (final c in codes) {
        final text = tunnelErrorText(l, c);
        expect(text, isNotNull, reason: '$lang $c');
        expect(text!.trim().length, greaterThan(20), reason: '$lang $c');
        expect(seen.add(text), isTrue, reason: '$lang: two codes share one text');
      }
    }
  });

  group('the tunnel controller', () {
    late FakeTunnelPlatform platform;

    Future<ProviderContainer> make({
      required bool flag,
      bool available = true,
      List<ServerSpec>? profiles,
      List<IpInfo?> ip = const [IpInfo('5.6.7.8', 'IR'), IpInfo('185.113.10.60', 'DE')],
      Map<String, String> settings = const {},
    }) async {
      platform = FakeTunnelPlatform()..availableEngines = {'openvpn3': available};
      final repo = await memoryRepo();
      final ids = <int>[
        for (final p in profiles ?? [ovpnSpec()]) await repo.addProfile(p),
      ];
      final c = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            await memorySettings({'server.group': 'profiles', 'server.selected': '${ids.first}', ...settings}),
          ),
          serverRepositoryProvider.overrideWithValue(repo),
          tunnelPlatformProvider.overrideWithValue(platform),
          ipCheckerProvider.overrideWithValue(FakeIpChecker(ip)),
          openVpnFlagProvider.overrideWithValue(flag),
        ],
      );
      addTearDown(c.dispose);
      c.read(tunnelProvider);
      await c.read(serversProvider.notifier).reload();
      await pump();
      return c;
    }

    test('FLAG OFF: an OpenVPN file runs on sing-box exactly as before (the engine is never even asked)', () async {
      final c = await make(flag: false);
      await c.read(tunnelProvider.notifier).connect();
      expect(platform.calls, ['prepare', 'start']);
      expect(platform.lastEngine, isNull, reason: 'the start call does not name an engine');
      expect(platform.lastConfig, contains('"type": "openvpn-client"'));
      platform.emit('connected');
      await pump();
      final s = c.read(tunnelProvider);
      expect(s.state, TunnelState.connected);
      expect(s.verified, isTrue);
      expect(c.read(openVpnVerifiedProvider), isFalse, reason: 'a sing-box tunnel never verifies the OpenVPN core');
      expect(c.read(openVpnCoreVisibleProvider), isFalse);
    });

    test('flag on: the OpenVPN file goes to the OpenVPN 3 engine, with the request JSON', () async {
      final c = await make(flag: true);
      await c.read(tunnelProvider.notifier).connect();
      expect(platform.calls, ['prepare', 'engines', 'start']);
      expect(platform.lastEngine, engineOpenVpn);
      final j = jsonDecode(platform.lastConfig!) as Map<String, dynamic>;
      expect(j['ovpn'], contains('remote ovpn.example.com 1194'));
      expect(j['username'], 'user1');
      expect(platform.lastConfig, isNot(contains('"endpoints"')), reason: 'not a sing-box config');
      expect(platform.lastXray, isNull);
    });

    test('the OpenVPN core is marked verified ONLY after the health check through an OpenVPN 3 tunnel', () async {
      final c = await make(flag: true);
      await c.read(tunnelProvider.notifier).connect();
      expect(c.read(openVpnVerifiedProvider), isFalse);
      platform.emit('connecting', engine: engineOpenVpn);
      platform.emit('connected', engine: engineOpenVpn);
      await pump();
      expect(c.read(tunnelProvider).verified, isTrue);
      expect(c.read(openVpnVerifiedProvider), isTrue);
      expect(c.read(openVpnCoreVisibleProvider), isTrue);
    });

    test('a split tunnel (the server routes only some networks) never marks the core verified', () async {
      final c = await make(flag: true);
      await c.read(tunnelProvider.notifier).connect();
      platform.emit('connected', engine: engineOpenVpn, fullTunnel: false);
      await pump();
      expect(c.read(tunnelProvider).verified, isTrue, reason: 'the app-level check still passes (it is direct)');
      expect(c.read(openVpnVerifiedProvider), isFalse, reason: 'but it did not travel through the tunnel');
      expect(c.read(openVpnCoreVisibleProvider), isFalse);
    });

    test('flag on but the health check fails: never marked verified', () async {
      final c = await make(flag: true, ip: const [IpInfo('5.6.7.8', 'IR'), null, null]);
      await c.read(tunnelProvider.notifier).connect();
      platform.emit('connected', engine: engineOpenVpn);
      await pump();
      expect(c.read(tunnelProvider).state, TunnelState.failed);
      expect(c.read(tunnelProvider).error, TunnelErrors.noResponse);
      expect(platform.calls.last, 'stop');
      expect(c.read(openVpnVerifiedProvider), isFalse);
    });

    test('flag on but the build has no engine: falls back to sing-box and says why in the log', () async {
      final c = await make(flag: true, available: false);
      await c.read(tunnelProvider.notifier).connect();
      expect(platform.calls, ['prepare', 'engines', 'start']);
      expect(platform.lastEngine, isNull);
      expect(platform.lastConfig, contains('"type": "openvpn-client"'));
      platform.emit('connected');
      await pump();
      expect(c.read(openVpnVerifiedProvider), isFalse);
    });

    test('flag on, a file the core cannot run (LZO): stays on sing-box', () async {
      final lzo = VpnFile.parse(mikrotik.replaceFirst('verb 3\n', 'verb 3\ncomp-lzo yes\n')).toSpec();
      final c = await make(flag: true, profiles: [lzo]);
      await c.read(tunnelProvider.notifier).connect();
      expect(platform.lastEngine, isNull);
      expect(platform.lastConfig, contains('"type": "openvpn-client"'));
    });

    test('flag on, other protocols: untouched (no engine question at all)', () async {
      platform = FakeTunnelPlatform()..availableEngines = {'openvpn3': true};
      final repo = await repoWithSample();
      final c = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(await memorySettings()),
          serverRepositoryProvider.overrideWithValue(repo),
          tunnelPlatformProvider.overrideWithValue(platform),
          ipCheckerProvider.overrideWithValue(FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('1.2.3.4', 'DE')])),
          openVpnFlagProvider.overrideWithValue(true),
        ],
      );
      addTearDown(c.dispose);
      c.read(tunnelProvider);
      await c.read(serversProvider.notifier).reload();
      await c.read(tunnelProvider.notifier).connect();
      expect(platform.calls, ['prepare', 'start']);
      expect(platform.lastEngine, isNull);
      expect(platform.lastConfig, contains('"type": "vless"'));
      platform.emit('connected');
      await pump();
      expect(c.read(tunnelProvider).verified, isTrue);
      expect(c.read(openVpnVerifiedProvider), isFalse, reason: 'a VLESS tunnel proves nothing about OpenVPN');
    });

    test('a refused login is named: auth failed', () async {
      final c = await make(flag: true);
      await c.read(tunnelProvider.notifier).connect();
      platform.emit('connecting', engine: engineOpenVpn);
      platform.emit('failed', engine: engineOpenVpn, errorCode: 'AUTH_FAILED', error: 'AUTH_FAILED');
      await pump();
      final s = c.read(tunnelProvider);
      expect(s.state, TunnelState.failed);
      expect(s.error, TunnelErrors.ovpnAuthFailed);
      expect(s.errorDetail, 'AUTH_FAILED');
    });

    test('no answer and TLS errors are named too', () async {
      var c = await make(flag: true);
      await c.read(tunnelProvider.notifier).connect();
      platform.emit('failed', engine: engineOpenVpn, errorCode: 'CONNECTION_TIMEOUT', error: 'timed out');
      await pump();
      expect(c.read(tunnelProvider).error, TunnelErrors.ovpnNoResponse);

      c = await make(flag: true);
      await c.read(tunnelProvider.notifier).connect();
      platform.emit('failed', engine: engineOpenVpn, errorCode: 'CERT_VERIFY_FAIL', error: 'bad certificate');
      await pump();
      expect(c.read(tunnelProvider).error, TunnelErrors.ovpnTls);
    });

    test('a sing-box failure keeps the generic message even if an old OpenVPN error code is around', () async {
      final c = await make(flag: false);
      await c.read(tunnelProvider.notifier).connect();
      platform.emit('failed', errorCode: 'AUTH_FAILED', error: 'x');
      await pump();
      expect(c.read(tunnelProvider).error, TunnelErrors.startFailed);
    });

    test('the OpenVPN engine honours the per-app split of the Routing settings', () async {
      final net = const NetSettings().copyWith(appMode: AppSplitMode.exclude, apps: const ['com.bank.app']);
      final c = await make(flag: true, settings: {'net.v1': net.encode()});
      await c.read(tunnelProvider.notifier).connect();
      final j = jsonDecode(platform.lastConfig!) as Map<String, dynamic>;
      expect(j['exclude'], ['com.bank.app']);
    });
  });

  group('server tests', () {
    test('with the engine switched on, sing-box does not measure OpenVPN files (wrong engine): -1 for them', () async {
      final platform = FakeTunnelPlatform()..probeResult = {'s0': 120};
      final tester = ServerTester(platform);
      final specs = [vlessSpec(), ovpnSpec()];
      final r = await tester.realDelays(specs, connected: false, skipOpenVpn: true);
      expect(r, [120, -1]);
      expect(platform.lastProbeConfig, isNot(contains('openvpn')));
      // flag off: both go into the probe as before
      final p2 = FakeTunnelPlatform()..probeResult = {'s0': 120, 's1': 300};
      final both = await ServerTester(p2).realDelays(specs, connected: false);
      expect(both, [120, 300]);
      expect(p2.lastProbeConfig, contains('openvpn-client'));
    });

    test('only OpenVPN files: nothing is probed at all', () async {
      final platform = FakeTunnelPlatform();
      final r = await ServerTester(platform).realDelays([ovpnSpec()], connected: false, skipOpenVpn: true);
      expect(r, [-1]);
      expect(platform.calls, isNot(contains('probe:probe')));
    });
  });

  test('the shipped brand keeps the engine off', () {
    // BrandConfig.openvpnEnabled is false unless a test build is made with --dart-define=OPENVPN_ENGINE=true
    expect(const bool.fromEnvironment('OPENVPN_ENGINE'), isFalse);
  });
}

Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 10));
