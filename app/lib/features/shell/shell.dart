import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/advanced/advanced_settings.dart';
import '../../core/android/system_surfaces.dart';
import '../../core/fab/fab_logic.dart';
import '../../core/fab/fab_settings.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart' show shopEnabledProvider;
import '../../core/shop/shop_flow.dart' show shopReturnOrderId;
import '../../core/shop/shop_state.dart' show shopSyncProvider;
import '../../core/stats/stats_policy.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/update/app_updater.dart';
import '../../ui/widgets.dart';
import '../config/import_confirm_screen.dart';
import '../home/home_screen.dart';
import '../home/usage_row.dart' show quotaSubscription;
import '../servers/servers_screen.dart';
import '../settings/settings_screen.dart';
import '../shop/purchase_screens.dart' show ShopOrderScreen;
import '../store/shop_tab.dart';
import '../subscriptions/subscriptions_screen.dart';
import 'floating_button.dart';

/// Main screen with the five bottom tabs.
class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});

  @override
  ConsumerState<Shell> createState() => _ShellState();
}

/// The four tabs of revision 4 (in RTL the first one is on the right): home, servers, shop,
/// settings. The OpenVPN / WireGuard files are a group inside "servers", statistics and routing
/// live in settings.
const homeTab = 0;
const serversTab = 1;
const shopTab = 2;
const settingsTab = 3;

/// The bottom tab shown (other screens can switch it, e.g. the welcome screen's OpenVPN choice).
class ShellTab extends Notifier<int> {
  @override
  int build() => homeTab;

  void go(int tab) => state = tab;
}

final shellTabProvider = NotifierProvider<ShellTab, int>(ShellTab.new);

/// The pace the core reports traffic at, from what is on screen (see [statsIntervalFor]).
final statsPaceProvider = Provider<Duration?>(
  (ref) => statsIntervalFor(
    foreground: ref.watch(appForegroundProvider),
    trafficOnScreen: ref.watch(shellTabProvider) == homeTab || ref.watch(trafficDemandProvider) > 0,
  ),
);

/// Links opened from other apps (vless://… in Telegram, "share to" text), and the launcher shortcut "Servers".
const _intentChannel = MethodChannel('app.vpnclient/intent');

/// The usage numbers the home-screen widgets show (remaining days / data of the subscription Home shows), pushed to
/// the phone side only when they change. null until the servers are loaded, so a fresh start never wipes the
/// numbers the widgets already have.
final widgetInfoProvider = Provider<WidgetInfo?>((ref) {
  final s = ref.watch(serversProvider);
  return s.loaded ? WidgetInfo.of(quotaSubscription(s)) : null;
});

