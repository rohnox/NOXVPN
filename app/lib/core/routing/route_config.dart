import '../protocols/protocol_settings.dart';
import '../share/proxy_share.dart';
import 'net_settings.dart';

/// Rule lists shipped in assets/rules (source format; the core reads the same files the
/// "why?" screen reads, so both always agree).
const ruleSetIranSites = 'geosite-ir';
const ruleSetIranIps = 'geoip-ir';
const ruleSetAds = 'geosite-ads';
const ruleSetFiles = [ruleSetIranSites, ruleSetIranIps, ruleSetAds];

/// What the tunnel config needs besides the servers.
class NetOptions {
  const NetOptions({
    this.settings = const NetSettings(),
    this.rulesDir,
    this.protocols = const ProtocolSettings(),
    this.share = const ShareSettings(),
    this.delayUrl = 'https://cp.cloudflare.com/generate_204',
  });

  final NetSettings settings;

  /// Settings > Test addresses: what the automatic group requests through each server.
  final String delayUrl;

  /// Settings > Protocol settings (WireGuard / OpenVPN / Hysteria2 / TUIC overrides).
  final ProtocolSettings protocols;

  /// Settings > Share proxy (SOCKS5 / HTTP for other devices on the same network).
  final ShareSettings share;

  /// Folder holding `<rule set>.json` on the phone; null = "rules" (desktop tools).
  final String? rulesDir;
}

/// Pieces of the sing-box config that depend on routing / DNS / connection settings.
class RouteConfig {
  RouteConfig(this.opts, {required this.proxyTag, required this.directTag, this.systemDomains = const []});

  final NetOptions opts;
  final String proxyTag;
  final String directTag;

  /// Names that must be resolved by the phone's own DNS (Xray servers' hostnames).
  final List<String> systemDomains;

  NetSettings get _s => opts.settings;
  RoutingProfile get _p => _s.profile;
  ConnSettings get _c => _s.conn;

  Iterable<RouteRule> get _rules => _p.rules.where((r) => r.enabled && (r.isList || r.value.isNotEmpty));

  bool get usesIran => _p.mode == RoutingMode.smart || _rules.any((r) => r.type == RuleType.iran);
  bool get usesAds => _p.blockAds || _rules.any((r) => r.type == RuleType.ads);

  List<String> get ruleSetsUsed => [
    if (usesIran) ...[ruleSetIranSites, ruleSetIranIps],
    if (usesAds) ruleSetAds,
  ];

  String _path(String tag) => '${opts.rulesDir ?? 'rules'}/$tag.json';

  List<Map<String, Object?>> get ruleSets => [
    for (final t in ruleSetsUsed) {'type': 'local', 'tag': t, 'format': 'source', 'path': _path(t)},
  ];

  Map<String, Object?> _action(RuleAction a) => switch (a) {
    RuleAction.proxy => {'outbound': proxyTag},
    RuleAction.direct => {'outbound': directTag},
    RuleAction.block => {'action': 'reject'},
  };

  Map<String, Object?> _match(RouteRule r) => switch (r.type) {
    RuleType.domain => {
      'domain': [r.value],
    },
    RuleType.suffix => {
      'domain_suffix': [r.value],
    },
    RuleType.keyword => {
      'domain_keyword': [r.value],
    },
    RuleType.cidr => {
      'ip_cidr': [r.value],
    },
    RuleType.iran => {
      'rule_set': [ruleSetIranSites, ruleSetIranIps],
    },
    RuleType.ads => {
      'rule_set': [ruleSetAds],
    },
  };

