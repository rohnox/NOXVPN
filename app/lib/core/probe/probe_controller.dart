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
  }) : _fetch = fetch ?? fetchIp;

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

  static Future<IpInfo?> fetchIp(String url, Duration timeout) async {
    final client = HttpClient()
      ..connectionTimeout = timeout
      ..findProxy = ((_) => 'DIRECT')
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

/// One real delay measurement to [url] through the current path: ms until the answer's
/// headers arrive, null when there is no answer.
Future<int?> measureDelay(String url, {Duration timeout = const Duration(seconds: 5)}) async {
  final client = HttpClient()
    ..connectionTimeout = timeout
    ..findProxy = (_) => 'DIRECT';
  final sw = Stopwatch()..start();
  try {
    final req = await client.getUrl(Uri.parse(url)).timeout(timeout);
    final res = await req.close().timeout(timeout);
    sw.stop();
    await res.drain<void>().timeout(timeout);
    return res.statusCode < 500 ? sw.elapsedMilliseconds : null;
  } on Object {
    return null;
  } finally {
    client.close(force: true);
  }
}
