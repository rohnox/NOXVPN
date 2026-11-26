// Settings tab structure: one owner per setting, every setting reachable through search,
// nothing stored was dropped, and the old Simple/Full switch value still works.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/features/settings/settings_mode.dart';
import 'package:vpn_app/features/settings/settings_registry.dart';
import 'package:vpn_app/l10n/gen/app_localizations.dart';

import '../helpers.dart';

/// Every stored value found by the S0 inventory (docs/settings-inventory.md, E01-E63). A setting
/// that stops being reachable in the new structure must fail here.
const inventoryStorage = [
  'theme',
  'locale',
  'digits',
  'calendar',
  'home.showIp',
  'home.globeStyle',
  'globe.origin',
  'adv.motion',
  'fab.v1.size',
  'fab.v1.fixed',
  'fab.v1.snap',
  'fab.v1.margin',
  'fab.v1.dim',
  'fab.v1.ping',
  'fab.v1.haptic',
  'fab.v1.confirm',
  'fab.v1.all',
  'fab.v1.fx',
  'fab.v1.fy',
  'fab.v1.placed',
  'net.v1.profile.mode',
  'net.v1.profiles',
  'net.v1.activeProfile',
  'net.v1.profile.rules',
  'net.v1.profile.blockAds',
  'net.v1.appMode',
  'net.v1.apps',
  'net.v1.dns.remote',
  'net.v1.dns.customDirect',
  'net.v1.dns.fakeIp',
  'net.v1.conn.ipv6',
  'net.v1.conn.lanDirect',
  'net.v1.conn.killSwitch',
  'net.v1.conn.stack',
  'net.v1.conn.mtu',
  'net.v1.conn.sniff',
  'net.v1.anti.fragment',
  'net.v1.anti.fingerprint',
  'net.v1.anti.mux',
  'net.v1.anti.fallback',
  'failover.attempts',
  'failover.seconds',
  'db:subscriptions.failover',
  'db:subscriptions.auto_update',
  'db:subscriptions.user_hours',
  'servers.showInfo',
  'adv.wifi',
  'adv.log',
  'sec.lock',
  'sec.screen',
  'sec.boot',
  'share.v1.enabled',
  'share.v1.port',
  'share.v1.auth',
  'probe.v1.delay',
  'probe.v1.ip',
  'probe.v1.ip2',
  'proto.v1.wgMtu',
  'proto.v1.wgKeepalive',
  'proto.v1.ovpnTlsMin',
  'proto.v1.ovpnLegacyCerts',
  'proto.v1.hy2Down',
  'proto.v1.hy2Up',
  'proto.v1.tuicCongestion',
  'proto.v1.tuicUdpRelay',
];

