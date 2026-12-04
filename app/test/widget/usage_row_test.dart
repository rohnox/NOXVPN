import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/advanced/advanced_settings.dart';
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/theme/app_theme.dart';
import 'package:vpn_app/core/theme/tokens.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/features/home/usage_row.dart';
import 'package:vpn_app/l10n/gen/app_localizations.dart';

import '../fakes.dart';
import '../helpers.dart';

const _tr = 'trojan://pw@tr.example.com:443?security=tls#Netherlands-1';

Future<ServerRepository> _repo(List<Object> responses) async {
  final r = await memoryRepo(fetcher: FakeFetcher(responses));
  final id = await r.addSubscription('https://sub.example.com/sub/x');
  await r.refresh(id);
  return r;
}

class _GateFetcher implements SubscriptionFetcher {
  _GateFetcher(this.answer);

  final FetchedSubscription answer;
  bool hold = false;
  bool fail = false;
  Completer<void>? _gate;

  void release() => _gate?.complete();

  @override
  Future<FetchedSubscription> fetch(String url) async {
    if (hold) {
      _gate = Completer<void>();
      await _gate!.future;
    }
    if (fail) throw const SubscriptionFetchException('timeout');
    return answer;
  }
}

FetchedSubscription _sub(SubscriptionUsage u) =>
    FetchedSubscription(decoded: decodeSubscription(_tr), title: 'Panel', usage: u);

Widget _usageHost(SettingsRepository s, {required ServerRepository repo, required String lang}) => ProviderScope(
  overrides: [
    settingsRepositoryProvider.overrideWithValue(s),
    secretStoreProvider.overrideWithValue(MemorySecretStore()),
    serverRepositoryProvider.overrideWithValue(repo),
    tunnelPlatformProvider.overrideWithValue(FakeTunnelPlatform()),
    ipCheckerProvider.overrideWithValue(FakeIpChecker(const [])),
    powerSaveProvider.overrideWith(FixedPowerSave.new),
  ],
  child: MaterialApp(
    locale: Locale(lang),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildTheme(ThemeTokens.aurora),
    home: const Scaffold(
      body: Padding(padding: EdgeInsets.all(18), child: UsageRow()),
    ),
  ),
);

void main() {
  const gb = 1 << 30;
  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
  }

  for (final lang in ['fa', 'en']) {
    testWidgets('usage row ($lang): at the physical left, days and traffic, refresh button beside it', (tester) async {
      await phone(tester);
      final s = await tester.runAsync(
        () => memorySettings({SettingsRepository.kLocale: lang, SettingsRepository.kOnboarded: '1'}),
      );
      final usage = SubscriptionUsage(
        upload: 1 * gb,
        download: 3 * gb,
        total: 20 * gb,
        expire: DateTime.now().add(const Duration(days: 12, hours: 3)),
      );
      final repo = await tester.runAsync(() => _repo([_sub(usage)]));
      await tester.pumpWidget(_usageHost(s!, repo: repo!, lang: lang));
      await settle(tester);

      expect(find.byType(UsageRow), findsOneWidget);
      final pill = tester.getRect(find.descendant(of: find.byType(UsageRow), matching: find.byType(Container)).first);
      final refresh = tester.getRect(find.byTooltip(lang == 'fa' ? 'به‌روزرسانی اشتراک' : 'Update subscription'));
      final data = tester.getRect(find.text(lang == 'fa' ? '۱۶ گیگ' : '16 GB'));
      final days = tester.getRect(find.text(lang == 'fa' ? '۱۳ روز' : '13 d'));
      final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(pill.height, 37, reason: 'compact pill');
      expect(pill.left, lessThan(40), reason: 'physical left in every language');
      expect(refresh.left, lessThan(data.left), reason: 'refresh is on the wall side');
      expect(data.left, lessThan(days.left), reason: 'data, a thin divider, then days');
      expect(pill.right, lessThan(width * .75), reason: 'the pill does not stretch across the screen');
    });
  }

  testWidgets('both unlimited: one clean unlimited box', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    final usage = SubscriptionUsage(
      upload: 5,
      download: 5,
      total: 0,
      expire: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
    final repo = await tester.runAsync(() => _repo([_sub(usage)]));
    await tester.pumpWidget(_usageHost(s!, repo: repo!, lang: 'en'));
    await settle(tester);
    expect(find.text('∞'), findsOneWidget, reason: 'one infinity sign when both are unlimited');
  });

  testWidgets('refresh button: spins while updating, shows a tick, then goes back', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1'}),
    );
    final usage = SubscriptionUsage(
      upload: 1,
      download: 1,
      total: 10 * gb,
      expire: DateTime.now().add(const Duration(days: 30)),
    );
    final gate = _GateFetcher(_sub(usage));
    final repo = await tester.runAsync(() async {
      final r = await memoryRepo(fetcher: gate);
      final id = await r.addSubscription('https://sub.example.com/sub/x');
      await r.refresh(id);
      return r;
    });
    await tester.pumpWidget(_usageHost(s!, repo: repo!, lang: 'en'));
    await settle(tester);

    gate.hold = true;
    await tester.tap(find.byTooltip('Update subscription'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byTooltip('Updating\u2026'), findsOneWidget);
    expect(find.byType(RotationTransition), findsWidgets);

    gate.release();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byTooltip('Subscription updated'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byTooltip('Update subscription'), findsOneWidget);
  });
}
