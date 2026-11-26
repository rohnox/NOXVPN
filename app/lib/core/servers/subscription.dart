import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../brand/brand_config.g.dart';
import '../device/device_headers.dart';
import '../device/panel_profile.dart';
import 'info_entry.dart';
import 'share_link.dart';

/// Data usage and expiry exactly as the panel reports them (`subscription-userinfo`).
class SubscriptionUsage {
  const SubscriptionUsage({this.upload, this.download, this.total, this.expire});

  final int? upload, download, total;

  /// null = the panel did not send it; DateTime(0) style "0" means unlimited (see [unlimitedTime]).
  final DateTime? expire;

  int? get used => upload == null && download == null ? null : (upload ?? 0) + (download ?? 0);

  /// Panels send total=0 for "unlimited".
  bool get unlimitedData => total == 0;

  /// Panels send expire=0 for "never".
  bool get unlimitedTime => expire?.millisecondsSinceEpoch == 0;
}

/// Parses `upload=1; download=2; total=3; expire=1700000000`.
SubscriptionUsage? parseUserInfo(String? header) {
  if (header == null || header.trim().isEmpty) return null;
  final m = <String, int>{};
  for (final part in header.split(';')) {
    final kv = part.split('=');
    if (kv.length != 2) continue;
    final v = int.tryParse(kv[1].trim().split('.').first);
    if (v != null) m[kv[0].trim().toLowerCase()] = v;
  }
  if (m.isEmpty) return null;
  final e = m['expire'];
  return SubscriptionUsage(
    upload: m['upload'],
    download: m['download'],
    total: m['total'],
    expire: e == null ? null : DateTime.fromMillisecondsSinceEpoch(e * 1000, isUtc: true),
  );
}

/// One entry that could not be used, with the reason code (see [ShareLinkException]).
class SkippedEntry {
  const SkippedEntry(this.scheme, this.code);

  final String scheme;
  final String code;
}

class DecodedSubscription {
  const DecodedSubscription(this.servers, this.skipped, [this.infos = const []]);

  final List<ServerSpec> servers;
  final List<SkippedEntry> skipped;

  /// Fake entries that carry information (user code, quota, expiry): not servers, see [InfoEntry].
  final List<InfoEntry> infos;
}

/// Decodes a subscription body: base64 list, plain list of links, or sing-box JSON.
/// Duplicates are removed (first one wins).
DecodedSubscription decodeSubscription(String body) {
  final text = body.trim();
  final servers = <ServerSpec>[];
  final skipped = <SkippedEntry>[];
  final infos = <InfoEntry>[];
  final seen = <String>{};

  void add(ServerSpec s) {
    if (isInfoServer(s)) {
      infos.add(InfoEntry(s.name));
      return;
    }
    if (seen.add(s.dedupKey)) servers.add(s);
  }

  if (text.startsWith('{')) {
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      for (final o in (j['outbounds'] as List? ?? const [])) {
        final spec = _fromSingBoxOutbound(Map<String, Object?>.from(o as Map));
        if (spec != null) add(spec);
      }
      return DecodedSubscription(servers, skipped, infos);
    } on Object {
      // not JSON after all: fall through to the link formats
    }
  }

  var lines = _splitLinks(text);
  if (!lines.any((l) => l.contains('://'))) {
    try {
      lines = _splitLinks(_b64(text));
    } on Object {
      return DecodedSubscription(servers, skipped, infos);
    }
  }
  for (final line in lines) {
    if (!line.contains('://')) continue;
    try {
      add(parseShareLink(line));
    } on ShareLinkException catch (e) {
      // an unusable entry whose NAME is information (quota, user code) is an info entry, not an error
      final name = linkName(line);
      if (nameLooksLikeInfo(name)) {
        infos.add(InfoEntry(name));
      } else {
        skipped.add(SkippedEntry(schemeOf(line), e.code));
      }
    }
  }
  return DecodedSubscription(servers, skipped, infos);
}

List<String> _splitLinks(String s) =>
    const LineSplitter().convert(s).map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

String _b64(String s) {
  var t = s.replaceAll(RegExp(r'\s'), '').replaceAll('-', '+').replaceAll('_', '/');
  while (t.length % 4 != 0) {
    t += '=';
  }
  return utf8.decode(base64.decode(t), allowMalformed: true);
}

