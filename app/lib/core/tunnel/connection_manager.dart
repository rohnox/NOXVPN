import 'dart:async';

import '../servers/share_link.dart';
import 'openvpn_engine.dart';

/// All protocols supported natively by the unified connection pipeline.
const supportedVpnProtocols = <String>{
  'vless',
  'vmess',
  'trojan',
  'shadowsocks',
  'hysteria2',
  'tuic',
  'wireguard',
  'openvpn',
};

/// Logical engine resolved for a connection plan.
enum VpnEngineKind {
  /// Standard sing-box core (VLESS Reality/WS/gRPC, VMess, Trojan, SS, Hysteria2, TUIC, WireGuard).
  singBox,

  /// sing-box TUN/DNS/routing paired with local Xray-core SOCKS bridges (XHTTP, VLESS Encryption).
  xrayBridged,

  /// OpenVPN (.ovpn) executed via sing-box's built-in `openvpn-client` endpoint (all ABIs).
  openVpnSingBox,

  /// Optional native OpenVPN 3 C++ engine (only when enabled in brand.yaml and present in APK).
  openVpnNative,
}

/// Deterministic engine decision produced by [UnifiedConnectionManager.resolve].
class EngineDecision {
  const EngineDecision({
    required this.kind,
    required this.nativeEngine,
    required this.needsXrayBridge,
    this.fallbackReason,
  });

  final VpnEngineKind kind;

  /// Value passed to the Android TunnelService (`sing-box` or `openvpn3`).
  final String nativeEngine;

  /// True when at least one server requires the local Xray-core SOCKS bridge.
  final bool needsXrayBridge;

  /// Reason OpenVPN fell back to sing-box when OpenVPN 3 was considered, or null.
  final String? fallbackReason;

  String get label => switch (kind) {
    VpnEngineKind.singBox => 'sing-box',
    VpnEngineKind.xrayBridged => 'sing-box + Xray',
    VpnEngineKind.openVpnSingBox => 'sing-box (OpenVPN)',
    VpnEngineKind.openVpnNative => 'OpenVPN 3',
  };
}

/// Coordinates engine selection across sing-box, Xray bridge, and OpenVPN so engine transitions
/// are deterministic and never leave overlapping TUN interfaces behind.
abstract final class UnifiedConnectionManager {
  /// Selects the appropriate engine for [specs].
  static EngineDecision resolve(
    List<ServerSpec> specs, {
    required bool openVpnNativeFlag,
    required bool openVpnNativeAvailable,
  }) {
    final hasOpenVpn = specs.any((s) => s.protocol == 'openvpn');
    if (hasOpenVpn) {
      if (openVpnNativeFlag) {
        final why = whyNotOpenVpn3(specs, flag: openVpnNativeFlag, available: openVpnNativeAvailable);
        if (why == null) {
          return const EngineDecision(
            kind: VpnEngineKind.openVpnNative,
            nativeEngine: engineOpenVpn,
            needsXrayBridge: false,
          );
        }
        return EngineDecision(
          kind: VpnEngineKind.openVpnSingBox,
          nativeEngine: engineSingBox,
          needsXrayBridge: specs.any((s) => s.engine == engineXray),
          fallbackReason: why,
        );
      }
      return EngineDecision(
        kind: VpnEngineKind.openVpnSingBox,
        nativeEngine: engineSingBox,
        needsXrayBridge: specs.any((s) => s.engine == engineXray),
      );
    }

    final needsXray = specs.any((s) => s.engine == engineXray);
    return EngineDecision(
      kind: needsXray ? VpnEngineKind.xrayBridged : VpnEngineKind.singBox,
      nativeEngine: engineSingBox,
      needsXrayBridge: needsXray,
    );
  }

  /// True when switching from [activeEngine] to [targetEngine] requires a full native teardown.
  static bool requiresFullRestart({required String activeEngine, required String targetEngine}) =>
      activeEngine != targetEngine;

  /// True when [protocol] is supported by the unified connection pipeline.
  static bool isProtocolSupported(String protocol) => supportedVpnProtocols.contains(protocol.toLowerCase());
}

/// Lightweight foreground watchdog that detects silent mid-session tunnel drops and invokes
/// [onStalled] after [maxConsecutiveFailures] consecutive failed probes.
class ConnectionWatchdog {
  ConnectionWatchdog({
    this.interval = const Duration(seconds: 45),
    this.maxConsecutiveFailures = 2,
    required Future<bool> Function() probe,
    required Future<void> Function() onStalled,
    bool Function()? shouldCheck,
  }) : _probe = probe,
       _onStalled = onStalled,
       _shouldCheck = shouldCheck;

  final Duration interval;
  final int maxConsecutiveFailures;
  final Future<bool> Function() _probe;
  final Future<void> Function() _onStalled;
  final bool Function()? _shouldCheck;

  Timer? _timer;
  bool _running = false;
  int _consecutiveFailures = 0;

  bool get active => _timer != null;
  int get consecutiveFailures => _consecutiveFailures;

  void start() {
    stop();
    _consecutiveFailures = 0;
    _timer = Timer.periodic(interval, (_) => unawaited(tick()));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _consecutiveFailures = 0;
  }

  /// Executes one health probe tick (also callable directly in unit tests).
  Future<void> tick() async {
    if (_running) return;
    if (_shouldCheck != null && !_shouldCheck()) return;
    _running = true;
    try {
      final ok = await _probe();
      if (ok) {
        _consecutiveFailures = 0;
        return;
      }
      _consecutiveFailures++;
      if (_consecutiveFailures >= maxConsecutiveFailures) {
        _consecutiveFailures = 0;
        await _onStalled();
      }
    } on Object {
      // Watchdog errors must never crash the active tunnel state machine.
    } finally {
      _running = false;
    }
  }
}
