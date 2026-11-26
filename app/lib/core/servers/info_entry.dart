import 'share_link.dart';

/// Some panels add fake "servers" to a subscription that carry INFORMATION instead of a way to
/// connect: "USER code: …", remaining quota, expiry date. They are not servers: they never reach the
/// connection plan, the server list or the tests. Their text is shown in the subscription details.
class InfoEntry {
  const InfoEntry(this.text);

  /// The readable text (the entry's name, decoded).
  final String text;
}

const _unusableHosts = {'0.0.0.0', '127.0.0.1', '::', '::1', 'localhost', '1.1.1.1.invalid', '0'};

/// Name patterns of such entries: a label followed by a colon ("USER code: x", "Remaining: 5 GB",
/// "Expire: 2026-12-01"), in English and Persian, or an entry that is only a quota / expiry emoji line.
final _namePatterns = <RegExp>[
  RegExp(
    r'^[^\p{L}\p{N}]*(user|username|uuid|id|code|expire[sd]?|expiry|expiration|remaining|remain|left|traffic|data|volume|usage|used|quota|days?|subscription|sub|plan|status|support|channel|telegram|website|contact)\b[^:：\n]{0,24}[:：]',
    caseSensitive: false,
    unicode: true,
  ),
  RegExp(
    r'^[^\p{L}\p{N}]*(کاربر|کد|حجم|ترافیک|مانده|باقی‌?مانده|انقضا|اعتبار|پشتیبانی|اشتراک|وضعیت|روز)[^:：\n]{0,24}[:：]',
    unicode: true,
  ),
  RegExp(r'^\s*(📊|⏳|📅|🕒|💰|ℹ️|📢)'),
];

/// True when a share link's NAME says it is information, not a server.
bool nameLooksLikeInfo(String name) {
  final n = name.trim();
  if (n.isEmpty) return false;
  return _namePatterns.any((p) => p.hasMatch(n));
}

/// True when a parsed server cannot be a real endpoint: an unusable address (0.0.0.0, 127.0.0.1,
/// localhost) or port, or an info-style name.
bool isInfoServer(ServerSpec s) {
  final host = s.host.trim().toLowerCase();
  if (_unusableHosts.contains(host)) return true;
  if (s.port <= 1 && s.protocol != 'wireguard' && s.protocol != 'openvpn') return true;
  return nameLooksLikeInfo(s.name);
}

/// The name part of a share link (`#fragment`), decoded; '' when there is none.
String linkName(String link) {
  final i = link.indexOf('#');
  if (i < 0 || i == link.length - 1) return '';
  final raw = link.substring(i + 1);
  try {
    return Uri.decodeComponent(raw).trim();
  } on ArgumentError {
    return raw.trim();
  }
}
