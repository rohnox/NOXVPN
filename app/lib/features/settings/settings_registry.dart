import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/settings/providers.dart';
import '../../l10n/gen/app_localizations.dart';
import 'settings_rows.dart';

/// The ten groups of the Settings tab, in the order they are shown.
enum SettingGroup { account, connection, routing, cores, floating, appearance, notifications, security, data, support }

String groupTitle(AppLocalizations l, SettingGroup g) => switch (g) {
  SettingGroup.account => l.groupAccount,
  SettingGroup.connection => l.settingsConnection,
  SettingGroup.routing => l.groupRouting,
  SettingGroup.cores => l.groupCores,
  SettingGroup.floating => l.fabTitle,
  SettingGroup.appearance => l.groupAppearance,
  SettingGroup.notifications => l.groupNotifications,
  SettingGroup.security => l.settingsSecurity,
  SettingGroup.data => l.groupData,
  SettingGroup.support => l.groupSupport,
};

String groupSummary(AppLocalizations l, SettingGroup g) => switch (g) {
  SettingGroup.account => l.groupAccountBody,
  SettingGroup.connection => l.groupConnectionBody,
  SettingGroup.routing => l.groupRoutingBody,
  SettingGroup.cores => l.groupCoresBody,
  SettingGroup.floating => l.fabTitleBody,
  SettingGroup.appearance => l.groupAppearanceBody,
  SettingGroup.notifications => l.groupNotificationsBody,
  SettingGroup.security => l.groupSecurityBody,
  SettingGroup.data => l.groupDataBody,
  SettingGroup.support => l.groupSupportBody,
};

IconData groupIcon(SettingGroup g) => switch (g) {
  SettingGroup.account => Icons.account_circle_outlined,
  SettingGroup.connection => Icons.link_rounded,
  SettingGroup.routing => Icons.alt_route_rounded,
  SettingGroup.cores => Icons.memory_rounded,
  SettingGroup.floating => Icons.touch_app_rounded,
  SettingGroup.appearance => Icons.palette_outlined,
  SettingGroup.notifications => Icons.notifications_outlined,
  SettingGroup.security => Icons.lock_outline_rounded,
  SettingGroup.data => Icons.backup_outlined,
  SettingGroup.support => Icons.help_outline_rounded,
};

/// What a row builder needs. [badge] is the "Advanced" tag (null on Simple rows).
class RowCtx {
  const RowCtx(this.context, this.ref, this.badge);

  final BuildContext context;
  final WidgetRef ref;
  final String? badge;
}

typedef RowBuilder = Widget Function(RowCtx c);
typedef Text0 = String Function(AppLocalizations l);

/// One visible row (or a small widget that is a row in spirit) of a group page. A row is rendered in
/// exactly ONE group. Rows with the same [block] sit in one rounded card.
class SettingRow {
  const SettingRow(
    this.id,
    this.group,
    this.build, {
    this.block = 0,
    this.blockLabel,
    this.blockNote,
    this.advanced = false,
    this.standalone = false,
    this.available,
  });

  final String id;
  final SettingGroup group;
  final RowBuilder build;
  final int block;

  /// Label above the card; given on the first row of a block.
  final Text0? blockLabel;

  /// Small text below the card; given on the first row of a block.
  final Text0? blockNote;

  /// Shown only in Advanced mode (search and "open from search" still reach it).
  final bool advanced;

  /// Builds its own card / control instead of one row inside the block's card.
  final bool standalone;

  /// null = always. Used for rows that exist only while a feature is open (the shop).
  final bool Function(WidgetRef ref)? available;
}

/// One searchable setting. It points at the row of the group page that shows it ([row]); a row that
/// opens a detail screen has one entry per setting inside that screen. [storage] lists the stored
/// keys (docs/settings-inventory.md) so a test can prove none was dropped.
class SettingEntry {
  const SettingEntry(this.key, this.row, this.title, {this.body, this.storage = const []});

  final String key;
  final String row;
  final Text0 title;
  final Text0? body;
  final List<String> storage;
}

const _g = SettingGroup.values;

