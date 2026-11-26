// Accessibility checks (TalkBack / large touch targets / readable text) on the main screens:
//  * every tappable thing is at least 48x48 dp (Android guideline)
//  * every tappable thing has a label a screen reader can say
// Text contrast is checked on the real theme colors in test/unit/theme_tokens_test.dart: Flutter's
// screenshot-based contrast check is fooled by the gradient page background (reports ~1.0 for text
// that is clearly readable).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';

import '../helpers.dart';

void main() {
  Future<void> open(WidgetTester tester, List<String> taps, {String lang = 'fa'}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: lang, SettingsRepository.kOnboarded: '1'}),
    );
    final repo = await tester.runAsync(() async {
      final r = await memoryRepo();
      await r.addManual(parseShareLink(sampleRealityLink));
      return r;
    });
    await tester.pumpWidget(testApp(s!, repo: repo!));
    await tester.pumpAndSettle();
    for (final t in taps) {
      // "tip:…" = an icon-only button, found by its tooltip
      final f = t.startsWith('tip:') ? find.byTooltip(t.substring(4)) : find.text(t);
      if (f.evaluate().isEmpty) {
        // further down a lazy list (not built yet): scroll until it shows
        await tester.dragUntilVisible(f, find.byType(Scrollable).hitTestable().first, const Offset(0, -200));
      }
      await tester.ensureVisible(f.last);
      await tester.pumpAndSettle();
      await tester.tap(f.last);
      await tester.pumpAndSettle();
    }
  }

  Future<void> check(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  }

  // the Settings tab: ten groups, the rarer rows are behind the Advanced switch
  const advanced = 'پیشرفته';
  final screens = <String, List<String>>{
    'home': [],
    'servers': ['سرورها'],
    'profiles': ['سرورها', 'فایل‌های WG/OVPN'],
    'shop': ['فروشگاه'],
    'stats': ['تنظیمات', 'داده و پشتیبان‌گیری', 'آمار'],
    'settings': ['تنظیمات'],
    'settings advanced': ['تنظیمات', advanced],
    'group account': ['تنظیمات', advanced, 'حساب و اشتراک'],
    'group connection': ['تنظیمات', advanced, 'اتصال'],
    'group routing': ['تنظیمات', advanced, 'مسیریابی و DNS'],
    'group cores': ['تنظیمات', advanced, 'هسته‌ها و پروتکل‌ها'],
    'group floating': ['تنظیمات', advanced, 'دکمه‌ی شناور'],
    'group appearance': ['تنظیمات', advanced, 'ظاهر و زبان'],
    'group notifications': ['تنظیمات', advanced, 'اعلان‌ها'],
    'group security': ['تنظیمات', advanced, 'امنیت و حریم خصوصی'],
    'group data': ['تنظیمات', advanced, 'داده و پشتیبان‌گیری'],
    'group support': ['تنظیمات', advanced, 'پشتیبانی و درباره'],
    'group connection (simple)': ['تنظیمات', 'اتصال'],
    'protocols': ['تنظیمات', advanced, 'هسته‌ها و پروتکل‌ها', 'تنظیمات پروتکل‌ها'],
    'share': ['تنظیمات', advanced, 'اتصال', 'اشتراک‌گذاری پراکسی'],
    'test urls': ['تنظیمات', advanced, 'اتصال', 'آدرس تست تأخیر واقعی'],
    'add sheet': ['سرورها', 'tip:افزودن اشتراک یا کانفیگ'],
    'manual config': ['سرورها', 'tip:افزودن اشتراک یا کانفیگ', 'ساخت دستی کانفیگ'],
  };
  for (final e in screens.entries) {
    testWidgets('accessibility: ${e.key} (fa)', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, e.value);
      await check(tester);
      handle.dispose();
    });
  }

  testWidgets('accessibility: home (en, left-to-right)', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, const [], lang: 'en');
    await check(tester);
    handle.dispose();
  });
}
