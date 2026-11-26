/// Everything the user chooses about routing, DNS and the connection (phase 3).
/// Stored as one versioned JSON value; unknown or broken values fall back to defaults.
library;

import 'dart:convert';

enum RoutingMode { global, smart, direct }

enum RuleAction { proxy, direct, block }

/// domain = exact name, suffix = name and its subdomains, keyword = part of the name,
/// cidr = IP or range (v4/v6), iran / ads = ready-made lists shipped with the app.
enum RuleType { domain, suffix, keyword, cidr, iran, ads }

enum AppSplitMode { off, include, exclude }

enum Ipv6Mode { allow, prefer, disable }

enum TunStack { mixed, system, gvisor }

T _enum<T extends Enum>(List<T> values, Object? name, T fallback) =>
    values.where((v) => v.name == name).firstOrNull ?? fallback;

class RouteRule {
  const RouteRule({required this.id, required this.type, this.value = '', required this.action, this.enabled = true});

  factory RouteRule.fromJson(Map<String, dynamic> j) => RouteRule(
    id: j['id'] as String? ?? '',
    type: _enum(RuleType.values, j['type'], RuleType.suffix),
    value: j['value'] as String? ?? '',
    action: _enum(RuleAction.values, j['action'], RuleAction.proxy),
    enabled: j['enabled'] as bool? ?? true,
  );

  final String id;
  final RuleType type;
  final String value;
  final RuleAction action;
  final bool enabled;

  bool get isList => type == RuleType.iran || type == RuleType.ads;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'value': value,
    'action': action.name,
    'enabled': enabled,
  };

  RouteRule copyWith({RuleType? type, String? value, RuleAction? action, bool? enabled}) => RouteRule(
    id: id,
    type: type ?? this.type,
    value: value ?? this.value,
    action: action ?? this.action,
    enabled: enabled ?? this.enabled,
  );
}

class RoutingProfile {
  const RoutingProfile({
    required this.id,
    required this.name,
    this.mode = RoutingMode.global,
    this.rules = const [],
    this.blockAds = false,
  });

  factory RoutingProfile.fromJson(Map<String, dynamic> j) => RoutingProfile(
    id: j['id'] as String? ?? 'default',
    name: j['name'] as String? ?? '',
    mode: _enum(RoutingMode.values, j['mode'], RoutingMode.global),
    rules: [for (final r in j['rules'] as List? ?? const []) RouteRule.fromJson(r as Map<String, dynamic>)],
    blockAds: j['blockAds'] as bool? ?? false,
  );

  final String id;

  /// Empty = the built-in default profile (its name is translated in the UI).
  final String name;
  final RoutingMode mode;
  final List<RouteRule> rules;
  final bool blockAds;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'mode': mode.name,
    'rules': [for (final r in rules) r.toJson()],
    'blockAds': blockAds,
  };

  RoutingProfile copyWith({String? name, RoutingMode? mode, List<RouteRule>? rules, bool? blockAds}) => RoutingProfile(
    id: id,
    name: name ?? this.name,
    mode: mode ?? this.mode,
    rules: rules ?? this.rules,
    blockAds: blockAds ?? this.blockAds,
  );
}

/// Ready-made DNS servers. All "remote" ones are used THROUGH the VPN.
class DnsPreset {
  const DnsPreset(this.id, this.label, this.type, this.server, {this.path});

  final String id;
  final String label;

  /// sing-box server type: https / tls / udp
  final String type;
  final String server;
  final String? path;
}

const dnsPresets = [
  DnsPreset('cloudflare-doh', 'Cloudflare (DoH)', 'https', '1.1.1.1'),
  DnsPreset('google-doh', 'Google (DoH)', 'https', '8.8.8.8'),
  DnsPreset('quad9-doh', 'Quad9 (DoH)', 'https', '9.9.9.9'),
  DnsPreset('adguard-doh', 'AdGuard (DoH)', 'https', '94.140.14.14'),
  DnsPreset('cloudflare-dot', 'Cloudflare (DoT)', 'tls', '1.1.1.1'),
  DnsPreset('google-dot', 'Google (DoT)', 'tls', '8.8.8.8'),
  DnsPreset('quad9-dot', 'Quad9 (DoT)', 'tls', '9.9.9.9'),
];

