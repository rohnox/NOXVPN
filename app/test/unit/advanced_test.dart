import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/advanced/advanced_settings.dart';
import 'package:vpn_app/core/advanced/logs.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

import '../fakes.dart';
import '../helpers.dart';

class FakePower implements PowerPlatform {
  bool unrestricted = false;
  final calls = <String>[];

  @override
  Future<bool> batteryUnrestricted() async => unrestricted;

  @override
  Future<void> requestUnrestricted() async => calls.add('request');

  @override
  Future<void> setOpenWifiConnect(bool on) async => calls.add('wifi:$on');

  bool powerSave = false;

  @override
  Future<bool> powerSaveMode() async => powerSave;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('nexus-logs'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('advanced settings are kept; the open Wi-Fi watch reaches the phone', () async {
    final power = FakePower();
    final settings = await memorySettings();
    ProviderContainer make() {
      final c = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          powerPlatformProvider.overrideWithValue(power),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    final c = make();
    expect(c.read(advancedProvider).motion, MotionLevel.full);
    await c.read(advancedProvider.notifier).setMotion(MotionLevel.saver);
    await c.read(advancedProvider.notifier).setDetailedLog(true);
    await c.read(advancedProvider.notifier).setOpenWifi(true);
    expect(power.calls, ['wifi:true']);
    final again = make().read(advancedProvider);
    expect(again.motion, MotionLevel.saver);
    expect(again.detailedLog, isTrue);
    expect(again.openWifi, isTrue);
  });

  test('log files: lines with time, tail, trimming keeps the newest, clear', () async {
    final logs = AppLogs('${tmp.path}/logs');
    await logs.add('first', at: DateTime(2026, 11, 18, 9, 30, 5));
    await logs.add('دوم'); // Persian text survives
    final text = await logs.tail(logs.appPath);
    expect(text, startsWith('2026-11-18 09:30:05  first'));
    expect(text, contains('دوم'));
    expect(logs.coreLogConfig(detailed: false), {'level': 'warn', 'timestamp': true, 'output': logs.corePath});
    expect(logs.coreLogConfig(detailed: true)['level'], 'debug'); // WireGuard's handshake is only logged at debug

    // a file over the limit keeps only its newest half, cut at a line start
    final big = File(logs.corePath)..writeAsStringSync([for (var i = 0; i < 40000; i++) 'line $i ابجد'].join('\n'));
    await logs.trim();
    final kept = big.readAsStringSync();
    expect(utf8.encode(kept).length, lessThanOrEqualTo(AppLogs.maxBytes));
    expect(kept, startsWith('line '));
    expect(kept.trimRight(), endsWith('line 39999 ابجد'));

    await logs.clear();
    expect(await logs.tail(logs.appPath), isEmpty);
  });

  test('a connection writes the app log and points the core log at the file', () async {
    final platform = FakeTunnelPlatform()..files = tmp.path;
    final c = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(await memorySettings()),
        serverRepositoryProvider.overrideWithValue(await repoWithSample()),
        tunnelPlatformProvider.overrideWithValue(platform),
        ipCheckerProvider.overrideWithValue(FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), null, null])),
      ],
    );
    addTearDown(c.dispose);
    c.read(tunnelProvider);
    await c.read(serversProvider.notifier).reload();
    await c.read(tunnelProvider.notifier).connect();
    final config = jsonDecode(platform.lastConfig!) as Map<String, dynamic>;
    expect(config['log'], {'level': 'warn', 'timestamp': true, 'output': '${tmp.path}/logs/core.log'});
    platform.emit('connected');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final log = await AppLogs('${tmp.path}/logs').tail('${tmp.path}/logs/app.log');
    expect(log, contains('connect: "Germany · 1" · 1 server(s): VLESS · REALITY'));
    expect(log, contains('check through the tunnel: no answer, tunnel stopped'));
    // never the link, the UUID or the key
    expect(log, isNot(contains('0b8a1f2c')));
    expect(log, isNot(contains('jNXHt1yRo0')));
  });
}
