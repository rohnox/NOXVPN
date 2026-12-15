import 'dart:convert';

import '../protocols/protocol_settings.dart';
import '../routing/net_settings.dart' show AntiCensor, applyAntiCensor;
import '../routing/route_config.dart';
import '../servers/share_link.dart';
import '../share/proxy_share.dart';
import 'vless.dart';
import 'xray_config.dart';

/// URL used by sing-box's urltest (V2Box / v2rayNG-standard HTTP 204 endpoint — avoids double-TLS
/// overhead so measured latency matches V2Box accurately).
const urlTestUrl = 'http://www.gstatic.com/generate_204';

/// A switch is made only when another server is at least this much faster (anti-flapping).
const urlTestToleranceMs = 50;

const autoTag = 'auto';
const proxyTag = 'proxy';
const probeTag = 'probe';

String serverTag(int index) => 's$index';

/// Single VLESS profile (phase 1 API, kept for the add-config flow and tests).
String buildSingBoxConfig(VlessProfile p) => const JsonEncoder.withIndent('  ').convert(singBoxConfigMap(p));

Map<String, Object?> singBoxConfigMap(VlessProfile p) => tunnelConfigMap([
  ServerSpec(protocol: 'vless', name: p.name, host: p.host, port: p.port, outbound: vlessOutbound(p), link: ''),
]);

/// Full tunnel config for one or more servers.
///
/// * `proxy` selector: [selectedIndex] or, when null, the `auto` urltest group
/// * `auto`: sing-box measures every server and keeps the fastest; it only switches when
///   another one is [urlTestToleranceMs] faster
/// * TUN inbound (IPv4 + IPv6 so nothing leaks around the tunnel), mixed stack
/// * DNS over HTTPS (1.1.1.1) THROUGH the proxy; server names resolved with the phone's DNS
/// * private / LAN addresses direct, everything else through the proxy
/// * Xray-only servers ([engineXray]) are reached through [xray]'s local SOCKS bridges; their
///   server names are looked up by Xray through the system resolver, which lands in the TUN,
///   so a DNS rule sends exactly those names to the phone's own DNS (no loop through the proxy)
///
/// [net] adds the user's routing mode and rules, DNS choice, per-app split and connection
/// options (phase 3); the defaults give the behaviour described above.
String buildTunnelConfig(
  List<ServerSpec> servers, {
  int? selectedIndex,
  XrayBridge? xray,
  NetOptions net = const NetOptions(),
  Map<String, Object?>? log,
}) => const JsonEncoder.withIndent('  ').convert({
  ...tunnelConfigMap(servers, selectedIndex: selectedIndex, xray: xray, net: net),
  'log': ?log, // the app's log file (Settings > Advanced > Log), else the default
});