/// Parses a DNS address typed by the user: `https://host[/path]`, `tls://host`, `udp://ip`,
/// a bare IP (UDP). Returns null when it is not usable.
DnsPreset? parseDnsAddress(String input) {
  final s = input.trim();
  if (s.isEmpty) return null;
  final ip = RegExp(r'^(\d{1,3}(\.\d{1,3}){3}|[0-9a-fA-F:]+:[0-9a-fA-F:]*)$');
  if (ip.hasMatch(s)) return DnsPreset('custom', s, 'udp', s);
  final u = Uri.tryParse(s);
  if (u == null || u.host.isEmpty) return null;
  return switch (u.scheme) {
    'https' => DnsPreset('custom', s, 'https', u.host, path: u.path.isEmpty || u.path == '/' ? null : u.path),
    'tls' => DnsPreset('custom', s, 'tls', u.host),
    'udp' => DnsPreset('custom', s, 'udp', u.host),
    _ => null,
  };
}

class DnsSettings {
  const DnsSettings({
    this.remote = 'cloudflare-doh',
    this.customRemote = '',
    this.customDirect = '',
    this.fakeIp = false,
  });

  factory DnsSettings.fromJson(Map<String, dynamic> j) => DnsSettings(
    remote: j['remote'] as String? ?? 'cloudflare-doh',
    customRemote: j['customRemote'] as String? ?? '',
    customDirect: j['customDirect'] as String? ?? '',
    fakeIp: j['fakeIp'] as bool? ?? false,
  );

  /// A preset id or 'custom' (then [customRemote]).
  final String remote;
  final String customRemote;

  /// DNS for direct traffic (Iranian domains in smart mode). Empty = the phone's own DNS.
  final String customDirect;
  final bool fakeIp;

  DnsPreset get remoteServer =>
      (remote == 'custom' ? parseDnsAddress(customRemote) : null) ??
      dnsPresets.where((p) => p.id == remote).firstOrNull ??
      dnsPresets.first;

  DnsPreset? get directServer => customDirect.isEmpty ? null : parseDnsAddress(customDirect);

  Map<String, dynamic> toJson() => {
    'remote': remote,
    'customRemote': customRemote,
    'customDirect': customDirect,
    'fakeIp': fakeIp,
  };

  DnsSettings copyWith({String? remote, String? customRemote, String? customDirect, bool? fakeIp}) => DnsSettings(
    remote: remote ?? this.remote,
    customRemote: customRemote ?? this.customRemote,
    customDirect: customDirect ?? this.customDirect,
    fakeIp: fakeIp ?? this.fakeIp,
  );
}

class ConnSettings {
  const ConnSettings({
    this.ipv6 = Ipv6Mode.allow,
    this.mtu = 9000,
    this.stack = TunStack.mixed,
    this.sniff = true,
    this.lanDirect = true,
    this.killSwitch = false,
  });

  factory ConnSettings.fromJson(Map<String, dynamic> j) => ConnSettings(
    ipv6: _enum(Ipv6Mode.values, j['ipv6'], Ipv6Mode.allow),
    mtu: ((j['mtu'] as int?) ?? 9000).clamp(1280, 9000),
    stack: _enum(TunStack.values, j['stack'], TunStack.mixed),
    sniff: j['sniff'] as bool? ?? true,
    lanDirect: j['lanDirect'] as bool? ?? true,
    killSwitch: j['killSwitch'] as bool? ?? false,
  );

  final Ipv6Mode ipv6;
  final int mtu;
  final TunStack stack;

  /// Reads the site name from the traffic, so domain rules work for every connection.
  final bool sniff;

  /// Local network (printer, router page, …) never goes through the VPN.
  final bool lanDirect;

  /// When the server stops answering, keep the tunnel up and block traffic instead of falling
  /// back to the open internet.
  final bool killSwitch;

  Map<String, dynamic> toJson() => {
    'ipv6': ipv6.name,
    'mtu': mtu,
    'stack': stack.name,
    'sniff': sniff,
    'lanDirect': lanDirect,
    'killSwitch': killSwitch,
  };

  ConnSettings copyWith({Ipv6Mode? ipv6, int? mtu, TunStack? stack, bool? sniff, bool? lanDirect, bool? killSwitch}) =>
      ConnSettings(
        ipv6: ipv6 ?? this.ipv6,
        mtu: mtu ?? this.mtu,
        stack: stack ?? this.stack,
        sniff: sniff ?? this.sniff,
        lanDirect: lanDirect ?? this.lanDirect,
        killSwitch: killSwitch ?? this.killSwitch,
      );
}

