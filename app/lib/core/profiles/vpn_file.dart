import 'dart:convert';

import '../servers/share_link.dart';

/// WireGuard (wg-quick `.conf`, `wireguard://` link) and OpenVPN (`.ovpn`) profiles.
///
/// Both run inside sing-box 1.14 as *endpoints* (`wireguard`, `openvpn-client`), so they use
/// the same tunnel, routing, DNS, kill switch and statistics as every other server. What is
/// stored is the original file (encrypted, see [VpnFile.encode]), so nothing is lost and a
/// later app version can read more of it.

const vpnKindWireGuard = 'wireguard';
const vpnKindOpenVpn = 'openvpn';

class VpnFileException implements Exception {
  const VpnFileException(this.code, [this.detail]);

  /// not_vpn_file | wg_missing | wg_bad_key | wg_amnezia | ovpn_tap | ovpn_no_remote |
  /// ovpn_file_ref | ovpn_pkcs12 | ovpn_no_ca | ovpn_unsafe | bad_port
  final String code;
  final String? detail;

  @override
  String toString() => 'VpnFileException($code${detail == null ? '' : ': $detail'})';
}

/// One imported WireGuard / OpenVPN file plus what the user added (name, login).
class VpnFile {
  const VpnFile({required this.kind, required this.text, required this.name, this.username = '', this.password = ''});

  /// [vpnKindWireGuard] or [vpnKindOpenVpn].
  final String kind;

  /// The file as imported (line ends normalised).
  final String text;
  final String name;

  /// OpenVPN `auth-user-pass` login (empty when the file has none or it was not entered yet).
  final String username, password;

  bool get isOpenVpn => kind == vpnKindOpenVpn;

  /// True when this OpenVPN file asks for a username and password.
  bool get asksLogin => isOpenVpn && _OvpnFile.read(text).has('auth-user-pass');

  /// True when the file asks for a login that has not been entered yet.
  bool get needsLogin => asksLogin && username.isEmpty;

  VpnFile copyWith({String? name, String? username, String? password}) => VpnFile(
    kind: kind,
    text: text,
    name: name ?? this.name,
    username: username ?? this.username,
    password: password ?? this.password,
  );

  /// What is stored (encrypted) in the database and in backups.
  String encode() => jsonEncode({
    'vpnfile': kind,
    'name': name,
    'text': text,
    if (username.isNotEmpty) 'u': username,
    if (password.isNotEmpty) 'p': password,
  });

  /// True when [stored] is what [encode] wrote.
  static bool isStored(String stored) => stored.trimLeft().startsWith('{"vpnfile"');

  static VpnFile decode(String stored) {
    final j = jsonDecode(stored) as Map<String, dynamic>;
    return VpnFile(
      kind: j['vpnfile'] as String,
      text: j['text'] as String,
      name: j['name'] as String? ?? '',
      username: j['u'] as String? ?? '',
      password: j['p'] as String? ?? '',
    );
  }

  /// Reads a file's text. Throws [VpnFileException] when it is not a usable WireGuard /
  /// OpenVPN profile. The name is the file name (without extension), else the server.
  static VpnFile parse(String text, {String? fileName}) {
    final t = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').replaceFirst('﻿', '').trim();
    final String kind;
    if (looksLikeWireGuard(t)) {
      kind = vpnKindWireGuard;
    } else if (looksLikeOpenVpn(t)) {
      kind = vpnKindOpenVpn;
    } else {
      throw const VpnFileException('not_vpn_file');
    }
    var f = VpnFile(kind: kind, text: t, name: '');
    if (f.isOpenVpn) {
      // a login written inside the file (<auth-user-pass> block) is used as is
      final inline = _OvpnFile.read(t).blocks['auth-user-pass'];
      if (inline != null) {
        final lines = inline.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
        if (lines.isNotEmpty) f = f.copyWith(username: lines[0], password: lines.length > 1 ? lines[1] : '');
      }
    }
    final spec = f.toSpec(); // validates
    final base = _baseName(fileName);
    return f.copyWith(name: base ?? spec.host);
  }