void main() {
  late AppLocalizations en, fa;

  setUpAll(() async {
    en = await AppLocalizations.delegate.load(const Locale('en'));
    fa = await AppLocalizations.delegate.load(const Locale('fa'));
  });

  group('structure', () {
    test('ten groups, in the order of the brief', () {
      expect(SettingGroup.values.map((g) => g.name), [
        'account',
        'connection',
        'routing',
        'cores',
        'floating',
        'appearance',
        'notifications',
        'security',
        'data',
        'support',
      ]);
      for (final g in SettingGroup.values) {
        expect(groupTitle(en, g), isNotEmpty);
        expect(groupSummary(en, g), isNotEmpty);
        expect(settingRows.any((r) => r.group == g), isTrue, reason: '${g.name} has rows');
      }
    });

    test('every row id is unique: one owner page per row', () {
      final ids = settingRows.map((r) => r.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('every entry key is unique and points at an existing row', () {
      final keys = settingEntries.map((e) => e.key).toList();
      expect(keys.toSet().length, keys.length);
      for (final e in settingEntries) {
        expect(settingRows.where((r) => r.id == e.row), hasLength(1), reason: '${e.key} -> ${e.row}');
      }
    });

    test('every row (but the two plain buttons) shows at least one searchable setting', () {
      const buttons = {'routingReset', 'coresReset'};
      for (final r in settingRows.where((r) => !buttons.contains(r.id))) {
        expect(settingEntries.any((e) => e.row == r.id), isTrue, reason: r.id);
      }
    });

    test('a stored key belongs to exactly one entry (never two copies of one setting)', () {
      final seen = <String, String>{};
      for (final e in settingEntries) {
        for (final s in e.storage) {
          expect(seen.containsKey(s), isFalse, reason: '$s is owned by ${seen[s]} and ${e.key}');
          seen[s] = e.key;
        }
      }
    });

    test('nothing stored was dropped: all 63 inventory keys are owned, hidden or external', () {
      final owned = {for (final e in settingEntries) ...e.storage, ...hiddenStorageKeys, ...externalStorageKeys};
      for (final k in inventoryStorage) {
        expect(owned, contains(k), reason: '$k has no owner in the Settings structure');
      }
    });

    test('Simple mode keeps the everyday rows', () {
      final simple = settingRows.where((r) => !r.advanced).toList();
      expect(simple.length, inInclusiveRange(20, 30));
      for (final id in ['kill', 'alwaysOn', 'boot', 'routing', 'dns', 'apps', 'theme', 'language', 'lock', 'backup']) {
        expect(rowById(id).advanced, isFalse, reason: id);
      }
      for (final id in ['failoverAttempts', 'fabFixed', 'share', 'protocols', 'anti', 'coreLog', 'ipv6']) {
        expect(rowById(id).advanced, isTrue, reason: id);
      }
    });
  });

  group('search', () {
    for (final (name, load) in [('en', () => en), ('fa', () => fa)]) {
      test('every setting is reachable by its own title ($name)', () {
        final l = load();
        for (final e in settingEntries) {
          final hits = searchEntries(l, e.title(l));
          expect(hits.map((h) => h.key), contains(e.key), reason: '"${e.title(l)}" (${e.key})');
        }
      });

      test('every setting with a description is reachable by it ($name)', () {
        final l = load();
        for (final e in settingEntries.where((e) => e.body != null)) {
          final hits = searchEntries(l, e.body!(l));
          expect(hits.map((h) => h.key), contains(e.key), reason: e.key);
        }
      });
    }

    test('an entry lands in the group that owns its row', () {
      final hit = searchEntries(en, 'kill switch').single;
      expect(hit.key, 'conn.killSwitch');
      expect(rowById(hit.row).group, SettingGroup.connection);
      expect(searchEntries(en, 'fakeip').single.row, 'dns');
      expect(rowById('dns').group, SettingGroup.routing);
    });

    test('rows that are not available (the shop is closed) are left out', () {
      expect(searchEntries(en, 'my orders').map((e) => e.key), contains('store.orders'));
      expect(searchEntries(en, 'my orders', available: (r) => r.id != 'orders'), isEmpty);
    });

    test('a group is found by its title', () {
      expect(searchGroups(en, 'notifications'), contains(SettingGroup.notifications));
      expect(searchGroups(en, ''), isEmpty);
    });

    test('an empty query finds nothing', () {
      expect(searchEntries(en, '   '), isEmpty);
    });
  });

  group('Simple / Advanced mode value', () {
    ProviderContainer container(SettingsRepository repo) =>
        ProviderContainer(overrides: [settingsRepositoryProvider.overrideWithValue(repo)]);

    test('the old value `full` means Advanced, `simple` and nothing mean Simple', () async {
      expect(isAdvancedValue('full'), isTrue);
      expect(isAdvancedValue('advanced'), isTrue);
      expect(isAdvancedValue('simple'), isFalse);
      expect(isAdvancedValue(null), isFalse);
      for (final (stored, expected) in [('full', true), ('simple', false), ('advanced', true)]) {
        final c = container(await memorySettings({settingsModeKey: stored}));
        addTearDown(c.dispose);
        expect(c.read(settingsAdvancedProvider), expected, reason: stored);
      }
      final empty = container(await memorySettings());
      addTearDown(empty.dispose);
      expect(empty.read(settingsAdvancedProvider), isFalse);
    });

    test('switching is saved under the same key', () async {
      final repo = await memorySettings({settingsModeKey: 'full'});
      final c = container(repo);
      addTearDown(c.dispose);
      await c.read(settingsAdvancedProvider.notifier).setAdvanced(false);
      expect(repo.get(settingsModeKey), 'simple');
      await c.read(settingsAdvancedProvider.notifier).setAdvanced(true);
      expect(repo.get(settingsModeKey), 'advanced');
      expect(c.read(settingsAdvancedProvider), isTrue);
    });
  });
}