/// uTLS fingerprints sing-box knows ('link' = keep what the config says).
const fingerprints = ['link', 'chrome', 'firefox', 'safari', 'ios', 'android', 'edge', 'random', 'randomized'];

/// Anti-censorship options (phase 4). Defaults = "automatic": only the fallback chain is on.
class AntiCensor {
  const AntiCensor({this.fallback = true, this.fragment = false, this.fingerprint = 'link', this.mux = false});

  factory AntiCensor.fromJson(Map<String, dynamic> j) => AntiCensor(
    fallback: j['fallback'] as bool? ?? true,
    fragment: j['fragment'] as bool? ?? false,
    fingerprint: fingerprints.contains(j['fingerprint']) ? j['fingerprint'] as String : 'link',
    mux: j['mux'] as bool? ?? false,
  );

  /// When the chosen server does not answer after connecting, try the next ones of the group.
  final bool fallback;

  /// Split the TLS ClientHello into several TCP segments and TLS records (sing-box `fragment`
  /// + `record_fragment`), which gets past some SNI filters.
  final bool fragment;

  /// uTLS client fingerprint for every TLS / REALITY server ('link' = the config's own).
  final String fingerprint;

  /// sing-box multiplex (h2mux). Needs a sing-box server; Xray (3x-ui) servers do not speak it.
  final bool mux;

  bool get isAuto => !fragment && fingerprint == 'link' && !mux;

  Map<String, dynamic> toJson() => {'fallback': fallback, 'fragment': fragment, 'fingerprint': fingerprint, 'mux': mux};

  AntiCensor copyWith({bool? fallback, bool? fragment, String? fingerprint, bool? mux}) => AntiCensor(
    fallback: fallback ?? this.fallback,
    fragment: fragment ?? this.fragment,
    fingerprint: fingerprint ?? this.fingerprint,
    mux: mux ?? this.mux,
  );
}

/// Applies [a] to one sing-box outbound (copy). Xray outbounds are never passed here.
Map<String, Object?> applyAntiCensor(Map<String, Object?> outbound, AntiCensor a) {
  if (a.isAuto || (!a.fragment && a.fingerprint == 'link' && !a.mux)) return outbound;
  final out = Map<String, Object?>.from(outbound);
  final tls = out['tls'];
  if (tls is Map && tls['enabled'] == true) {
    final t = Map<String, Object?>.from(tls.cast<String, Object?>());
    if (a.fragment) {
      t['fragment'] = true;
      t['record_fragment'] = true;
    }
    if (a.fingerprint != 'link') t['utls'] = {'enabled': true, 'fingerprint': a.fingerprint};
    out['tls'] = t;
  }
  final muxable = const {'vless', 'vmess', 'trojan', 'shadowsocks'}.contains(out['type']);
  // Vision (flow) and multiplex do not mix; QUIC protocols have their own streams.
  if (a.mux && muxable && (out['flow'] as String? ?? '').isEmpty) {
    out['multiplex'] = {'enabled': true, 'protocol': 'h2mux', 'max_connections': 4, 'padding': false};
  }
  return out;
}

const defaultProfileId = 'default';

class NetSettings {
  const NetSettings({
    this.profiles = const [RoutingProfile(id: defaultProfileId, name: '')],
    this.activeProfile = defaultProfileId,
    this.appMode = AppSplitMode.off,
    this.apps = const [],
    this.dns = const DnsSettings(),
    this.conn = const ConnSettings(),
    this.anti = const AntiCensor(),
  });

  static const version = 1;

  factory NetSettings.fromJson(Map<String, dynamic> j) {
    final profiles = [
      for (final p in j['profiles'] as List? ?? const []) RoutingProfile.fromJson(p as Map<String, dynamic>),
    ];
    if (!profiles.any((p) => p.id == defaultProfileId)) {
      profiles.insert(0, const RoutingProfile(id: defaultProfileId, name: ''));
    }
    final active = j['activeProfile'] as String? ?? defaultProfileId;
    return NetSettings(
      profiles: profiles,
      activeProfile: profiles.any((p) => p.id == active) ? active : defaultProfileId,
      appMode: _enum(AppSplitMode.values, j['appMode'], AppSplitMode.off),
      apps: [for (final a in j['apps'] as List? ?? const []) a as String],
      dns: DnsSettings.fromJson((j['dns'] as Map<String, dynamic>?) ?? const {}),
      conn: ConnSettings.fromJson((j['conn'] as Map<String, dynamic>?) ?? const {}),
      anti: AntiCensor.fromJson((j['anti'] as Map<String, dynamic>?) ?? const {}),
    );
  }