Map<String, Object?> tunnelConfigMap(
  List<ServerSpec> servers, {
  int? selectedIndex,
  XrayBridge? xray,
  NetOptions net = const NetOptions(),
}) {
  if (servers.isEmpty) throw ArgumentError('no servers');
  final tags = [for (var i = 0; i < servers.length; i++) serverTag(i)];
  final useAuto = selectedIndex == null && servers.length > 1;
  final rc = RouteConfig(net, proxyTag: proxyTag, directTag: 'direct', systemDomains: _xrayDomains(servers));
  // A WireGuard file with only an IPv4 address (e.g. 3x-ui: "AllowedIPs = 0.0.0.0/0") cannot carry
  // IPv6: refuse it at once (and ask DNS for IPv4 only) so apps fall back to IPv4 without waiting.
  final v4Only = servers.every(_wireGuardWithoutIpv6);
  final routeRules = [
    for (final r in rc.routeRules) ...[
      r,
      if (v4Only && r['action'] == 'hijack-dns') {'ip_version': 6, 'action': 'reject'},
    ],
  ];
  return {
    'log': {'level': 'warn', 'timestamp': false},
    'dns': {...rc.dns, if (v4Only) 'strategy': 'ipv4_only'},
    'inbounds': [
      {
        'type': 'tun',
        'tag': 'tun-in',
        // IPv6 stays in the tunnel even when "off": it is then blocked, never left outside.
        'address': ['172.19.0.1/30', 'fdfe:dcba:9876::1/126'],
        'mtu': rc.mtu,
        'auto_route': true,
        'strict_route': true,
        'stack': rc.stack,
        ...rc.tunApps,
        // proxy sharing: answers to devices on the Wi-Fi / hotspot must not enter the tunnel
        if (net.share.enabled) 'route_exclude_address': ShareSettings.lanRanges,
      },
      if (net.share.enabled) net.share.inbound(),
    ],
    'outbounds': [
      {
        'type': 'selector',
        'tag': proxyTag,
        'outbounds': [if (servers.length > 1) autoTag, ...tags],
        'default': useAuto ? autoTag : tags[(selectedIndex ?? 0).clamp(0, tags.length - 1)],
        'interrupt_exist_connections': true,
      },
      if (servers.length > 1) _urlTest(autoTag, tags, net.delayUrl),
      for (var i = 0; i < servers.length; i++)
        if (!servers[i].isEndpoint)
          {
            ...applyProtocolSettings(servers[i], _outbound(servers, i, xray, net.settings.anti), net.protocols),
            'tag': tags[i],
          },
      {'type': 'direct', 'tag': 'direct'},
      ?_wireGuardDirect(servers),
    ],
    ..._endpoints(servers, tags, net.protocols),
    'route': {
      'rules': routeRules,
      if (rc.ruleSets.isNotEmpty) 'rule_set': rc.ruleSets,
      'final': rc.routeFinal,
      'auto_detect_interface': true,
      'default_domain_resolver': 'system',
    },
  };
}

/// Config for "test mode": no tunnel, only the servers in one urltest group so the core can
/// measure the real delay through each of them while the VPN is off.
String buildProbeConfig(
  List<ServerSpec> servers, {
  XrayBridge? xray,
  AntiCensor anti = const AntiCensor(),
  ProtocolSettings protocols = const ProtocolSettings(),
  String delayUrl = urlTestUrl,
  int tagOffset = 0,
}) {
  final tags = [for (var i = 0; i < servers.length; i++) serverTag(tagOffset + i)];
  return const JsonEncoder.withIndent('  ').convert({
    'log': {'level': 'warn', 'timestamp': false},
    'dns': {
      'servers': [
        {'type': 'local', 'tag': 'local'},
      ],
    },
    'outbounds': [
      _urlTest(probeTag, tags, delayUrl),
      for (var i = 0; i < servers.length; i++)
        if (!servers[i].isEndpoint)
          {...applyProtocolSettings(servers[i], _outbound(servers, i, xray, anti), protocols), 'tag': tags[i]},
      {'type': 'direct', 'tag': 'direct'},
      ?_wireGuardDirect(servers),
    ],
    ..._endpoints(servers, tags, protocols),
    'route': {'final': 'direct', 'auto_detect_interface': true, 'default_domain_resolver': 'local'},
  });
}

/// WireGuard / OpenVPN servers: sing-box endpoints, under the same tags (s0, s1, …) so the
/// selector, urltest and the fallback chain treat them like every other server. The
/// anti-censorship options (fragment, fingerprint, mux) belong to TLS proxies, not to these.
Map<String, Object?> _endpoints(List<ServerSpec> servers, List<String> tags, ProtocolSettings protocols) => {
  if (servers.any((s) => s.isEndpoint))
    'endpoints': [
      for (var i = 0; i < servers.length; i++)
        if (servers[i].isEndpoint)
          {
            ...applyProtocolSettings(servers[i], servers[i].outbound, protocols),
            'tag': tags[i],
            if (servers[i].protocol == 'wireguard') 'detour': wireGuardDirectTag,
          },
    ],
};

