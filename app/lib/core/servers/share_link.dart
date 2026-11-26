import 'dart:convert';

import '../profiles/vpn_file.dart' show wireGuardFromLink;
import '../tunnel/singbox_config.dart' show vlessOutbound;
import '../tunnel/vless.dart';
import '../tunnel/xray_config.dart' show xrayVlessOutbound;

const engineSingBox = 'sing-box';
const engineXray = 'xray';

/// The OpenVPN 3 engine (C++ core, MPL-2.0, behind the `openvpn_enabled` flag; see
/// docs\reports\rev-4-1-openvpn-integration.md). It runs only OpenVPN files, as a tunnel of its own.
const engineOpenVpn = 'openvpn3';

/// WireGuard / OpenVPN: sing-box *endpoints* (not outbounds), kept in their own tab when added
/// by hand (a subscription may also carry `wireguard://` servers).
const profileProtocols = ['wireguard', 'openvpn'];

/// One server, whatever the protocol, ready for the core.
class ServerSpec {
  const ServerSpec({
    required this.protocol,
    required this.name,
    required this.host,
    required this.port,
    required this.outbound,
    required this.link,
    this.security = '',
    this.transport = 'tcp',
    this.engine = engineSingBox,
    this.badge = '',
  });

  /// vless | vmess | trojan | shadowsocks | hysteria2 | tuic | wireguard | openvpn
  final String protocol;

  /// WireGuard / OpenVPN run as sing-box endpoints (`endpoints` list, not `outbounds`).
  bool get isEndpoint => profileProtocols.contains(protocol);
  final String name;
  final String host;
  final int port;

  /// Outbound WITHOUT "tag" (the config builder adds it): a sing-box outbound, or an Xray one
  /// when [engine] is [engineXray].
  final Map<String, Object?> outbound;

  /// [engineSingBox], or [engineXray] for what only Xray-core speaks (VLESS Encryption, XHTTP).
  final String engine;

  /// Extra label, e.g. "ML-KEM-768" / "X25519" for VLESS Encryption.
  final String badge;

  /// The original share link (stored encrypted).
  final String link;
  final String security;
  final String transport;

  /// The same server, run by another engine (see lib/core/tunnel/openvpn_engine.dart).
  ServerSpec withEngine(String engine) => ServerSpec(
    protocol: protocol,
    name: name,
    host: host,
    port: port,
    outbound: outbound,
    link: link,
    security: security,
    transport: transport,
    engine: engine,
    badge: badge,
  );

  /// Same server = same key (used to drop duplicates in a subscription).
  String get dedupKey {
    final o = Map<String, Object?>.from(outbound)..remove('tag');
    return '$protocol|$host|$port|${jsonEncode(o)}';
  }

  String get protocolLabel {
    if (protocol == 'wireguard') return 'WireGuard';
    if (protocol == 'openvpn') return 'OpenVPN · ${transport.toUpperCase()}';
    final p = switch (protocol) {
      'shadowsocks' => 'Shadowsocks',
      'hysteria2' => 'Hysteria2',
      'tuic' => 'TUIC',
      _ => protocol.toUpperCase(),
    };
    final sec = switch (security) {
      'reality' => 'REALITY',
      'tls' => 'TLS',
      _ => '',
    };
    final net = transport == 'tcp' || transport.isEmpty ? '' : transport.toUpperCase();
    return [p, badge, sec, net].where((s) => s.isNotEmpty).join(' · ');
  }

  String get hostHint {
    if (RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(host)) {
      final p = host.split('.');
      return '${p[0]}.${p[1]}.•.•';
    }
    if (host.contains(':')) return '${host.split(':').first}:•••';
    final parts = host.split('.');
    return parts.length <= 2 ? '•••.${parts.last}' : '${parts.first}.•••••';
  }
}

class ShareLinkException implements Exception {
  const ShareLinkException(this.code, [this.detail]);

  /// unknown_scheme | later_protocol | bad_link | bad_host | bad_port | bad_uuid |
  /// unsupported_transport | unsupported_security | unsupported_method | unsupported_plugin | missing_reality_key
  final String code;
  final String? detail;

  @override
  String toString() => 'ShareLinkException($code${detail == null ? '' : ': $detail'})';
}

/// Schemes this version can connect with.
const supportedSchemes = {'vless', 'vmess', 'trojan', 'ss', 'hysteria2', 'hy2', 'tuic', 'wireguard', 'wg'};

