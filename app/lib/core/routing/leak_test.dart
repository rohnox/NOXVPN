import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../tunnel/tunnel_platform.dart';

/// ok = nothing leaks, leak = something goes around the tunnel, none = not applicable (e.g. no
/// IPv6 at all), unknown = the check itself could not finish (never reported as "ok").
enum LeakVerdict { ok, leak, none, unknown }

class DnsServerSeen {
  const DnsServerSeen(this.ip, this.country, this.isp);

  final String ip;
  final String? country;
  final String? isp;
}

class LeakReport {
  const LeakReport({
    this.ip,
    this.dns = LeakVerdict.unknown,
    this.dnsServers = const [],
    this.ipv6 = LeakVerdict.unknown,
    this.ipv6Address,
    this.ipv6Country,
  });

  final IpInfo? ip;
  final LeakVerdict dns;
  final List<DnsServerSeen> dnsServers;
  final LeakVerdict ipv6;
  final String? ipv6Address;
  final String? ipv6Country;
}

typedef HttpGet = Future<String?> Function(Uri url, Duration timeout);
typedef NameLookup = Future<void> Function(String host);

Future<String?> _httpGet(Uri url, Duration timeout) async {
  final c = HttpClient()
    ..connectionTimeout = timeout
    ..findProxy = (_) => 'DIRECT';
  try {
    final req = await c.getUrl(url).timeout(timeout);
    final res = await req.close().timeout(timeout);
    if (res.statusCode != 200) return null;
    return await res.transform(utf8.decoder).join().timeout(timeout);
  } on Object {
    return null;
  } finally {
    c.close(force: true);
  }
}

Future<void> _lookup(String host) async {
  try {
    await InternetAddress.lookup(host).timeout(const Duration(seconds: 4));
  } on Object {
    // the names do not exist; only the question reaching the test servers matters
  }
}

/// Real checks, run on the phone:
/// * public IP (Cloudflare trace)
/// * DNS leak: the phone asks for a few random names under bash.ws; the service lists which DNS
///   servers asked it. A server in [homeCountry] (the country without VPN) means DNS leaks.
/// * IPv6 leak: Cloudflare's trace over IPv6; an IPv6 seen from [homeCountry] means IPv6 goes
///   around the tunnel.
class LeakTester {
  LeakTester({required this.ip, HttpGet? get, NameLookup? lookup})
    : _get = get ?? _httpGet,
      _lookupName = lookup ?? _lookup;

  final IpChecker ip;
  final HttpGet _get;
  final NameLookup _lookupName;

  Future<LeakReport> run({String homeCountry = 'IR'}) async {
    final home = homeCountry.toUpperCase();
    final results = await Future.wait([ip.lookup(timeout: const Duration(seconds: 8)), _dns(home), _ipv6(home)]);
    final dns = results[1] as (LeakVerdict, List<DnsServerSeen>);
    final v6 = results[2] as (LeakVerdict, String?, String?);
    return LeakReport(
      ip: results[0] as IpInfo?,
      dns: dns.$1,
      dnsServers: dns.$2,
      ipv6: v6.$1,
      ipv6Address: v6.$2,
      ipv6Country: v6.$3,
    );
  }

  Future<(LeakVerdict, List<DnsServerSeen>)> _dns(String home) async {
    const t = Duration(seconds: 10);
    final id = (await _get(Uri.parse('https://bash.ws/id'), t))?.trim();
    if (id == null || !RegExp(r'^\d{3,}$').hasMatch(id)) return (LeakVerdict.unknown, const <DnsServerSeen>[]);
    await Future.wait([for (var i = 1; i <= 6; i++) _lookupName('$i.$id.bash.ws')]);
    final body = await _get(Uri.parse('https://bash.ws/dnsleak/test/$id?json'), t);
    if (body == null) return (LeakVerdict.unknown, const <DnsServerSeen>[]);
    try {
      final list = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
      final servers = [
        for (final e in list)
          if (e['type'] == 'dns')
            DnsServerSeen(e['ip'] as String? ?? '', (e['country'] as String?)?.toUpperCase(), e['asn'] as String?),
      ];
      if (servers.isEmpty) return (LeakVerdict.unknown, servers);
      final leak = servers.any((s) => s.country == home);
      return (leak ? LeakVerdict.leak : LeakVerdict.ok, servers);
    } on Object {
      return (LeakVerdict.unknown, const <DnsServerSeen>[]);
    }
  }

  Future<(LeakVerdict, String?, String?)> _ipv6(String home) async {
    final body = await _get(Uri.parse('https://[2606:4700:4700::1111]/cdn-cgi/trace'), const Duration(seconds: 6));
    if (body == null) return (LeakVerdict.none, null, null); // no IPv6 way out at all
    final info = parseTrace(body);
    if (info == null) return (LeakVerdict.unknown, null, null);
    final c = info.country?.toUpperCase();
    return (c == home ? LeakVerdict.leak : LeakVerdict.ok, info.ip, c);
  }
}
