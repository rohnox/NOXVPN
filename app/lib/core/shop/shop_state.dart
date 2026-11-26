import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart' show WebViewCookieManager;

import '../device/device_providers.dart';
import '../security/secret_store.dart';
import '../servers/servers_controller.dart';
import '../settings/providers.dart';
import '../store/store_controller.dart' show shopEnabledProvider;
import '../tunnel/tunnel_controller.dart';
import '../tunnel/tunnel_state.dart';
import 'shop_api.dart';
import 'shop_config.dart';
import 'shop_models.dart';
import 'shop_prefs.dart';
import 'shop_session.dart';

/// Overridden in tests.
final shopSessionStoreProvider = Provider<ShopSessionStore>((ref) => ShopSessionStore(ref.watch(secretStoreProvider)));

/// Overridden in tests. While the shop is closed it has NO address at all, so even a stray call fails before any network
/// is touched.
final shopApiProvider = Provider<ShopApi>(
  (ref) => ShopApi(
    baseUrls: ref.watch(shopEnabledProvider) ? shopBaseUrls : const [],
    identity: ref.watch(deviceIdentityProvider),
    session: ref.watch(shopSessionStoreProvider),
    language: () => ref.read(localeCodeProvider) ?? PlatformDispatcher.instance.locale.languageCode,
    tunnelUp: () {
      final t = ref.read(tunnelProvider);
      return t.state == TunnelState.connected && t.verified;
    },
  ),
);

/// The domains the in-app browser may open (overridden in tests).
final shopWebDomainsProvider = Provider<List<String>>((ref) => shopWebDomains);

/// Current time (fixed in screenshot tests).
final shopClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

// ───────────────────────── session ─────────────────────────

class ShopSessionView {
  const ShopSessionView({this.loaded = false, this.data});

  final bool loaded;
  final ShopSessionData? data;

  bool get loggedIn => data != null;
  bool get limited => data?.limited ?? false;
}

/// Who is logged in. Tokens stay in the secret store; this only mirrors "is there a session, who".
class ShopSessionController extends Notifier<ShopSessionView> {
  @override
  ShopSessionView build() {
    unawaited(load());
    return const ShopSessionView();
  }

  Future<void> load() async {
    final d = await ref.read(shopSessionStoreProvider).read();
    state = ShopSessionView(loaded: true, data: d);
  }

  /// After any login (or a guest order that completed and brought an account).
  Future<void> adopt(AuthResult r) async {
    final d = await ref.read(shopSessionStoreProvider).save(r);
    state = ShopSessionView(loaded: true, data: d);
  }

  /// The session may have been ended by a refresh failure: re-read it.
  Future<void> recheck() => load();

  Future<void> logout() async {
    await ref.read(shopApiProvider).logout();
    state = const ShopSessionView(loaded: true);
    ref.read(dashboardProvider.notifier).forget();
    await ref.read(shopCacheProvider).clear();
    await ref.read(shopWebCleanerProvider)();
    ref.read(shopUnlockedProvider.notifier).lock();
  }
}

final shopSessionProvider = NotifierProvider<ShopSessionController, ShopSessionView>(ShopSessionController.new);

/// Clears the in-app browser's cookies and storage (on logout). Overridden in tests (no WebView there).
final shopWebCleanerProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    try {
      await WebViewCookieManager().clearCookies();
    } on Object {
      // no WebView on this platform / in tests
    }
  },
);

// ───────────────────────── public data ─────────────────────────

/// Providers that talk to the shop do not retry by themselves (Riverpod's default would keep the screen on a spinner for
/// minutes while offline): an error shows at once with a "Try again" button.
Duration? shopNoRetry(int retryCount, Object error) => null;

final shopCapabilitiesProvider = FutureProvider.autoDispose<ShopCapabilities>(
  (ref) => ref.read(shopApiProvider).capabilities(),
  retry: shopNoRetry,
);

final shopPlansProvider = FutureProvider.autoDispose<List<ShopPlan>>(
  (ref) => ref.read(shopApiProvider).plans(),
  retry: shopNoRetry,
);

// ───────────────────────── dashboard + offline cache ─────────────────────────

/// The last dashboard, kept for offline viewing in the secret store (it holds a name and a masked phone, so it is not
/// put in the settings database).
class ShopCache {
  ShopCache(this._secrets);

  final SecretStore _secrets;
  static const _key = 'shop.dashboard.v1';

  Future<({ShopDashboard dashboard, DateTime at})?> read() async {
    final raw = await _secrets.read(_key);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return (
        dashboard: ShopDashboard.fromJson((j['d'] as Map).cast<String, dynamic>()),
        at: DateTime.fromMillisecondsSinceEpoch(j['t'] as int),
      );
    } on Object {
      return null;
    }
  }

  Future<void> write(ShopDashboard d, DateTime at) =>
      _secrets.write(_key, jsonEncode({'d': d.toJson(), 't': at.millisecondsSinceEpoch}));

  Future<void> clear() => _secrets.delete(_key);
}

