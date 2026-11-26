import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/advanced/advanced_settings.dart';
import '../../core/shop/shop_state.dart' show shopApiProvider;
import '../../core/store/store_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import '../config/add_sheet.dart';
import '../shop/shop_root.dart';
import 'orders_screen.dart';
import 'store_screen.dart';

/// Bottom tab "Shop".
///
/// While the shop is CLOSED (brand.yaml `shop_enabled: false`, the default) the tab is a calm
/// "Under development" page: a calm ring motif, a title, one line, and the way to add your own
/// config. Nothing here talks to a shop server, and no order or receipt screen can be reached.
/// When the flag is on, the real shop opens - or, while the shop server is not set up yet, an
/// honest "coming soon" card (no products, prices, accounts or wallets are invented).
class ShopTab extends ConsumerWidget {
  const ShopTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final open = ref.watch(shopEnabledProvider);
    void push(Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

    if (!open) return const ShopClosedPage();

    // The account shop (mini-app of the website) when its API is set up; otherwise the older signed-server shop, or the
    // honest "coming soon" card below.
    if (ref.watch(shopApiProvider).configured) return const ShopRoot();

    final live = ref.watch(storeApiProvider).configured;
    return ListView(
      padding: EdgeInsets.fromLTRB(18, 8, 18, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        TopBar(title: l.navShop, showBack: false),
        const SizedBox(height: 8),
        AppCard(
          highlighted: true,
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
          child: Column(
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [t.a1, t.a2.withValues(alpha: .7), t.a2.withValues(alpha: 0)]),
                ),
                child: Icon(Icons.storefront_rounded, size: 34, color: t.btx),
              ),
              const SizedBox(height: 14),
              Text(
                live ? l.shopReadyTitle : l.shopSoonTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                live ? l.shopReadyBody : l.shopSoonBody,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              if (live) ...[
                PrimaryButton(label: l.storeTitle, onPressed: () => StoreScreen.open(context)),
                const SizedBox(height: 10),
                GhostButton(label: l.storeMyOrders, onPressed: () => push(const OrdersScreen())),
              ] else
                GhostButton(icon: Icons.add, label: l.shopAddOwn, onPressed: () => showAddSheet(context, ref)),
            ],
          ),
        ),
        if (!live) ...[
          const SizedBox(height: 14),
          SectionLabel(l.shopComing),
          ListGroup(
            children: [
              ListRow(leading: Icons.login_rounded, title: l.shopComingLogin, subtitle: l.shopComingLoginBody),
              ListRow(leading: Icons.autorenew_rounded, title: l.shopComingManage, subtitle: l.shopComingManageBody),
              ListRow(leading: Icons.shopping_bag_outlined, title: l.shopComingBuy, subtitle: l.shopComingBuyBody),
            ],
          ),
        ],
      ],
    );
  }
}

/// "Under development": a ring of ticks with a lit band that turns slowly when decorative motion is on and\n/// stands still otherwise.
class ShopClosedPage extends ConsumerStatefulWidget {
  const ShopClosedPage({super.key, this.message = ''});

  /// A text from the server's kill switch (shown instead of the default line when not empty).
  final String message;

  @override
  ConsumerState<ShopClosedPage> createState() => _ShopClosedState();
}

class _ShopClosedState extends ConsumerState<ShopClosedPage> with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(seconds: 9));

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final motion = decorativeMotionOn(ref, context);
    if (motion && !_loop.isAnimating) {
      _loop.repeat();
    } else if (!motion && _loop.isAnimating) {
      _loop.stop();
    }
    return ListView(
      padding: EdgeInsets.fromLTRB(18, 8, 18, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        TopBar(title: l.navShop, showBack: false),
        const SizedBox(height: 24),
        Center(
          child: ExcludeSemantics(
            child: RepaintBoundary(
              child: SizedBox.square(
                dimension: 230,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _loop,
                      builder: (context, _) => CustomPaint(
                        size: const Size.square(230),
                        painter: _DevRingPainter(t, motion ? _loop.value : .15),
                      ),
                    ),
                    Icon(Icons.storefront_rounded, size: 60, color: t.tx2),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l.shopDevTitle,
          key: const Key('shop-dev-title'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          widget.message.isNotEmpty ? widget.message : l.shopDevBody,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: t.tx2, height: 1.6),
        ),
        const SizedBox(height: 22),
        GhostButton(icon: Icons.add, label: l.shopAddOwn, onPressed: () => showAddSheet(context, ref)),
      ],
    );
  }
}

/// 120 ticks round a circle; a lit band (the accent colour) runs round them: "work in progress".
class _DevRingPainter extends CustomPainter {
  const _DevRingPainter(this.t, this.loop);

  final ThemeTokens t;
  final double loop;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    for (var i = 0; i < 120; i++) {
      final a = i * math.pi * 2 / 120 - math.pi / 2;
      final f = i / 120;
      var d = (f - loop).abs();
      d = math.min(d, 1 - d);
      final band = (1 - (d / .12)).clamp(0.0, 1.0);
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + dir * (r * (i % 5 == 0 ? .86 : .9)),
        c + dir * (r * .985),
        Paint()
          ..color = Color.lerp(t.line2, t.a2, band)!
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_DevRingPainter old) => old.t != t || old.loop != loop;
}
