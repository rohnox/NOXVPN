import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';
import '../tunnel/tunnel_platform.dart' show IpChecker, IpInfo;
import 'probe_settings.dart';

const _kProbe = 'probe.v1';

class ProbeController extends Notifier<ProbeSettings> {
  @override
  ProbeSettings build() => ProbeSettings.decode(ref.read(settingsRepositoryProvider).get(_kProbe));

  /// Saves only valid addresses (the screen checks them first; this is the last guard).
  Future<void> set(ProbeSettings s) async {
    if (probeUrlError(s.delayUrl) != null || probeUrlError(s.ipUrl) != null) return;
    if (s.ipFallbackUrl.isNotEmpty && probeUrlError(s.ipFallbackUrl) != null) return;
    await ref.read(settingsRepositoryProvider).set(_kProbe, s.encode());
    state = s;
  }

  Future<void> reset() => set(const ProbeSettings());
}

final probeSettingsProvider = NotifierProvider<ProbeController, ProbeSettings>(ProbeController.new);

/// Exit IP through whatever path the app's own traffic takes (the tunnel when connected).
/// Asks every configured address at once. The first answer that also names the COUNTRY wins at once;
/// a bare-IP answer (some addresses send only the IP) waits a short moment for a sibling that knows the
/// country, then goes out on its own. A filtered or slow address never delays the check.
class UrlIpChecker implements IpChecker {
  UrlIpChecker(
    this._urls, {
    this.countryGrace = const Duration(milliseconds: 1500),
    Future<IpInfo?> Function(String url, Duration timeout)? fetch,
    String? Function()? proxyProvider,
  }) : _fetch = fetch ?? ((url, timeout) => fetchIp(url, timeout, proxy: proxyProvider?.call()));

  final List<String> Function() _urls;
  final Future<IpInfo?> Function(String url, Duration timeout) _fetch;

  /// How long a country-less answer waits for another address that has the country.
  final Duration countryGrace;

  @override
  Future<IpInfo?> lookup({Duration timeout = const Duration(seconds: 8)}) async {
    final urls = _urls();
    if (urls.isEmpty) return null;
    final done = Completer<IpInfo?>();
    var left = urls.length;
    IpInfo? bare; // first answer without a country
    Timer? grace;
    void finish(IpInfo? v) {
      if (done.isCompleted) return;
      grace?.cancel();
      done.complete(v);
    }

    for (final u in urls) {
      unawaited(
        _fetch(u, timeout).then((info) {
          left--;
          if (done.isCompleted) return;
          if (info != null && (info.country ?? '').isNotEmpty) {
            // this answer names the country
            finish(info);
          } else if (info != null) {
            if (bare == null) {
              bare = info;
              grace = Timer(countryGrace, () => finish(bare));
            }
            if (left == 0) finish(bare);
          } else if (left == 0) {
            finish(bare);
          }
        }),
      );
    }
    return done.future;
  }

  static Future<IpInfo?> fetchIp(String url, Duration timeout, {String? proxy}) async {
    final route = (proxy != null && proxy.isNotEmpty) ? proxy : 'DIRECT';
    final client = HttpClient()
      ..connectionTimeout = timeout
      ..findProxy = ((_) => route)
      ..userAgent = 'curl/8';
    try {
      final req = await client.getUrl(Uri.parse(url)).timeout(timeout);
      final res = await req.close().timeout(timeout);
      if (res.statusCode != 200) return null;
      final body = await res.transform(utf8.decoder).join().timeout(timeout);
      return parseIpAnswer(body.length > 20000 ? body.substring(0, 20000) : body);
    } on Object {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}

HttpClient? _sharedPingClient;

HttpClient _pingClient(Duration timeout) {
  final existing = _sharedPingClient;
  if (existing != null) return existing;
  final c = HttpClient()
    ..connectionTimeout = timeout
    ..idleTimeout = const Duration(seconds: 25)
    ..maxConnectionsPerHost = 2
    ..autoUncompress = false
    ..findProxy = (_) => 'DIRECT';
  _sharedPingClient = c;
  return c;
}

/// Drops any warm keep-alive ping socket (called when the tunnel disconnects or switches servers).
void resetPingClient() {
  _sharedPingClient?.close(force: true);
  _sharedPingClient = null;
}

/// One real delay measurement to [url] (v2rayNG `generate_204` style) through the current path:
/// uses a keep-alive HTTP client with redirects disabled so repeat pings measure true single-RTT
/// latency without captive-portal false positives. If a pooled keep-alive socket was closed by an
/// intermediate proxy/NAT, automatically retries once on a fresh socket.
/// Returns ms until response headers arrive, or null on timeout/error.
Future<int?> measureDelay(String url, {Duration timeout = const Duration(seconds: 6)}) async {
  final uri = Uri.parse(url);
  for (var attempt = 0; attempt < 2; attempt++) {
    final reused = _sharedPingClient != null;
    final client = _pingClient(timeout);
    final sw = Stopwatch()..start();
    try {
      final req = await client.getUrl(uri).timeout(timeout);
      req.followRedirects = false;
      req.persistentConnection = true;
      req.headers.set(HttpHeaders.userAgentHeader, 'curl/8');
      req.headers.set(HttpHeaders.acceptHeader, '*/*');
      final res = await req.close().timeout(timeout);
      sw.stop();
      await res.drain<void>().timeout(timeout);
      final ok = res.statusCode == 204 || (res.statusCode >= 200 && res.statusCode < 400);
      return ok ? sw.elapsedMilliseconds : null;
    } on Object {
      resetPingClient();
      // Only retry immediately when a previously pooled keep-alive socket went stale.
      if (!reused || attempt == 1) return null;
    }
  }
  return null;
}