final shopCacheProvider = Provider<ShopCache>((ref) => ShopCache(ref.watch(secretStoreProvider)));

class DashboardState {
  const DashboardState({this.dashboard, this.updatedAt, this.fromCache = false, this.loading = false, this.errorCode});

  final ShopDashboard? dashboard;
  final DateTime? updatedAt;

  /// True when the numbers are the saved copy (the server could not be reached): the screen shows "last updated".
  final bool fromCache;
  final bool loading;
  final String? errorCode;
}

class DashboardController extends Notifier<DashboardState> {
  @override
  DashboardState build() => const DashboardState();

  void forget() => state = const DashboardState();

  /// Loads the dashboard. A network failure shows the saved copy; every other failure is reported.
  /// New account subscriptions are added to the Servers screen; [activate] makes a fresh one the active group.
  Future<void> load({bool activate = false, bool refreshExisting = false}) async {
    state = DashboardState(
      dashboard: state.dashboard,
      updatedAt: state.updatedAt,
      fromCache: state.fromCache,
      loading: true,
    );
    final api = ref.read(shopApiProvider);
    final now = ref.read(shopClockProvider)();
    try {
      final d = await api.dashboard();
      await ref.read(shopCacheProvider).write(d, now);
      state = DashboardState(dashboard: d, updatedAt: now);
      await ref
          .read(shopSyncProvider)
          .importSubscriptions(d.subscriptions, activate: activate, refreshExisting: refreshExisting);
    } on ShopException catch (e) {
      if (e.code == 'session_revoked' || e.code == 'unauthorized') {
        await ref.read(shopSessionProvider.notifier).recheck();
      }
      final cached = state.dashboard == null ? await ref.read(shopCacheProvider).read() : null;
      state = DashboardState(
        dashboard: state.dashboard ?? cached?.dashboard,
        updatedAt: state.updatedAt ?? cached?.at,
        fromCache: true,
        errorCode: e.code,
      );
    }
  }
}

final dashboardProvider = NotifierProvider<DashboardController, DashboardState>(DashboardController.new);

// ───────────────────────── subscriptions → Servers screen ─────────────────────────

/// Puts the account's subscriptions into the Servers screen: one source of truth, matched by the subscription link, so a
/// second import never creates a duplicate. An existing one is refreshed (e.g. right after a renewal).
class ShopSync {
  ShopSync(this._ref);

  final Ref _ref;

  Future<void> importSubscriptions(
    List<AccountSubscription> subs, {
    bool activate = false,
    bool refreshExisting = false,
  }) async {
    final repo = _ref.read(serverRepositoryProvider);
    final servers = _ref.read(serversProvider.notifier);
    for (final s in subs) {
      if (s.url.isEmpty) continue;
      try {
        final existing = await repo.findSubscription(s.url);
        if (existing == null) {
          if (activate) {
            await servers.addSubscription(s.url);
          } else {
            await repo.addSubscription(s.url);
            await servers.reload();
          }
        } else if (refreshExisting) {
          await servers.refresh(existing);
        }
      } on Object {
        // the panel is not reachable right now: the next dashboard load tries again
      }
    }
  }

  /// The subscription token the "I have a subscription" shortcut sends: the last path segment of a subscription link.
  static String? tokenOf(String url) {
    final u = Uri.tryParse(url.trim());
    if (u == null) return null;
    final seg = u.pathSegments.where((s) => s.isNotEmpty).toList();
    return seg.isEmpty ? null : seg.last;
  }

  /// Tokens of the subscriptions already added in the app (never logged).
  Future<List<String>> localTokens() async {
    final repo = _ref.read(serverRepositoryProvider);
    final ids = [for (final s in _ref.read(serversProvider).subscriptions) s.id];
    final out = <String>[];
    for (final id in ids) {
      final url = await repo.subscriptionUrl(id);
      final t = url == null ? null : tokenOf(url);
      if (t != null) out.add(t);
    }
    return out;
  }

  /// On app open and resume: refresh the dashboard (which imports new subscriptions). Only with a session.
  Future<void> onAppOpen() async {
    if (!_ref.read(shopEnabledProvider) || !_ref.read(shopApiProvider).configured) return;
    final s = _ref.read(shopSessionProvider);
    if (!s.loaded) await _ref.read(shopSessionProvider.notifier).load();
    if (!_ref.read(shopSessionProvider).loggedIn) return;
    await _ref.read(dashboardProvider.notifier).load();
  }
}

final shopSyncProvider = Provider<ShopSync>(ShopSync.new);
