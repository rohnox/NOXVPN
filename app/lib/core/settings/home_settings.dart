import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

const _kShowIp = 'home.showIp';

/// Whether Home's config box shows the exit IP (default on). The IP is tap-to-copy.
class ShowExitIp extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).get(_kShowIp) != '0';

  Future<void> set({required bool on}) async {
    state = on;
    await ref.read(settingsRepositoryProvider).set(_kShowIp, on ? '1' : '0');
  }
}

final showExitIpProvider = NotifierProvider<ShowExitIp, bool>(ShowExitIp.new);