const _singBoxProtocols = {'vless', 'vmess', 'trojan', 'shadowsocks', 'hysteria2', 'tuic'};

ServerSpec? _fromSingBoxOutbound(Map<String, Object?> o) {
  final type = o['type'] as String?;
  if (!_singBoxProtocols.contains(type)) return null;
  final host = o['server'] as String? ?? '';
  final port = (o['server_port'] as num?)?.toInt() ?? 0;
  if (host.isEmpty || port <= 0) return null;
  final out = Map<String, Object?>.from(o)..remove('tag');
  final tls = o['tls'] as Map?;
  final security = tls == null || tls['enabled'] != true ? '' : (tls['reality'] is Map ? 'reality' : 'tls');
  final transport = (o['transport'] as Map?)?['type'] as String? ?? 'tcp';
  return ServerSpec(
    protocol: type!,
    name: o['tag'] as String? ?? host,
    host: host,
    port: port,
    outbound: out,
    link: jsonEncode(o),
    security: security,
    transport: transport,
  );
}

/// What one download of a subscription produced.
class FetchedSubscription {
  const FetchedSubscription({
    required this.decoded,
    this.usage,
    this.title,
    this.updateHours,
    this.supportUrl,
    this.webPageUrl,
    this.announce,
    this.announceUrl,
  });

  final DecodedSubscription decoded;
  final SubscriptionUsage? usage;
  final String? title;
  final int? updateHours;
  final String? supportUrl;
  final String? webPageUrl;

  /// The panel's announcement (`announce` header: 3x-ui "Announce", Marzban / Rebecca / PasarGuard).
  final String? announce;

  /// Optional link for the announcement (`announce-url` header); only http(s) is kept.
  final String? announceUrl;
}

class SubscriptionFetchException implements Exception {
  const SubscriptionFetchException(this.code, [this.detail]);

  /// bad_url | http_status | network | timeout | empty | device_limit
  final String code;
  final String? detail;

  @override
  String toString() => 'SubscriptionFetchException($code${detail == null ? '' : ': $detail'})';
}

abstract interface class SubscriptionFetcher {
  Future<FetchedSubscription> fetch(String url);
}

/// Downloads a subscription. The User-Agent is neutral, so panels (3x-ui, Marzban family:
/// Rebecca, PasarGuard) return their default share-link list.
///
/// Device limit: [device] adds the device headers (names from the panel profile) to EVERY download, and only
/// to the host of the subscription itself: a redirect to another host is followed without them.
class HttpSubscriptionFetcher implements SubscriptionFetcher {
  HttpSubscriptionFetcher({
    this.userAgent = '${BrandConfig.userAgentToken}/0.3 (sing-box 1.14.4)',
    this.timeout = const Duration(seconds: 15),
    this.device,
    this.profile = const PanelProfile(),
  });

  final String userAgent;

  /// The whole download (connect, headers, body) must finish within this time.
  final Duration timeout;

  final DeviceRequestHeaders? device;
  final PanelProfile profile;

  @override
  Future<FetchedSubscription> fetch(String url) =>
      _fetch(url).timeout(timeout, onTimeout: () => throw const SubscriptionFetchException('timeout'));

