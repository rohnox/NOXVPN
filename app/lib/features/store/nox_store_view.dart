import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format/formatters.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../services/nox_api.dart';
import '../../ui/widgets.dart';
import '../shop/shop_webview.dart';

/// Integrated NOX customer account + secure Mini-Store WebView backed by the Go API (`/api/v1/*`).
class NoxStoreView extends ConsumerStatefulWidget {
  const NoxStoreView({super.key});

  @override
  ConsumerState<NoxStoreView> createState() => _NoxStoreViewState();
}

class _NoxStoreViewState extends ConsumerState<NoxStoreView> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  int _webNonce = 0;

  @override
  void initState() {
    super.initState();
    unawaited(Future.microtask(() => ref.read(noxSessionProvider.notifier).restore()));
  }

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    final id = _identifier.text.trim();
    final pw = _password.text;
    if (id.isEmpty || pw.isEmpty) return;
    final ok = await ref.read(noxSessionProvider.notifier).login(identifier: id, password: pw);
    if (ok && mounted) {
      _password.clear();
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('حساب NOX متصل و اشتراک‌ها همگام‌سازی شدند')));
    }
  }

  Future<void> _syncNow() async {
    final count = await ref.read(noxSessionProvider.notifier).syncSubscriptions();
    if (!mounted) return;
    setState(() => _webNonce++);
    final msg = count > 0 ? '$count اشتراک فعال با کلاینت همگام‌سازی شد' : 'لیست اشتراک‌ها بروزرسانی شد';
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final session = ref.watch(noxSessionProvider);
    final api = ref.watch(noxApiProvider);
    final baseUrl = ref.watch(noxApiBaseUrlProvider);

    if (!session.initialized) {
      return ListView(
        padding: EdgeInsets.fromLTRB(18, 8, 18, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          TopBar(title: l.navShop, showBack: false),
          const Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    if (!session.authenticated) {
      final fa = context.lang == 'fa';
      final siteUri = Uri.tryParse(baseUrl);
      final siteHost = siteUri?.host.isNotEmpty == true ? siteUri!.host : baseUrl;

      return ColoredBox(
        color: const Color(0xFF060A12),
        child: ListView(
          padding: EdgeInsets.fromLTRB(18, 8, 18, 24 + MediaQuery.paddingOf(context).bottom),
          children: [
            TopBar(title: l.navShop, showBack: false),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xBA0B111E),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0x24818CF8)),
                boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 24, offset: Offset(0, 8))],
              ),
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]),
                          border: Border.all(color: const Color(0x73818CF8)),
                        ),
                        child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.shopLogin, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                            Text(
                              siteHost,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: Color(0xFFA5B4FC)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (session.error != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: ThemeTokens.err.withValues(alpha: .14),
                        border: Border.all(color: ThemeTokens.err.withValues(alpha: .4)),
                      ),
                      child: Text(session.error!, style: const TextStyle(color: ThemeTokens.err, fontSize: 12.5)),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _identifier,
                    textDirection: TextDirection.ltr,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: fa ? 'ایمیل یا نام کاربری' : 'Email or username',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _password,
                    textDirection: TextDirection.ltr,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => unawaited(_submitLogin()),
                    decoration: InputDecoration(
                      labelText: fa ? 'رمز عبور' : 'Password',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      suffixIcon: IconButton(
                        tooltip: _obscure ? (fa ? 'نمایش رمز' : 'Show password') : (fa ? 'مخفی کردن رمز' : 'Hide password'),
                        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    icon: Icons.login_rounded,
                    label: session.busy ? '...' : l.shopLogin,
                    onPressed: session.busy ? null : () => unawaited(_submitLogin()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Dedicated card to open the full website directly in the browser
            Material(
              key: const Key('shop-open-website-card'),
              type: MaterialType.transparency,
              child: Ink(
                decoration: BoxDecoration(
                  color: const Color(0xBA0B111E),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0x3310B981)),
                  boxShadow: const [BoxShadow(color: Color(0x8C000000), blurRadius: 20, offset: Offset(0, 6))],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: siteUri == null
                      ? null
                      : () => unawaited(launchUrl(siteUri, mode: LaunchMode.externalApplication)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            color: const Color(0x1F10B981),
                            border: Border.all(color: const Color(0x4D34D399)),
                          ),
                          child: const Icon(Icons.language_rounded, color: Color(0xFF34D399), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fa ? 'ورود به وب‌سایت NOX' : 'Open NOX Website',
                                style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                fa ? 'خرید، تمدید یا ثبت‌نام مستقیم در $siteHost' : 'Sign up, buy or manage on $siteHost',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            color: const Color(0x1F10B981),
                            border: Border.all(color: const Color(0x4034D399)),
                          ),
                          child: const Icon(Icons.open_in_new_rounded, color: Color(0xFF6EE7B7), size: 17),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final user = session.user!;
    final storeUri = api.miniStoreUri(miniStoreToken: user.miniStoreToken);
    final webBuilder = ref.watch(shopWebBuilderProvider);
    final digits = ref.watch(digitsProvider);
    final lang = context.lang;
    final walletText = localizeDigits('${user.walletBalance}', lang, digits);
    final walletStyle = TextStyle(color: t.tx, fontSize: 12, fontWeight: FontWeight.w700);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: AppCard(
            highlighted: true,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [t.a2.withValues(alpha: .24), t.hi.withValues(alpha: .46)],
                    ),
                    border: Border.all(color: t.line2),
                  ),
                  child: Icon(Icons.person_rounded, color: t.a1, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName.isNotEmpty ? user.displayName : user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text('$walletText T', style: walletStyle),
                    ],
                  ),
                ),
                IconBox(
                  icon: Icons.sync_rounded,
                  tooltip: l.subsUpdateNow,
                  onTap: session.busy ? null : () => unawaited(_syncNow()),
                ),
                const SizedBox(width: 8),
                IconBox(
                  icon: Icons.logout_rounded,
                  tooltip: l.shopLogout,
                  onTap: session.busy ? null : () => unawaited(ref.read(noxSessionProvider.notifier).logout()),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: storeUri == null
              ? const Center(child: Text('آدرس فروشگاه تنظیم نشده است'))
              : Padding(
                  padding: EdgeInsets.fromLTRB(12, 0, 12, MediaQuery.paddingOf(context).bottom + 6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: KeyedSubtree(
                      key: ValueKey('nox-webview-$_webNonce-$storeUri'),
                      child: webBuilder(
                        context,
                        storeUri,
                        (uri) => NoxApi.isAllowedStoreUri(uri, baseUrl),
                        (uri) => unawaited(openExternalLink(uri)),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
