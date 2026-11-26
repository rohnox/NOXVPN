import '../../l10n/gen/app_localizations.dart';

String themeName(AppLocalizations l, String id) => switch (id) {
  'softPurple' => l.themeSoftPurple,
  'iceBlue' => l.themeIceBlue,
  'aurora' => l.themeAurora,
  'minimalBlue' => l.themeMinimalBlue,
  'minimalYellow' => l.themeMinimalYellow,
  'minimalPink' => l.themeMinimalPink,
  'oled' => l.themeOled,
  _ => id,
};
