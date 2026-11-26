import 'dart:convert';

import '../profiles/vpn_file.dart';
import '../routing/route_config.dart';
import '../servers/share_link.dart';
import 'tunnel_state.dart';

/// The OpenVPN 3 engine (second core next to sing-box), seen from Dart: which plans it runs, what it is told to
/// do, and how its failures are named. The engine itself is native (android/app/src/main/cpp, Kotlin OpenVpnEngine).
///
/// Rule (docs/reports/rev-4-1-openvpn-integration.md): the engine runs a plan only when
///   * the `openvpn_enabled` flag is on (brand.yaml, or the `-OpenVpn` test build), AND
///   * the build really contains the native library (asked from the phone), AND
///   * the plan is exactly ONE profile and that profile is an OpenVPN file, AND
///   * the OpenVPN 3 core understands that file ([openVpn3Unsupported]).
/// Everything else (every other protocol, several profiles at once, a file the core cannot run, flag off) stays on
/// sing-box exactly as before.

/// Why a plan stays on sing-box, or null when the OpenVPN 3 engine runs it.
String? whyNotOpenVpn3(List<ServerSpec> specs, {required bool flag, required bool available}) {
  if (!flag) return 'flag_off';
  if (!available) return 'engine_missing';
  if (specs.length != 1) return 'not_single';
  final s = specs.single;
  if (s.protocol != 'openvpn') return 'not_openvpn';
  if (!VpnFile.isStored(s.link)) return 'not_a_file';
  return openVpn3Unsupported(VpnFile.decode(s.link).text);
}

/// The engine that runs [specs]: [engineOpenVpn] or [engineSingBox].
String selectEngine(List<ServerSpec> specs, {required bool flag, required bool available}) =>
    whyNotOpenVpn3(specs, flag: flag, available: available) == null ? engineOpenVpn : engineSingBox;

/// What the native OpenVPN engine is started with (JSON; parsed by Kotlin `OpenVpnEngine.Request.parse`).
/// Nothing from routing rules is used: the OpenVPN server decides the routes and DNS it pushes. The app's own
/// per-app split, a custom MTU and its DNS choice (only as a fallback when the server pushes none) are applied.
String buildOpenVpnRequest(
  ServerSpec spec, {
  required NetOptions net,
  String? name,
  bool detailed = false,
  int connTimeoutSeconds = 30,
}) {
  final file = VpnFile.decode(spec.link);
  final apps = RouteConfig(net, proxyTag: 'proxy', directTag: 'direct').tunApps;
  final dns = net.settings.dns.remoteServer.server;
  final mtu = net.settings.conn.mtu;
  return jsonEncode({
    'ovpn': file.text,
    'username': file.username,
    'password': file.password,
    // 9000 is the app's "automatic" value; only a deliberate lower value is imposed on the tunnel
    'mtu': mtu < 9000 ? mtu : 0,
    'include': (apps['include_package'] as List?)?.cast<String>() ?? const <String>[],
    'exclude': (apps['exclude_package'] as List?)?.cast<String>() ?? const <String>[],
    'dns': RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(dns) ? [dns] : const ['1.1.1.1'],
    'detailed': detailed,
    'connTimeout': connTimeoutSeconds,
    'name': name ?? spec.name,
  });
}

/// The user-facing error code for a failure the OpenVPN 3 engine reported: [code] is the core's event / status
/// name (`AUTH_FAILED`, `CONNECTION_TIMEOUT`, ...), [detail] its text.
String openVpnFailureCode(String? code, [String? detail]) {
  final c = (code ?? '').toUpperCase();
  const auth = {'AUTH_FAILED', 'DYNAMIC_CHALLENGE', 'NEED_CREDS', 'SESSION_EXPIRED', 'CREDENTIALS', 'PROXY_NEED_CREDS'};
  const noResponse = {'CONNECTION_TIMEOUT', 'INACTIVE_TIMEOUT', 'TRANSPORT_ERROR', 'RELAY_ERROR', 'PROXY_ERROR'};
  const tun = {'TUN_SETUP_FAILED', 'TUN_IFACE_CREATE', 'TUN_IFACE_DISABLED', 'TUN_HALT', 'TUN_ERROR'};
  // some servers report a cipher mismatch with the same AUTH_FAILED event as a wrong password: the text tells
  if (c == 'AUTH_FAILED' && (detail ?? '').toLowerCase().contains('cipher')) return TunnelErrors.ovpnCipher;
  if (auth.contains(c)) return TunnelErrors.ovpnAuthFailed;
  if (noResponse.contains(c)) return TunnelErrors.ovpnNoResponse;
  if (c.startsWith('TLS_') || c == 'CERT_VERIFY_FAIL' || c.startsWith('SSL_')) return TunnelErrors.ovpnTls;
  if (tun.contains(c)) return TunnelErrors.ovpnTun;
  if (c == 'CONFIG' || c == 'EPKI_ERROR' || c == 'EPKI_INVALID_ALIAS' || c == 'CLIENT_SETUP' || c == 'COMPRESS_ERROR') {
    return TunnelErrors.ovpnConfig;
  }
  if (c == 'ENGINE_MISSING') return TunnelErrors.ovpnEngineMissing;
  return TunnelErrors.startFailed;
}
