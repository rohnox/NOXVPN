import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../tunnel/tunnel_controller.dart';
import '../tunnel/tunnel_state.dart';
import 'probe_controller.dart';

/// One real delay measurement through the tunnel (replaced in tests).
final delayProbeProvider = Provider<Future<int?> Function(String url)>((ref) => measureDelay);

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
