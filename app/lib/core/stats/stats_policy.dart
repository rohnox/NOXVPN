import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How often the core should report traffic (revision 4.1, step 11: CPU / battery).
///
/// The numbers are only for the Home screen and the Stats screen. So: 1 s while one of them is on
/// screen, 10 s while the app is open on another screen, and not at all while the app is in the
/// background (the foreground notification shows no numbers). The core keeps cumulative counters,
/// so the first report after a pause is complete and nothing is lost.
Duration? statsIntervalFor({required bool foreground, required bool trafficOnScreen}) {
  if (!foreground) return null;
  return trafficOnScreen ? const Duration(seconds: 1) : const Duration(seconds: 10);
}

/// True while the app is in the foreground (resumed). Set by the shell from the lifecycle.
class AppForeground extends Notifier<bool> {
  @override
  bool build() => true;

  void set(bool v) => state = v;
}

final appForegroundProvider = NotifierProvider<AppForeground, bool>(AppForeground.new);

/// How many screens other than Home show live traffic numbers right now (the Stats screen).
class TrafficDemand extends Notifier<int> {
  @override
  int build() => 0;

  void acquire() => state = state + 1;

  void release() {
    try {
      state = state > 0 ? state - 1 : 0;
    } on Object {
      // the app's scope is already gone (shutting down): nothing left to inform
    }
  }
}

final trafficDemandProvider = NotifierProvider<TrafficDemand, int>(TrafficDemand.new);