  /// Order = priority: local network, then the user's rules top to bottom, then ads, then
  /// the mode. The first rule that matches wins.
  List<Map<String, Object?>> get routeRules => [
    if (_c.sniff) {'action': 'sniff'},
    {'protocol': 'dns', 'action': 'hijack-dns'},
    if (_s.dns.fakeIp) {'action': 'resolve'},
    if (_c.ipv6 == Ipv6Mode.disable) {'ip_version': 6, 'action': 'reject'},
    if (_c.lanDirect) {'ip_is_private': true, 'outbound': directTag},
    for (final r in _rules) {..._match(r), ..._action(r.action)},
    if (_p.blockAds)
      {
        'rule_set': [ruleSetAds],
        'action': 'reject',
      },
    if (_p.mode == RoutingMode.smart)
      {
        'rule_set': [ruleSetIranSites, ruleSetIranIps],
        'outbound': directTag,
      },
  ];

  String get routeFinal => _p.mode == RoutingMode.direct ? directTag : proxyTag;

  Map<String, Object?> _server(DnsPreset p, String tag, {String? detour}) => {
    'type': p.type,
    'tag': tag,
    'server': p.server,
    if (p.path != null) 'path': p.path,
    'detour': ?detour,
    if (p.type != 'udp' && !_isIp(p.server)) 'domain_resolver': 'system',
  };

  static bool _isIp(String s) => RegExp(r'^(\d{1,3}(\.\d{1,3}){3}|[0-9a-fA-F:]*:[0-9a-fA-F:]*)$').hasMatch(s);

  /// remote = the chosen DNS, through the VPN; local = DNS for direct traffic; system = the
  /// phone's DNS for the servers' own names.
  Map<String, Object?> get dns {
    final d = _s.dns;
    final direct = d.directServer;
    final domainRules = [
      for (final r in _rules)
        if (r.type != RuleType.cidr) r,
    ];
    final directMode = _p.mode == RoutingMode.direct;
    final rules = _dnsRules(d, domainRules, directMode);
    return {
      'servers': [
        _server(d.remoteServer, 'remote', detour: proxyTag),
        if (direct == null) {'type': 'local', 'tag': 'local'} else _server(direct, 'local'),
        {'type': 'local', 'tag': 'system'},
        if (d.fakeIp) {'type': 'fakeip', 'tag': 'fakeip', 'inet4_range': '198.18.0.0/15', 'inet6_range': 'fc00::/18'},
      ],
      if (rules.isNotEmpty) 'rules': rules,
      'final': directMode ? 'local' : 'remote',
      'strategy': switch (_c.ipv6) {
        Ipv6Mode.disable => 'ipv4_only',
        Ipv6Mode.prefer => 'prefer_ipv6',
        Ipv6Mode.allow => 'prefer_ipv4',
      },
    };
  }

  List<Map<String, Object?>> _dnsRules(DnsSettings d, List<RouteRule> domainRules, bool directMode) => [
    if (systemDomains.isNotEmpty) {'domain': systemDomains, 'server': 'system'},
    for (final r in domainRules)
      {
        ...(r.type == RuleType.iran
            ? {
                'rule_set': [ruleSetIranSites],
              }
            : _match(r)),
        ...switch (r.action) {
          RuleAction.proxy => {'server': d.fakeIp ? 'fakeip' : 'remote'},
          RuleAction.direct => {'server': 'local'},
          RuleAction.block => {'action': 'reject'},
        },
      },
    if (_p.blockAds)
      {
        'rule_set': [ruleSetAds],
        'action': 'reject',
      },
    if (_p.mode == RoutingMode.smart)
      {
        'rule_set': [ruleSetIranSites],
        'server': 'local',
      },
    if (d.fakeIp && !directMode)
      {
        'query_type': ['A', 'AAAA'],
        'server': 'fakeip',
      },
  ];

  /// Per-app split for the TUN inbound (Android applies it in VpnService).
  Map<String, Object?> get tunApps => switch (_s.appMode) {
    AppSplitMode.include when _s.apps.isNotEmpty => {'include_package': _s.apps},
    AppSplitMode.exclude when _s.apps.isNotEmpty => {'exclude_package': _s.apps},
    _ => const {},
  };

  int get mtu => _c.mtu;
  String get stack => _c.stack.name;
}