  /// The server for the tunnel. Throws [VpnFileException].
  ServerSpec toSpec() {
    final (endpoint, host, port, network) = isOpenVpn
        ? openVpnEndpoint(text, username: username, password: password)
        : wireGuardEndpoint(text);
    return ServerSpec(
      protocol: kind,
      name: name.isEmpty ? host : name,
      host: host,
      port: port,
      outbound: endpoint,
      link: encode(),
      security: isOpenVpn ? 'tls' : '',
      transport: network,
    );
  }
}

bool looksLikeWireGuard(String t) =>
    RegExp(r'^\s*\[Interface\]', multiLine: true, caseSensitive: false).hasMatch(t) &&
    RegExp(r'^\s*\[Peer\]', multiLine: true, caseSensitive: false).hasMatch(t);

bool looksLikeOpenVpn(String t) =>
    RegExp(r'^\s*(remote|client|dev|proto|tls-client)(\s|$)', multiLine: true).hasMatch(t) ||
    t.contains('<ca>') ||
    t.contains('<secret>');

String? _baseName(String? fileName) {
  if (fileName == null || fileName.trim().isEmpty) return null;
  var n = fileName.replaceAll(r'\', '/').split('/').last.trim();
  final dot = n.lastIndexOf('.');
  if (dot > 0) n = n.substring(0, dot);
  return n.isEmpty ? null : n;
}

/// Changes the name inside a stored server (profile JSON or share link). Null = cannot be
/// renamed there (outbound JSON from a subscription): then only the list name changes.
String? renameStored(String stored, String name) {
  if (VpnFile.isStored(stored)) return VpnFile.decode(stored).copyWith(name: name).encode();
  if (stored.trimLeft().startsWith('{')) return null;
  if (schemeOf(stored) == 'vmess') {
    try {
      final b = stored.substring('vmess://'.length).trim();
      var p = b.replaceAll('-', '+').replaceAll('_', '/');
      while (p.length % 4 != 0) {
        p += '=';
      }
      final j = jsonDecode(utf8.decode(base64.decode(p))) as Map<String, dynamic>;
      j['ps'] = name;
      return 'vmess://${base64.encode(utf8.encode(jsonEncode(j)))}';
    } on Object {
      return null;
    }
  }
  final hash = stored.indexOf('#');
  return '${hash >= 0 ? stored.substring(0, hash) : stored}#${Uri.encodeComponent(name)}';
}

// ── WireGuard ────────────────────────────────────────────────────────────────

String _cidr(String a) => a.contains('/') ? a : (a.contains(':') ? '$a/128' : '$a/32');

List<String> _csv(String? v) => (v ?? '').split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

/// A WireGuard key as the core wants it: standard base64 with padding, 32 bytes. Copy and paste often
/// loses the trailing "="`, adds a space or a line break inside, or turns it into URL-safe base64
/// ("-" / "_"): all of that is repaired. Null = not a 32-byte key at all.
String? normalizeWireGuardKey(String key) {
  var k = key.replaceAll(RegExp(r'\s'), '').replaceAll('-', '+').replaceAll('_', '/');
  k = k.replaceAll(RegExp(r'=+$'), '');
  if (k.isEmpty || !RegExp(r'^[A-Za-z0-9+/]+$').hasMatch(k)) return null;
  while (k.length % 4 != 0) {
    k += '=';
  }
  try {
    return base64.decode(k).length == 32 ? k : null;
  } on FormatException {
    return null;
  }
}

void _checkKey(String key, String field) {
  if (normalizeWireGuardKey(key) == null) throw VpnFileException('wg_bad_key', field);
}

/// "host:port" or "[v6]:port".
(String, int) _hostPort(String v) {
  final s = v.trim();
  final colon = s.lastIndexOf(':');
  if (colon <= 0) throw const VpnFileException('wg_missing', 'Endpoint');
  var host = s.substring(0, colon).trim();
  if (host.startsWith('[') && host.endsWith(']')) host = host.substring(1, host.length - 1);
  final port = int.tryParse(s.substring(colon + 1).trim()) ?? 0;
  if (port <= 0 || port > 65535) throw const VpnFileException('bad_port');
  return (host, port);
}

List<int>? _reserved(String? v) {
  final parts = _csv(v);
  if (parts.length != 3) return null;
  final n = parts.map(int.tryParse).toList();
  return n.every((x) => x != null && x >= 0 && x < 256) ? n.cast<int>() : null;
}

/// sing-box `wireguard` endpoint for a wg-quick `.conf`, and the first peer's address.
/// The file's DNS line is not used: DNS follows the app's own DNS settings.
(Map<String, Object?>, String, int, String) wireGuardEndpoint(String text) {
  final sections = <(String, Map<String, String>)>[];
  // a byte-order mark (Windows editors) must not hide the first section header
  // line endings: Windows (CRLF), classic Mac (a lone CR) and Unix are all fine
  for (final raw in text.replaceFirst('\uFEFF', '').replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n')) {
    final line = raw.split('#').first.trim();
    if (line.isEmpty) continue;
    final sec = RegExp(r'^\[\s*(\w+)\s*\]$').firstMatch(line);
    if (sec != null) {
      sections.add((sec[1]!.toLowerCase(), {}));
      continue;
    }
    final eq = line.indexOf('=');
    if (eq <= 0 || sections.isEmpty) continue;
    final key = line.substring(0, eq).trim().toLowerCase();
    final value = line.substring(eq + 1).trim();
    final map = sections.last.$2;
    // repeated keys (several Address / AllowedIPs lines) are joined
    map[key] = map.containsKey(key) ? '${map[key]}, $value' : value;
  }
  final iface = sections.where((s) => s.$1 == 'interface').firstOrNull?.$2;
  if (iface == null) throw const VpnFileException('wg_missing', 'Interface');
  // AmneziaWG obfuscation needs a different engine
  if (const ['jc', 'jmin', 'jmax', 's1', 's2', 'h1', 'h2', 'h3', 'h4'].any(iface.containsKey)) {
    throw const VpnFileException('wg_amnezia');
  }
  final privateKey = iface['privatekey'] ?? '';
  if (privateKey.isEmpty) throw const VpnFileException('wg_missing', 'PrivateKey');
  _checkKey(privateKey, 'PrivateKey');
  final address = _csv(iface['address']).map(_cidr).toList();
  if (address.isEmpty) throw const VpnFileException('wg_missing', 'Address');
  final peers = <Map<String, Object?>>[];
  String? host;
  var port = 0;
  for (final (name, p) in sections) {
    if (name != 'peer') continue;
    final pub = p['publickey'] ?? '';
    if (pub.isEmpty) throw const VpnFileException('wg_missing', 'PublicKey');
    _checkKey(pub, 'PublicKey');
    final psk = p['presharedkey'] ?? '';
    if (psk.isNotEmpty) _checkKey(psk, 'PresharedKey');
    final ep = p['endpoint'];
    if (ep == null || ep.isEmpty) throw const VpnFileException('wg_missing', 'Endpoint');
    final (h, pt) = _hostPort(ep);
    host ??= h;
    if (port == 0) port = pt;
    final allowed = _csv(p['allowedips']).map(_cidr).toList();
    final keepalive = int.tryParse(p['persistentkeepalive'] ?? '') ?? 0;
    final reserved = _reserved(p['reserved'] ?? iface['reserved']);
    peers.add({
      'address': h,
      'port': pt,
      'public_key': normalizeWireGuardKey(pub),
      if (psk.isNotEmpty) 'pre_shared_key': normalizeWireGuardKey(psk),
      'allowed_ips': allowed.isEmpty ? const ['0.0.0.0/0', '::/0'] : allowed,
      if (keepalive > 0) 'persistent_keepalive_interval': keepalive,
      'reserved': ?reserved,
    });
  }
  if (peers.isEmpty) throw const VpnFileException('wg_missing', 'Peer');
  final mtu = int.tryParse(iface['mtu'] ?? '');
  return (
    {
      'type': 'wireguard',
      'address': address,
      'private_key': normalizeWireGuardKey(privateKey),
      if (mtu != null && mtu >= 576 && mtu <= 9000) 'mtu': mtu,
      'peers': peers,
    },
    host!,
    port,
    'udp',
  );
}

/// `wireguard://<private key>@host:port?publickey=&address=&presharedkey=&reserved=&mtu=#name`
/// (v2rayN / Hiddify / NekoBox style; `wg://` too).
ServerSpec wireGuardFromLink(String link) {
  final hashAt = link.indexOf('#');
  final body = hashAt >= 0 ? link.substring(0, hashAt) : link;
  final rawName = hashAt >= 0 ? link.substring(hashAt + 1) : '';
  final Uri u;
  try {
    u = Uri.parse(body.replaceFirst(RegExp(r'^(wireguard|wg)://', caseSensitive: false), 'wg://'));
  } on FormatException {
    throw const ShareLinkException('bad_link');
  }
  if (u.host.isEmpty) throw const ShareLinkException('bad_host');
  if (!u.hasPort || u.port <= 0 || u.port > 65535) throw const ShareLinkException('bad_port');
  final q = u.queryParameters;
  final privateKey = Uri.decodeComponent(
    u.userInfo.isNotEmpty ? u.userInfo : (q['privatekey'] ?? q['secretKey'] ?? ''),
  );
  final publicKey = q['publickey'] ?? q['publicKey'] ?? q['peer_public_key'] ?? '';
  final address = _csv(q['address'] ?? q['ip'] ?? q['local_address']).map(_cidr).toList();
  try {
    if (privateKey.isEmpty) throw const VpnFileException('wg_missing', 'PrivateKey');
    _checkKey(privateKey, 'PrivateKey');
    _checkKey(publicKey, 'PublicKey');
    final psk = q['presharedkey'] ?? q['preSharedKey'] ?? q['psk'] ?? '';
    if (psk.isNotEmpty) _checkKey(psk, 'PresharedKey');
    if (address.isEmpty) throw const VpnFileException('wg_missing', 'Address');
    final reserved = _reserved(q['reserved']);
    final mtu = int.tryParse(q['mtu'] ?? '');
    String name;
    try {
      name = Uri.decodeComponent(rawName).trim();
    } on ArgumentError {
      name = rawName.trim();
    }
    return ServerSpec(
      protocol: vpnKindWireGuard,
      name: name.isEmpty ? u.host : name,
      host: u.host,
      port: u.port,
      outbound: {
        'type': 'wireguard',
        'address': address,
        'private_key': normalizeWireGuardKey(privateKey),
        if (mtu != null && mtu >= 576 && mtu <= 9000) 'mtu': mtu,
        'peers': [
          {
            'address': u.host,
            'port': u.port,
            'public_key': normalizeWireGuardKey(publicKey),
            if (psk.isNotEmpty) 'pre_shared_key': normalizeWireGuardKey(psk),
            'allowed_ips': const ['0.0.0.0/0', '::/0'],
            'reserved': ?reserved,
          },
        ],
      },
      link: link,
      transport: 'udp',
    );
  } on VpnFileException catch (e) {
    throw ShareLinkException('bad_link', e.detail ?? e.code);
  }
}

// ── OpenVPN ──────────────────────────────────────────────────────────────────

class _OvpnFile {
  _OvpnFile(this.directives, this.blocks);

  /// Directives in order: name (lower case, without "--") followed by its arguments.
  final List<List<String>> directives;

  /// Inline blocks (`<ca> … </ca>`), by tag.
  final Map<String, String> blocks;

  static _OvpnFile read(String text) {
    final directives = <List<String>>[];
    final blocks = <String, String>{};
    String? block;
    final buf = StringBuffer();
    for (final raw in text.split('\n')) {
      final line = raw.trim();
      if (block != null) {
        if (line.toLowerCase() == '</$block>') {
          blocks[block] = buf.toString().trim();
          buf.clear();
          block = null;
        } else {
          buf.writeln(raw.trimRight());
        }
        continue;
      }
      if (line.isEmpty || line.startsWith('#') || line.startsWith(';')) continue;
      final open = RegExp(r'^<([A-Za-z0-9-]+)>$').firstMatch(line);
      if (open != null) {
        block = open[1]!.toLowerCase();
        continue;
      }
      final words = _words(line);
      if (words.isEmpty) continue;
      words[0] = words[0].replaceFirst(RegExp('^--'), '').toLowerCase();
      directives.add(words);
    }
    return _OvpnFile(directives, blocks);
  }

  /// Splits a line into words; "quoted words" stay together.
  static List<String> _words(String line) {
    final out = <String>[];
    final re = RegExp(r'"((?:[^"\\]|\\.)*)"|(\S+)');
    for (final m in re.allMatches(line)) {
      out.add(m[1] != null ? m[1]!.replaceAllMapped(RegExp(r'\\(.)'), (x) => x[1]!) : m[2]!);
    }
    return out;
  }

  bool has(String name) => directives.any((d) => d.first == name);

  /// The last occurrence's arguments (OpenVPN lets later lines win); null = not in the file.
  List<String>? last(String name) {
    for (var i = directives.length - 1; i >= 0; i--) {
      if (directives[i].first == name) return directives[i].sublist(1);
    }
    return null;
  }

  String? arg(String name, [int i = 0]) {
    final a = last(name);
    return a == null || a.length <= i ? null : a[i];
  }
}

/// Directives that make OpenVPN RUN PROGRAMS, open a control port or hand a decision to a script.
/// A client app must never import a file that asks for any of them (the file is refused, not
/// silently stripped: what it does would change).
const unsafeOvpnDirectives = {
  'up',
  'down',
  'route-up',
  'route-pre-down',
  'ipchange',
  'tls-verify',
  'auth-user-pass-verify',
  'client-connect',
  'client-disconnect',
  'learn-address',
  'plugin',
  'management',
  'management-client',
  'management-hold',
  'management-query-passwords',
  'management-external-key',
  'management-external-cert',
  'management-client-auth',
  'management-client-pf',
  'management-forget-disconnect',
  'management-log-cache',
  'management-up-down',
  'management-signal',
  'management-client-user',
  'management-client-group',
  'cryptoapicert',
  'daemon',
};

/// The first unsafe directive of an .ovpn file (name only), or null. script-security 2 or higher
/// is unsafe too: it is the switch that allows scripts.
String? _unsafeOvpnDirective(_OvpnFile o) {
  for (final d in o.directives) {
    if (unsafeOvpnDirectives.contains(d.first)) return d.first;
    if (d.first == 'script-security') {
      final level = d.length > 1 ? int.tryParse(d[1]) ?? 3 : 1;
      if (level >= 2) return 'script-security $level';
    }
  }
  return null;
}

/// The first unsafe directive in the text of an .ovpn file, or null (see [unsafeOvpnDirectives]).
String? unsafeOvpnDirectiveIn(String text) => _unsafeOvpnDirective(_OvpnFile.read(text));

/// Why the OpenVPN 3 engine cannot run this .ovpn file (so it stays on sing-box), or null when it can:
/// `static_key` (pre-shared key mode, no TLS), `fragment` (the directive and servers that use it), `lzo`
/// (real LZO compression; the engine is built without LZO). Everything else a MikroTik or panel export asks
/// for is understood by the core.
String? openVpn3Unsupported(String text) {
  final o = _OvpnFile.read(text);
  if (o.blocks['secret'] != null && !o.has('client') && !o.has('tls-client')) return 'static_key';
  if (o.has('fragment')) return 'fragment';
  final lzo = (o.arg('comp-lzo') ?? '').toLowerCase();
  if (o.has('comp-lzo') && !const ['no', 'none', 'disabled', 'off'].contains(lzo)) return 'lzo';
  if ((o.arg('compress') ?? '').toLowerCase() == 'lzo') return 'lzo';
  return null;
}

String _network(String proto) => switch (proto.toLowerCase()) {
  'tcp' || 'tcp-client' => 'tcp',
  'tcp4' || 'tcp4-client' => 'tcp4',
  'tcp6' || 'tcp6-client' => 'tcp6',
  'udp4' => 'udp4',
  'udp6' => 'udp6',
  _ => 'udp',
};

const _defaultDataCiphers = ['AES-256-GCM', 'AES-128-GCM', 'CHACHA20-POLY1305'];

/// sing-box `openvpn-client` endpoint for an `.ovpn` file, the first server and its network
/// (udp / tcp). Certificates and keys must be inside the file (`<ca>…</ca>`), as every
/// panel / MikroTik export does; a reference to a separate file is reported.
(Map<String, Object?>, String, int, String) openVpnEndpoint(String text, {String username = '', String password = ''}) {
  final o = _OvpnFile.read(text);
  if ((o.arg('dev') ?? '').toLowerCase().startsWith('tap') || o.arg('dev-type')?.toLowerCase() == 'tap') {
    throw const VpnFileException('ovpn_tap');
  }
  if (o.has('pkcs12')) throw const VpnFileException('ovpn_pkcs12');
  final unsafe = _unsafeOvpnDirective(o);
  if (unsafe != null) throw VpnFileException('ovpn_unsafe', unsafe);
  for (final k in ['ca', 'cert', 'key', 'tls-auth', 'tls-crypt', 'tls-crypt-v2', 'secret']) {
    final a = o.arg(k);
    if (a != null && a != '[inline]' && !o.blocks.containsKey(k)) throw VpnFileException('ovpn_file_ref', a);
  }

  final defNet = _network(o.arg('proto') ?? 'udp');
  final defPort = int.tryParse(o.arg('port') ?? o.arg('rport') ?? '') ?? 1194;
  final remotes = <Map<String, Object?>>[];
  for (final d in o.directives.where((d) => d.first == 'remote')) {
    if (d.length < 2) continue;
    final port = d.length > 2 ? int.tryParse(d[2]) ?? 0 : defPort;
    if (port <= 0 || port > 65535) throw const VpnFileException('bad_port');
    remotes.add({'server': d[1], 'server_port': port, 'network': d.length > 3 ? _network(d[3]) : defNet});
  }
  if (remotes.isEmpty) throw const VpnFileException('ovpn_no_remote');
  final first = remotes.first;
  final allTcp = remotes.every((r) => (r['network']! as String).startsWith('tcp'));

  final ep = <String, Object?>{'type': 'openvpn-client'};
  if (remotes.length == 1) {
    ep['server'] = first['server'];
    ep['server_port'] = first['server_port'];
    ep['network'] = first['network'];
  } else {
    ep['servers'] = remotes;
  }
  if (o.has('remote-random')) ep['remote_random'] = true;

  String secs(String v) => '${int.tryParse(v) ?? 0}s';
  int? number(String name, [int i = 0]) => int.tryParse(o.arg(name, i) ?? '');

  final staticKey = o.blocks['secret'] != null && !o.has('client') && !o.has('tls-client');
  if (staticKey) {
    // pre-shared static key, no TLS (old point-to-point setups)
    ep['mode'] = 'static_key';
    ep['static_key'] = o.blocks['secret'];
    final dir = o.arg('secret', 1) ?? o.arg('key-direction');
    if (dir == '0') ep['key_direction'] = 'server';
    if (dir == '1') ep['key_direction'] = 'client';
    final cipher = o.arg('cipher');
    if (cipher != null) ep['cipher'] = cipher;
    final ifconfig = o.last('ifconfig');
    if (ifconfig != null && ifconfig.length >= 2) {
      ep['address'] = ['${ifconfig[0]}/32'];
      ep['peer_address'] = ifconfig[1];
    }
  } else {
    final tls = <String, Object?>{};
    final ca = o.blocks['ca'];
    if (ca != null) tls['certificate'] = ca;
    if (o.blocks['cert'] != null) tls['client_certificate'] = o.blocks['cert'];
    if (o.blocks['key'] != null) tls['client_key'] = o.blocks['key'];
    final fp = [
      ...?o.last('peer-fingerprint'),
      ...?o.blocks['peer-fingerprint']?.split('\n'),
    ].map((s) => s.trim().replaceAll(':', '').toLowerCase()).where((s) => RegExp(r'^[0-9a-f]{64}$').hasMatch(s));
    if (fp.isNotEmpty) tls['peer_fingerprint'] = fp.toList();
    if (ca == null && fp.isEmpty) throw const VpnFileException('ovpn_no_ca');

    final verify = o.last('verify-x509-name');
    if (verify != null && verify.isNotEmpty) {
      tls['server_name'] = verify[0];
      // OpenVPN's default type is the full subject
      final type = verify.length > 1 ? verify[1] : 'subject';
      if (const ['subject', 'name', 'name-prefix'].contains(type)) tls['server_name_type'] = type;
    }
    final certTls = o.arg('remote-cert-tls');
    final eku = o.arg('remote-cert-eku');
    if (eku != null) {
      tls['remote_certificate_eku'] = eku;
    } else {
      // OpenVPN checks the certificate purpose only when the file asks for it; sing-box
      // checks "server" unless told otherwise, so match OpenVPN.
      tls['remote_certificate_tls'] = const ['server', 'client'].contains(certTls) ? certTls : 'none';
    }
    final ku = o.last('remote-cert-ku');
    if (ku != null && ku.isNotEmpty) tls['remote_certificate_ku'] = ku;
    final ns = o.arg('ns-cert-type');
    if (ns == 'server' || ns == 'client') tls['ns_certificate_type'] = ns;
    const versions = ['1.0', '1.1', '1.2', '1.3'];
    final vmin = o.arg('tls-version-min'), vmax = o.arg('tls-version-max');
    if (versions.contains(vmin)) tls['version_min'] = vmin;
    if (versions.contains(vmax)) tls['version_max'] = vmax;
    // an old server may only speak TLS 1.0 / 1.1 when the file says so; otherwise the default
    final tlsCipher = o.arg('tls-cipher');
    if (tlsCipher != null) tls['cipher'] = tlsCipher;
    final groups = o.arg('tls-groups');
    if (groups != null) tls['groups'] = groups;
    final profile = o.arg('tls-cert-profile');
    if (const ['insecure', 'legacy', 'preferred', 'suiteb'].contains(profile)) tls['certificate_profile'] = profile;

    Map<String, Object?>? wrap;
    if (o.blocks['tls-crypt-v2'] != null) {
      wrap = {'type': 'tls_crypt_v2', 'key': o.blocks['tls-crypt-v2']};
    } else if (o.blocks['tls-crypt'] != null) {
      wrap = {'type': 'tls_crypt', 'key': o.blocks['tls-crypt']};
    } else if (o.blocks['tls-auth'] != null) {
      final dir = o.arg('tls-auth', 1) ?? o.arg('key-direction');
      wrap = {
        'type': 'tls_auth',
        'key': o.blocks['tls-auth'],
        if (dir == '0') 'direction': 'server',
        if (dir == '1') 'direction': 'client',
      };
    }
    if (wrap != null) tls['control_wrap'] = wrap;
    ep['tls'] = tls;

    if (o.has('auth-user-pass')) {
      if (username.isNotEmpty) ep['username'] = username;
      if (password.isNotEmpty) ep['password'] = password;
    }
    final retry = o.arg('auth-retry');
    if (const ['none', 'nointeract', 'interact'].contains(retry)) ep['auth_retry'] = retry;
    final challenge = o.last('static-challenge');
    if (challenge != null && challenge.isNotEmpty) {
      ep['static_challenge'] = challenge[0];
      if (challenge.length > 1 && challenge[1] == '1') ep['static_challenge_echo'] = true;
    }

    // data channel: negotiated ciphers, plus the file's "cipher" for servers that cannot
    // negotiate (OpenVPN 2.3 / MikroTik RouterOS 6)
    final listed = o.arg('data-ciphers') ?? o.arg('ncp-ciphers');
    final ciphers = [...(listed?.split(':') ?? _defaultDataCiphers)].where((c) => c.isNotEmpty).toList();
    final cipher = o.arg('cipher');
    if (cipher != null &&
        cipher.toUpperCase() != 'NONE' &&
        !ciphers.any((c) => c.toUpperCase() == cipher.toUpperCase())) {
      ciphers.add(cipher);
    }
    if (listed != null || cipher != null) ep['data_ciphers'] = ciphers;
    final fallback = o.arg('data-ciphers-fallback') ?? cipher;
    if (fallback != null) ep['data_ciphers_fallback'] = fallback;
  }

  final auth = o.arg('auth');
  if (auth != null) ep['auth'] = auth.toUpperCase();

  // compression framing exactly as the file says
  if (o.has('comp-lzo')) {
    final v = (o.arg('comp-lzo') ?? 'adaptive').toLowerCase();
    if (const ['none', 'no', 'yes', 'adaptive', 'asym', 'disabled', 'off'].contains(v)) {
      ep['compression_lzo'] = v;
      if (const ['yes', 'adaptive', 'asym'].contains(v)) ep['allow_compression'] = 'yes';
    }
  }
  if (o.has('compress')) {
    final v = (o.arg('compress') ?? 'stub').toLowerCase();
    if (v == 'lzo') {
      ep['compression_lzo'] = 'yes';
      ep['allow_compression'] = 'yes';
    } else if (const ['none', 'no', 'lz4', 'lz4-v2', 'stub', 'stub-v2', 'disabled', 'off'].contains(v)) {
      ep['compression'] = v;
      if (v.startsWith('lz4')) ep['allow_compression'] = 'yes';
    }
  }
  final allow = o.arg('allow-compression');
  if (const ['no', 'asym', 'yes'].contains(allow) && ep['allow_compression'] == null) ep['allow_compression'] = allow;

  final mtu = number('tun-mtu');
  if (mtu != null && mtu >= 576 && mtu <= 9000) ep['mtu'] = mtu;
  final fragment = number('fragment');
  if (fragment != null && fragment >= 68 && !allTcp) ep['fragment'] = fragment;
  if (o.has('mssfix')) {
    final m = number('mssfix');
    if (m == 0) {
      ep['mss_fix_disabled'] = true;
    } else if (m != null && m > 0) {
      ep['mss_fix'] = m;
    }
  }
  final keepalive = o.last('keepalive');
  if (keepalive != null && keepalive.length >= 2) {
    ep['ping_interval'] = secs(keepalive[0]);
    ep['ping_restart'] = secs(keepalive[1]);
  }
  if (o.arg('ping') != null) ep['ping_interval'] = secs(o.arg('ping')!);
  if (o.arg('ping-restart') != null) {
    if (number('ping-restart') == 0) {
      ep.remove('ping_restart');
      ep['ping_restart_disabled'] = true;
    } else {
      ep['ping_restart'] = secs(o.arg('ping-restart')!);
    }
  }
  final reneg = number('reneg-sec');
  if (reneg == 0) {
    ep['renegotiate_disabled'] = true;
  } else if (reneg != null && reneg > 0) {
    ep['renegotiate_interval'] = '${reneg}s';
  }
  final renegBytes = number('reneg-bytes'), renegPkts = number('reneg-pkts');
  if (renegBytes != null && renegBytes > 0) ep['renegotiate_bytes'] = renegBytes;
  if (renegPkts != null && renegPkts > 0) ep['renegotiate_packets'] = renegPkts;
  final hand = number('hand-window');
  if (hand != null && hand > 0) ep['handshake_window'] = '${hand}s';
  final tlsTimeout = number('tls-timeout');
  if (tlsTimeout != null && tlsTimeout > 0) ep['tls_timeout'] = '${tlsTimeout}s';
  final replay = number('replay-window');
  if (replay != null && replay > 0) {
    ep['replay_window'] = replay;
    final t = number('replay-window', 1);
    if (t != null && t > 0) ep['replay_window_time'] = '${t}s';
  }
  if (o.has('route-nopull')) ep['route_no_pull'] = true;
  final filters = [
    for (final d in o.directives.where((d) => d.first == 'pull-filter'))
      if (d.length >= 3 && const ['accept', 'ignore', 'reject'].contains(d[1])) {'action': d[1], 'text': d[2]},
  ];
  if (filters.isNotEmpty) ep['pull_filters'] = filters;
  if (o.has('explicit-exit-notify') && !allTcp) ep['explicit_exit_notify'] = number('explicit-exit-notify') ?? 1;

  final network = (first['network']! as String).startsWith('tcp') ? 'tcp' : 'udp';
  return (ep, first['server']! as String, first['server_port']! as int, network);
}
