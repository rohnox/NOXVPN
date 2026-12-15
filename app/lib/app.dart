import 'dart:io' show Platform;

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/brand/brand_config.g.dart';
import 'core/l10n/languages.dart';
import 'core/settings/providers.dart';
import 'core/theme/app_theme.dart';
import 'features/desktop/windows_shell.dart';
import 'features/settings/security_screen.dart';
import 'features/shell/shell.dart';
import 'features/welcome/welcome_screen.dart';
import 'l10n/gen/app_localizations.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = ref.watch(themeTokensProvider);
    final locale = ref.watch(appLocaleProvider);
    final onboarded = ref.watch(onboardedProvider);
    return MaterialApp(
      title: BrandConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(tokens),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // Flutter 3.47+ moved Material/Cupertino into their own packages, so their
      // localization delegates come from there (the gen-l10n list still points
      // at the old, deprecated flutter_localizations ones).
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      localeListResolutionCallback: resolveLocale,
      home: AppLockGate(
        child: (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS))
            ? const WindowsShell()
            : (onboarded ? const Shell() : const WelcomeScreen()),
      ),
    );
  }
}

/// System language → app language; anything we do not ship falls back to the brand default (or English).
Locale resolveLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final p in preferred ?? const <Locale>[]) {
    for (final s in supported) {
      if (s.languageCode == p.languageCode) return s;
    }
  }
  return languageByCode(BrandConfig.defaultLanguage)?.locale ?? const Locale('en');
}
