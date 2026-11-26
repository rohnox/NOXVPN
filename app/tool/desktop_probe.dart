// Desktop check of the app's config generator against a REAL server, without a phone:
//   dart run tool/desktop_probe.dart <file with one share link | .ovpn | wg .conf> <out dir>
//                                    [--user=<openvpn login> --pass=<password>]
// Writes the exact configs the app would use:
//   <out>/singbox.json  sing-box, except that the TUN inbound is replaced by a local mixed
//                       (SOCKS/HTTP) inbound on 127.0.0.1:2080
//   <out>/xray.json     only for Xray-only servers (VLESS Encryption, XHTTP): the local SOCKS
//                       bridge the app starts before sing-box
// Then: [xray run -c xray.json]  sing-box run -c singbox.json
//       curl -x socks5h://127.0.0.1:2080 https://1.1.1.1/cdn-cgi/trace
import 'dart:convert';
import 'dart:io';

import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/protocols/protocol_settings.dart';
import 'package:vpn_app/core/routing/net_settings.dart';
import 'package:vpn_app/core/routing/route_config.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/share/proxy_share.dart';
import 'package:vpn_app/core/tunnel/singbox_config.dart';
import 'package:vpn_app/core/tunnel/xray_config.dart';

Future<void> main(List<String> args) async {
  final text = File(args[0]).readAsStringSync();
  final out = Directory(args[1])..createSync(recursive: true);
  // An .ovpn / WireGuard .conf goes through the same importer as the app's OpenVPN/WG tab;
  // --user= / --pass= give the OpenVPN login the app would ask for.
  String opt(String name) => args.where((a) => a.startsWith('--$name=')).firstOrNull?.substring(name.length + 3) ?? '';
  final isFile = looksLikeWireGuard(text) || looksLikeOpenVpn(text);
  final spec = isFile
      ? VpnFile.parse(text, fileName: args[0]).copyWith(username: opt('user'), password: opt('pass')).toSpec()
      : parseShareLink(text.trim());
  // --smart: smart routing (Iran direct) with the shipped lists, and a log that names the
  // outbound of every connection, to see where each site really goes.
  final smart = args.contains('--smart');
  final specs = [spec];
  final bridge = await XrayBridge.allocate(specs);
  final net = smart
      ? NetOptions(
          settings: const NetSettings().withProfile(
            const RoutingProfile(id: defaultProfileId, name: '', mode: RoutingMode.smart),
          ),
          rulesDir: Directory('assets/rules').absolute.path.replaceAll(r'\', '/'),
        )
      : const NetOptions();
  // --anti=fragment,mux,<fingerprint>: phase 4 options, e.g. --anti=fragment,firefox
  final antiArg = args.where((a) => a.startsWith('--anti=')).firstOrNull?.substring(7).split(',') ?? const <String>[];
  final anti = AntiCensor(
    fragment: antiArg.contains('fragment'),
    mux: antiArg.contains('mux'),
    fingerprint: antiArg.where(fingerprints.contains).firstOrNull ?? 'link',
  );
  final config = tunnelConfigMap(
    specs,
    xray: bridge,
    net: NetOptions(
      settings: net.settings.copyWith(anti: anti),
      rulesDir: net.rulesDir,
      // --proto: sample protocol settings (MTU 1280, keepalive 25, OpenVPN TLS 1.0 + old certs,
      // Hysteria2 50/20, TUIC cubic/quic); --share: proxy sharing on 0.0.0.0:10808 (user test / pass test1234)
      protocols: args.contains('--proto')
          ? const ProtocolSettings(
              wgMtu: 1280,
              wgKeepalive: 25,
              ovpnTlsMin: '1.0',
              ovpnLegacyCerts: true,
              hy2Up: 20,
              hy2Down: 50,
              tuicCongestion: 'cubic',
              tuicUdpRelay: 'quic',
            )
          : const ProtocolSettings(),
      share: args.contains('--share')
          ? const ShareSettings(enabled: true, user: 'test', pass: 'test1234')
          : const ShareSettings(),
    ),
  );
  if (smart) config['log'] = {'level': 'info', 'timestamp': false};
  // the TUN inbound becomes a local mixed inbound; a sharing inbound stays as the app makes it
  config['inbounds'] = [
    {'type': 'mixed', 'tag': 'mixed-in', 'listen': '127.0.0.1', 'listen_port': 2080},
    ...(config['inbounds']! as List).where((i) => (i as Map)['type'] != 'tun'),
  ];
  const enc = JsonEncoder.withIndent('  ');
  File('${out.path}/singbox.json').writeAsStringSync(enc.convert(config));
  final xray = buildXrayConfig(specs, bridge);
  final xrayFile = File('${out.path}/xray.json');
  if (xray != null) {
    xrayFile.writeAsStringSync(xray);
  } else if (xrayFile.existsSync()) {
    xrayFile.deleteSync();
  }
  stdout.writeln(
    'engine=${specs.single.engine} label="${specs.single.protocolLabel}" '
    'singbox.json${xray == null ? '' : ' + xray.json (bridge port ${bridge.ports.values.single})'} '
    '(inbound: mixed 127.0.0.1:2080)',
  );
}
