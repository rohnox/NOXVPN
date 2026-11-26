import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/backup/backup.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';

import '../fakes.dart';
import '../helpers.dart';

void main() {
  FetchedSubscription sub() => FetchedSubscription(
    decoded: decodeSubscription('trojan://pw@tr.example.com:443?security=tls#TR\n'),
    title: 'NEXUS',
    updateHours: 12,
    usage: const SubscriptionUsage(upload: 0, download: 0, total: null, expire: null),
  );

  test('round trip: servers, subscriptions and settings come back on another phone', () async {
    final repo = await memoryRepo(fetcher: FakeFetcher([sub()]));
    await repo.addManual(parseShareLink(sampleRealityLink));
    final sid = await repo.addSubscription('https://sub.example.com/sub/abcdef123456');
    await repo.setAutoUpdate(sid, enabled: false, hours: 6);
    final settings = await memorySettings({
      SettingsRepository.kTheme: 'aurora',
      'net.v1': '{"v":1}',
      'store.device': 'x',
    });

    final file = await sealBackup(await collectBackup(repo, settings), 'correct horse', iterations: 1000);
    expect(file, startsWith(backupMagic));
    expect(file, isNot(contains('sub.example.com'))); // nothing readable without the passphrase
    expect(file, isNot(contains('0b8a1f2c')));

    await expectLater(
      openBackup(file, 'wrong pass'),
      throwsA(isA<BackupException>().having((e) => e.code, 'code', 'wrong_passphrase')),
    );
    await expectLater(
      openBackup('hello', 'x'),
      throwsA(isA<BackupException>().having((e) => e.code, 'code', 'not_backup')),
    );
    // a file made before the brand system (older first line) still opens
    final legacy = file.replaceFirst(backupMagic, legacyBackupMagic);
    expect((await openBackup(legacy, 'correct horse')).isNotEmpty, isTrue);

    final repo2 = await memoryRepo(fetcher: FakeFetcher([sub()]));
    final settings2 = await memorySettings();
    final report = await restoreBackup(await openBackup(file, 'correct horse'), repo2, settings2);
    expect((report.servers, report.subscriptions, report.failedSubscriptions), (1, 1, 0));
    expect(await repo2.servers(manual: true), hasLength(1));
    final subs = await repo2.subscriptions();
    expect((subs.single.autoUpdate, subs.single.userHours), (false, 6));
    expect(settings2.get(SettingsRepository.kTheme), 'aurora');
    expect(settings2.get('net.v1'), '{"v":1}');
    expect(settings2.get('store.device'), isNull); // the shop's device id never travels

    // restoring twice adds nothing new
    final again = await restoreBackup(await openBackup(file, 'correct horse'), repo2, settings2);
    expect(again.subscriptions, 0);
    expect(await repo2.servers(manual: true), hasLength(1));
  });

  test('a subscription that cannot be downloaded now is reported, the rest is restored', () async {
    final repo = await memoryRepo(fetcher: FakeFetcher([sub()]));
    await repo.addSubscription('https://sub.example.com/sub/abcdef123456');
    final content = await collectBackup(repo, await memorySettings());
    final repo2 = await memoryRepo(); // fetcher without answers = offline
    final r = await restoreBackup(content, repo2, await memorySettings());
    expect(r.failedSubscriptions, 1);
  });

  test('a backup from a newer version is refused, not half-read', () async {
    final file = await sealBackup({'v': backupVersion + 1}, 'passphrase', iterations: 1000);
    await expectLater(
      openBackup(file, 'passphrase'),
      throwsA(isA<BackupException>().having((e) => e.code, 'code', 'too_new')),
    );
  });
}
