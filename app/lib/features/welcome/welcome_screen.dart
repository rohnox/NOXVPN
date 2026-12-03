import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand/brand_config.g.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/widgets.dart';
import '../config/add_config_screen.dart';
import '../servers/servers_screen.dart';
import '../shell/shell.dart';

/// First launch (design board 00): buy a subscription, use your own config, or OpenVPN login.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final tagline = BrandConfig.taglineByLang[lang] ?? BrandConfig.taglineByLang['en'] ?? '';

    return Scaffold(
      body: ThemedBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => ref.read(onboardedProvider.notifier).complete(),
                  child: Text(l.welcomeSkip, style: TextStyle(color: t.tx)),
                ),
              ),
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  padding: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [t.a3.withValues(alpha: .72), t.a2.withValues(alpha: .62)],
                    ),
                    boxShadow: [
                      BoxShadow(color: t.glow.withValues(alpha: .35), blurRadius: 28, offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: t.base2,
                    ),
                    child: Center(child: Image.asset(BrandConfig.logoAsset, width: 62, height: 62)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                BrandConfig.shortName,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: .5),
              ),
              Text(tagline, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 22),
              Text(
                l.welcomeTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              if (ref.watch(shopEnabledProvider)) ...[
                _Choice(
                  highlighted: true,
                  icon: Icons.shopping_cart_outlined,
                  iconBg: t.hi,
                  iconFg: t.a1,
                  title: l.welcomeBuyTitle,
                  body: l.welcomeBuyBody,
                  tags: [
                    if (BrandConfig.storePayments.contains('usdt')) AppBadge(l.welcomeBuyTagUsdt, tone: BadgeTone.ok),
                    if (BrandConfig.storePayments.contains('card')) AppBadge(l.welcomeBuyTagCard),
                  ],
                  onTap: () async {
                    ref.read(shellTabProvider.notifier).go(shopTab);
                    await ref.read(onboardedProvider.notifier).complete();
                  },
                ),
                const SizedBox(height: 12),
              ],
              _Choice(
                icon: Icons.link_rounded,
                iconBg: const Color(0x24A4EBCA),
                iconFg: const Color(0xFFA4EBCA),
                title: l.welcomeOwnTitle,
                body: l.welcomeOwnBody,
                onTap: () async {
                  await ref.read(onboardedProvider.notifier).complete();
                  if (context.mounted) {
                    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AddConfigScreen()));
                  }
                },
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                // OpenVPN / WireGuard file: the files group of the servers tab
                onTap: () async {
                  ref.read(serversViewProvider.notifier).show(const ProfilesGroup());
                  ref.read(shellTabProvider.notifier).go(serversTab);
                  await ref.read(onboardedProvider.notifier).complete();
                },
                child: Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, color: t.tx),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l.welcomeOpenVpn,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(l.welcomeFooter, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.body,
    required this.onTap,
    this.tags = const [],
    this.highlighted = false,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String body;
  final List<Widget> tags;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      highlighted: highlighted,
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(15)),
            child: Icon(icon, color: iconFg),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                Text(body, style: Theme.of(context).textTheme.bodySmall),
                if (tags.isNotEmpty) ...[const SizedBox(height: 8), Wrap(spacing: 6, runSpacing: 6, children: tags)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