/// Schemes recognised but planned for a later phase (shown as "later", never silently dropped).
const laterSchemes = {'ssh', 'socks', 'socks5', 'http', 'https', 'anytls', 'naive+https'};

String schemeOf(String link) {
  final i = link.indexOf('://');
  return i <= 0 ? '' : link.substring(0, i).toLowerCase();
}

/// Parses any supported share link. Throws [ShareLinkException].
ServerSpec parseShareLink(String input) {
  final link = input.trim();
  final scheme = schemeOf(link);
  switch (scheme) {
    case 'vless':
      try {
        final p = parseVless(link);
        return ServerSpec(
          protocol: 'vless',
          name: p.name,
          host: p.host,
          port: p.port,
          outbound: p.needsXray ? xrayVlessOutbound(p) : (vlessOutbound(p)..remove('tag')),
          link: link,
          security: p.security,
          transport: p.transport,
          engine: p.needsXray ? engineXray : engineSingBox,
          badge: p.encryptionLabel,
        );
      } on VlessParseException catch (e) {
        throw ShareLinkException(e.code, e.detail);
      }
    case 'vmess':
      return _vmess(link);
    case 'trojan':
      return _trojan(link);
    case 'ss':
      return _shadowsocks(link);
    case 'hysteria2' || 'hy2':
      return _hysteria2(link);
    case 'tuic':
      return _tuic(link);
    case 'wireguard' || 'wg':
      return wireGuardFromLink(link);
  }
  if (laterSchemes.contains(scheme)) throw ShareLinkException('later_protocol', scheme);
  throw ShareLinkException('unknown_scheme', scheme.isEmpty ? null : scheme);
}

// ── helpers ──────────────────────────────────────────────────────────────────

String _decodeB64(String s) {
  var t = s.trim().replaceAll('-', '+').replaceAll('_', '/').replaceAll(RegExp(r'\s'), '');
  while (t.length % 4 != 0) {
    t += '=';
  }
  return utf8.decode(base64.decode(t), allowMalformed: true);
}

String _name(String raw, String fallback) {
  if (raw.isEmpty) return fallback;
  try {
    final n = Uri.decodeComponent(raw).trim();
    return n.isEmpty ? fallback : n;
  } on ArgumentError {
    return raw.trim();
  }
}

/// Splits "scheme://rest#name" and parses the rest as a URI.
(Uri, String) _uri(String link) {
  final hashAt = link.indexOf('#');
  final body = hashAt >= 0 ? link.substring(0, hashAt) : link;
  final name = hashAt >= 0 ? link.substring(hashAt + 1) : '';
  try {
    return (Uri.parse(body), name);
  } on FormatException catch (e) {
    throw ShareLinkException('bad_link', e.message);
  }
}

void _checkHostPort(Uri u) {
  if (u.host.isEmpty) throw const ShareLinkException('bad_host');
  if (!u.hasPort || u.port <= 0 || u.port > 65535) throw const ShareLinkException('bad_port');
}

bool _truthy(String? v) => v == '1' || v?.toLowerCase() == 'true';

Map<String, Object?> _tls({
  required String sni,
  List<String> alpn = const [],
  bool insecure = false,
  String fingerprint = '',
}) => {
  'enabled': true,
  if (sni.isNotEmpty) 'server_name': sni,
  if (alpn.isNotEmpty) 'alpn': alpn,
  if (insecure) 'insecure': true,
  if (fingerprint.isNotEmpty) 'utls': {'enabled': true, 'fingerprint': fingerprint},
};

List<String> _list(String? v) => (v ?? '').split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

/// V2Ray transport block; null for plain TCP. Throws for transports sing-box lacks.
Map<String, Object?>? _transport(String type, {String path = '', String host = '', String serviceName = ''}) {
  switch (type) {
    case '' || 'tcp' || 'raw' || 'none':
      return null;
    case 'ws':
      return {
        'type': 'ws',
        'path': path.isEmpty ? '/' : path,
        if (host.isNotEmpty) 'headers': {'Host': host},
      };
    case 'grpc':
      return {'type': 'grpc', 'service_name': serviceName};
    case 'httpupgrade':
      return {'type': 'httpupgrade', 'path': path.isEmpty ? '/' : path, if (host.isNotEmpty) 'host': host};
    case 'h2' || 'http':
      return {
        'type': 'http',
        if (path.isNotEmpty) 'path': path,
        if (host.isNotEmpty) 'host': [host],
      };
    default:
      throw ShareLinkException('unsupported_transport', type);
  }
}

// ── VMess: vmess://base64(json) ──────────────────────────────────────────────