SettingRow _row(
  String id,
  SettingGroup group,
  RowBuilder build, {
  int block = 0,
  Text0? label,
  Text0? note,
  bool adv = false,
  bool standalone = false,
  bool Function(WidgetRef ref)? available,
}) => SettingRow(
  id,
  group,
  build,
  block: block,
  blockLabel: label,
  blockNote: note,
  advanced: adv,
  standalone: standalone,
  available: available,
);

/// Every row of every group page, in display order (single owner: each id appears once).
final List<SettingRow> settingRows = [
  // 1. Account and subscription
  _row('subs', SettingGroup.account, Rows.subs),
  _row('globeOrigin', SettingGroup.account, Rows.globeOrigin),
  _row('sendDevice', SettingGroup.account, Rows.sendDevice, block: 1),
  _row('thisDevice', SettingGroup.account, Rows.thisDevice, block: 1),
  _row('showInfo', SettingGroup.account, Rows.showInfo, adv: true),
  _row('ipEndpoints', SettingGroup.account, Rows.ipEndpoints, adv: true),
  _row('noxApiUrl', SettingGroup.account, Rows.noxApiUrl, adv: true),
  _row('orders', SettingGroup.account, Rows.orders, adv: true, available: (ref) => ref.watch(shopEnabledProvider)),
  // 2. Connection
  _row('kill', SettingGroup.connection, Rows.kill),
  _row('alwaysOn', SettingGroup.connection, Rows.alwaysOn, note: (l) => l.alwaysOnBody),
  _row('boot', SettingGroup.connection, Rows.boot),
  _row(
    'failoverAttempts',
    SettingGroup.connection,
    Rows.failoverAttempts,
    block: 1,
    label: (l) => l.failoverTitle,
    note: (l) => l.failoverBody,
    adv: true,
  ),
  _row('failoverSeconds', SettingGroup.connection, Rows.failoverSeconds, block: 1, adv: true),
  _row('openWifi', SettingGroup.connection, Rows.openWifi, block: 2, adv: true),
  _row('battery', SettingGroup.connection, Rows.battery, block: 3, label: (l) => l.advBattery, adv: true),
  _row('delayUrl', SettingGroup.connection, Rows.delayUrl, block: 4, adv: true),
  _row('share', SettingGroup.connection, Rows.share, block: 4, adv: true),
  _row('qsTile', SettingGroup.connection, Rows.qsTile, block: 5, label: (l) => l.androidQuick, adv: true),
  _row('qsWidget', SettingGroup.connection, Rows.qsWidget, block: 5, adv: true),
  _row('qsShortcut', SettingGroup.connection, Rows.qsShortcut, block: 5, adv: true),
  // 3. Routing and DNS
  _row('routing', SettingGroup.routing, Rows.routing),
  _row('apps', SettingGroup.routing, Rows.apps),
  _row('dns', SettingGroup.routing, Rows.dns),
  _row('ipv6', SettingGroup.routing, Rows.ipv6, block: 1, adv: true),
  _row('lan', SettingGroup.routing, Rows.lan, block: 1, adv: true),
  _row('routingReset', SettingGroup.routing, Rows.routingReset, block: 2, adv: true, standalone: true),
  // 4. Cores and protocols
  _row('coreLog', SettingGroup.cores, Rows.coreLog, adv: true),
  _row('stack', SettingGroup.cores, Rows.stack, block: 1, adv: true),
  _row('mtu', SettingGroup.cores, Rows.mtu, block: 1, adv: true),
  _row('sniff', SettingGroup.cores, Rows.sniff, block: 1, adv: true),
  _row('anti', SettingGroup.cores, Rows.anti, block: 2, label: (l) => l.antiTitle, adv: true, standalone: true),
  _row('protocols', SettingGroup.cores, Rows.protocols, block: 3, adv: true),
  _row('coresReset', SettingGroup.cores, Rows.coresReset, block: 4, adv: true, standalone: true),
  // 5. Floating button
  _row('fabUseFloating', SettingGroup.floating, Rows.fabUseFloating),
  _row('fabSize', SettingGroup.floating, Rows.fabSize, block: 1, standalone: true),
  _row('fabFixed', SettingGroup.floating, Rows.fabFixed, block: 2, adv: true),
  _row('fabSnap', SettingGroup.floating, Rows.fabSnap, block: 2, adv: true),
  _row('fabMargin', SettingGroup.floating, Rows.fabMargin, block: 2, adv: true),
  _row('fabDim', SettingGroup.floating, Rows.fabDim, block: 3, adv: true, standalone: true),
  _row('fabPing', SettingGroup.floating, Rows.fabPing, block: 4),
  _row('fabConfirm', SettingGroup.floating, Rows.fabConfirm, block: 4, adv: true),
  _row('fabEverywhere', SettingGroup.floating, Rows.fabEverywhere, block: 4, adv: true),
  _row('fabReset', SettingGroup.floating, Rows.fabReset, block: 5, standalone: true),
  // 6. Appearance and language
  _row('theme', SettingGroup.appearance, Rows.theme),
  _row('language', SettingGroup.appearance, Rows.language),
  _row('digits', SettingGroup.appearance, Rows.digits),
  _row('calendar', SettingGroup.appearance, Rows.calendar),
  _row('showIp', SettingGroup.appearance, Rows.showIp, block: 1, adv: true),
  _row('motion', SettingGroup.appearance, Rows.motion, block: 1, adv: true),
  _row('haptic', SettingGroup.appearance, Rows.haptic, block: 1, adv: true),
  // 7. Notifications
  _row('notifSystem', SettingGroup.notifications, Rows.notifSystem),
  _row('notifSpeeds', SettingGroup.notifications, Rows.notifSpeeds, adv: true),
  // 8. Security and privacy
  _row('lock', SettingGroup.security, Rows.lock),
  _row('screen', SettingGroup.security, Rows.screen),
  _row(
    'shopSecure',
    SettingGroup.security,
    Rows.shopSecure,
    adv: true,
    available: (ref) => ref.watch(shopEnabledProvider),
  ),
  _row('shopLock', SettingGroup.security, Rows.shopLock, adv: true, available: (ref) => ref.watch(shopEnabledProvider)),
  _row('privacy', SettingGroup.security, Rows.privacy),
  _row('leak', SettingGroup.security, Rows.leak, adv: true),
  // 9. Data and backup
  _row('backup', SettingGroup.data, Rows.backup),
  _row('stats', SettingGroup.data, Rows.stats),
  // 10. Support and about
  _row('about', SettingGroup.support, Rows.about),
  _row('logs', SettingGroup.support, Rows.logs, adv: true),
];

