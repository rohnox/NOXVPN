/// A single VLESS server parsed from a `vless://` share link.
///
/// Supported: TCP (+ xtls-rprx-vision), WebSocket, gRPC, HTTP upgrade, HTTP/2, XHTTP;
/// security none / TLS / REALITY; VLESS Encryption (X25519 / ML-KEM-768).
/// XHTTP and VLESS Encryption exist only in Xray-core ([needsXray]).
class VlessProfile {
  const VlessProfile({
    required this.uuid,
    required this.host,
    required this.port,
    required this.name,
    this.flow = '',
    this.security = 'none',
    this.sni = '',
    this.fingerprint = '',
    this.publicKey = '',
    this.shortId = '',
    this.alpn = const [],
    this.allowInsecure = false,
    this.transport = 'tcp',
    this.path = '',
    this.hostHeader = '',
    this.serviceName = '',
    this.encryption = 'none',
    this.xhttpMode = '',
    this.xhttpExtra = '',
    this.spiderX = '',
    this.pqv = '',
  });

  final String uuid;

  /// "none", or Xray VLESS Encryption (`mlkem768x25519plus.MODE.RTT.KEY…`).
  final String encryption;

  /// XHTTP mode (auto | packet-up | stream-up | stream-one) and raw "extra" JSON.
  final String xhttpMode;
  final String xhttpExtra;

  /// REALITY spiderX and ML-DSA-65 verify key (post-quantum signature check, Xray only).
  final String spiderX;
  final String pqv;

  /// Servers only Xray-core can speak (sing-box has neither feature).
  bool get needsXray => encryption != 'none' || transport == 'xhttp';

  /// "ML-KEM-768" / "X25519" for VLESS Encryption, else empty. The client key of ML-KEM-768
  /// is ~1.6 KB (base64), an X25519 one is 43 characters.
  String get encryptionLabel {
    if (encryption == 'none') return '';
    return encryption.split('.').skip(3).any((k) => k.length > 200) ? 'ML-KEM-768' : 'X25519';
  }

  final String host;
  final int port;
  final String name;
  final String flow;

  /// none | tls | reality
  final String security;
  final String sni;
  final String fingerprint;
  final String publicKey;
  final String shortId;
  final List<String> alpn;
  final bool allowInsecure;

  /// tcp | ws | grpc | httpupgrade | http
  final String transport;
  final String path;
  final String hostHeader;
  final String serviceName;

  String get protocolLabel {
    final sec = switch (security) {
      'reality' => 'REALITY',
      'tls' => 'TLS',
      _ => '',
    };
    final net = transport == 'tcp' ? '' : transport.toUpperCase();
    return ['VLESS', encryptionLabel, sec, net].where((s) => s.isNotEmpty).join(' · ');
  }

  /// Host shown in the UI without giving the whole address away (e.g. "de-fra.•••••").
  String get hostHint {
    if (RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(host)) {
      final p = host.split('.');
      return '${p[0]}.${p[1]}.•.•';
    }
    final parts = host.split('.');
    return parts.length <= 2 ? '•••.${parts.last}' : '${parts.first}.•••••';
  }
}

class VlessParseException implements Exception {
  const VlessParseException(this.code, [this.detail]);

  /// not_vless | bad_uuid | bad_host | bad_port | unsupported_transport | unsupported_security |
  /// unsupported_encryption | missing_reality_key
  final String code;
  final String? detail;

  @override
  String toString() => 'VlessParseException($code${detail == null ? '' : ': $detail'})';
}

final _uuidRe = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');

/// Parses one `vless://uuid@host:port?params#name` link. Throws [VlessParseException].
VlessProfile parseVless(String input) {
  final text = input.trim();
  if (!text.toLowerCase().startsWith('vless://')) throw const VlessParseException('not_vless');

  // Uri.parse does not like every character found in names, so split the fragment off first.
  final hashAt = text.indexOf('#');
  final body = hashAt >= 0 ? text.substring(0, hashAt) : text;
  final rawName = hashAt >= 0 ? text.substring(hashAt + 1) : '';
  final Uri uri;
  try {
    uri = Uri.parse(body);
  } on FormatException catch (e) {
    throw VlessParseException('bad_host', e.message);
  }

  final uuid = Uri.decodeComponent(uri.userInfo);
  if (!_uuidRe.hasMatch(uuid)) throw const VlessParseException('bad_uuid');
  final host = uri.host;
  if (host.isEmpty) throw const VlessParseException('bad_host');
  if (!uri.hasPort || uri.port <= 0 || uri.port > 65535) throw const VlessParseException('bad_port');

  final q = uri.queryParameters;
  String p(String k) => (q[k] ?? '').trim();

  var transport = p('type').toLowerCase();
  if (transport.isEmpty || transport == 'raw') transport = 'tcp';
  if (transport == 'h2') transport = 'http';
  if (transport == 'splithttp') transport = 'xhttp';
  if (!const {'tcp', 'ws', 'grpc', 'httpupgrade', 'http', 'xhttp'}.contains(transport)) {
    throw VlessParseException('unsupported_transport', transport);
  }

  // Xray "VLESS Encryption" (3x-ui: X25519 / ML-KEM-768 post-quantum). Keys are base64url, so the
  // value is kept as written; only the scheme name is checked.
  var encryption = p('encryption');
  if (encryption.isEmpty || encryption.toLowerCase() == 'none') {
    encryption = 'none';
  } else if (!encryption.startsWith('mlkem768x25519plus.') || encryption.split('.').length < 4) {
    throw VlessParseException('unsupported_encryption', encryption.split('.').first);
  }
  // HTTP/2 was removed from Xray, so it cannot be combined with encryption.
  if (encryption != 'none' && transport == 'http') throw const VlessParseException('unsupported_transport', 'h2');

  var security = p('security').toLowerCase();
  if (security.isEmpty) security = 'none';
  if (security == 'xtls') security = 'tls';
  if (!const {'none', 'tls', 'reality'}.contains(security)) {
    throw VlessParseException('unsupported_security', security);
  }
  if (security == 'reality' && p('pbk').isEmpty) throw const VlessParseException('missing_reality_key');

  String name;
  try {
    name = Uri.decodeComponent(rawName).trim();
  } on ArgumentError {
    name = rawName.trim();
  }
  if (name.isEmpty) name = host;

  return VlessProfile(
    uuid: uuid,
    host: host,
    port: uri.port,
    name: name,
    flow: p('flow'),
    security: security,
    sni: p('sni').isNotEmpty ? p('sni') : p('peer'),
    fingerprint: p('fp'),
    publicKey: p('pbk'),
    shortId: p('sid'),
    alpn: p('alpn').isEmpty ? const [] : p('alpn').split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
    allowInsecure: p('allowInsecure') == '1' || p('allowInsecure').toLowerCase() == 'true' || p('insecure') == '1',
    transport: transport,
    path: p('path'),
    hostHeader: p('host'),
    serviceName: p('serviceName'),
    encryption: encryption,
    xhttpMode: p('mode'),
    xhttpExtra: p('extra'),
    spiderX: p('spx'),
    pqv: p('pqv'),
  );
}
