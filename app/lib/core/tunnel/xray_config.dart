import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../servers/share_link.dart';
import 'vless.dart';

/// Local SOCKS bridges between sing-box and Xray-core.
///
/// Servers only Xray can speak (VLESS Encryption, XHTTP) run inside Xray; Xray listens on
/// 127.0.0.1 with one SOCKS inbound per server (random port, random user/password so other apps
/// on the phone cannot use it), and sing-box reaches each one through a `socks` outbound. sing-box
/// keeps doing TUN, DNS and routing; the urltest / auto mode treats these servers like any other.
class XrayBridge {
  const XrayBridge({required this.ports, required this.user, required this.password});

  /// Index of the server in the plan -> local port.
  final Map<int, int> ports;
  final String user;
  final String password;

  bool get isEmpty => ports.isEmpty;

  /// Picks free local ports and random credentials for every Xray server in [servers].
  static Future<XrayBridge> allocate(List<ServerSpec> servers) async {
    final ports = <int, int>{};
    final held = <ServerSocket>[];
    try {
      for (var i = 0; i < servers.length; i++) {
        if (servers[i].engine != engineXray) continue;
        final s = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        held.add(s); // keep them open until all are picked so no port is handed out twice
        ports[i] = s.port;
      }
    } finally {
      for (final s in held) {
        await s.close();
      }
    }
    return XrayBridge(ports: ports, user: _random(12), password: _random(24));
  }

  /// sing-box outbound (without tag) for server [index].
  Map<String, Object?> socksOutbound(int index) => {
    'type': 'socks',
    'server': '127.0.0.1',
    'server_port': ports[index],
    'version': '5',
    'username': user,
    'password': password,
  };
}

String _random(int n) {
  const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final r = Random.secure();
  return String.fromCharCodes([for (var i = 0; i < n; i++) chars.codeUnitAt(r.nextInt(chars.length))]);
}

String _inTag(int i) => 'in-$i';
String _outTag(int i) => 'out-$i';

/// Xray config for the bridged servers, or null when no server needs Xray.
String? buildXrayConfig(List<ServerSpec> servers, XrayBridge bridge) {
  if (bridge.isEmpty) return null;
  final idx = bridge.ports.keys.toList()..sort();
  return const JsonEncoder.withIndent('  ').convert({
    'log': {'loglevel': 'warning'},
    'inbounds': [
      for (final i in idx)
        {
          'tag': _inTag(i),
          'listen': '127.0.0.1',
          'port': bridge.ports[i],
          'protocol': 'socks',
          'settings': {
            'auth': 'password',
            'accounts': [
              {'user': bridge.user, 'pass': bridge.password},
            ],
            'udp': true,
            'ip': '127.0.0.1',
          },
        },
    ],
    'outbounds': [
      // First outbound = default: anything unmatched is dropped, never sent around the tunnel.
      {'tag': 'block', 'protocol': 'blackhole'},
      for (final i in idx) {...servers[i].outbound, 'tag': _outTag(i)},
    ],
    'routing': {
      'rules': [
        for (final i in idx)
          {
            'type': 'field',
            'inboundTag': [_inTag(i)],
            'outboundTag': _outTag(i),
          },
      ],
    },
  });
}

/// Xray outbound (without tag) for a VLESS profile.
Map<String, Object?> xrayVlessOutbound(VlessProfile p) {
  final network = p.transport == 'tcp' ? 'raw' : p.transport;
  final stream = <String, Object?>{'network': network, 'security': p.security};
  final sni = p.sni.isNotEmpty ? p.sni : (p.hostHeader.isNotEmpty ? p.hostHeader : p.host);
  final fp = p.fingerprint.isNotEmpty ? p.fingerprint : 'chrome';
  if (p.security == 'tls') {
    stream['tlsSettings'] = {
      'serverName': sni,
      if (p.alpn.isNotEmpty) 'alpn': p.alpn,
      'fingerprint': fp,
      if (p.allowInsecure) 'allowInsecure': true,
    };
  } else if (p.security == 'reality') {
    stream['realitySettings'] = {
      'serverName': sni,
      'fingerprint': fp,
      'publicKey': p.publicKey,
      'shortId': p.shortId,
      if (p.spiderX.isNotEmpty) 'spiderX': p.spiderX,
      if (p.pqv.isNotEmpty) 'mldsa65Verify': p.pqv,
    };
  }
  switch (p.transport) {
    case 'ws':
      stream['wsSettings'] = {'path': p.path.isEmpty ? '/' : p.path, if (p.hostHeader.isNotEmpty) 'host': p.hostHeader};
    case 'grpc':
      stream['grpcSettings'] = {'serviceName': p.serviceName};
    case 'httpupgrade':
      stream['httpupgradeSettings'] = {
        'path': p.path.isEmpty ? '/' : p.path,
        if (p.hostHeader.isNotEmpty) 'host': p.hostHeader,
      };
    case 'xhttp':
      Object? extra;
      if (p.xhttpExtra.isNotEmpty) {
        try {
          extra = jsonDecode(p.xhttpExtra);
        } on FormatException {
          extra = null; // a broken "extra" is ignored rather than failing the whole server
        }
      }
      stream['xhttpSettings'] = {
        'path': p.path.isEmpty ? '/' : p.path,
        if (p.hostHeader.isNotEmpty) 'host': p.hostHeader,
        'mode': p.xhttpMode.isEmpty ? 'auto' : p.xhttpMode,
        if (extra is Map) 'extra': extra,
      };
  }
  return {
    'protocol': 'vless',
    'settings': {
      'vnext': [
        {
          'address': p.host,
          'port': p.port,
          'users': [
            {
              'id': p.uuid,
              'encryption': p.encryption,
              // Vision only on raw TCP.
              if (p.flow.isNotEmpty && network == 'raw') 'flow': p.flow,
            },
          ],
        },
      ],
    },
    'streamSettings': stream,
  };
}
