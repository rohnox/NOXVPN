import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Carries the active [ThemeTokens] through the widget tree.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors(this.tokens);

  final ThemeTokens tokens;

  @override
  AppColors copyWith({ThemeTokens? tokens}) => AppColors(tokens ?? this.tokens);

  @override
  AppColors lerp(covariant AppColors? other, double t) => (other == null || t < .5) ? this : other;
}

extension AppColorsContext on BuildContext {
  /// Tokens of the active theme.
  ThemeTokens get tokens => Theme.of(this).extension<AppColors>()!.tokens;
}

/// Numbers in statistics use tabular figures so columns do not jump.
const tabular = [FontFeature.tabularFigures()];

ThemeData buildTheme(ThemeTokens t) {
  final scheme = ColorScheme.dark(
    primary: t.btn2,
    onPrimary: t.btx,
    secondary: t.a2,
    onSecondary: t.base,
    surface: t.base2,
    onSurface: ThemeTokens.text,
    error: ThemeTokens.err,
    onError: t.base,
    outline: t.line2,
    outlineVariant: t.line,
  );
  final base = ThemeData(useMaterial3: true, brightness: Brightness.dark, colorScheme: scheme, fontFamily: 'Vazirmatn');
  final text = base.textTheme.apply(bodyColor: ThemeTokens.text, displayColor: ThemeTokens.text);
  return base.copyWith(
    scaffoldBackgroundColor: t.base,
    canvasColor: t.base,
    dividerColor: t.line,
    extensions: [AppColors(t)],
    textTheme: text.copyWith(
      titleLarge: text.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 14, height: 1.6),
      bodySmall: text.bodySmall?.copyWith(fontSize: 12, height: 1.6, color: ThemeTokens.muted),
      labelLarge: text.labelLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: ThemeTokens.text,
      titleTextStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: ThemeTokens.text,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : const Color(0xFF94A3B8),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? t.btn1 : const Color(0xFF1A203A),
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? t.line2 : t.line,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: t.card,
      selectedColor: t.hi,
      disabledColor: t.card.withValues(alpha: .45),
      side: BorderSide(color: t.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
      labelStyle: const TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: ThemeTokens.text,
      ),
      secondaryLabelStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: t.a1,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: t.card,
      hintStyle: const TextStyle(color: ThemeTokens.muted, fontSize: 13.5),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: t.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: t.line2, width: 1.3),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: t.line),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.base2,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: t.line2),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.base2,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: t.line2),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: t.base2,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: t.line2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: t.base2,
      contentTextStyle: const TextStyle(fontFamily: 'Vazirmatn', color: ThemeTokens.text),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: t.line2),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
  );
}
