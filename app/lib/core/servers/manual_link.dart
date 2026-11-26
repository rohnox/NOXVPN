import 'dart:convert';

/// Protocols the manual builder offers (the ones the app connects with through share links).
const manualProtocols = ['vless', 'vmess', 'trojan', 'shadowsocks', 'hysteria2', 'tuic'];

/// Shadowsocks methods sing-box speaks (2022 ones first).
const manualSsMethods = [
  '2022-blake3-aes-128-gcm',
  '2022-blake3-aes-256-gcm',
  '2022-blake3-chacha20-poly1305',
  'aes-128-gcm',
  'aes-256-gcm',
  'chacha20-ietf-poly1305',
];

/// What the user typed in Add > Manual config. It is turned into an ordinary share link, which
/// then goes through the SAME parser and checks as a pasted link (nothing is trusted twice).
class ManualConfig {
  const ManualConfig({
    this.protocol = 'vless',
    this.name = '',
    this.host = '',
    this.port = 443,
    this.id = '',
    this.password = '',
    this.method = '2022-blake3-aes-128-gcm',
    this.security = 'tls',
    this.sni = '',
    this.fingerprint = '',
    this.publicKey = '',
    this.shortId = '',
    this.flow = '',
    this.transport = 'tcp',
    this.path = '',
    this.hostHeader = '',
    this.serviceName = '',
    this.insecure = false,
  });

  final String protocol, name, host;
  final int port;

  /// UUID (VLESS, VMess, TUIC).
  final String id;

  /// Trojan, Shadowsocks, Hysteria2, TUIC.
  final String password;

  /// Shadowsocks cipher.
  final String method;

  /// none | tls | reality (VLESS / VMess / Trojan).
  final String security;
  final String sni, fingerprint, publicKey, shortId, flow;

  /// tcp | ws | grpc | httpupgrade (VLESS / VMess / Trojan).
  final String transport;
  final String path, hostHeader, serviceName;
  final bool insecure;

  bool get usesId => protocol == 'vless' || protocol == 'vmess' || protocol == 'tuic';
  bool get usesPassword => protocol != 'vless' && protocol != 'vmess';
  bool get usesSecurity => protocol == 'vless' || protocol == 'vmess' || protocol == 'trojan';
  bool get usesTransport => usesSecurity;

  /// REALITY exists for VLESS only.
  List<String> get securities => switch (protocol) {
    'vless' => const ['none', 'tls', 'reality'],
    'vmess' || 'trojan' => const ['none', 'tls'],
    _ => const [],
  };

  ManualConfig copyWith({
    String? protocol,
    String? name,
    String? host,
    int? port,
    String? id,
    String? password,
    String? method,
    String? security,
    String? sni,
    String? fingerprint,
    String? publicKey,
    String? shortId,
    String? flow,
    String? transport,
    String? path,
    String? hostHeader,
    String? serviceName,
    bool? insecure,
  }) => ManualConfig(
    protocol: protocol ?? this.protocol,
    name: name ?? this.name,
    host: host ?? this.host,
    port: port ?? this.port,
    id: id ?? this.id,
    password: password ?? this.password,
    method: method ?? this.method,
    security: security ?? this.security,
    sni: sni ?? this.sni,
    fingerprint: fingerprint ?? this.fingerprint,
    publicKey: publicKey ?? this.publicKey,
    shortId: shortId ?? this.shortId,
    flow: flow ?? this.flow,
    transport: transport ?? this.transport,
    path: path ?? this.path,
    hostHeader: hostHeader ?? this.hostHeader,
    serviceName: serviceName ?? this.serviceName,
    insecure: insecure ?? this.insecure,
  );
}

/// The share link for [c] (not validated here: the caller parses it with parseShareLink).
String buildManualLink(ManualConfig c) {
  final host = c.host.trim();
  final hostPart = host.contains(':') && !host.startsWith('[') ? '[$host]' : host;
  final at = '$hostPart:${c.port}';
  final name = c.name.trim().isEmpty ? '' : '#${Uri.encodeComponent(c.name.trim())}';
  String enc(String s) => Uri.encodeComponent(s);
  String query(Map<String, String> m) {
    final kept = {
      for (final e in m.entries)
        if (e.value.isNotEmpty) e.key: e.value,
    };
    return kept.isEmpty ? '' : '?${kept.entries.map((e) => '${e.key}=${enc(e.value)}').join('&')}';
  }

  Map<String, String> v2rayParams({bool reality = false}) => {
    'type': c.transport,
    'security': c.security,
    if (c.security != 'none') 'sni': c.sni.trim(),
    if (c.security != 'none') 'fp': c.fingerprint.trim(),
    if (reality) 'pbk': c.publicKey.trim(),
    if (reality) 'sid': c.shortId.trim(),
    if (c.transport == 'ws' || c.transport == 'httpupgrade') 'path': c.path.trim(),
    if (c.transport == 'ws' || c.transport == 'httpupgrade') 'host': c.hostHeader.trim(),
    if (c.transport == 'grpc') 'serviceName': c.serviceName.trim(),
    if (c.security == 'tls' && c.insecure) 'allowInsecure': '1',
  };

  switch (c.protocol) {
    case 'vless':
      return 'vless://${c.id.trim()}@$at'
          '${query({...v2rayParams(reality: c.security == 'reality'), if (c.transport == 'tcp') 'flow': c.flow.trim(), 'encryption': 'none'})}$name';
    case 'vmess':
      final j = {
        'v': '2',
        'ps': c.name.trim(),
        'add': host,
        'port': '${c.port}',
        'id': c.id.trim(),
        'aid': '0',
        'scy': 'auto',
        'net': c.transport,
        'type': 'none',
        'host': c.hostHeader.trim(),
        'path': c.transport == 'grpc' ? c.serviceName.trim() : c.path.trim(),
        'tls': c.security == 'tls' ? 'tls' : '',
        'sni': c.sni.trim(),
        'fp': c.fingerprint.trim(),
        if (c.insecure) 'allowInsecure': '1',
      };
      return 'vmess://${base64.encode(utf8.encode(jsonEncode(j)))}';
    case 'trojan':
      return 'trojan://${enc(c.password)}@$at${query(v2rayParams())}$name';
    case 'shadowsocks':
      final user = base64Url.encode(utf8.encode('${c.method}:${c.password}')).replaceAll('=', '');
      return 'ss://$user@$at$name';
    case 'hysteria2':
      return 'hysteria2://${enc(c.password)}@$at${query({'sni': c.sni.trim(), if (c.insecure) 'insecure': '1'})}$name';
    case 'tuic':
      return 'tuic://${c.id.trim()}:${enc(c.password)}@$at'
          '${query({'sni': c.sni.trim(), 'congestion_control': 'bbr', 'alpn': 'h3', if (c.insecure) 'insecure': '1'})}$name';
    default:
      throw ArgumentError('protocol ${c.protocol}');
  }
}