/// WireGuard goes out through its own direct outbound (bug fix 0.12.1).
///
/// Without a detour, sing-box 1.14 opens WireGuard's UDP socket for IPv4 AND IPv6 together;
/// on a network without IPv6 (most networks in Iran) the IPv6 half fails with "invalid
/// argument", the whole socket is dropped and not even the handshake is sent. With a detour it
/// opens ONE UDP connection straight to the server (the same path as every other server).
/// sing-box refuses a detour to a plain direct outbound ("makes no sense"), so this one has a
/// harmless connect timeout (TCP only; WireGuard is UDP). Reproduced and verified against an
/// Xray (3x-ui) WireGuard inbound, see docs/reports/bugfix-0.12.1-report.md.
const wireGuardDirectTag = 'ep-direct';

Map<String, Object?>? _wireGuardDirect(List<ServerSpec> servers) => servers.any((s) => s.protocol == 'wireguard')
    ? {'type': 'direct', 'tag': wireGuardDirectTag, 'connect_timeout': '15s'}
    : null;

Map<String, Object?> _outbound(List<ServerSpec> servers, int i, XrayBridge? xray, AntiCensor anti) {
  if (servers[i].engine != engineXray) return applyAntiCensor(servers[i].outbound, anti);
  if (xray == null || !xray.ports.containsKey(i)) throw ArgumentError('server $i needs the Xray bridge');
  return xray.socksOutbound(i);
}

final _ipv4 = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$');

bool _wireGuardWithoutIpv6(ServerSpec s) =>
    s.protocol == 'wireguard' && !((s.outbound['address'] as List?) ?? const []).any((a) => '$a'.contains(':'));

List<String> _xrayDomains(List<ServerSpec> servers) => {
  for (final s in servers)
    if (s.engine == engineXray && !_ipv4.hasMatch(s.host) && !s.host.contains(':')) s.host,
}.toList();

Map<String, Object?> _urlTest(String tag, List<String> tags, String url) => {
  'type': 'urltest',
  'tag': tag,
  'outbounds': tags,
  'url': url,
  'interval': '3m',
  'tolerance': urlTestToleranceMs,
  'idle_timeout': '30m',
  'interrupt_exist_connections': false,
};

/// sing-box outbound for one VLESS profile (tag "proxy"; callers may replace it).
Map<String, Object?> vlessOutbound(VlessProfile p) {
  final out = <String, Object?>{
    'type': 'vless',
    'tag': proxyTag,
    'server': p.host,
    'server_port': p.port,
    'uuid': p.uuid,
  };
  // Vision only works on plain TCP.
  if (p.flow.isNotEmpty && p.transport == 'tcp') out['flow'] = p.flow;

  if (p.security != 'none') {
    final tls = <String, Object?>{'enabled': true};
    final sni = p.sni.isNotEmpty ? p.sni : (p.hostHeader.isNotEmpty ? p.hostHeader : p.host);
    tls['server_name'] = sni;
    if (p.alpn.isNotEmpty) tls['alpn'] = p.alpn;
    if (p.allowInsecure && p.security == 'tls') tls['insecure'] = true;
    // REALITY needs a uTLS fingerprint; use the link's or Chrome's.
    final fp = p.fingerprint.isNotEmpty ? p.fingerprint : (p.security == 'reality' ? 'chrome' : '');
    if (fp.isNotEmpty) tls['utls'] = {'enabled': true, 'fingerprint': fp};
    if (p.security == 'reality') {
      tls['reality'] = {'enabled': true, 'public_key': p.publicKey, 'short_id': p.shortId};
    }
    out['tls'] = tls;
  }

  switch (p.transport) {
    case 'ws':
      out['transport'] = {
        'type': 'ws',
        'path': p.path.isEmpty ? '/' : p.path,
        if (p.hostHeader.isNotEmpty) 'headers': {'Host': p.hostHeader},
      };
    case 'grpc':
      out['transport'] = {'type': 'grpc', 'service_name': p.serviceName};
    case 'httpupgrade':
      out['transport'] = {
        'type': 'httpupgrade',
        'path': p.path.isEmpty ? '/' : p.path,
        if (p.hostHeader.isNotEmpty) 'host': p.hostHeader,
      };
    case 'http':
      out['transport'] = {
        'type': 'http',
        if (p.path.isNotEmpty) 'path': p.path,
        if (p.hostHeader.isNotEmpty) 'host': [p.hostHeader],
      };
  }
  return out;
}
