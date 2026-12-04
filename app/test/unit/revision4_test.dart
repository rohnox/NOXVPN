// Revision 4 (four tabs, new home / servers / settings): the logic behind the new screens.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/probe/live_ping.dart';
import 'package:vpn_app/core/probe/probe_controller.dart';
import 'package:vpn_app/core/probe/probe_settings.dart';
import 'package:vpn_app/core/routing/route_config.dart';
import 'package:vpn_app/core/servers/manual_link.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/tunnel/singbox_config.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';
import 'package:vpn_app/features/profiles/profiles_screen.dart' show looksLikeProfile;
import 'package:vpn_app/features/servers/server_badges.dart';

import '../fakes.dart';
import '../helpers.dart';

Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  group('test addresses', () {
    test('only http / https addresses with a host are accepted', () {
      expect(ProbeSettings.defaultDelayUrl, 'https://www.gstatic.com/generate_204');
      expect(probeUrlError('https://www.gstatic.com/generate_204'), isNull);
      expect(probeUrlError('https://cp.cloudflare.com/generate_204'), isNull);
      expect(probeUrlError('http://1.1.1.1/cdn-cgi/trace'), isNull);
      expect(probeUrlError(''), 'empty');
      expect(probeUrlError('ftp://example.com'), 'scheme');
      expect(probeUrlError('example.com/x'), 'scheme');
      expect(probeUrlError('https:///path'), 'host');
      expect(probeUrlError('https://a b.com'), 'spaces');
    });

    test('a stored bad value falls back to the default; an empty fallback stays empty', () {
      final s = ProbeSettings.decode(jsonEncode({'delay': 'ftp://x', 'ip': 'https://ip.example/json', 'ip2': ''}));
      expect(s.delayUrl, ProbeSettings.defaultDelayUrl);
      expect(s.ipUrl, 'https://ip.example/json');
      expect(s.ipUrls, ['https://ip.example/json']);
      expect(ProbeSettings.decode('not json').isDefault, isTrue);
      const d = ProbeSettings();
      expect(ProbeSettings.decode(d.encode()).isDefault, isTrue);
      expect(d.pingMode, PingMode.realDelay);
      final tcp = d.copyWith(pingMode: PingMode.tcp, delayUrl: ProbeSettings.fastHttpDelayUrl);
      final round = ProbeSettings.decode(tcp.encode());
      expect(round.pingMode, PingMode.tcp);
      expect(round.delayUrl, ProbeSettings.fastHttpDelayUrl);
      expect(d.ipUrls, [ProbeSettings.defaultIpUrl, ProbeSettings.defaultIpFallbackUrl]);
    });

    test('exit-IP answers: JSON (api.ip.sb / ip-api style), Cloudflare trace, bare IP', () {
      final a = parseIpAnswer('{"ip":"203.0.113.24","country_code":"de","country":"Germany"}')!;
      expect((a.ip, a.country), ('203.0.113.24', 'DE'));
      final b = parseIpAnswer('{"query":"198.51.100.7","countryCode":"NL"}')!;
      expect((b.ip, b.country), ('198.51.100.7', 'NL'));
      final c = parseIpAnswer('fl=1\nip=192.0.2.1\nloc=FI\n')!;
      expect((c.ip, c.country), ('192.0.2.1', 'FI'));
      expect(parseIpAnswer('2001:db8::1\n')!.ip, '2001:db8::1');
      expect(parseIpAnswer('<html>blocked</html>'), isNull);
      expect(parseIpAnswer('{"ip":"not-an-ip"}'), isNull);
    });

    test('the exit-IP check asks every address at once and takes the first real answer', () async {
      final dead = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final good = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => dead.close(force: true));
      addTearDown(() => good.close(force: true));
      dead.listen((r) async {
        r.response.statusCode = 403; // a filtered first address
        await r.response.close();
      });
      good.listen((r) async {
        r.response.write('{"ip":"203.0.113.9","country_code":"SE"}');
        await r.response.close();
      });
      final checker = UrlIpChecker(() => ['http://127.0.0.1:${dead.port}/', 'http://127.0.0.1:${good.port}/']);
      final info = await checker.lookup(timeout: const Duration(seconds: 3));
      expect((info!.ip, info.country), ('203.0.113.9', 'SE'));
      final none = await UrlIpChecker(() => ['http://127.0.0.1:${dead.port}/']).lookup();
      expect(none, isNull);
    });

    test('the delay URL goes into the automatic group and the test-mode config', () {
      final specs = [parseShareLink(sampleRealityLink), parseShareLink('trojan://pw@tr.example.com:443#T')];
      final cfg = tunnelConfigMap(specs, net: const NetOptions(delayUrl: 'https://probe.example/204'));
      final auto = (cfg['outbounds']! as List).cast<Map<String, Object?>>().firstWhere((o) => o['tag'] == autoTag);
      expect(auto['url'], 'https://probe.example/204');
      final probe = jsonDecode(buildProbeConfig(specs, delayUrl: 'https://probe.example/204')) as Map<String, dynamic>;
      expect(((probe['outbounds'] as List).first as Map)['url'], 'https://probe.example/204');
    });
  });

  group('manual config builder', () {
    test('every protocol becomes a link the normal parser accepts, with what was typed', () {
      final cases = <ManualConfig, (String, String, String)>{
        const ManualConfig(
          protocol: 'vless',
          name: 'دستی ۱',
          host: 'v.example.com',
          id: '0b8a1f2c-1111-4a2b-9c3d-123456789abc',
          security: 'reality',
          sni: 'www.example.com',
          publicKey: 'Hb2ZbvN4Oqiodz9LgyZHk2Qm3YWQIwfTQuHmwI5wHiQ',
          shortId: 'abcd',
          flow: 'xtls-rprx-vision',
        ): (
          'vless',
          'reality',
          'tcp',
        ),
        const ManualConfig(
          protocol: 'vmess',
          host: 'm.example.com',
          port: 8443,
          id: '0b8a1f2c-1111-4a2b-9c3d-123456789abc',
          transport: 'ws',
          path: '/ws',
          hostHeader: 'cdn.example.com',
        ): (
          'vmess',
          'tls',
          'ws',
        ),
        const ManualConfig(
          protocol: 'trojan',
          host: 't.example.com',
          password: 'p@ss w',
          transport: 'grpc',
          serviceName: 'g',
        ): (
          'trojan',
          'tls',
          'grpc',
        ),
        const ManualConfig(
          protocol: 'shadowsocks',
          host: '192.0.2.5',
          port: 8388,
          password: 'secret',
          method: 'aes-256-gcm',
        ): (
          'shadowsocks',
          '',
          'tcp',
        ),
        const ManualConfig(protocol: 'hysteria2', host: 'h.example.com', password: 'pw', sni: 'h.example.com'): (
          'hysteria2',
          '',
          '',
        ),
        const ManualConfig(
          protocol: 'tuic',
          host: 'u.example.com',
          id: '0b8a1f2c-1111-4a2b-9c3d-123456789abc',
          password: 'pw',
        ): (
          'tuic',
          '',
          '',
        ),
      };
      for (final e in cases.entries) {
        final spec = parseShareLink(buildManualLink(e.key));
        expect(spec.protocol, e.value.$1, reason: e.key.protocol);
        expect(spec.host, e.key.host);
        expect(spec.port, e.key.port);
        if (e.value.$2.isNotEmpty) expect(spec.security, e.value.$2, reason: e.key.protocol);
        if (e.value.$3.isNotEmpty) expect(spec.transport, e.value.$3, reason: e.key.protocol);
      }
      final vless = parseShareLink(buildManualLink(cases.keys.first));
      expect(vless.name, 'دستی ۱');
      expect(((vless.outbound['tls']! as Map)['reality']! as Map)['short_id'], 'abcd');
      final trojan = parseShareLink(buildManualLink(cases.keys.elementAt(2)));
      expect(trojan.outbound['password'], 'p@ss w');
    });

    test('a wrong UUID is refused by the same checks as a pasted link', () {
      expect(
        () => parseShareLink(buildManualLink(const ManualConfig(host: 'x.example.com', id: 'nope'))),
        throwsA(isA<ShareLinkException>()),
      );
    });
  });

  group('screens helpers', () {
    test('profile detection: .ovpn / .conf / [Interface] / wireguard:// vs links and JSON', () {
      expect(looksLikeProfile('anything', fileName: 'office.ovpn'), isTrue);
      expect(looksLikeProfile('[Interface]\nPrivateKey = x\n'), isTrue);
      expect(looksLikeProfile('wireguard://abc@1.2.3.4:51820#x'), isTrue);
      expect(looksLikeProfile('client\ndev tun\nremote vpn.example.com 1194\n'), isTrue);
      expect(looksLikeProfile(sampleRealityLink), isFalse);
      expect(looksLikeProfile('{"outbounds":[]}', fileName: 'config.json'), isFalse);
      expect(looksLikeProfile('https://sub.example.com/sub/x'), isFalse);
    });

    test('server search, protocol filter, core badge, UDP-only', () async {
      final repo = await memoryRepo();
      await repo.addManual(parseShareLink(sampleRealityLink));
      await repo.addManual(parseShareLink('hysteria2://pw@hy.example.com:8443#Finland HY'));
      final rows = await repo.servers(manual: true);
      expect(searchServers(rows, 'finland').single.protocol, 'hysteria2');
      expect(searchServers(rows, '', protocol: 'vless').single.protocol, 'vless');
      expect(searchServers(rows, 'REALITY').single.protocol, 'vless');
      expect(rows.map(coreLabel).toSet(), {'sing-box'});
      expect(isUdpOnly(rows.firstWhere((r) => r.protocol == 'hysteria2')), isTrue);
      expect(isUdpOnly(rows.firstWhere((r) => r.protocol == 'vless')), isFalse);
    });
  });

  group('servers tab: looking vs using a group', () {
    late FakeTunnelPlatform platform;
    late ServerRepository repo;
    late ProviderContainer c;
    late int subId;

    setUp(() async {
      platform = FakeTunnelPlatform();
      repo = await memoryRepo(
        fetcher: FakeFetcher([
          FetchedSubscription(
            decoded: decodeSubscription(
              'trojan://pw@tr.example.com:443#TR\nvless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@v.example.com:443?security=tls#V',
            ),
            title: 'Panel',
            updateHours: 12,
          ),
        ]),
      );
      await repo.addManual(parseShareLink(sampleRealityLink));
      subId = await repo.addSubscription('https://sub.example.com/sub/x');
      c = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(await memorySettings({'server.group': 'manual'})),
          serverRepositoryProvider.overrideWithValue(repo),
          tunnelPlatformProvider.overrideWithValue(platform),
          ipCheckerProvider.overrideWithValue(
            FakeIpChecker(const [
              IpInfo('5.6.7.8', 'IR'),
              IpInfo('9.9.9.9', 'NL'),
              IpInfo('5.6.7.8', 'IR'),
              IpInfo('9.9.9.9', 'DE'),
            ]),
          ),
          delayProbeProvider.overrideWithValue((_) async => 42),
        ],
      );
      addTearDown(c.dispose);
      c.read(tunnelProvider);
      await c.read(serversProvider.notifier).reload();
      await pump();
    });

    test('picking a server in another group switches group + server with ONE reconnect', () async {
      final ctl = c.read(serversProvider.notifier);
      await c.read(tunnelProvider.notifier).connect();
      platform.emit('connected');
      await pump();
      final trojan = c
          .read(serversProvider)
          .serversOf(SubscriptionGroup(subId))
          .firstWhere((r) => r.protocol == 'trojan');
      final stops = platform.calls.where((x) => x == 'stop').length;
      await ctl.selectIn(SubscriptionGroup(subId), trojan.id);
      expect(c.read(serversProvider).group, SubscriptionGroup(subId));
      expect(c.read(serversProvider).selectedId, trojan.id);
      expect(platform.calls.where((x) => x == 'stop').length, stops + 1);
    });

    test('"fastest" measures the shown group and uses its best server', () async {
      final ctl = c.read(serversProvider.notifier);
      final g = SubscriptionGroup(subId);
      final rows = c.read(serversProvider).serversOf(g);
      // the probe answers in the group's order: s0 slow, s1 fast
      platform.probeResult = const {'s0': 700, 's1': 120};
      final picked = await ctl.pickFastest(g);
      expect(picked!.id, rows[1].id);
      expect(platform.calls.where((x) => x == 'probe:probe').length, rows.length, reason: 'probed sequentially one-by-one');
      expect(c.read(serversProvider).group, g);
      expect(c.read(serversProvider).selectedId, rows[1].id);
    });

    test('live ping: samples only while connected, checked and on screen; cleared on disconnect', () async {
      final ping = c.read(livePingProvider.notifier);
      ping.setActive(true);
      await pump();
      expect(c.read(livePingProvider), isEmpty); // not connected: nothing measured
      await c.read(tunnelProvider.notifier).connect();
      platform.emit('connected');
      await pump();
      await pump();
      expect(c.read(livePingProvider), [42]);
      ping.setActive(false);
      await c.read(tunnelProvider.notifier).disconnect();
      platform.emit('disconnected');
      await pump();
      expect(c.read(livePingProvider), isEmpty);
    });

    test('test addresses are saved only when valid', () async {
      final p = c.read(probeSettingsProvider.notifier);
      await p.set(const ProbeSettings(delayUrl: 'ftp://bad'));
      expect(c.read(probeSettingsProvider).isDefault, isTrue);
      await p.set(const ProbeSettings(delayUrl: 'https://probe.example/204'));
      expect(c.read(probeSettingsProvider).delayUrl, 'https://probe.example/204');
      await p.reset();
      expect(c.read(probeSettingsProvider).isDefault, isTrue);
    });
  });
}
