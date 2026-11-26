import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../servers/share_link.dart';

/// Cloudflare's published IPv4 ranges (https://www.cloudflare.com/ips-v4).
const cloudflareV4 = [
  '173.245.48.0/20',
  '103.21.244.0/22',
  '103.22.200.0/22',
  '103.31.4.0/22',
  '141.101.64.0/18',
  '108.162.192.0/18',
  '190.93.240.0/20',
  '188.114.96.0/20',
  '197.234.240.0/22',
  '198.41.128.0/17',
  '162.158.0.0/15',
  '104.16.0.0/13',
  '104.24.0.0/14',
  '172.64.0.0/13',
  '131.0.72.0/22',
];

/// Only configs that reach their server THROUGH a CDN can use another CDN address:
/// TLS + WebSocket / gRPC / HTTPUpgrade, a domain name (not an IP), no REALITY, sing-box engine.
bool cleanIpScannable(ServerSpec s) {
  final tls = s.outbound['tls'];
  final transport = (s.outbound['transport'] as Map?)?['type'];
  return s.engine == engineSingBox &&
      tls is Map &&
      tls['enabled'] == true &&
      tls['reality'] == null &&
      const {'ws', 'grpc', 'httpupgrade'}.contains(transport) &&
      InternetAddress.tryParse(s.host) == null;
}

/// The name the TLS handshake must carry (the CDN routes by it).
String sniOf(ServerSpec s) {
  final tls = s.outbound['tls'] as Map?;
  final sni = tls?['server_name'] as String?;
  return sni == null || sni.isEmpty ? s.host : sni;
}

/// The same server reached through [ip]: address changed, name kept for TLS and Host.
ServerSpec specWithIp(ServerSpec s, String ip) {
  final out = Map<String, Object?>.from(s.outbound)..['server'] = ip;
  final sni = sniOf(s);
  out['tls'] = {...(s.outbound['tls']! as Map).cast<String, Object?>(), 'server_name': sni};
  final tr = (s.outbound['transport'] as Map?)?.cast<String, Object?>();
  if (tr != null) {
    final t = Map<String, Object?>.from(tr);
    if (t['type'] == 'ws') {
      final headers = Map<String, Object?>.from((t['headers'] as Map?)?.cast<String, Object?>() ?? const {});
      headers.putIfAbsent('Host', () => s.host);
      t['headers'] = headers;
    } else if (t['type'] == 'httpupgrade') {
      t.putIfAbsent('host', () => s.host);
    }
    out['transport'] = t;
  }
  return ServerSpec(
    protocol: s.protocol,
    name: '${s.name} · $ip',
    host: ip,
    port: s.port,
    outbound: out,
    link: '',
    security: s.security,
    transport: s.transport,
  );
}

class CleanIpResult {
  const CleanIpResult(this.ip, this.ms, this.colo);

  final String ip;
  final int ms;

  /// Cloudflare data center that answered (e.g. "FRA").
  final String? colo;
}

/// One check: TCP + TLS (with the config's name) + `GET /cdn-cgi/trace` to [ip]. Null = failed.
typedef CleanIpProbe = Future<CleanIpResult?> Function(String ip, int port, String sni);

Future<CleanIpResult?> probeCleanIp(String ip, int port, String sni) async {
  final sw = Stopwatch()..start();
  SecureSocket? s;
  try {
    final raw = await Socket.connect(ip, port, timeout: const Duration(seconds: 2));
    s = await SecureSocket.secure(raw, host: sni).timeout(const Duration(seconds: 3));
    s.write('GET /cdn-cgi/trace HTTP/1.1\r\nHost: $sni\r\nUser-Agent: curl/8\r\nConnection: close\r\n\r\n');
    final body = await s.cast<List<int>>().transform(utf8.decoder).join().timeout(const Duration(seconds: 3));
    sw.stop();
    if (!body.startsWith('HTTP/1.1 200') || !body.contains('colo=')) return null;
    final colo = RegExp(r'colo=([A-Z]{3})').firstMatch(body)?.group(1);
    return CleanIpResult(ip, sw.elapsedMilliseconds, colo);
  } on Object {
    return null;
  } finally {
    s?.destroy();
  }
}

/// Picks [count] random addresses from Cloudflare's ranges (bigger ranges more often).
List<String> sampleCloudflareIps(int count, Random rnd) {
  final ranges = [
    for (final c in cloudflareV4)
      () {
        final p = c.split('/');
        final b = p[0].split('.').map(int.parse).toList();
        final base = (b[0] << 24) | (b[1] << 16) | (b[2] << 8) | b[3];
        return (base, 1 << (32 - int.parse(p[1])));
      }(),
  ];
  final total = ranges.fold<int>(0, (a, r) => a + r.$2);
  final out = <String>{};
  while (out.length < count) {
    var x = rnd.nextInt(total);
    for (final r in ranges) {
      if (x < r.$2) {
        final host = r.$1 + 1 + rnd.nextInt(r.$2 - 2); // never the network / broadcast address
        out.add('${(host >> 24) & 255}.${(host >> 16) & 255}.${(host >> 8) & 255}.${host & 255}');
        break;
      }
      x -= r.$2;
    }
  }
  return out.toList();
}

/// User-started, rate-limited scan: at most [count] addresses, [parallel] at a time.
/// Results are sorted fastest first; nothing leaves the phone except the checks themselves.
Future<List<CleanIpResult>> scanCleanIps(
  ServerSpec s, {
  int count = 200,
  int parallel = 8,
  CleanIpProbe probe = probeCleanIp,
  Random? rnd,
  void Function(int done, int total, int found)? progress,
  bool Function()? cancelled,
}) async {
  final ips = sampleCloudflareIps(count, rnd ?? Random.secure());
  final sni = sniOf(s);
  final found = <CleanIpResult>[];
  var done = 0;
  var next = 0;
  Future<void> worker() async {
    while (next < ips.length && !(cancelled?.call() ?? false)) {
      final ip = ips[next++];
      final r = await probe(ip, s.port, sni);
      if (r != null) found.add(r);
      done++;
      progress?.call(done, ips.length, found.length);
    }
  }

  await Future.wait([for (var i = 0; i < parallel; i++) worker()]);
  found.sort((a, b) => a.ms.compareTo(b.ms));
  return found;
}
