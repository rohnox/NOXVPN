import 'dart:convert';
import 'dart:io';

import 'net_settings.dart';
import 'route_config.dart';

/// Version of the lists in assets/rules (copied to the phone when it changes).
const ruleListsVersion = 'iran-rules-202611171353';

/// A sing-box "source" rule set read back in Dart, matched the way sing-box matches it.
class RuleList {
  RuleList({Set<String>? domains, Set<String>? suffixes, List<RegExp>? regexes, List<Cidr>? cidrs})
    : domains = domains ?? {},
      suffixes = suffixes ?? {},
      regexes = regexes ?? [],
      cidrs = cidrs ?? [];

  factory RuleList.parse(String json) {
    final l = RuleList();
    final rules = (jsonDecode(json) as Map<String, dynamic>)['rules'] as List;
    for (final r in rules.cast<Map<String, dynamic>>()) {
      l.domains.addAll([for (final d in r['domain'] as List? ?? const []) (d as String).toLowerCase()]);
      l.suffixes.addAll([for (final d in r['domain_suffix'] as List? ?? const []) (d as String).toLowerCase()]);
      l.regexes.addAll([for (final d in r['domain_regex'] as List? ?? const []) RegExp(d as String)]);
      for (final c in r['ip_cidr'] as List? ?? const []) {
        final p = Cidr.tryParse(c as String);
        if (p != null) l.cidrs.add(p);
      }
    }
    return l;
  }

  final Set<String> domains;
  final Set<String> suffixes;
  final List<RegExp> regexes;
  final List<Cidr> cidrs;

  /// The entry that matched [host] (for "why?"), or null.
  String? matchDomain(String host) {
    final h = host.toLowerCase();
    if (domains.contains(h)) return h;
    // suffix "example.com" matches example.com and *.example.com; ".ir" matches *.ir
    final labels = h.split('.');
    for (var i = 0; i < labels.length; i++) {
      final tail = labels.sublist(i).join('.');
      if (suffixes.contains(tail)) return tail;
      if (i > 0 && suffixes.contains('.$tail')) return '.$tail';
    }
    for (final r in regexes) {
      if (r.hasMatch(h)) return r.pattern;
    }
    return null;
  }

  String? matchIp(InternetAddress ip) {
    for (final c in cidrs) {
      if (c.contains(ip)) return c.text;
    }
    return null;
  }
}

class Cidr {
  Cidr(this.text, this._bytes, this.bits);

  static Cidr? tryParse(String s) {
    final i = s.indexOf('/');
    final addr = InternetAddress.tryParse(i < 0 ? s : s.substring(0, i));
    if (addr == null) return null;
    final max = addr.rawAddress.length * 8;
    final bits = i < 0 ? max : int.tryParse(s.substring(i + 1));
    if (bits == null || bits < 0 || bits > max) return null;
    return Cidr(s, addr.rawAddress, bits);
  }

  final String text;
  final List<int> _bytes;
  final int bits;

  bool contains(InternetAddress ip) {
    final b = ip.rawAddress;
    if (b.length != _bytes.length) return false;
    var left = bits;
    for (var k = 0; k < b.length && left > 0; k++) {
      final take = left >= 8 ? 8 : left;
      final mask = (0xFF << (8 - take)) & 0xFF;
      if ((b[k] & mask) != (_bytes[k] & mask)) return false;
      left -= take;
    }
    return true;
  }
}

/// The lists the app ships with, by rule-set tag.
class RuleLists {
  const RuleLists(this.byTag);

  final Map<String, RuleList> byTag;

  RuleList get iranSites => byTag[ruleSetIranSites] ?? RuleList();
  RuleList get iranIps => byTag[ruleSetIranIps] ?? RuleList();
  RuleList get ads => byTag[ruleSetAds] ?? RuleList();
}

enum RouteReason { lan, ipv6Off, userRule, ads, iranSite, iranIp, modeGlobal, modeSmart, modeDirect }

/// The answer of "why?" for one address.
class RouteDecision {
  const RouteDecision(this.action, this.reason, {this.rule, this.ruleIndex, this.matched, this.ips = const []});

  final RuleAction action;
  final RouteReason reason;
  final RouteRule? rule;

  /// Position of [rule] in the profile (0 = top).
  final int? ruleIndex;

