// Device identity (hwid + install id), the panel profile and what never leaves the phone.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/device/device_identity.dart';
import 'package:vpn_app/core/device/panel_profile.dart';
import 'package:vpn_app/core/security/secret_store.dart';

import '../fakes.dart';

final _hex64 = RegExp(r'^[0-9a-f]{64}$');
final _uuid4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

void main() {
  group('hwid', () {
    test('is SHA-256 in hex and never contains the raw Android ID', () async {
      final id = testIdentity(MemorySecretStore(), FakeDevicePlatform(rawId: 'a1b2c3d4e5f60718'));
      final h = await id.hwid();
      expect(h, matches(_hex64));
      expect(h, isNot(contains('a1b2c3d4e5f60718')));
    });

    test('is stable: the same phone and salt give the same value after a restart (new object, same storage)', () async {
      final secrets = MemorySecretStore();
      final a = await testIdentity(secrets, FakeDevicePlatform()).hwid();
      final b = await testIdentity(secrets, FakeDevicePlatform()).hwid();
      expect(b, a);
    });

    test('the brand salt matters, and two phones differ', () async {
      final p = FakeDevicePlatform();
      final one = DeviceIdentity(platform: p, secrets: MemorySecretStore(), salt: 'salt-one-xxxxxx');
      final two = DeviceIdentity(platform: p, secrets: MemorySecretStore(), salt: 'salt-two-xxxxxx');
      expect(await one.hwid(), isNot(await two.hwid()));
      final other = testIdentity(MemorySecretStore(), FakeDevicePlatform(rawId: 'ffeeddccbbaa0099'));
      expect(await other.hwid(), isNot(await testIdentity().hwid()));
    });

    test('asks the platform only once', () async {
      final p = FakeDevicePlatform();
      final id = testIdentity(MemorySecretStore(), p);
      await id.hwid();
      await id.hwid();
      await id.info();
      expect(p.calls, 1);
    });

    for (final bad in <String?>[
      null,
      '',
      '   ',
      '9774d56d682e549c',
      '9774D56D682E549C',
      'null',
      'unknown',
      '0000000000000000',
      'abc',
    ]) {
      test(
        'a missing or known-bad Android ID (${bad ?? 'null'}) falls back to a random id kept in secure storage',
        () async {
          final secrets = MemorySecretStore();
          final first = await testIdentity(secrets, FakeDevicePlatform(rawId: bad)).hwid();
          expect(first, matches(_hex64));
          final stored = secrets.values[DeviceIdentity.kFallback];
          expect(stored, isNotNull);
          expect(stored, matches(_uuid4));
          // stable across restarts, and the stored fallback is what is hashed
          expect(await testIdentity(secrets, FakeDevicePlatform(rawId: bad)).hwid(), first);
          // the fallback is made once, not re-rolled
          expect(secrets.values[DeviceIdentity.kFallback], stored);
        },
      );
    }

    test('two phones that both report the known-bad id do NOT share an hwid', () async {
      final a = await testIdentity(MemorySecretStore(), FakeDevicePlatform(rawId: '9774d56d682e549c')).hwid();
      final b = await testIdentity(MemorySecretStore(), FakeDevicePlatform(rawId: '9774d56d682e549c')).hwid();
      expect(a, isNot(b));
    });
  });

  group('installId', () {
    test('is a random UUIDv4, kept, and a different concept from the hwid', () async {
      final secrets = MemorySecretStore();
      final id = testIdentity(secrets);
      final i = await id.installId();
      expect(i, matches(_uuid4));
      expect(await testIdentity(secrets).installId(), i);
      expect(i, isNot(await id.hwid()));
      expect(await testIdentity().installId(), isNot(i));
    });

    test("adopts the shop's old random id once, so existing shop sessions survive", () async {
      final secrets = MemorySecretStore()..values[DeviceIdentity.kLegacyShop] = 'A' * 43;
      final i = await testIdentity(secrets).installId();
      expect(i, 'A' * 43);
      expect(secrets.values.containsKey(DeviceIdentity.kLegacyShop), isFalse, reason: 'the old shop-only id is gone');
      expect(await testIdentity(secrets).installId(), 'A' * 43);
    });
  });

  group('device info', () {
    test('model, OS, app version and a short id of 8 characters', () async {
      final info = await testIdentity(
        MemorySecretStore(),
        FakeDevicePlatform(model: 'Pixel 7', osVersion: '14'),
      ).info();
      expect(info.model, 'Pixel 7');
      expect(info.osName, 'Android');
      expect(info.osVersion, '14');
      expect(info.appVersion, '1.2.3');
      expect(info.shortId, hasLength(8));
      expect(info.hwid, startsWith(info.shortId));
    });
  });

  group('the raw id never leaves', () {
    test('nothing printed while the identity is used contains it', () async {
      const raw = 'a1b2c3d4e5f60718';
      final printed = <String>[];
      await runZoned(() async {
        final id = testIdentity(MemorySecretStore(), FakeDevicePlatform(rawId: raw));
        await id.hwid();
        await id.installId();
        printed.add((await id.info()).toString());
      }, zoneSpecification: ZoneSpecification(print: (self, parent, zone, line) => printed.add(line)));
      expect(printed.join('\n'), isNot(contains(raw)));
    });
  });

  group('panel profile', () {
    test(
      'header names are configuration: defaults are the common convention, custom names are used as given',
      () async {
        final info = await testIdentity().info();
        const std = PanelProfile(
          hwidHeader: 'x-hwid',
          osHeader: 'x-device-os',
          osVersionHeader: 'x-ver-os',
          modelHeader: 'x-device-model',
        );
        final h = std.headersFor(info);
        expect(h.keys, ['x-hwid', 'x-device-os', 'x-ver-os', 'x-device-model']);
        expect(h['x-hwid'], info.hwid);
        expect(h['x-device-os'], 'Android');
        const custom = PanelProfile(
          hwidHeader: 'X-My-Id',
          osHeader: 'X-My-Os',
          osVersionHeader: 'X-My-V',
          modelHeader: 'X-My-M',
        );
        expect(custom.headersFor(info).keys, ['X-My-Id', 'X-My-Os', 'X-My-V', 'X-My-M']);
      },
    );

    test('the brand User-Agent is <Brand>/<appVersion> (Android <osVersion>; <model>)', () async {
      final info = await testIdentity(
        MemorySecretStore(),
        FakeDevicePlatform(model: 'Pixel 7', osVersion: '14'),
      ).info();
      const p = PanelProfile();
      expect(p.brandUserAgentFor(info), matches(RegExp(r'^[A-Za-z0-9._-]+/1\.2\.3 \(Android 14; Pixel 7\)$')));
      // odd characters in a model name cannot break the header
      final odd = await testIdentity(
        MemorySecretStore(),
        FakeDevicePlatform(model: 'Mo"del\r\nX;y', osVersion: '14'),
      ).info();
      expect(p.brandUserAgentFor(odd), isNot(anyOf(contains('\r'), contains('\n'), contains('"'))));
    });

    test('the brand User-Agent is OFF unless the profile says so (today\'s value stays)', () {
      expect(const PanelProfile().brandUserAgent, isFalse);
    });

    test('the limit answer: nothing configured never matches; all configured parts must match', () {
      String? noHeader(String n) => null;
      expect(const PanelProfile().isLimitAnswer(status: 403, header: noHeader, body: 'device limit'), isFalse);
      const byStatus = PanelProfile(limitStatus: 403);
      expect(byStatus.isLimitAnswer(status: 403, header: noHeader, body: ''), isTrue);
      expect(byStatus.isLimitAnswer(status: 404, header: noHeader, body: ''), isFalse);
      const byBody = PanelProfile(limitStatus: 403, limitBodyContains: 'Device Limit');
      expect(byBody.isLimitAnswer(status: 403, header: noHeader, body: 'error: device limit reached'), isTrue);
      expect(byBody.isLimitAnswer(status: 403, header: noHeader, body: 'forbidden'), isFalse);
      const byHeader = PanelProfile(limitHeader: 'x-limit', limitHeaderValue: 'devices');
      expect(
        byHeader.isLimitAnswer(status: 200, header: (n) => n == 'x-limit' ? 'devices-exceeded' : null, body: ''),
        isTrue,
      );
      expect(byHeader.isLimitAnswer(status: 200, header: (n) => n == 'x-limit' ? 'other' : null, body: ''), isFalse);
      expect(byHeader.isLimitAnswer(status: 200, header: noHeader, body: ''), isFalse);
      const presence = PanelProfile(limitHeader: 'x-limit');
      expect(presence.isLimitAnswer(status: 200, header: (n) => n == 'x-limit' ? '' : null, body: ''), isTrue);
    });
  });
}