  /// Never throws: a broken stored value gives the defaults.
  static NetSettings decode(String? s) {
    if (s == null || s.isEmpty) return const NetSettings();
    try {
      return NetSettings.fromJson(jsonDecode(s) as Map<String, dynamic>);
    } on Object {
      return const NetSettings();
    }
  }

  final List<RoutingProfile> profiles;
  final String activeProfile;
  final AppSplitMode appMode;
  final List<String> apps;
  final DnsSettings dns;
  final ConnSettings conn;
  final AntiCensor anti;

  RoutingProfile get profile => profiles.firstWhere((p) => p.id == activeProfile, orElse: () => profiles.first);

  Map<String, dynamic> toJson() => {
    'v': version,
    'profiles': [for (final p in profiles) p.toJson()],
    'activeProfile': activeProfile,
    'appMode': appMode.name,
    'apps': apps,
    'dns': dns.toJson(),
    'conn': conn.toJson(),
    'anti': anti.toJson(),
  };

  String encode() => jsonEncode(toJson());

  NetSettings copyWith({
    List<RoutingProfile>? profiles,
    String? activeProfile,
    AppSplitMode? appMode,
    List<String>? apps,
    DnsSettings? dns,
    ConnSettings? conn,
    AntiCensor? anti,
  }) => NetSettings(
    profiles: profiles ?? this.profiles,
    activeProfile: activeProfile ?? this.activeProfile,
    appMode: appMode ?? this.appMode,
    apps: apps ?? this.apps,
    dns: dns ?? this.dns,
    conn: conn ?? this.conn,
    anti: anti ?? this.anti,
  );

  /// Replaces the active profile.
  NetSettings withProfile(RoutingProfile p) => copyWith(profiles: [for (final x in profiles) x.id == p.id ? p : x]);
}

/// Validates a rule value; returns the cleaned value or null.
String? cleanRuleValue(RuleType type, String input) {
  final v = input.trim().toLowerCase();
  switch (type) {
    case RuleType.iran:
    case RuleType.ads:
      return '';
    case RuleType.cidr:
      final m = RegExp(r'^([0-9a-f:.]+)(/(\d{1,3}))?$').firstMatch(v);
      if (m == null) return null;
      final addr = m[1]!;
      final isV4 = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(addr);
      final isV6 = !isV4 && addr.contains(':');
      if (!isV4 && !isV6) return null;
      if (isV4 && addr.split('.').any((p) => int.parse(p) > 255)) return null;
      final bits = m[3] == null ? (isV4 ? 32 : 128) : int.parse(m[3]!);
      if (bits > (isV4 ? 32 : 128)) return null;
      return '$addr/$bits';
    case RuleType.keyword:
      return RegExp(r'^[a-z0-9.\-_]+$').hasMatch(v) ? v : null;
    case RuleType.domain:
    case RuleType.suffix:
      var d = v;
      if (d.startsWith('*.')) d = d.substring(2);
      if (d.startsWith('.')) d = d.substring(1);
      final u = Uri.tryParse(d.contains('://') ? d : 'x://$d');
      d = u?.host ?? d;
      return RegExp(r'^([a-z0-9\-_]+\.)*[a-z0-9\-_]+$').hasMatch(d) && d.isNotEmpty ? d : null;
  }
}

/// Packages of well-known Iranian apps. A starting point only: the user edits the list, and any
/// installed app whose package starts with "ir." is suggested too.
const iranianApps = [
  'com.farsitel.bazaar',
  'ir.mservices.market',
  'cab.snapp.passenger',
  'taxi.tap30.passenger',
  'ir.divar',
  'com.digikala',
  'com.zoodfood.android',
  'ir.eitaa.messenger',
  'ir.resaneh1.iptv',
  'ir.nasim',
  'com.aparat',
  'ir.mci.ecareapp',
  'com.myirancell',
  'ir.alibaba',
  'com.asanpardakht.android',
];

bool looksIranian(String pkg) => iranianApps.contains(pkg) || pkg.startsWith('ir.');