  Future<FetchedSubscription> _fetch(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) {
      throw const SubscriptionFetchException('bad_url');
    }
    final parts = await device?.build();
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15)
      ..userAgent = parts?.userAgent ?? userAgent
      ..findProxy = (_) => 'DIRECT';
    try {
      // Redirects are followed by hand (at most 5, like before) so that the device headers never leave the
      // subscription's own host.
      var target = uri;
      var hops = 0;
      late HttpClientResponse res;
      while (true) {
        final req = await client.getUrl(target).timeout(const Duration(seconds: 15));
        req.followRedirects = false;
        if (parts != null && target.host.toLowerCase() == uri.host.toLowerCase()) {
          parts.headers.forEach(req.headers.set);
        }
        res = await req.close().timeout(const Duration(seconds: 20));
        final location = res.headers.value(HttpHeaders.locationHeader);
        if (res.isRedirect && location != null && hops < 5) {
          await res.drain<void>();
          final next = Uri.tryParse(location);
          if (next == null) throw const SubscriptionFetchException('network', 'bad redirect');
          target = target.resolveUri(next);
          if (!(target.scheme == 'http' || target.scheme == 'https') || target.host.isEmpty) {
            throw const SubscriptionFetchException('network', 'bad redirect');
          }
          hops++;
          continue;
        }
        break;
      }
      String? h(String name) => headerText(res.headers.value(name));
      if (res.statusCode != 200) {
        // The panel's "device limit reached" answer (panel profile) is told apart from a plain error.
        var body = '';
        if (profile.limitConfigured) {
          body = await _readCapped(res);
        } else {
          await res.drain<void>();
        }
        if (profile.isLimitAnswer(status: res.statusCode, header: h, body: body)) {
          throw const SubscriptionFetchException('device_limit');
        }
        throw SubscriptionFetchException('http_status', '${res.statusCode}');
      }
      final body = await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 30));
      if (profile.isLimitAnswer(status: res.statusCode, header: h, body: body)) {
        throw const SubscriptionFetchException('device_limit');
      }
      final decoded = decodeSubscription(body);
      if (decoded.servers.isEmpty && decoded.skipped.isEmpty) throw const SubscriptionFetchException('empty');
      return FetchedSubscription(
        decoded: decoded,
        usage: parseUserInfo(h('subscription-userinfo')),
        title: decodeProfileTitle(h('profile-title')),
        updateHours: int.tryParse(h('profile-update-interval') ?? ''),
        supportUrl: h('support-url'),
        webPageUrl: h('profile-web-page-url'),
        announce: decodeAnnounce(h('announce')),
        announceUrl: decodeAnnounceUrl(h('announce-url')),
      );
    } on SubscriptionFetchException {
      rethrow;
    } on TimeoutException {
      throw const SubscriptionFetchException('timeout');
    } on Object catch (e) {
      throw SubscriptionFetchException('network', e.toString());
    } finally {
      client.close(force: true);
    }
  }

  /// At most 4 KB of an error answer, only to look for the panel's device-limit text.
  static Future<String> _readCapped(HttpClientResponse res) async {
    final bytes = <int>[];
    await for (final chunk in res.timeout(const Duration(seconds: 10))) {
      if (bytes.length < 4096) bytes.addAll(chunk.take(4096 - bytes.length));
    }
    return utf8.decode(bytes, allowMalformed: true);
  }
}

/// dart:io hands header bytes over as Latin-1; panels that put raw UTF-8 (e.g. Persian) in a
/// header would show up garbled, so such values are decoded again as UTF-8.
String? headerText(String? v) {
  if (v == null || !v.codeUnits.any((c) => c > 0x7f) || v.codeUnits.any((c) => c > 0xff)) return v;
  try {
    return utf8.decode(latin1.encode(v));
  } on FormatException {
    return v;
  }
}

/// `announce` may be plain, "base64:...", or percent-encoded (non-ASCII text in an HTTP header).
/// Capped at 500 characters; empty = no announcement.
String? decodeAnnounce(String? raw) {
  final decoded = decodeProfileTitle(raw);
  if (decoded == null) return null;
  var t = decoded;
  if (t.contains('%')) {
    try {
      t = Uri.decodeComponent(t);
    } on ArgumentError {
      // a literal "%" in the text: keep it as sent
    }
  }
  t = t.trim();
  if (t.isEmpty) return null;
  return t.length > 500 ? '${t.substring(0, 500)}…' : t;
}

/// `announce-url` may be plain or "base64:..."; only an absolute http(s) address is accepted.
String? decodeAnnounceUrl(String? raw) {
  final t = decodeProfileTitle(raw)?.trim();
  if (t == null || t.isEmpty || t.length > 2000) return null;
  final u = Uri.tryParse(t);
  if (u == null || !(u.scheme == 'http' || u.scheme == 'https') || u.host.isEmpty) return null;
  return t;
}

/// `profile-title` may be plain or "base64:...".
String? decodeProfileTitle(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final t = raw.trim();
  if (t.startsWith('base64:')) {
    try {
      return _b64(t.substring(7)).trim();
    } on Object {
      return null;
    }
  }
  return t;
}
