import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/providers.dart';

const settingsModeKey = 'settings.mode';

/// Settings always expose every option in one clean, organized layout (no Simple / Advanced split).
/// Kept for compatibility with stored preferences from earlier versions.
class SettingsModeController extends Notifier<bool> {
  @override
  bool build() => true;

  Future<void> setAdvanced(bool advanced) async {
    await ref.read(settingsRepositoryProvider).set(settingsModeKey, 'advanced');
    state = true;
  }
}

bool isAdvancedValue(String? stored) => true;

/// Always true: every setting is directly accessible without toggling a separate mode.
final settingsAdvancedProvider = NotifierProvider<SettingsModeController, bool>(SettingsModeController.new);