ServerSpec _vmess(String link) {
  final Map<String, dynamic> j;
  try {
    j = jsonDecode(_decodeB64(link.substring('vmess://'.length))) as Map<String, dynamic>;
  } on Object {
    throw const ShareLinkException('bad_link');
  }
  String s(String k) => (j[k] ?? '').toString().trim();
  final host = s('add');
  final port = int.tryParse(s('port')) ?? 0;
  final id = s('id');
  if (host.isEmpty) throw const ShareLinkException('bad_host');
  if (port <= 0 || port > 65535) throw const ShareLinkException('bad_port');
  if (!RegExp(r'^[0-9a-fA-F-]{32,36}$').hasMatch(id)) throw const ShareLinkException('bad_uuid');
  var net = s('net').toLowerCase();
  // tcp with "http" header obfuscation is an HTTP transport in sing-box
  if (net == 'tcp' && s('type') == 'http') net = 'http';
  if (net == 'kcp' || net == 'quic' || net == 'xhttp') throw ShareLinkException('unsupported_transport', net);
  final tlsOn = s('tls') == 'tls';
  final transport = _transport(net, path: s('path'), host: s('host'), serviceName: s('path'));
  final out = <String, Object?>{
    'type': 'vmess',
    'server': host,
    'server_port': port,
    'uuid': id,
    'security': s('scy').isEmpty ? 'auto' : s('scy'),
    'alter_id': int.tryParse(s('aid')) ?? 0,
    if (tlsOn)
      'tls': _tls(
        sni: s('sni').isNotEmpty ? s('sni') : s('host'),
        alpn: _list(s('alpn')),
        fingerprint: s('fp'),
        insecure: _truthy(s('allowInsecure')),
      ),
    'transport': ?transport,
  };
  return ServerSpec(
    protocol: 'vmess',
    name: s('ps').isEmpty ? host : s('ps'),
    host: host,
    port: port,
    outbound: out,
    link: link,
    security: tlsOn ? 'tls' : '',
    transport: net.isEmpty ? 'tcp' : net,
  );
}

// ── Trojan: trojan://password@host:port?params#name ─────────────────────────

ServerSpec _trojan(String link) {
  final (u, rawName) = _uri(link);
  _checkHostPort(u);
  final password = Uri.decodeComponent(u.userInfo);
  if (password.isEmpty) throw const ShareLinkException('bad_link', 'password');
  final q = u.queryParameters;
  final security = (q['security'] ?? 'tls').toLowerCase();
  if (security == 'reality') throw const ShareLinkException('unsupported_security', 'reality');
  final type = (q['type'] ?? 'tcp').toLowerCase();
  final transport = _transport(type, path: q['path'] ?? '', host: q['host'] ?? '', serviceName: q['serviceName'] ?? '');
  final tlsOn = security != 'none';
  return ServerSpec(
    protocol: 'trojan',
    name: _name(rawName, u.host),
    host: u.host,
    port: u.port,
    outbound: {
      'type': 'trojan',
      'server': u.host,
      'server_port': u.port,
      'password': password,
      if (tlsOn)
        'tls': _tls(
          sni: q['sni'] ?? q['peer'] ?? q['host'] ?? u.host,
          alpn: _list(q['alpn']),
          insecure: _truthy(q['allowInsecure']) || _truthy(q['insecure']),
          fingerprint: q['fp'] ?? '',
        ),
      'transport': ?transport,
    },
    link: link,
    security: tlsOn ? 'tls' : '',
    transport: type,
  );
}

// ── Shadowsocks: SIP002 ss://base64(method:pass)@host:port or legacy ss://base64(all) ──

const _ssMethods = {
  'aes-128-gcm', 'aes-192-gcm', 'aes-256-gcm', 'chacha20-ietf-poly1305', 'xchacha20-ietf-poly1305', //
  '2022-blake3-aes-128-gcm', '2022-blake3-aes-256-gcm', '2022-blake3-chacha20-poly1305', 'none',
  'aes-128-ctr', 'aes-192-ctr', 'aes-256-ctr', 'aes-128-cfb', 'aes-192-cfb', 'aes-256-cfb',
  'rc4-md5', 'chacha20-ietf', 'xchacha20',
};