  /// The list entry or value that matched (e.g. ".ir", "5.160.0.0/14").
  final String? matched;

  /// Addresses the name was resolved to (IP rules are checked against these).
  final List<InternetAddress> ips;
}

/// Explains how the tunnel would route [input] (a name or an IP), in the same order as the
/// generated sing-box rules (see RouteConfig.routeRules).
RouteDecision explainRoute(String input, NetSettings s, RuleLists lists, {List<InternetAddress> resolved = const []}) {
  var host = input.trim().toLowerCase();
  final u = Uri.tryParse(host.contains('://') ? host : 'x://$host');
  if (u != null && u.host.isNotEmpty) host = u.host;
  final literal = InternetAddress.tryParse(host);
  final ips = literal != null ? [literal] : resolved;
  final name = literal == null ? host : null;
  final p = s.profile;
  final c = s.conn;

  if (c.ipv6 == Ipv6Mode.disable && ips.isNotEmpty && ips.every((a) => a.type == InternetAddressType.IPv6)) {
    return RouteDecision(RuleAction.block, RouteReason.ipv6Off, ips: ips);
  }
  if (c.lanDirect && ips.any(_isPrivate)) {
    return RouteDecision(RuleAction.direct, RouteReason.lan, ips: ips);
  }
  for (var i = 0; i < p.rules.length; i++) {
    final r = p.rules[i];
    if (!r.enabled || (!r.isList && r.value.isEmpty)) continue;
    final m = _matchRule(r, name, ips, lists);
    if (m != null) return RouteDecision(r.action, RouteReason.userRule, rule: r, ruleIndex: i, matched: m, ips: ips);
  }
  if (p.blockAds && name != null) {
    final m = lists.ads.matchDomain(name);
    if (m != null) return RouteDecision(RuleAction.block, RouteReason.ads, matched: m, ips: ips);
  }
  if (p.mode == RoutingMode.smart) {
    final m = name == null ? null : lists.iranSites.matchDomain(name);
    if (m != null) return RouteDecision(RuleAction.direct, RouteReason.iranSite, matched: m, ips: ips);
    for (final a in ips) {
      final mi = lists.iranIps.matchIp(a);
      if (mi != null) return RouteDecision(RuleAction.direct, RouteReason.iranIp, matched: mi, ips: ips);
    }
  }
  return switch (p.mode) {
    RoutingMode.direct => RouteDecision(RuleAction.direct, RouteReason.modeDirect, ips: ips),
    RoutingMode.smart => RouteDecision(RuleAction.proxy, RouteReason.modeSmart, ips: ips),
    RoutingMode.global => RouteDecision(RuleAction.proxy, RouteReason.modeGlobal, ips: ips),
  };
}

String? _matchRule(RouteRule r, String? name, List<InternetAddress> ips, RuleLists lists) {
  switch (r.type) {
    case RuleType.domain:
      return name == r.value ? r.value : null;
    case RuleType.suffix:
      return name != null && (name == r.value || name.endsWith('.${r.value}')) ? r.value : null;
    case RuleType.keyword:
      return name != null && name.contains(r.value) ? r.value : null;
    case RuleType.cidr:
      final c = Cidr.tryParse(r.value);
      return c != null && ips.any(c.contains) ? r.value : null;
    case RuleType.iran:
      final m = name == null ? null : lists.iranSites.matchDomain(name);
      if (m != null) return m;
      for (final a in ips) {
        final mi = lists.iranIps.matchIp(a);
        if (mi != null) return mi;
      }
      return null;
    case RuleType.ads:
      return name == null ? null : lists.ads.matchDomain(name);
  }
}

bool _isPrivate(InternetAddress a) {
  final b = a.rawAddress;
  if (a.type == InternetAddressType.IPv4) {
    return b[0] == 10 ||
        b[0] == 127 ||
        (b[0] == 172 && b[1] >= 16 && b[1] <= 31) ||
        (b[0] == 192 && b[1] == 168) ||
        (b[0] == 169 && b[1] == 254) ||
        (b[0] == 100 && b[1] >= 64 && b[1] <= 127);
  }
  return a.isLoopback || (b[0] & 0xFE) == 0xFC || (b[0] == 0xFE && (b[1] & 0xC0) == 0x80);
}
