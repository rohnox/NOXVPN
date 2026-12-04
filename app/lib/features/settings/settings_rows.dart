import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/advanced/advanced_settings.dart';
import '../../core/android/android_features.dart';
import '../../core/android/system_surfaces.dart';
import '../../core/device/device_providers.dart';
import '../../core/fab/fab_settings.dart';
import '../../core/format/formatters.dart';
import '../../core/globe/globe_data.dart';
import '../../core/l10n/languages.dart';
import '../../core/routing/net_controller.dart';
import '../../core/routing/net_settings.dart';
import '../../core/security/device_security.dart';
import '../../core/servers/failover.dart';
import '../../core/servers/info_settings.dart';
import '../../core/settings/home_settings.dart';
import '../../core/settings/providers.dart';
import '../../core/shop/shop_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../services/nox_api.dart';
import '../../ui/widgets.dart';
import '../routing/apps_screen.dart';
import '../routing/dns_screen.dart';
import '../routing/leak_test_screen.dart';
import '../routing/routing_screen.dart';
import '../routing/routing_widgets.dart' show modeTitle;
import '../shop/account_screens.dart' show ShopOrdersScreen;
import '../stats/stats_screen.dart';
import '../subscriptions/subscriptions_screen.dart';
import 'about_screen.dart';
import 'anti_censor_box.dart';
import 'appearance_screen.dart' show Segmented;
import 'backup_screen.dart';
import 'battery_state.dart';
import 'globe_origin_screen.dart';
import 'language_screen.dart';
import 'logs_screen.dart';
import 'privacy_screen.dart';
import 'protocols_screen.dart';
import 'proxy_share_screen.dart';
import 'settings_registry.dart' show RowCtx, mtuTitle;
import 'test_urls_screen.dart';
import 'theme_names.dart';
import 'theme_screen.dart';

void _open(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

/// Writes one field of the connection options (kill switch, IPv6, stack, MTU, sniffing, LAN).
Future<void> _setConn(WidgetRef ref, ConnSettings Function(ConnSettings) f) =>
    ref.read(netSettingsProvider.notifier).update((s) => s.copyWith(conn: f(s.conn)));

Future<void> _setFab(WidgetRef ref, FabSettings Function(FabSettings) f) =>
    ref.read(fabSettingsProvider.notifier).update(f);

ListRow _switch(
  RowCtx c, {
  required IconData icon,
  required String title,
  String? subtitle,
  required bool value,
  required ValueChanged<bool> onChanged,
}) => ListRow(
  leading: icon,
  title: title,
  subtitle: subtitle,
  badge: c.badge,
  trailing: Switch(value: value, onChanged: onChanged),
);

/// A row whose value is picked from a short menu. The current value sits at the end of the row
/// (shortened when long), so a long label never squeezes the title.
ListRow _drop<T>(
  RowCtx c, {
  required IconData icon,
  required String title,
  String? subtitle,
  required T value,
  required Map<T, String> items,
  required ValueChanged<T> onChanged,
}) => ListRow(
  leading: icon,
  title: title,
  subtitle: subtitle,
  badge: c.badge,
  trailing: PopupMenuButton<T>(
    tooltip: title,
    initialValue: value,
    onSelected: onChanged,
    itemBuilder: (_) => [for (final e in items.entries) PopupMenuItem(value: e.key, child: Text(e.value))],
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48, maxWidth: 150),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              items[value] ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ),
          const Icon(Icons.arrow_drop_down_rounded),
        ],
      ),
    ),
  ),
);

ListRow _link(
  RowCtx c, {
  required IconData icon,
  required String title,
  String? subtitle,
  required VoidCallback onTap,
}) => ListRow(leading: icon, title: title, subtitle: subtitle, badge: c.badge, onTap: onTap);

/// The row builders of the Settings tab. Each setting appears in exactly one of them.
abstract final class Rows {
  // ---- 1. Account and subscription
  static Widget subs(RowCtx c) => _link(
    c,
    icon: Icons.cloud_sync_outlined,
    title: c.context.l10n.subsTitle,
    subtitle: c.context.l10n.subsAdd,
    onTap: () => _open(c.context, const SubscriptionsScreen()),
  );