class _ShellState extends ConsumerState<Shell> with WidgetsBindingObserver {
  /// Automatic subscription update happens ONLY when the app is opened: cold start, and coming
  /// back from the background after 5 minutes or more (debounced to once per 60 s in the
  /// controller). No timers, no wake-ups, nothing while the app is closed.
  static const _backgroundBeforeRefresh = Duration(minutes: 5);
  DateTime? _leftAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // the core reports traffic only as often as the screen needs it (1 s / 10 s / not at all)
    ref.listenManual(statsPaceProvider, (_, pace) => unawaited(_setPace(pace)), fireImmediately: true);
    _intentChannel.setMethodCallHandler((call) async {
      if (call.method == 'link' && call.arguments is String) _openImport(call.arguments as String);
      if (call.method == 'route' && call.arguments == 'servers') _openRoute('servers');
    });
    // Widgets work while the app is closed, so they keep their own copy of the usage numbers.
    ref.listenManual(widgetInfoProvider, (_, info) {
      if (info != null) unawaited(ref.read(systemSurfacesProvider).setWidgetInfo(info));
    }, fireImmediately: true);
    unawaited(ref.read(systemSurfacesProvider).setNotificationSpeeds(on: ref.read(notificationSpeedsProvider)));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(serversProvider.notifier).reload();
      unawaited(ref.read(serversProvider.notifier).refreshOnOpen());
      unawaited(_checkOrders());
      unawaited(_checkAppUpdate());
      try {
        final initial = await _intentChannel.invokeMethod<String>('initial');
        if (initial != null && initial.isNotEmpty) _openImport(initial);
        final route = await _intentChannel.invokeMethod<String>('initialRoute');
        if (route != null && route.isNotEmpty) _openRoute(route);
      } on MissingPluginException {
        // tests / desktop: no native side
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // only a resumed app is in the foreground: the core stops reporting traffic otherwise
    ref.read(appForegroundProvider.notifier).set(state == AppLifecycleState.resumed);
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(powerSaveProvider.notifier).refresh());
      final left = _leftAt;
      _leftAt = null;
      if (left != null && DateTime.now().difference(left) >= _backgroundBeforeRefresh) {
        unawaited(ref.read(serversProvider.notifier).refreshOnOpen());
      }
      unawaited(_checkOrders());
    } else if (state == AppLifecycleState.paused) {
      _leftAt ??= DateTime.now();
    }
  }

  Future<void> _setPace(Duration? pace) async {
    try {
      await ref.read(tunnelPlatformProvider).setStatsInterval(pace);
    } on Object {
      // no native side (tests / desktop)
    }
  }

  /// Refreshes active account subscriptions when the shop is open.
  Future<void> _checkOrders() async {
    if (!ref.read(shopEnabledProvider)) return; // shop closed: nothing to look up, nothing to contact
    unawaited(ref.read(shopSyncProvider).onAppOpen());
  }

  /// Launcher shortcut "Servers" (the only route today).
  void _openRoute(String route) {
    if (!mounted) return;
    if (route == 'servers') ref.read(shellTabProvider.notifier).go(serversTab);
  }

  void _openImport(String text) {
    if (!mounted) return;
    // the payment gateway sent the customer back: show that order (not a config to import)
    final order = shopReturnOrderId(text);
    if (order != null) {
      if (ref.read(shopEnabledProvider)) {
        ref.read(shellTabProvider.notifier).go(shopTab);
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ShopOrderScreen(orderId: order)));
      }
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => ImportConfirmScreen(text: text)));
  }

  Future<void> _checkAppUpdate() async {
    final info = await checkForAppUpdate(ref, manual: false);
    if (!mounted || info == null || !info.hasUpdate) return;
    await showAppUpdateSheet(context, info);
  }

  void _needServer() {
    ref.read(shellTabProvider.notifier).go(serversTab);
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.fabNoServerHint)));
  }

  /// The subscription ran out: the usage details of that subscription, or the shop page when the
  /// shop is open (while it is closed the Shop tab only says "under development", so details win).
  void _locked() {
    if (ref.read(shopEnabledProvider)) {
      ref.read(shellTabProvider.notifier).go(shopTab);
      return;
    }
    final id = fabLockedSubscriptionId(ref.read(serversProvider), DateTime.now());
    if (id == null) return;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SubscriptionDetailScreen(subscriptionId: id)));
  }

  @override
  Widget build(BuildContext context) {
    const tabs = <Widget>[HomeScreen(), ServersScreen(), ShopTab(), SettingsScreen()];
    final tab = ref.watch(shellTabProvider);
    final fab = ref.watch(fabSettingsProvider);
    final mq = MediaQuery.of(context);
    // the glass menu hides while the keyboard is open (it would ride on top of it)
    final keyboard = mq.viewInsets.bottom > 0;
    final navRoom = keyboard ? 0.0 : _GlassNav.height + _GlassNav.gap + math.max(mq.padding.bottom, 10);
    return Scaffold(
      // the content runs under the glass menu; the empty bottom bar only keeps snack bars above it
      extendBody: true,
      bottomNavigationBar: SizedBox(height: navRoom),
      body: ThemedBackground(
        child: LayoutBuilder(
          builder: (context, c) {
            // the room the connect button may move in: below the status bar, above the menu
            final area = Rect.fromLTRB(
              0,
              mq.padding.top + 8,
              c.maxWidth,
              math.max(mq.padding.top + 80, c.maxHeight - navRoom - 8),
            );
            final inner = MediaQuery.of(context);
            return Stack(
              children: [
                Positioned.fill(
                  // tabs learn the menu's height through the bottom padding: lists add it to their own
                  child: MediaQuery(
                    data: inner.copyWith(padding: inner.padding.copyWith(bottom: navRoom)),
                    child: SafeArea(
                      top: tab != homeTab,
                      bottom: false,
                      // hidden tabs keep their state but stop animating (battery)
                      child: IndexedStack(
                        index: tab,
                        children: [for (var i = 0; i < tabs.length; i++) TickerMode(enabled: i == tab, child: tabs[i])],
                      ),
                    ),
                  ),
                ),
                if (!keyboard)
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: math.max(mq.padding.bottom, 10),
                    child: _GlassNav(index: tab, onTap: ref.read(shellTabProvider.notifier).go),
                  ),
                // Optional draggable floating orb (second connect style, toggled in Settings -> Floating button)
                if (fab.useFloating && (fab.everywhere || tab == homeTab))
                  Positioned.fill(
                    child: FloatingConnectButton(
                      area: area,
                      onNeedServer: _needServer,
                      onLocked: _locked,
                      centerDefault: tab == homeTab,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The floating glass menu: a rounded pill with margins from the screen edges, four tabs, a soft
/// indicator behind the active one. The only blurred surface of the app shell.
class _GlassNav extends StatelessWidget {
  const _GlassNav({required this.index, required this.onTap});

  static const height = 64.0;

  /// Space between the menu and the content above it.
  static const gap = 8.0;

  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final items = [
      (Icons.home_outlined, Icons.home_rounded, l.navHome),
      (Icons.public, Icons.public, l.navServers),
      (Icons.storefront_outlined, Icons.storefront_rounded, l.navShop),
      (Icons.tune_rounded, Icons.tune_rounded, l.navSettings),
    ];
    final r = BorderRadius.circular(height / 2);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(color: t.glow.withValues(alpha: .16), blurRadius: 28, offset: const Offset(0, 10)),
          const BoxShadow(color: Color(0x7A03050E), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: height,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              borderRadius: r,
              color: Color.alphaBlend(t.card, t.base2).withValues(alpha: .86),
              border: Border.all(color: t.line2.withValues(alpha: .75)),
            ),
            child: Row(
              // the row follows the language direction: the first tab is on the right in RTL
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == index,
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular((height - 10) / 2),
                            gradient: i == index
                                ? LinearGradient(
                                    begin: AlignmentDirectional.topStart,
                                    end: AlignmentDirectional.bottomEnd,
                                    colors: [t.a3.withValues(alpha: .28), t.a2.withValues(alpha: .18)],
                                  )
                                : null,
                            border: i == index ? Border.all(color: t.line2.withValues(alpha: .9)) : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                i == index ? items[i].$2 : items[i].$1,
                                color: i == index ? t.a1 : ThemeTokens.navIcon,
                                size: 22,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                items[i].$3,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                                  color: i == index ? t.tx2 : ThemeTokens.navLabel,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