SettingEntry _e(String key, String row, Text0 title, {Text0? body, List<String> storage = const []}) =>
    SettingEntry(key, row, title, body: body, storage: storage);

/// Every setting the user can change, for search. Titles and descriptions are the same strings the
/// rows show. `storage` entries use the keys of docs/settings-inventory.md (`net.v1.dns.remote` is the
/// field `dns.remote` inside the `net.v1` value; `db:` marks a database column).
final List<SettingEntry> settingEntries = [
  // account
  _e('subs.list', 'subs', (l) => l.subsTitle, body: (l) => l.subsAdd, storage: ['db:subscriptions']),
  _e(
    'subs.autoUpdate',
    'subs',
    (l) => l.subsAutoUpdate,
    storage: ['db:subscriptions.auto_update', 'db:subscriptions.user_hours'],
  ),
  _e(
    'globe.origin',
    'globeOrigin',
    (l) => l.settingsGlobeOrigin,
    body: (l) => l.settingsGlobeOriginBody,
    storage: ['globe.origin'],
  ),
  _e(
    'sub.sendDevice',
    'sendDevice',
    (l) => l.settingsSendDevice,
    body: (l) => l.settingsSendDeviceBody,
    storage: ['sub.sendDevice'],
  ),
  _e('device.info', 'thisDevice', (l) => l.settingsThisDevice, body: (l) => l.thisDeviceCopy),
  _e(
    'servers.showInfo',
    'showInfo',
    (l) => l.settingsShowInfoEntries,
    body: (l) => l.settingsShowInfoEntriesBody,
    storage: ['servers.showInfo'],
  ),
  _e('probe.ip', 'ipEndpoints', (l) => l.testUrlsIp, body: (l) => l.testUrlsIpHint, storage: ['probe.v1.ip']),
  _e('probe.ip2', 'ipEndpoints', (l) => l.testUrlsIpFallback, storage: ['probe.v1.ip2']),
  _e('nox.apiBaseUrl', 'noxApiUrl', (_) => 'NOX API URL', storage: ['nox.apiBaseUrl']),
  _e('store.orders', 'orders', (l) => l.storeMyOrders),
  // connection
  _e(
    'conn.killSwitch',
    'kill',
    (l) => l.settingsKillSwitch,
    body: (l) => l.killSwitchBody,
    storage: ['net.v1.conn.killSwitch'],
  ),
  _e('alwaysOn', 'alwaysOn', (l) => l.alwaysOnTitle, body: (l) => l.androidAlwaysOnBody),
  _e('sec.boot', 'boot', (l) => l.secBoot, body: (l) => l.secBootBody, storage: ['sec.boot']),
  _e(
    'failover.attempts',
    'failoverAttempts',
    (l) => l.failoverAttempts,
    body: (l) => l.failoverAttemptsBody,
    storage: ['failover.attempts'],
  ),
  _e(
    'failover.seconds',
    'failoverSeconds',
    (l) => l.failoverTimeout,
    body: (l) => l.failoverTimeoutBody,
    storage: ['failover.seconds'],
  ),
  _e('adv.wifi', 'openWifi', (l) => l.advOpenWifi, body: (l) => l.advOpenWifiBody, storage: ['adv.wifi']),
  _e('battery', 'battery', (l) => l.advBackground, body: (l) => l.advSamsungHint),
  _e('probe.delay', 'delayUrl', (l) => l.testUrlsDelay, body: (l) => l.testUrlsDelayHint, storage: ['probe.v1.delay']),
  _e('share.enabled', 'share', (l) => l.shareOn, body: (l) => l.shareIntro, storage: ['share.v1.enabled']),
  _e('share.port', 'share', (l) => l.sharePort, storage: ['share.v1.port']),
  _e('share.auth', 'share', (l) => l.sharePassword, body: (l) => l.sharePasswordBody, storage: ['share.v1.auth']),
  _e('qs.tile', 'qsTile', (l) => l.androidTile, body: (l) => l.androidTileBody),
  _e('qs.widget', 'qsWidget', (l) => l.androidWidget, body: (l) => l.androidWidgetBody),
  _e('qs.shortcut', 'qsShortcut', (l) => l.androidShortcut, body: (l) => l.androidShortcutBody),
  // routing and DNS
  _e(
    'routing.mode',
    'routing',
    (l) => l.routingMode,
    body: (l) => l.settingsRoutingBody,
    storage: ['net.v1.profile.mode'],
  ),
  _e('routing.profiles', 'routing', (l) => l.routingProfile, storage: ['net.v1.profiles', 'net.v1.activeProfile']),
  _e('routing.rules', 'routing', (l) => l.routingRules, storage: ['net.v1.profile.rules']),
  _e(
    'routing.blockAds',
    'routing',
    (l) => l.routingBlockAds,
    body: (l) => l.routingBlockAdsBody,
    storage: ['net.v1.profile.blockAds'],
  ),
  _e('apps.split', 'apps', (l) => l.appsTitle, body: (l) => l.appsOffBody, storage: ['net.v1.appMode', 'net.v1.apps']),
  _e('dns.remote', 'dns', (l) => l.dnsRemote, body: (l) => l.dnsRemoteBody, storage: ['net.v1.dns.remote']),
  _e('dns.direct', 'dns', (l) => l.dnsDirect, body: (l) => l.dnsDirectBody, storage: ['net.v1.dns.customDirect']),
  _e('dns.fakeIp', 'dns', (l) => l.dnsFakeIp, body: (l) => l.dnsFakeIpBody, storage: ['net.v1.dns.fakeIp']),
  _e('conn.ipv6', 'ipv6', (l) => l.connIpv6, body: (l) => l.connIpv6Body, storage: ['net.v1.conn.ipv6']),
  _e('conn.lan', 'lan', (l) => l.connLan, body: (l) => l.connLanBody, storage: ['net.v1.conn.lanDirect']),
  // cores and protocols
  _e('adv.log', 'coreLog', (l) => l.advDetailedLog, body: (l) => l.advDetailedLogBody, storage: ['adv.log']),
  _e('conn.stack', 'stack', (l) => l.connStack, body: (l) => l.connStackBody, storage: ['net.v1.conn.stack']),
  _e('conn.mtu', 'mtu', mtuTitle, storage: ['net.v1.conn.mtu']),
  _e('conn.sniff', 'sniff', (l) => l.connSniff, body: (l) => l.connSniffBody, storage: ['net.v1.conn.sniff']),
  _e('anti.auto', 'anti', (l) => l.antiAuto, body: (l) => l.antiAutoBody),
  _e(
    'anti.fragment',
    'anti',
    (l) => l.antiFragment,
    body: (l) => l.antiFragmentBody,
    storage: ['net.v1.anti.fragment'],
  ),
  _e('anti.fingerprint', 'anti', (l) => l.antiFingerprint, storage: ['net.v1.anti.fingerprint']),
  _e('anti.mux', 'anti', (l) => l.antiMux, body: (l) => l.antiMuxBody, storage: ['net.v1.anti.mux']),
  _e(
    'proto.wgMtu',
    'protocols',
    (l) => '${l.protoWgMtu} (WireGuard)',
    body: (l) => l.protoWgMtuBody,
    storage: ['proto.v1.wgMtu'],
  ),
  _e(
    'proto.wgKeepalive',
    'protocols',
    (l) => '${l.protoWgKeepalive} (WireGuard)',
    body: (l) => l.protoWgKeepaliveBody,
    storage: ['proto.v1.wgKeepalive'],
  ),
  _e(
    'proto.ovpnTls',
    'protocols',
    (l) => '${l.protoOvpnTls} (OpenVPN)',
    body: (l) => l.protoOvpnTlsBody,
    storage: ['proto.v1.ovpnTlsMin'],
  ),
  _e(
    'proto.ovpnLegacy',
    'protocols',
    (l) => '${l.protoOvpnLegacy} (OpenVPN)',
    body: (l) => l.protoOvpnLegacyBody,
    storage: ['proto.v1.ovpnLegacyCerts'],
  ),
  _e(
    'proto.hy2Down',
    'protocols',
    (l) => '${l.protoHy2Down} (Hysteria2)',
    body: (l) => l.protoHy2Body,
    storage: ['proto.v1.hy2Down'],
  ),
  _e('proto.hy2Up', 'protocols', (l) => '${l.protoHy2Up} (Hysteria2)', storage: ['proto.v1.hy2Up']),
  _e('proto.tuicCc', 'protocols', (l) => '${l.protoTuicCc} (TUIC)', storage: ['proto.v1.tuicCongestion']),
  _e('proto.tuicUdp', 'protocols', (l) => '${l.protoTuicUdp} (TUIC)', storage: ['proto.v1.tuicUdpRelay']),
  // floating button
  _e('fab.floating', 'fabUseFloating', (l) => l.fabTitle, storage: ['fab.v1.floating']),
  _e('fab.size', 'fabSize', (l) => l.fabSize, storage: ['fab.v1.size']),
  _e('fab.fixed', 'fabFixed', (l) => l.fabFixed, body: (l) => l.fabFixedBody, storage: ['fab.v1.fixed']),
  _e('fab.snap', 'fabSnap', (l) => l.fabSnap, storage: ['fab.v1.snap']),
  _e('fab.margin', 'fabMargin', (l) => l.fabSnapMargin, storage: ['fab.v1.margin']),
  _e('fab.dim', 'fabDim', (l) => l.fabAutoDim, storage: ['fab.v1.dim']),
  _e('fab.ping', 'fabPing', (l) => l.fabShowPing, storage: ['fab.v1.ping']),
  _e('fab.confirm', 'fabConfirm', (l) => l.fabConfirmDisconnect, storage: ['fab.v1.confirm']),
  _e(
    'fab.all',
    'fabEverywhere',
    (l) => l.fabShowEverywhere,
    body: (l) => l.fabShowEverywhereBody,
    storage: ['fab.v1.all'],
  ),
  _e('fab.position', 'fabReset', (l) => l.fabReset, storage: ['fab.v1.fx', 'fab.v1.fy', 'fab.v1.placed']),
  // appearance and language
  _e('theme', 'theme', (l) => l.settingsTheme, body: (l) => l.themeNote, storage: ['theme']),
  _e('locale', 'language', (l) => l.settingsLanguage, storage: ['locale']),
  _e('digits', 'digits', (l) => l.appearanceDigits, storage: ['digits']),
  _e('calendar', 'calendar', (l) => l.appearanceCalendar, storage: ['calendar']),
  _e('home.showIp', 'showIp', (l) => l.settingsShowIp, storage: ['home.showIp']),
  _e('adv.motion', 'motion', (l) => l.advMotion, body: (l) => l.advMotionFullBody, storage: ['adv.motion']),
  _e('fab.haptic', 'haptic', (l) => l.fabHaptic, storage: ['fab.v1.haptic']),
  // notifications
  _e('notif.system', 'notifSystem', (l) => l.androidNotifications, body: (l) => l.androidNotificationsBody),
  _e('notif.speeds', 'notifSpeeds', (l) => l.notifSpeeds, body: (l) => l.notifSpeedsBody, storage: ['notif.speeds']),
  // security and privacy
  _e('sec.lock', 'lock', (l) => l.secLock, body: (l) => l.secLockBody, storage: ['sec.lock']),
  _e('sec.screen', 'screen', (l) => l.secScreen, body: (l) => l.secScreenBody, storage: ['sec.screen']),
  _e(
    'shop.secure',
    'shopSecure',
    (l) => l.shopSecureScreens,
    body: (l) => l.shopSecureScreensBody,
    storage: ['shop.secure'],
  ),
  _e('shop.lock', 'shopLock', (l) => l.shopLockAccount, body: (l) => l.shopLockAccountBody, storage: ['shop.lock']),
  _e('privacy', 'privacy', (l) => l.aboutPrivacyTitle, body: (l) => l.settingsPrivacyBody),
  _e('leak', 'leak', (l) => l.leakTitle, body: (l) => l.leakIntroOn),
  // data and backup
  _e('backup', 'backup', (l) => l.settingsBackup, body: (l) => l.backupBody),
  _e('stats', 'stats', (l) => l.navStats, body: (l) => l.statsReset),
  // support and about
  _e('about', 'about', (l) => l.settingsAbout, body: (l) => l.aboutReportProblem),
  _e('logs', 'logs', (l) => l.logsTitle, body: (l) => l.logsRowBody),
];

