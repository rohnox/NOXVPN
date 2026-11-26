import 'package:material_ui/material_ui.dart';

/// One selectable app language.
class AppLanguage {
  const AppLanguage(this.code, this.nativeName, {this.rtl = false, this.translated = false});

  final String code;

  /// Shown in the picker in its own script (spec §17).
  final String nativeName;
  final bool rtl;

  /// false = the ARB file exists but is not translated yet; the UI falls back
  /// to English and the picker shows "translation pending".
  final bool translated;

  Locale get locale => Locale(code);
}

const appLanguages = <AppLanguage>[
  AppLanguage('fa', 'فارسی', rtl: true, translated: true),
  AppLanguage('en', 'English', translated: true),
  AppLanguage('ar', 'العربية', rtl: true, translated: true),
  AppLanguage('tr', 'Türkçe', translated: true),
  AppLanguage('de', 'Deutsch', translated: true),
  AppLanguage('ru', 'Русский', translated: true),
  AppLanguage('fr', 'Français', translated: true),
  AppLanguage('zh', '中文', translated: true),
];

/// Languages the architecture already allows but that are not offered yet (spec §17).
const plannedLanguages = <String>['ckb', 'az', 'ur', 'es', 'id', 'hi'];

AppLanguage? languageByCode(String? code) {
  for (final l in appLanguages) {
    if (l.code == code) return l;
  }
  return null;
}
