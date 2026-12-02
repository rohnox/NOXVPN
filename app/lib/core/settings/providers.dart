import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../brand/brand_config.g.dart';
import '../format/formatters.dart';
import '../l10n/languages.dart';
import '../security/secret_store.dart';
import '../shop/shop_config.dart' show shopDevOpen;
import '../theme/tokens.dart';
import 'settings_repository.dart';

/// Current time (overridden in deterministic tests).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Feature flag controlling in-app shop visibility (brand.yaml `shop_enabled`).
final shopEnabledProvider = Provider<bool>((ref) => BrandConfig.shopEnabled || shopDevOpen);

/// Overridden in main() (and in tests) with the opened repository.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) => throw UnimplementedError('override in main'));

/// Overridden in main() (and in tests).
final secretStoreProvider = Provider<SecretStore>((ref) => KeystoreSecretStore());

/// Active theme id. Only themes enabled in brand.yaml can be selected.
class ThemeController extends Notifier<String> {
  @override
  String build() {
    final saved = ref.read(settingsRepositoryProvider).get(SettingsRepository.kTheme);
    return (saved != null && BrandConfig.themes.contains(saved)) ? saved : BrandConfig.defaultTheme;
  }

  Future<void> select(String id) async {
    if (!BrandConfig.themes.contains(id)) return;
    state = id;
    await ref.read(settingsRepositoryProvider).set(SettingsRepository.kTheme, id);
  }
}

final themeIdProvider = NotifierProvider<ThemeController, String>(ThemeController.new);
final themeTokensProvider = Provider<ThemeTokens>((ref) => ThemeTokens.byId(ref.watch(themeIdProvider)));

/// Selected language code, or null for the system default.
class LocaleController extends Notifier<String?> {
  @override
  String? build() {
    final saved = ref.read(settingsRepositoryProvider).get(SettingsRepository.kLocale);
    if (saved == null) return languageByCode(BrandConfig.defaultLanguage)?.code;
    return languageByCode(saved)?.code;
  }

  Future<void> select(String? code) async {
    state = languageByCode(code)?.code;
    await ref.read(settingsRepositoryProvider).set(SettingsRepository.kLocale, state ?? '');
  }
}

final localeCodeProvider = NotifierProvider<LocaleController, String?>(LocaleController.new);

/// Locale passed to MaterialApp (null = follow the system).
final appLocaleProvider = Provider<Locale?>((ref) {
  final c = ref.watch(localeCodeProvider);
  return c == null ? null : Locale(c);
});

class DigitsController extends Notifier<DigitStyle> {
  @override
  DigitStyle build() => ref.read(settingsRepositoryProvider).get(SettingsRepository.kDigits) == 'latin'
      ? DigitStyle.latin
      : DigitStyle.local;

  Future<void> select(DigitStyle v) async {
    state = v;
    await ref.read(settingsRepositoryProvider).set(SettingsRepository.kDigits, v.name);
  }
}

final digitsProvider = NotifierProvider<DigitsController, DigitStyle>(DigitsController.new);

class CalendarController extends Notifier<CalendarKind> {
  @override
  CalendarKind build() => ref.read(settingsRepositoryProvider).get(SettingsRepository.kCalendar) == 'gregorian'
      ? CalendarKind.gregorian
      : CalendarKind.jalali;

  Future<void> select(CalendarKind v) async {
    state = v;
    await ref.read(settingsRepositoryProvider).set(SettingsRepository.kCalendar, v.name);
  }
}

final calendarProvider = NotifierProvider<CalendarController, CalendarKind>(CalendarController.new);

class OnboardedController extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).get(SettingsRepository.kOnboarded) == '1';

  Future<void> complete() async {
    state = true;
    await ref.read(settingsRepositoryProvider).set(SettingsRepository.kOnboarded, '1');
  }
}

final onboardedProvider = NotifierProvider<OnboardedController, bool>(OnboardedController.new);
