import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../protocols/protocols_controller.dart';
import '../routing/net_controller.dart';
import '../servers/openvpn_core.dart';
import '../servers/servers_controller.dart';
import '../tunnel/tunnel_controller.dart';
import '../tunnel/tunnel_state.dart';
import 'probe_controller.dart';
import 'probe_settings.dart' show PingMode;

/// One real delay measurement through the tunnel (replaced in tests).
final delayProbeProvider = Provider<Future<int?> Function(String url)>((ref) => measureDelay);

/// Shared interactive ping state synced across the Home config hero card, the docked connect
/// control's ping tile, and the floating button's ping pill.
class ActivePingState {
  const ActivePingState({this.ms, this.busy = false, this.failed = false, this.serverId});

  final int? ms;
  final bool busy;
  final bool failed;
  final int? serverId;

  int? get validMs => (ms != null && ms! > 0) ? ms : null;
}

class ActivePingNotifier extends Notifier<ActivePingState> {
  int _seq = 0;

  @override
  ActivePingState build() {
    ref
      ..listen<TunnelState>(tunnelProvider.select((s) => s.state), (was, now) {
        if (was != now) reset();
      })
      ..listen<int?>(serversProvider.select((s) => s.selectedId ?? s.liveAutoId), (was, now) {
        if (was != now) reset();
      })
      ..listen<bool>(serversProvider.select((s) => s.testing), (was, now) {
        if (was == true && now == false) reset();
      });
    return const ActivePingState();
  }

  void reset() {
    _seq++;
    if (state.ms != null || state.busy || state.failed || state.serverId != null) {
      state = const ActivePingState();
    }
  }

  /// Syncs a latency measured elsewhere (e.g. the floating button's PingPill) into the config box
  /// and persists it to the active server row when valid.
  void recordExternal(int? ms) {
    final valid = (ms != null && ms > 0) ? ms : null;
    int? activeId;
    try {
      final s = ref.read(serversProvider);
      activeId = (s.selected ?? s.liveAuto ?? s.groupServers.firstOrNull)?.id;
    } on Object {
      activeId = null;
    }
    state = ActivePingState(ms: valid, failed: valid == null, serverId: activeId);
    if (valid != null && activeId != null) {
      try {
        unawaited(ref.read(serversProvider.notifier).recordSinglePing(activeId, delayMs: valid));
      } on Object {
        // ignore if server repository is not mounted
      }
    }
  }

  /// Measures the active server's latency (through the live tunnel when connected, or via the
  /// configured PingMode when disconnected), updates the shared UI immediately, and saves the
  /// measured delay back to the server row so the config hero box and server list stay in sync.
  Future<int?> measure() async {
    if (state.busy) return state.validMs;
    final token = ++_seq;
    final status = ref.read(tunnelProvider);
    final probe = ref.read(probeSettingsProvider);
    final s = ref.read(serversProvider);
    final target = s.selected ?? s.liveAuto ?? s.bestTested ?? s.groupServers.firstOrNull;
    final targetId = target?.id;

    state = ActivePingState(ms: state.ms, busy: true, serverId: targetId);

    int? ms;
    int? tcpToSave;
    int? delayToSave;
    var clearDelay = false;

    if (status.state == TunnelState.connected) {
      try {
        final measured = await ref.read(delayProbeProvider)(probe.delayUrl);
        ms = (measured != null && measured > 0) ? measured : null;
        delayToSave = ms;
      } on Object {
        ms = null;
      }
    } else if (target != null) {
      try {
        final repo = ref.read(serverRepositoryProvider);
        final spec = await repo.spec(target.id);
        final tester = ref.read(serverTesterProvider);
        final anti = ref.read(netSettingsProvider).anti;
        final protocols = ref.read(protocolSettingsProvider);
        final skipOpenVpn = ref.read(openVpnFlagProvider);

        if (probe.pingMode == PingMode.tcp) {
          final t = await tester.tcpPing(spec);
          tcpToSave = t ?? -1;
          clearDelay = true;
          ms = (t != null && t > 0) ? t : null;
        } else if (probe.pingMode == PingMode.both) {
          final t = await tester.tcpPing(spec);
          tcpToSave = t;
          final d = await tester.realDelayOne(
            spec,
            anti: anti,
            protocols: protocols,
            delayUrl: probe.delayUrl,
            skipOpenVpn: skipOpenVpn,
          );
          delayToSave = d;
          ms = d > 0 ? d : ((t != null && t > 0) ? t : null);
        } else {
          final d = await tester.realDelayOne(
            spec,
            anti: anti,
            protocols: protocols,
            delayUrl: probe.delayUrl,
            skipOpenVpn: skipOpenVpn,
          );
          delayToSave = d;
          ms = d > 0 ? d : null;
        }
      } on Object {
        ms = null;
      }
    }

    if (token != _seq) return ms;
    state = ActivePingState(ms: ms, failed: ms == null, serverId: targetId);

    if (targetId != null && (tcpToSave != null || delayToSave != null)) {
      unawaited(
        ref
            .read(serversProvider.notifier)
            .recordSinglePing(targetId, tcpMs: tcpToSave, delayMs: delayToSave, clearDelay: clearDelay),
      );
    }
    return ms;
  }
}

final activePingProvider = NotifierProvider<ActivePingNotifier, ActivePingState>(ActivePingNotifier.new);

/// The home screen's live ping line: a real request to the delay URL every [every] while the
/// tunnel is up and checked AND the home screen is on screen with the app open. Null entries are
/// requests that got no answer. Cleared when the tunnel stops.
class LivePing extends Notifier<List<int?>> {
  static const every = Duration(seconds: 10);
  static const keep = 30;

  Timer? _timer;
  bool _active = false;

  @override
  List<int?> build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(tunnelProvider, (_, _) => _update());
    return const [];
  }

  /// Called by the home screen: visible + app in the foreground.
  void setActive(bool active) {
    if (active == _active) return;
    _active = active;
    _update();
  }

  bool get _tunnelUp {
    final t = ref.read(tunnelProvider);
    return t.state == TunnelState.connected && t.verified;
  }

  void _update() {
    if (ref.read(tunnelProvider).state != TunnelState.connected) {
      resetPingClient();
      if (state.isNotEmpty) state = const [];
    }
    final run = _active && _tunnelUp;
    if (run && _timer == null) {
      unawaited(_sample());
      _timer = Timer.periodic(every, (_) => unawaited(_sample()));
    } else if (!run) {
      _timer?.cancel();
      _timer = null;
    }
  }

  Future<void> _sample() async {
    final ms = await ref.read(delayProbeProvider)(ref.read(probeSettingsProvider).delayUrl);
    if (!_tunnelUp) return;
    final next = [...state, ms];
    state = next.length > keep ? next.sublist(next.length - keep) : next;
  }
}

final livePingProvider = NotifierProvider<LivePing, List<int?>>(LivePing.new);
