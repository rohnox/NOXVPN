import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/tunnel/singbox_config.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

import '../fakes.dart';
import '../helpers.dart';

/// "Every selected server exits through the Netherlands": the selection must reach the core
/// unchanged. Servers that share a host but differ by port, uuid, SNI or short id are DIFFERENT
/// servers (several panels hand out exactly that), and the outbound the selector points at must be
/// the chosen one, whatever its position in the list.
const _host = 'same.example.com';

String _vless(
  String name, {
  required int port,
  required String uuid,
  String sni = 'a.example.com',
  String sid = '01',
}) =>
    'vless://$uuid@$_host:$port?encryption=none&security=reality&sni=$sni&fp=chrome'
    '&pbk=k2L9v6nQkq3r6u7t8y9z0A1B2C3D4E5F6G7H8I9J0K1&sid=$sid&type=tcp&flow=xtls-rprx-vision#$name';

final _links = [
  _vless('NL', port: 443, uuid: '11111111-1111-4111-8111-111111111111'),
  _vless('SE', port: 8443, uuid: '11111111-1111-4111-8111-111111111111'), // same uuid, other port
  _vless('DE', port: 443, uuid: '22222222-2222-4222-8222-222222222222'), // same port, other uuid
  _vless('TR', port: 443, uuid: '11111111-1111-4111-8111-111111111111', sni: 'b.example.com'), // other SNI
  _vless('FI', port: 443, uuid: '11111111-1111-4111-8111-111111111111', sid: '02'), // other short id
];

Map<String, Object?> _outboundOf(Map<String, Object?> cfg, String tag) =>
    ((cfg['outbounds']! as List).cast<Map<String, Object?>>()).firstWhere((o) => o['tag'] == tag);

void main() {
  late SettingsRepository settings;
  late ServerRepository repo;
  late FakeTunnelPlatform platform;
  late ProviderContainer c;

  ProviderContainer make() {
    final k = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settings),
        serverRepositoryProvider.overrideWithValue(repo),
        tunnelPlatformProvider.overrideWithValue(platform),
        ipCheckerProvider.overrideWithValue(FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('9.9.9.9', 'NL')])),
      ],
    );
    addTearDown(k.dispose);
    k.read(tunnelProvider);
    return k;
  }

  ServersController ctl() => c.read(serversProvider.notifier);
  ServersState st() => c.read(serversProvider);

  setUp(() async {
    settings = await memorySettings();
    repo = await memoryRepo();
    platform = FakeTunnelPlatform();
    for (final l in _links) {
      await repo.addManual(parseShareLink(l));
    }
    c = make();
    await ctl().reload();
    await Future<void>.delayed(const Duration(milliseconds: 10));
  });

  test('five servers on one host are five different servers (no merging)', () {
    expect(st().manual.length, 5);
    expect(st().manual.map((r) => r.name).toList(), ['NL', 'SE', 'DE', 'TR', 'FI']);
  });

  test(
    'for every chosen server the selector points at an outbound with exactly its host, port and credentials',
    () async {
      for (final row in st().manual) {
        await ctl().selectServer(row.id);
        final plan = (await ctl().tunnelPlan())!;
        expect(plan.selectedIndex, isNotNull, reason: row.name);
        final want = plan.specs[plan.selectedIndex!];
        expect(want.name, row.name);

        final cfg =
            jsonDecode(buildTunnelConfig(plan.specs, selectedIndex: plan.selectedIndex)) as Map<String, Object?>;
        final selector = _outboundOf(cfg, proxyTag);
        expect(selector['type'], 'selector');
        expect(selector['default'], serverTag(plan.selectedIndex!), reason: '${row.name}: selector default');
        expect((cfg['route']! as Map)['final'], proxyTag, reason: 'route.final goes through the selector');

        final active = _outboundOf(cfg, selector['default']! as String);
        final spec = want;
        expect(active['server'], spec.host);
        expect(active['server_port'], spec.port);
        expect(active['uuid'], spec.outbound['uuid']);
        final tls = active['tls']! as Map<String, Object?>;
        final specTls = spec.outbound['tls']! as Map<String, Object?>;
        expect(tls['server_name'], specTls['server_name']);
        expect((tls['reality']! as Map)['short_id'], (specTls['reality']! as Map)['short_id']);
      }
    },
  );

  test('every server gets its own outbound tag and a distinct identity', () async {
    final plan = (await ctl().tunnelPlan())!;
    final cfg = jsonDecode(buildTunnelConfig(plan.specs)) as Map<String, Object?>;
    final tags = [
      for (final o in (cfg['outbounds']! as List).cast<Map<String, Object?>>())
        if (o['type'] == 'vless') o['tag'],
    ];
    expect(tags.toSet().length, 5);
    final identities = {for (final s in plan.specs) s.dedupKey};
    expect(identities.length, 5);
  });

  test('the selection survives an app restart (a new container on the same storage)', () async {
    final se = st().manual.firstWhere((r) => r.name == 'SE');
    await ctl().selectServer(se.id);

    c = make();
    await ctl().reload();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(st().selectedId, se.id);
    expect(st().selected!.name, 'SE');
    final plan = (await ctl().tunnelPlan())!;
    expect(plan.specs[plan.selectedIndex!].port, 8443);
  });

  test('switching while connected moves the running core to the chosen server (no restart)', () async {
    await ctl().selectServer(st().manual.first.id);
    await c.read(tunnelProvider.notifier).connect();
    platform.emit('connected');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    final starts = platform.calls.where((x) => x == 'start').length;

    for (final name in ['DE', 'FI', 'SE']) {
      final row = st().manual.firstWhere((r) => r.name == name);
      await ctl().selectServer(row.id);
      final index = ctl().liveIds.indexOf(row.id);
      expect(platform.selects.last, 'proxy=${serverTag(index)}', reason: name);
    }
    expect(platform.calls.where((x) => x == 'start').length, starts);
  });

  test('a core that came up on another server is moved to the chosen one (and a right one is left alone)', () async {
    final de = st().manual.firstWhere((r) => r.name == 'DE');
    await ctl().selectServer(de.id);

    platform.liveSelected = 's0'; // the core answers: still the first server
    await c.read(tunnelProvider.notifier).connect();
    platform.emit('connected');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final want = serverTag(ctl().liveIds.indexOf(de.id));
    expect(platform.selects, ['proxy=$want']);

    await c.read(tunnelProvider.notifier).disconnect();
    platform.emit('disconnected');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    platform.selects.clear();
    platform.liveSelected = want; // already right
    await c.read(tunnelProvider.notifier).connect();
    platform.emit('connected');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(platform.selects, isEmpty);
  });
}
