import 'dart:convert';

import '../tunnel/tunnel_platform.dart' show IpInfo, parseTrace;

/// Settings > Test addresses: the URL used to measure the real delay through a server, and the
/// URLs used to read the exit IP (and its country) through the tunnel.
class ProbeSettings {
  const ProbeSettings({
    this.delayUrl = defaultDelayUrl,
    this.ipUrl = defaultIpUrl,
    this.ipFallbackUrl = defaultIpFallbackUrl,
  });

  static const defaultDelayUrl = 'https://cp.cloudflare.com/generate_204';
  static const defaultIpUrl = 'https://api.ip.sb/geoip';

  /// Same format as the first answer the app ever used (Cloudflare trace); an IP address, so it
  /// needs no DNS and still works where the first one is filtered.
  static const defaultIpFallbackUrl = 'https://1.1.1.1/cdn-cgi/trace';

  final String delayUrl, ipUrl, ipFallbackUrl;

  /// The exit-IP addresses to ask, in order of preference (empty fallback = only the first).
  List<String> get ipUrls => [ipUrl, if (ipFallbackUrl.isNotEmpty && ipFallbackUrl != ipUrl) ipFallbackUrl];

  bool get isDefault => delayUrl == defaultDelayUrl && ipUrl == defaultIpUrl && ipFallbackUrl == defaultIpFallbackUrl;

  ProbeSettings copyWith({String? delayUrl, String? ipUrl, String? ipFallbackUrl}) => ProbeSettings(
    delayUrl: delayUrl ?? this.delayUrl,
    ipUrl: ipUrl ?? this.ipUrl,
    ipFallbackUrl: ipFallbackUrl ?? this.ipFallbackUrl,
  );

  String encode() => jsonEncode({'delay': delayUrl, 'ip': ipUrl, 'ip2': ipFallbackUrl});

  /// Bad or missing values fall back to the defaults (a stored value is used only if valid).
  static ProbeSettings decode(String? s) {
    if (s == null || s.isEmpty) return const ProbeSettings();
    try {
      final j = jsonDecode(s) as Map<String, dynamic>;
      String pick(Object? v, String def, {bool allowEmpty = false}) {
        final x = '${v ?? ''}'.trim();
        if (allowEmpty && x.isEmpty) return '';
        return probeUrlError(x) == null ? x : def;
      }

      return ProbeSettings(
        delayUrl: pick(j['delay'], defaultDelayUrl),
        ipUrl: pick(j['ip'], defaultIpUrl),
        ipFallbackUrl: pick(j['ip2'], defaultIpFallbackUrl, allowEmpty: true),
      );
    } on Object {
      return const ProbeSettings();
    }
  }
}

/// Why [url] cannot be used as a test address, or null when it is fine:
/// `empty`, `scheme` (only http / https), `host` (no host name), `spaces`.
String? probeUrlError(String url) {
  final u = url.trim();
  if (u.isEmpty) return 'empty';
  if (u.contains(RegExp(r'\s'))) return 'spaces';
  final uri = Uri.tryParse(u);
  if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) return 'scheme';
  if (uri.host.isEmpty) return 'host';
  return null;
}

/// Reads an exit-IP answer: JSON (`{"ip": "…", "country_code": "DE"}`, as api.ip.sb, ipinfo,
/// ipwho.is and most others send), Cloudflare's `key=value` trace, or a bare IP address.
IpInfo? parseIpAnswer(String body) {
  final b = body.trim();
  if (b.isEmpty) return null;
  if (b.startsWith('{')) {
    try {
      final j = jsonDecode(b) as Map<String, dynamic>;
      final ip = '${j['ip'] ?? j['query'] ?? j['ip_addr'] ?? ''}'.trim();
      if (!_looksLikeIp(ip)) return null;
      final cc = '${j['country_code'] ?? j['countryCode'] ?? j['country'] ?? ''}'.trim().toUpperCase();
      return IpInfo(ip, RegExp(r'^[A-Z]{2}$').hasMatch(cc) ? cc : null);
    } on Object {
      return null;
    }
  }
  if (b.contains('ip=')) return parseTrace(b);
  final first = b.split(RegExp(r'\s')).first;
  return _looksLikeIp(first) ? IpInfo(first, null) : null;
}

bool _looksLikeIp(String s) =>
    RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(s) || (s.contains(':') && RegExp(r'^[0-9a-fA-F:.]+$').hasMatch(s));