  /// "Send device info to the subscription provider". Turning it off asks first: device-limited subscriptions
  /// may stop working without it.
  static Widget sendDevice(RowCtx c) {
    final l = c.context.l10n;
    final ctl = c.ref.read(sendDeviceInfoProvider.notifier);
    return _switch(
      c,
      icon: Icons.devices_other_rounded,
      title: l.settingsSendDevice,
      subtitle: l.settingsSendDeviceBody,
      value: c.ref.watch(sendDeviceInfoProvider),
      onChanged: (on) async {
        if (on) return ctl.set(true);
        final ok = await showDialog<bool>(
          context: c.context,
          builder: (ctx) => AlertDialog(
            title: Text(l.sendDeviceOffTitle),
            content: Text(l.sendDeviceOffBody),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.commonCancel)),
              TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.sendDeviceOffConfirm)),
            ],
          ),
        );
        if (ok == true) await ctl.set(false);
      },
    );
  }

  /// "This device": model, Android version and the first 8 characters of the device id, with a copy button
  /// (support asks for it when a customer needs a device slot freed).
  static Widget thisDevice(RowCtx c) {
    final l = c.context.l10n;
    final info = c.ref.watch(deviceInfoProvider).asData?.value;
    return ListRow(
      leading: Icons.smartphone_rounded,
      title: l.settingsThisDevice,
      subtitle: info == null ? null : l.thisDeviceLine(info.model, info.osVersion, info.shortId),
      badge: c.badge,
      chevron: false,
      trailing: IconButton(
        tooltip: l.thisDeviceCopy,
        icon: const Icon(Icons.copy_rounded),
        onPressed: info == null
            ? null
            : () async {
                await Clipboard.setData(ClipboardData(text: info.shortId));
                if (c.context.mounted) {
                  ScaffoldMessenger.of(c.context).showSnackBar(SnackBar(content: Text(l.thisDeviceCopied)));
                }
              },
      ),
    );
  }

  static Widget globeOrigin(RowCtx c) => _link(
    c,
    icon: Icons.public_rounded,
    title: c.context.l10n.settingsGlobeOrigin,
    subtitle: countryName(c.ref.watch(globeOriginProvider), c.context.lang),
    onTap: () => _open(c.context, const GlobeOriginScreen()),
  );

  static Widget showInfo(RowCtx c) => _switch(
    c,
    icon: Icons.info_outline_rounded,
    title: c.context.l10n.settingsShowInfoEntries,
    subtitle: c.context.l10n.settingsShowInfoEntriesBody,
    value: c.ref.watch(showInfoEntriesProvider),
    onChanged: c.ref.read(showInfoEntriesProvider.notifier).set,
  );

  static Widget ipEndpoints(RowCtx c) => _link(
    c,
    icon: Icons.travel_explore_rounded,
    title: c.context.l10n.testUrlsIp,
    subtitle: c.context.l10n.testUrlsIpFallback,
    onTap: () => _open(c.context, const TestUrlsScreen(part: ProbePart.ip)),
  );

  static Widget noxApiUrl(RowCtx c) {
    final current = c.ref.watch(noxApiBaseUrlProvider);
    return _link(
      c,
      icon: Icons.dns_rounded,
      title: 'NOX API URL',
      subtitle: current.isEmpty ? '—' : current,
      onTap: () => _editNoxApiUrl(c.context, c.ref, current),
    );
  }

  static Future<void> _editNoxApiUrl(BuildContext context, WidgetRef ref, String current) async {
    final controller = TextEditingController(text: current);
    String? error;
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('NOX API URL'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(hintText: 'https://panel.example.com', errorText: error),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(''), child: Text(context.l10n.connReset)),
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(context.l10n.commonCancel)),
            FilledButton(
              onPressed: () {
                final v = controller.text.trim();
                final err = validateNoxApiBaseUrl(v);
                if (err != null) {
                  setState(() => error = 'https://... or http://...');
                  return;
                }
                Navigator.of(ctx).pop(v);
              },
              child: Text(context.l10n.commonSave),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (saved == null) return;
    await ref.read(noxApiBaseUrlProvider.notifier).setUrl(saved);
  }

  static Widget orders(RowCtx c) => _link(
    c,
    icon: Icons.receipt_long_rounded,
    title: c.context.l10n.storeMyOrders,
    onTap: () => _open(c.context, const ShopOrdersScreen()),
  );

  // ---- 2. Connection
  static Widget kill(RowCtx c) => _switch(
    c,
    icon: Icons.shield_outlined,
    title: c.context.l10n.settingsKillSwitch,
    subtitle: c.context.l10n.killSwitchBody,
    value: c.ref.watch(netSettingsProvider).conn.killSwitch,
    onChanged: (v) => _setConn(c.ref, (x) => x.copyWith(killSwitch: v)),
  );

  static Widget alwaysOn(RowCtx c) {
    final l = c.context.l10n;
    return _link(
      c,
      icon: Icons.vpn_lock_rounded,
      title: l.alwaysOnTitle,
      subtitle: l.androidAlwaysOnBody,
      onTap: () async {
        final ok = await c.ref.read(tunnelPlatformProvider).openVpnSettings();
        if (!ok && c.context.mounted) {
          ScaffoldMessenger.of(c.context).showSnackBar(SnackBar(content: Text(l.alwaysOnFailed)));
        }
      },
    );
  }

  static Widget boot(RowCtx c) => _switch(
    c,
    icon: Icons.power_settings_new_rounded,
    title: c.context.l10n.secBoot,
    subtitle: c.context.l10n.secBootBody,
    value: c.ref.watch(securityProvider).connectOnBoot,
    onChanged: c.ref.read(securityProvider.notifier).setConnectOnBoot,
  );

  static Widget failoverAttempts(RowCtx c) {
    final l = c.context.l10n;
    final digits = c.ref.watch(digitsProvider);
    String n(int v) => localizeDigits('$v', c.context.lang, digits);
    return _drop<int>(
      c,
      icon: Icons.format_list_numbered_rounded,
      title: l.failoverAttempts,
      subtitle: l.failoverAttemptsBody,
      value: c.ref.watch(failoverSettingsProvider).maxAttempts,
      items: {for (final v in FailoverSettings.attemptChoices) v: n(v)},
      onChanged: c.ref.read(failoverSettingsProvider.notifier).setAttempts,
    );
  }

  static Widget failoverSeconds(RowCtx c) {
    final l = c.context.l10n;
    final digits = c.ref.watch(digitsProvider);
    String n(int v) => localizeDigits('$v', c.context.lang, digits);
    return _drop<int>(
      c,
      icon: Icons.timer_outlined,
      title: l.failoverTimeout,
      subtitle: l.failoverTimeoutBody,
      value: c.ref.watch(failoverSettingsProvider).attemptSeconds,
      items: {for (final v in FailoverSettings.secondChoices) v: l.failoverSeconds(n(v))},
      onChanged: c.ref.read(failoverSettingsProvider.notifier).setSeconds,
    );
  }

  static Widget openWifi(RowCtx c) {
    final l = c.context.l10n;
    final on = c.ref.watch(advancedProvider).openWifi;
    final unrestricted = c.ref.watch(batteryUnrestrictedProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _switch(
          c,
          icon: Icons.wifi_lock_rounded,
          title: l.advOpenWifi,
          subtitle: l.advOpenWifiBody,
          value: on,
          onChanged: (v) async {
            await c.ref.read(advancedProvider.notifier).setOpenWifi(v);
            // Android only lets a closed app start the VPN when it may run in the background
            if (v && unrestricted == false) await c.ref.read(batteryUnrestrictedProvider.notifier).ask();
          },
        ),
        if (on && unrestricted == false)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Text(l.advOpenWifiNeedsBattery, style: const TextStyle(color: ThemeTokens.warn, fontSize: 12.5)),
          ),
      ],
    );
  }

  static Widget battery(RowCtx c) {
    final l = c.context.l10n;
    final unrestricted = c.ref.watch(batteryUnrestrictedProvider);
    final ask = c.ref.read(batteryUnrestrictedProvider.notifier).ask;
    return ListRow(
      leading: unrestricted == true ? Icons.battery_full_rounded : Icons.battery_alert_rounded,
      title: l.advBackground,
      badge: c.badge,
      subtitle: switch (unrestricted) {
        true => l.advBackgroundOk,
        false => l.advBackgroundLimited,
        null => l.detailsUnknown,
      },
      trailing: unrestricted == false ? TextButton(onPressed: ask, child: Text(l.advBackgroundAllow)) : null,
      onTap: unrestricted == false ? ask : null,
    );
  }

  static Widget delayUrl(RowCtx c) => _link(
    c,
    icon: Icons.network_check_rounded,
    title: c.context.l10n.testUrlsDelay,
    subtitle: c.context.l10n.testUrlsDelayHint,
    onTap: () => _open(c.context, const TestUrlsScreen(part: ProbePart.delay)),
  );

  static Widget share(RowCtx c) => _link(
    c,
    icon: Icons.share_rounded,
    title: c.context.l10n.settingsShare,
    subtitle: c.context.l10n.settingsShareBody,
    onTap: () => _open(c.context, const ProxyShareScreen()),
  );

  static Widget _quick(
    RowCtx c, {
    required IconData icon,
    required String title,
    required String body,
    required Future<AddResult> Function(AndroidFeatures f) ask,
  }) {
    final l = c.context.l10n;
    final t = c.context.tokens;
    Future<void> add() async {
      final r = await ask(c.ref.read(androidFeaturesProvider));
      if (!c.context.mounted) return;
      final text = switch (r) {
        AddResult.added => l.androidAdded,
        AddResult.already => l.androidAlready,
        AddResult.asked => l.androidAsked,
        AddResult.notAdded => null,
        AddResult.unsupported => l.androidUnsupported,
      };
      if (text != null) ScaffoldMessenger.maybeOf(c.context)?.showSnackBar(SnackBar(content: Text(text)));
    }

    return ListRow(
      leading: icon,
      title: title,
      subtitle: body,
      badge: c.badge,
      trailing: TextButton(
        style: TextButton.styleFrom(foregroundColor: t.tx),
        onPressed: add,
        child: Text(l.androidAdd),
      ),
    );
  }

  static Widget qsTile(RowCtx c) => _quick(
    c,
    icon: Icons.toggle_on_outlined,
    title: c.context.l10n.androidTile,
    body: c.context.l10n.androidTileBody,
    ask: (f) => f.addTile(),
  );

  static Widget qsWidget(RowCtx c) => _quick(
    c,
    icon: Icons.widgets_outlined,
    title: c.context.l10n.androidWidget,
    body: c.context.l10n.androidWidgetBody,
    ask: (f) => f.pinWidget(),
  );

  static Widget qsShortcut(RowCtx c) => _quick(
    c,
    icon: Icons.app_shortcut_rounded,
    title: c.context.l10n.androidShortcut,
    body: c.context.l10n.androidShortcutBody,
    ask: (f) => f.pinShortcut(),
  );

  // ---- 3. Routing and DNS
  static Widget routing(RowCtx c) {
    final l = c.context.l10n;
    return _link(
      c,
      icon: Icons.alt_route_rounded,
      title: l.navRouting,
      subtitle: '${modeTitle(l, c.ref.watch(netSettingsProvider).profile.mode)} · ${l.settingsRoutingBody}',
      onTap: () => RoutingScreen.open(c.context),
    );
  }

  static Widget apps(RowCtx c) {
    final l = c.context.l10n;
    final s = c.ref.watch(netSettingsProvider);
    return _link(
      c,
      icon: Icons.apps_rounded,
      title: l.appsTitle,
      subtitle: switch (s.appMode) {
        AppSplitMode.off => l.appsModeOff,
        AppSplitMode.include => l.appsIncludeCount(s.apps.length),
        AppSplitMode.exclude => l.appsExcludeCount(s.apps.length),
      },
      onTap: () => _open(c.context, const AppsScreen()),
    );
  }

  static Widget dns(RowCtx c) => _link(
    c,
    icon: Icons.dns_outlined,
    title: c.context.l10n.settingsDns,
    subtitle: c.ref.watch(netSettingsProvider).dns.remoteServer.label,
    onTap: () => _open(c.context, const DnsScreen()),
  );

  static Widget ipv6(RowCtx c) {
    final l = c.context.l10n;
    return _drop<Ipv6Mode>(
      c,
      icon: Icons.language_rounded,
      title: l.connIpv6,
      subtitle: l.connIpv6Body,
      value: c.ref.watch(netSettingsProvider).conn.ipv6,
      items: {Ipv6Mode.allow: l.connIpv6Allow, Ipv6Mode.prefer: l.connIpv6Prefer, Ipv6Mode.disable: l.connIpv6Off},
      onChanged: (v) => _setConn(c.ref, (x) => x.copyWith(ipv6: v)),
    );
  }

  static Widget lan(RowCtx c) => _switch(
    c,
    icon: Icons.router_outlined,
    title: c.context.l10n.connLan,
    subtitle: c.context.l10n.connLanBody,
    value: c.ref.watch(netSettingsProvider).conn.lanDirect,
    onChanged: (v) => _setConn(c.ref, (x) => x.copyWith(lanDirect: v)),
  );

  static Widget routingReset(RowCtx c) => GhostButton(
    label: c.context.l10n.connReset,
    icon: Icons.restart_alt_rounded,
    onPressed: () => _setConn(c.ref, (x) {
      const d = ConnSettings();
      return x.copyWith(ipv6: d.ipv6, lanDirect: d.lanDirect);
    }),
  );

  // ---- 4. Cores and protocols
  static Widget coreLog(RowCtx c) => _switch(
    c,
    icon: Icons.manage_search_rounded,
    title: c.context.l10n.advDetailedLog,
    subtitle: c.context.l10n.advDetailedLogBody,
    value: c.ref.watch(advancedProvider).detailedLog,
    onChanged: c.ref.read(advancedProvider.notifier).setDetailedLog,
  );

  static Widget stack(RowCtx c) {
    final l = c.context.l10n;
    return _drop<TunStack>(
      c,
      icon: Icons.layers_rounded,
      title: l.connStack,
      subtitle: l.connStackBody,
      value: c.ref.watch(netSettingsProvider).conn.stack,
      items: {for (final s in TunStack.values) s: s.name},
      onChanged: (v) => _setConn(c.ref, (x) => x.copyWith(stack: v)),
    );
  }

  static Widget mtu(RowCtx c) {
    final digits = c.ref.watch(digitsProvider);
    String n(int v) => localizeDigits('$v', c.context.lang, digits);
    return _drop<int>(
      c,
      icon: Icons.straighten_rounded,
      title: mtuTitle(c.context.l10n),
      value: c.ref.watch(netSettingsProvider).conn.mtu,
      items: {
        for (final m in const [1400, 1500, 9000]) m: n(m),
      },
      onChanged: (v) => _setConn(c.ref, (x) => x.copyWith(mtu: v)),
    );
  }

  static Widget sniff(RowCtx c) => _switch(
    c,
    icon: Icons.manage_search_rounded,
    title: c.context.l10n.connSniff,
    subtitle: c.context.l10n.connSniffBody,
    value: c.ref.watch(netSettingsProvider).conn.sniff,
    onChanged: (v) => _setConn(c.ref, (x) => x.copyWith(sniff: v)),
  );

  static Widget anti(RowCtx c) => AntiCensorBox(badge: c.badge);

  static Widget protocols(RowCtx c) => _link(
    c,
    icon: Icons.tune_rounded,
    title: c.context.l10n.settingsProtocols,
    subtitle: c.context.l10n.settingsProtocolsBody,
    onTap: () => _open(c.context, const ProtocolsScreen()),
  );

  static Widget coresReset(RowCtx c) => GhostButton(
    label: c.context.l10n.connReset,
    icon: Icons.restart_alt_rounded,
    onPressed: () => _setConn(c.ref, (x) {
      const d = ConnSettings();
      return x.copyWith(stack: d.stack, mtu: d.mtu, sniff: d.sniff);
    }),
  );

  // ---- 5. Floating button
  static Widget fabUseFloating(RowCtx c) {
    final fa = c.context.lang == 'fa';
    return _switch(
      c,
      icon: Icons.radio_button_checked_rounded,
      title: c.context.l10n.fabTitle,
      subtitle: fa
          ? 'به‌جای دکمه کپسولی پایین صفحه خانه، دکمه شناور نمایش داده شود'
          : 'Use the draggable floating orb instead of the Home capsule button',
      value: c.ref.watch(fabSettingsProvider).useFloating,
      onChanged: (v) => _setFab(c.ref, (s) => s.copyWith(useFloating: v)),
    );
  }

  static Widget fabSize(RowCtx c) {
    final l = c.context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l.fabSize),
        Segmented<FabSize>(
          value: c.ref.watch(fabSettingsProvider).size,
          options: {FabSize.small: l.fabSizeSmall, FabSize.normal: l.fabSizeDefault, FabSize.large: l.fabSizeLarge},
          onChanged: (v) => _setFab(c.ref, (s) => s.copyWith(size: v)),
        ),
      ],
    );
  }

  static Widget fabFixed(RowCtx c) => _switch(
    c,
    icon: Icons.lock_outline_rounded,
    title: c.context.l10n.fabFixed,
    subtitle: c.context.l10n.fabFixedBody,
    value: c.ref.watch(fabSettingsProvider).fixed,
    onChanged: (v) => _setFab(c.ref, (s) => s.copyWith(fixed: v)),
  );

  static Widget fabSnap(RowCtx c) => _switch(
    c,
    icon: Icons.align_horizontal_left_rounded,
    title: c.context.l10n.fabSnap,
    value: c.ref.watch(fabSettingsProvider).snap,
    onChanged: (v) => _setFab(c.ref, (s) => s.copyWith(snap: v)),
  );

  static Widget fabMargin(RowCtx c) {
    final digits = c.ref.watch(digitsProvider);
    String n(int v) => localizeDigits('$v', c.context.lang, digits);
    return _drop<int>(
      c,
      icon: Icons.space_bar_rounded,
      title: c.context.l10n.fabSnapMargin,
      value: c.ref.watch(fabSettingsProvider).snapMargin,
      items: {for (final v in FabSettings.snapMargins) v: n(v)},
      onChanged: (v) => _setFab(c.ref, (s) => s.copyWith(snapMargin: v)),
    );
  }

  static Widget fabDim(RowCtx c) {
    final l = c.context.l10n;
    final digits = c.ref.watch(digitsProvider);
    String n(int v) => localizeDigits('$v', c.context.lang, digits);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l.fabAutoDim),
        Segmented<int>(
          value: c.ref.watch(fabSettingsProvider).autoDimSeconds,
          options: {for (final v in FabSettings.dimChoices) v: v == 0 ? l.fabOff : l.failoverSeconds(n(v))},
          onChanged: (v) => _setFab(c.ref, (s) => s.copyWith(autoDimSeconds: v)),
        ),
      ],
    );
  }

  static Widget fabPing(RowCtx c) => _switch(
    c,
    icon: Icons.show_chart_rounded,
    title: c.context.l10n.fabShowPing,
    value: c.ref.watch(fabSettingsProvider).showPing,
    onChanged: (v) => _setFab(c.ref, (s) => s.copyWith(showPing: v)),
  );

  static Widget fabConfirm(RowCtx c) => _switch(
    c,
    icon: Icons.verified_user_outlined,
    title: c.context.l10n.fabConfirmDisconnect,
    value: c.ref.watch(fabSettingsProvider).confirmDisconnect,
    onChanged: (v) => _setFab(c.ref, (s) => s.copyWith(confirmDisconnect: v)),
  );

  static Widget fabEverywhere(RowCtx c) => _switch(
    c,
    icon: Icons.layers_outlined,
    title: c.context.l10n.fabShowEverywhere,
    subtitle: c.context.l10n.fabShowEverywhereBody,
    value: c.ref.watch(fabSettingsProvider).everywhere,
    onChanged: (v) => _setFab(c.ref, (s) => s.copyWith(everywhere: v)),
  );

  static Widget fabReset(RowCtx c) => GhostButton(
    icon: Icons.restart_alt_rounded,
    label: c.context.l10n.fabReset,
    onPressed: c.ref.read(fabSettingsProvider.notifier).resetPosition,
  );

  // ---- 6. Appearance and language
  static Widget theme(RowCtx c) => _link(
    c,
    icon: Icons.palette_outlined,
    title: c.context.l10n.settingsTheme,
    subtitle: themeName(c.context.l10n, c.ref.watch(themeIdProvider)),
    onTap: () => _open(c.context, const ThemeScreen()),
  );

  static Widget language(RowCtx c) => _link(
    c,
    icon: Icons.translate_rounded,
    title: c.context.l10n.settingsLanguage,
    subtitle: languageByCode(c.ref.watch(localeCodeProvider))?.nativeName ?? c.context.l10n.languageSystem,
    onTap: () => _open(c.context, const LanguageScreen()),
  );

  static Widget digits(RowCtx c) {
    final l = c.context.l10n;
    return _drop<DigitStyle>(
      c,
      icon: Icons.pin_outlined,
      title: l.appearanceDigits,
      value: c.ref.watch(digitsProvider),
      items: {DigitStyle.local: l.appearanceDigitsLocal, DigitStyle.latin: l.appearanceDigitsLatin},
      onChanged: c.ref.read(digitsProvider.notifier).select,
    );
  }

  static Widget calendar(RowCtx c) {
    final l = c.context.l10n;
    final cal = c.ref.watch(calendarProvider);
    final preview = formatDate(
      DateTime.now(),
      lang: c.context.lang,
      calendar: cal,
      digits: c.ref.watch(digitsProvider),
    );
    return _drop<CalendarKind>(
      c,
      icon: Icons.calendar_month_outlined,
      title: l.appearanceCalendar,
      subtitle: l.appearancePreview(preview),
      value: cal,
      items: {CalendarKind.jalali: l.appearanceCalendarJalali, CalendarKind.gregorian: l.appearanceCalendarGregorian},
      onChanged: c.ref.read(calendarProvider.notifier).select,
    );
  }

  static Widget showIp(RowCtx c) => _switch(
    c,
    icon: Icons.visibility_outlined,
    title: c.context.l10n.settingsShowIp,
    value: c.ref.watch(showExitIpProvider),
    onChanged: (v) => c.ref.read(showExitIpProvider.notifier).set(on: v),
  );

  static Widget motion(RowCtx c) {
    final l = c.context.l10n;
    final m = c.ref.watch(advancedProvider).motion;
    return _drop<MotionLevel>(
      c,
      icon: Icons.animation_rounded,
      title: l.advMotion,
      subtitle: switch (m) {
        MotionLevel.full => l.advMotionFullBody,
        MotionLevel.saver => l.advMotionSaverBody,
        MotionLevel.off => l.advMotionOffBody,
      },
      value: m,
      items: {MotionLevel.full: l.advMotionFull, MotionLevel.saver: l.advMotionSaver, MotionLevel.off: l.advMotionOff},
      onChanged: c.ref.read(advancedProvider.notifier).setMotion,
    );
  }

  /// Haptics of the floating button: kept in its stored place (`fab.v1`), shown with Appearance.
  static Widget haptic(RowCtx c) => _switch(
    c,
    icon: Icons.vibration_rounded,
    title: c.context.l10n.fabHaptic,
    value: c.ref.watch(fabSettingsProvider).haptic,
    onChanged: (v) => _setFab(c.ref, (s) => s.copyWith(haptic: v)),
  );

  // ---- 7. Notifications
  static Widget notifSystem(RowCtx c) {
    final l = c.context.l10n;
    return _link(
      c,
      icon: Icons.notifications_outlined,
      title: l.androidNotifications,
      subtitle: l.androidNotificationsBody,
      onTap: () => c.ref.read(androidFeaturesProvider).openNotificationSettings(),
    );
  }

  /// Live upload / download speed in the connection notification (off by default: keeps the core reporting in the
  /// background, every few seconds).
  static Widget notifSpeeds(RowCtx c) => _switch(
    c,
    icon: Icons.speed_rounded,
    title: c.context.l10n.notifSpeeds,
    subtitle: c.context.l10n.notifSpeedsBody,
    value: c.ref.watch(notificationSpeedsProvider),
    onChanged: (v) => c.ref.read(notificationSpeedsProvider.notifier).set(on: v),
  );

  // ---- 8. Security and privacy
  static Widget lock(RowCtx c) {
    final l = c.context.l10n;
    return _switch(
      c,
      icon: Icons.fingerprint_rounded,
      title: l.secLock,
      subtitle: l.secLockBody,
      value: c.ref.watch(securityProvider).appLock,
      onChanged: (v) async {
        final ok = await c.ref.read(securityProvider.notifier).setAppLock(v, l.secLockTitle);
        if (!ok && c.context.mounted) {
          ScaffoldMessenger.of(c.context).showSnackBar(SnackBar(content: Text(l.secLockFailed)));
        }
      },
    );
  }

  static Widget screen(RowCtx c) => _switch(
    c,
    icon: Icons.screenshot_monitor_outlined,
    title: c.context.l10n.secScreen,
    subtitle: c.context.l10n.secScreenBody,
    value: c.ref.watch(securityProvider).secureScreen,
    onChanged: c.ref.read(securityProvider.notifier).setSecureScreen,
  );

  static Widget shopSecure(RowCtx c) => _switch(
    c,
    icon: Icons.screenshot_monitor_outlined,
    title: c.context.l10n.shopSecureScreens,
    subtitle: c.context.l10n.shopSecureScreensBody,
    value: c.ref.watch(shopSecureScreensProvider),
    onChanged: (v) => c.ref.read(shopSecureScreensProvider.notifier).set(on: v),
  );

  static Widget shopLock(RowCtx c) {
    final l = c.context.l10n;
    return _switch(
      c,
      icon: Icons.lock_person_outlined,
      title: l.shopLockAccount,
      subtitle: l.shopLockAccountBody,
      value: c.ref.watch(shopAccountLockProvider),
      onChanged: (v) async {
        final ok = await c.ref.read(shopAccountLockProvider.notifier).set(on: v, title: l.shopLockPrompt);
        if (!ok && c.context.mounted) {
          ScaffoldMessenger.of(c.context).showSnackBar(SnackBar(content: Text(l.secLockFailed)));
        }
      },
    );
  }

  static Widget privacy(RowCtx c) => _link(
    c,
    icon: Icons.privacy_tip_outlined,
    title: c.context.l10n.aboutPrivacyTitle,
    subtitle: c.context.l10n.settingsPrivacyBody,
    onTap: () => _open(c.context, const PrivacyScreen()),
  );

  static Widget leak(RowCtx c) => _link(
    c,
    icon: Icons.policy_outlined,
    title: c.context.l10n.leakTitle,
    onTap: () => _open(c.context, const LeakTestScreen()),
  );

  // ---- 9. Data and backup
  static Widget backup(RowCtx c) => _link(
    c,
    icon: Icons.backup_outlined,
    title: c.context.l10n.settingsBackup,
    onTap: () => _open(c.context, const BackupScreen()),
  );

  static Widget stats(RowCtx c) => _link(
    c,
    icon: Icons.bar_chart_rounded,
    title: c.context.l10n.navStats,
    subtitle: c.context.l10n.statsReset,
    onTap: () => _open(c.context, const StatsScreen()),
  );

  // ---- 10. Support and about
  static Widget about(RowCtx c) => _link(
    c,
    icon: Icons.info_outline_rounded,
    title: c.context.l10n.settingsAbout,
    subtitle: c.context.l10n.aboutReportProblem,
    onTap: () => _open(c.context, const AboutScreen()),
  );

  static Widget logs(RowCtx c) => _link(
    c,
    icon: Icons.receipt_long_outlined,
    title: c.context.l10n.logsTitle,
    subtitle: c.context.l10n.logsRowBody,
    onTap: () => _open(c.context, const LogsScreen()),
  );
}