ServerSpec _shadowsocks(String link) {
  final hashAt = link.indexOf('#');
  final rawName = hashAt >= 0 ? link.substring(hashAt + 1) : '';
  var body = (hashAt >= 0 ? link.substring(0, hashAt) : link).substring('ss://'.length);
  if (!body.contains('@')) {
    // legacy: everything base64
    final q = body.indexOf('?');
    body = q >= 0 ? _decodeB64(body.substring(0, q)) + body.substring(q) : _decodeB64(body);
  }
  final at = body.lastIndexOf('@');
  if (at <= 0) throw const ShareLinkException('bad_link');
  var userInfo = Uri.decodeComponent(body.substring(0, at));
  if (!userInfo.contains(':')) userInfo = _decodeB64(userInfo);
  final colon = userInfo.indexOf(':');
  if (colon <= 0) throw const ShareLinkException('bad_link');
  final method = userInfo.substring(0, colon).toLowerCase();
  final password = userInfo.substring(colon + 1);
  if (!_ssMethods.contains(method)) throw ShareLinkException('unsupported_method', method);
  final Uri u;
  try {
    u = Uri.parse('ss://x@${body.substring(at + 1)}');
  } on FormatException {
    throw const ShareLinkException('bad_host');
  }
  _checkHostPort(u);
  final out = <String, Object?>{
    'type': 'shadowsocks',
    'server': u.host,
    'server_port': u.port,
    'method': method,
    'password': password,
  };
  final plugin = u.queryParameters['plugin'];
  if (plugin != null && plugin.isNotEmpty) {
    final parts = plugin.split(';');
    final name = parts.first;
    if (name != 'obfs-local' && name != 'simple-obfs' && name != 'v2ray-plugin') {
      throw ShareLinkException('unsupported_plugin', name);
    }
    out['plugin'] = name == 'simple-obfs' ? 'obfs-local' : name;
    out['plugin_opts'] = parts.skip(1).join(';');
  }
  return ServerSpec(
    protocol: 'shadowsocks',
    name: _name(rawName, u.host),
    host: u.host,
    port: u.port,
    outbound: out,
    link: link,
  );
}

// ── Hysteria2: hysteria2://auth@host:port?sni=&insecure=1&obfs=salamander&obfs-password= ──

ServerSpec _hysteria2(String link) {
  final (u, rawName) = _uri(link);
  _checkHostPort(u);
  final q = u.queryParameters;
  final auth = Uri.decodeComponent(u.userInfo);
  final obfs = q['obfs'] ?? '';
  return ServerSpec(
    protocol: 'hysteria2',
    name: _name(rawName, u.host),
    host: u.host,
    port: u.port,
    outbound: {
      'type': 'hysteria2',
      'server': u.host,
      'server_port': u.port,
      if (auth.isNotEmpty) 'password': auth,
      if (obfs == 'salamander') 'obfs': {'type': 'salamander', 'password': q['obfs-password'] ?? ''},
      'tls': _tls(
        sni: q['sni'] ?? u.host,
        alpn: _list(q['alpn']).isEmpty ? const ['h3'] : _list(q['alpn']),
        insecure: _truthy(q['insecure']) || _truthy(q['allowInsecure']),
      ),
    },
    link: link,
    security: 'tls',
    transport: 'quic',
  );
}

// ── TUIC v5: tuic://uuid:password@host:port?congestion_control=bbr&alpn=h3&sni= ──

ServerSpec _tuic(String link) {
  final (u, rawName) = _uri(link);
  _checkHostPort(u);
  final q = u.queryParameters;
  final info = Uri.decodeComponent(u.userInfo);
  final colon = info.indexOf(':');
  final uuid = colon >= 0 ? info.substring(0, colon) : info;
  final password = colon >= 0 ? info.substring(colon + 1) : '';
  if (!RegExp(r'^[0-9a-fA-F-]{32,36}$').hasMatch(uuid)) throw const ShareLinkException('bad_uuid');
  return ServerSpec(
    protocol: 'tuic',
    name: _name(rawName, u.host),
    host: u.host,
    port: u.port,
    outbound: {
      'type': 'tuic',
      'server': u.host,
      'server_port': u.port,
      'uuid': uuid,
      if (password.isNotEmpty) 'password': password,
      'congestion_control': q['congestion_control'] ?? 'bbr',
      if ((q['udp_relay_mode'] ?? '').isNotEmpty) 'udp_relay_mode': q['udp_relay_mode'],
      'tls': _tls(
        sni: q['sni'] ?? u.host,
        alpn: _list(q['alpn']).isEmpty ? const ['h3'] : _list(q['alpn']),
        insecure: _truthy(q['allow_insecure']) || _truthy(q['insecure']) || _truthy(q['allowInsecure']),
      ),
    },
    link: link,
    security: 'tls',
    transport: 'quic',
  );
}
