import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/tunnel/connection_manager.dart';

import '../helpers.dart';
import 'vpn_file_test.dart' show mikrotik;

void main() {
  group('UnifiedConnectionManager', () {
    test('supports all required VPN protocols', () {
      for (final p in const ['vless', 'vmess', 'trojan', 'shadowsocks', 'hysteria2', 'tuic', 'wireguard', 'openvpn']) {
        expect(UnifiedConnectionManager.isProtocolSupported(p), isTrue, reason: p);
      }
      expect(UnifiedConnectionManager.isProtocolSupported('unknown'), isFalse);
    });

    test('resolves sing-box for standard VLESS / Trojan / Hysteria2 / TUIC plans', () {
      final vless = parseShareLink(sampleRealityLink);
      final decision = UnifiedConnectionManager.resolve(
        [vless],
        openVpnNativeFlag: false,
        openVpnNativeAvailable: false,
      );
      expect(decision.kind, VpnEngineKind.singBox);
      expect(decision.nativeEngine, engineSingBox);
      expect(decision.needsXrayBridge, isFalse);
    });

    test('resolves sing-box OpenVPN engine when openvpn_enabled is false (default universal APK)', () {
      final ovpn = VpnFile.parse(mikrotik, fileName: 'eu.ovpn').copyWith(username: 'u', password: 'p').toSpec();
      final decision = UnifiedConnectionManager.resolve(
        [ovpn],
        openVpnNativeFlag: false,
        openVpnNativeAvailable: false,
      );
      expect(decision.kind, VpnEngineKind.openVpnSingBox);
      expect(decision.nativeEngine, engineSingBox);
      expect(decision.fallbackReason, isNull);
    });

    test('resolves OpenVPN 3 native engine only when flag and native library are both active', () {
      final ovpn = VpnFile.parse(mikrotik, fileName: 'eu.ovpn').copyWith(username: 'u', password: 'p').toSpec();
      final native = UnifiedConnectionManager.resolve(
        [ovpn],
        openVpnNativeFlag: true,
        openVpnNativeAvailable: true,
      );
      expect(native.kind, VpnEngineKind.openVpnNative);
      expect(native.nativeEngine, engineOpenVpn);

      final fallback = UnifiedConnectionManager.resolve(
        [ovpn],
        openVpnNativeFlag: true,
        openVpnNativeAvailable: false,
      );
      expect(fallback.kind, VpnEngineKind.openVpnSingBox);
      expect(fallback.nativeEngine, engineSingBox);
      expect(fallback.fallbackReason, 'engine_missing');
    });

    test('detects engine switches that require full native teardown', () {
      expect(
        UnifiedConnectionManager.requiresFullRestart(activeEngine: engineSingBox, targetEngine: engineOpenVpn),
        isTrue,
      );
      expect(
        UnifiedConnectionManager.requiresFullRestart(activeEngine: engineSingBox, targetEngine: engineSingBox),
        isFalse,
      );
    });
  });

  group('ConnectionWatchdog', () {
    test('fires onStalled only after consecutive failed probes and resets on success', () async {
      final answers = <bool>[false, true, false, false];
      var i = 0;
      var stalled = 0;
      final watchdog = ConnectionWatchdog(
        maxConsecutiveFailures: 2,
        probe: () async => answers[i++],
        onStalled: () async => stalled++,
      );

      await watchdog.tick();
      expect(watchdog.consecutiveFailures, 1);
      expect(stalled, 0);

      await watchdog.tick();
      expect(watchdog.consecutiveFailures, 0);
      expect(stalled, 0);

      await watchdog.tick();
      expect(watchdog.consecutiveFailures, 1);
      expect(stalled, 0);

      await watchdog.tick();
      expect(watchdog.consecutiveFailures, 0);
      expect(stalled, 1);
    });

    test('skips probe when shouldCheck returns false', () async {
      var probed = 0;
      final watchdog = ConnectionWatchdog(
        shouldCheck: () => false,
        probe: () async {
          probed++;
          return false;
        },
        onStalled: () async {},
      );
      await watchdog.tick();
      expect(probed, 0);
    });
  });
}
