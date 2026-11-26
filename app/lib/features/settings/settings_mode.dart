import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/providers.dart';

const settingsModeKey = 'settings.mode';

/// Simple (the everyday rows) or Advanced (every row, each with an "Advanced" tag). Search always
/// looks at all rows. Stored under the old key: before 0.17.0-31 the values were `simple` / `full`,
/// and `full` still means Advanced.
class SettingsModeController extends Notifier<bool> {
  @override
  bool build() => isAdvancedValue(ref.read(settingsRepositoryProvider).get(settingsModeKey));

  Future<void> setAdvanced(bool advanced) async {
    await ref.read(settingsRepositoryProvider).set(settingsModeKey, advanced ? 'advanced' : 'simple');
    state = advanced;
  }
}

bool isAdvancedValue(String? stored) => stored == 'advanced' || stored == 'full';

/// True while Settings shows the Advanced rows too.
final settingsAdvancedProvider = NotifierProvider<SettingsModeController, bool>(SettingsModeController.new);
