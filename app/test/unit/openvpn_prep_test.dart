import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/brand/brand_config.g.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/servers/openvpn_core.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/features/servers/server_badges.dart';

import '../helpers.dart';
import 'vpn_file_test.dart' show mikrotik;

/// Revision 4.1, step 9 (preparation only): unsafe `.ovpn` directives are refused, and the OpenVPN
/// core is never shown as working unless the flag is on AND a real tunnel was verified. The OpenVPN 3
/// engine itself waits for the owner's licence decision.
void main() {
  Matcher unsafe(String directive) => throwsA(
    isA<VpnFileException>().having((e) => e.code, 'code', 'ovpn_unsafe').having((e) => e.detail, 'detail', directive),
  );

  group('unsafe directives are refused (not silently dropped)', () {
    String withLine(String line) => mikrotik.replaceFirst('verb 3\n', 'verb 3\n$line\n');

    test('programs and scripts', () {
      for (final d in [
        'up /etc/openvpn/up.sh',
        'down /etc/openvpn/down.sh',
        'route-up /tmp/x.sh',
        'route-pre-down /tmp/x.sh',
        'ipchange /tmp/x.sh',
        'tls-verify /tmp/check.sh',
        'auth-user-pass-verify /tmp/auth.sh via-env',
        'client-connect /tmp/c.sh',
        'client-disconnect /tmp/c.sh',
        'learn-address /tmp/l.sh',
        'plugin /usr/lib/openvpn-plugin-auth-pam.so login',
      ]) {
        final name = d.split(' ').first;
        expect(() => VpnFile.parse(withLine(d)), unsafe(name), reason: d);
      }
    });

    test('a control port', () {
      expect(() => VpnFile.parse(withLine('management 127.0.0.1 7505')), unsafe('management'));
      expect(() => VpnFile.parse(withLine('management-client')), unsafe('management-client'));
      expect(() => VpnFile.parse(withLine('management-hold')), unsafe('management-hold'));
    });

    test('script-security 2 or higher is the switch that allows scripts', () {
      expect(() => VpnFile.parse(withLine('script-security 2')), unsafe('script-security 2'));
      expect(() => VpnFile.parse(withLine('script-security 3')), unsafe('script-security 3'));
      // 0 and 1 allow no scripts: harmless
      expect(VpnFile.parse(withLine('script-security 1')).kind, vpnKindOpenVpn);
      expect(VpnFile.parse(withLine('script-security 0')).kind, vpnKindOpenVpn);
    });

    test('also with the leading dashes of the command line form, and in any case', () {
      expect(() => VpnFile.parse(withLine('--up /tmp/x.sh')), unsafe('up'));
      expect(() => VpnFile.parse(withLine('Route-Up /tmp/x.sh')), unsafe('route-up'));
    });

    test('a commented-out directive is not a directive', () {
      expect(VpnFile.parse(withLine('# up /tmp/x.sh\n; plugin x.so')).kind, vpnKindOpenVpn);
    });

    test('an ordinary MikroTik / panel file still imports', () {
      final f = VpnFile.parse(mikrotik);
      expect(f.kind, vpnKindOpenVpn);
      expect(unsafeOvpnDirectiveIn(mikrotik), isNull);
    });

    test('the refusal message is localized in every language', () {
      // texts.dart maps the code to profilesErrUnsafe; the key exists in all 8 ARB files
      for (final l in ['en', 'fa', 'ar', 'tr', 'de', 'ru', 'fr', 'zh']) {
        final raw = _arb(l);
        expect(raw.contains('"profilesErrUnsafe"'), isTrue, reason: l);
        expect(raw.contains('{directive}'), isTrue, reason: l);
      }
    });
  });

  group('the OpenVPN core is never shown on a guess', () {
    ServerRow ovpn() =>
        const ServerRow(id: 1, name: 'Office', protocol: 'openvpn', label: 'OpenVPN · UDP', hostHint: 'h');
    ServerRow vless() => const ServerRow(id: 2, name: 'x', protocol: 'vless', label: 'VLESS', hostHint: 'h');

    test('the flag is false in the shipped brand, and the engine name exists', () {
      expect(BrandConfig.openvpnEnabled, isFalse);
      expect(engineOpenVpn, 'openvpn3');
    });

    test('flag off: an OpenVPN file is a sing-box one, whatever the verified bit says', () async {
      final s = await memorySettings({'openvpn.verified': '1'});
      final c = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(s), openVpnFlagProvider.overrideWithValue(false)],
      );
      addTearDown(c.dispose);
      expect(c.read(openVpnCoreVisibleProvider), isFalse);
      expect(coreLabelFor(ovpn(), openvpnCore: c.read(openVpnCoreVisibleProvider)), 'sing-box');
    });

    test('flag on but nothing verified yet: still hidden', () async {
      final s = await memorySettings();
      final c = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(s), openVpnFlagProvider.overrideWithValue(true)],
      );
      addTearDown(c.dispose);
      expect(c.read(openVpnCoreVisibleProvider), isFalse);
      expect(coreLabelFor(ovpn(), openvpnCore: false), 'sing-box');
    });

    test('flag on AND a real tunnel verified: the OpenVPN core shows for OpenVPN files only', () async {
      final s = await memorySettings();
      final c = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(s), openVpnFlagProvider.overrideWithValue(true)],
      );
      addTearDown(c.dispose);
      await c.read(openVpnVerifiedProvider.notifier).markVerified();
      expect(c.read(openVpnCoreVisibleProvider), isTrue);
      expect(coreLabelFor(ovpn(), openvpnCore: true), 'OpenVPN');
      expect(coreLabelFor(vless(), openvpnCore: true), 'sing-box', reason: 'other protocols never change core');
      // saved: a restart remembers the verification
      final c2 = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(s), openVpnFlagProvider.overrideWithValue(true)],
      );
      addTearDown(c2.dispose);
      expect(c2.read(openVpnCoreVisibleProvider), isTrue);
    });

    test('nothing marks it verified by itself', () async {
      final s = await memorySettings();
      final c = ProviderContainer(overrides: [settingsRepositoryProvider.overrideWithValue(s)]);
      addTearDown(c.dispose);
      expect(c.read(openVpnVerifiedProvider), isFalse);
    });
  });
}

String _arb(String lang) => File('lib/l10n/app_$lang.arb').readAsStringSync();
