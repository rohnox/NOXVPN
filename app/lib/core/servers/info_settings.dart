import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';

const _kShowInfo = 'servers.showInfo';

/// "Show info entries": the panel's information entries (user code, quota, expiry) are never
/// servers. Off (default): they appear only in the subscription details. On: they are also listed,
/// as read-only rows, at the top of that subscription's servers.
class ShowInfoEntries extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).get(_kShowInfo) == '1';

  Future<void> set(bool on) async {
    state = on;
    await ref.read(settingsRepositoryProvider).set(_kShowInfo, on ? '1' : '0');
  }
}

final showInfoEntriesProvider = NotifierProvider<ShowInfoEntries, bool>(ShowInfoEntries.new);
