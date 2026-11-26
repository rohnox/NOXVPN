import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Settings > Share proxy: while connected, the phone also offers its VPN as a SOCKS5 / HTTP
/// proxy (one port, both) to other devices on the same Wi-Fi or on the phone's hotspot.
/// Off by default; a username and password are required unless the user turns them off.
class ShareSettings {
  const ShareSettings({
    this.enabled = false,
    this.port = defaultPort,
    this.auth = true,
    this.user = '',
    this.pass = '',
  });

  factory ShareSettings.decode(String? s) {
    if (s == null || s.isEmpty) return const ShareSettings();
    try {
      final j = jsonDecode(s) as Map<String, dynamic>;
      final port = j['port'];
      return ShareSettings(
        enabled: j['enabled'] == true,
        port: port is int && port >= 1024 && port <= 65535 ? port : defaultPort,
        auth: j['auth'] != false,
        user: j['user'] as String? ?? '',
        pass: j['pass'] as String? ?? '',
      );
    } on Object {
      return const ShareSettings();
    }
  }

  static const defaultPort = 10808;

  final bool enabled;
  final int port;
  final bool auth;
  final String user, pass;

  String encode() => jsonEncode({'enabled': enabled, 'port': port, 'auth': auth, 'user': user, 'pass': pass});

  ShareSettings copyWith({bool? enabled, int? port, bool? auth, String? user, String? pass}) => ShareSettings(
    enabled: enabled ?? this.enabled,
    port: port ?? this.port,
    auth: auth ?? this.auth,
    user: user ?? this.user,
    pass: pass ?? this.pass,
  );

  /// sing-box inbound: SOCKS5 + HTTP on one port, on every network of the phone.
  Map<String, Object?> inbound() => {
    'type': 'mixed',
    'tag': shareInboundTag,
    'listen': '0.0.0.0',
    'listen_port': port,
    if (auth && user.isNotEmpty)
      'users': [
        {'username': user, 'password': pass},
      ],
  };

  /// Local networks kept outside the VPN interface while sharing, so answers to the other
  /// devices go straight back on Wi-Fi / hotspot instead of into the tunnel.
  static const lanRanges = ['10.0.0.0/8', '192.168.0.0/16'];
}

const shareInboundTag = 'share-in';

/// A random login that is easy to type on another device (no look-alike characters).
String randomToken(int length, {Random? random}) {
  const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
  final r = random ?? Random.secure();
  return List.generate(length, (_) => chars[r.nextInt(chars.length)]).join();
}

/// The phone's addresses other devices can reach (Wi-Fi, hotspot, USB/Ethernet), IPv4 only.
/// The VPN interface itself (tun, 172.19.0.1) is left out.
Future<List<String>> lanAddresses() async {
  try {
    final list = await NetworkInterface.list(type: InternetAddressType.IPv4);
    return [
      for (final ni in list)
        if (!ni.name.startsWith('tun') && !ni.name.startsWith('rmnet') && !ni.name.startsWith('lo'))
          for (final a in ni.addresses)
            if (!a.isLoopback && !a.address.startsWith('172.19.') && !a.address.startsWith('169.254.')) a.address,
    ];
  } on Object {
    return const [];
  }
}