/// The MTU entry's title without its number ("MTU: 9000" -> "MTU").
String mtuTitle(AppLocalizations l) => l.connMtu('').replaceAll(RegExp(r'[:：]\s*$'), '').trim();

/// Keys that are stored but have no control: [home.globeStyle] has one value so far, [anti.fallback]
/// is switched together with the "Automatic" anti-censorship row. They stay stored untouched.
const hiddenStorageKeys = {'home.globeStyle', 'net.v1.anti.fallback'};

/// Stored by the Servers screen (one switch per subscription), not by Settings.
const externalStorageKeys = {'db:subscriptions.failover'};

SettingRow rowById(String id) => settingRows.firstWhere((r) => r.id == id);

/// The entries whose title or description contains [query] (lower-cased match), rows that are not
/// available right now left out.
List<SettingEntry> searchEntries(AppLocalizations l, String query, {bool Function(SettingRow row)? available}) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  bool hit(String? s) => s != null && s.toLowerCase().contains(q);
  return [
    for (final e in settingEntries)
      if ((available?.call(rowById(e.row)) ?? true) && (hit(e.title(l)) || hit(e.body?.call(l)))) e,
  ];
}

/// The groups whose title or summary contains [query].
List<SettingGroup> searchGroups(AppLocalizations l, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  return [
    for (final g in _g)
      if (groupTitle(l, g).toLowerCase().contains(q) || groupSummary(l, g).toLowerCase().contains(q)) g,
  ];
}
