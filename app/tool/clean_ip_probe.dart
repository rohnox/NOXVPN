// Real run of the clean-IP scanner from this computer (no VPN):
//   dart run tool/clean_ip_probe.dart [sni] [count]
// Any Cloudflare-proxied name works as sni, because /cdn-cgi/trace exists on all of them.
import 'dart:io';

import 'package:vpn_app/core/scanner/clean_ip.dart';
import 'package:vpn_app/core/servers/share_link.dart';

Future<void> main(List<String> args) async {
  final sni = args.isNotEmpty ? args[0] : 'speed.cloudflare.com';
  final count = args.length > 1 ? int.parse(args[1]) : 40;
  final spec = parseShareLink(
    'vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@$sni:443?type=ws&security=tls&sni=$sni&path=%2F&host=$sni#probe',
  );
  final sw = Stopwatch()..start();
  final r = await scanCleanIps(
    spec,
    count: count,
    progress: (d, t, f) {
      if (d % 10 == 0) stdout.writeln('  $d/$t tested, $f working');
    },
  );
  stdout.writeln('done in ${sw.elapsed.inSeconds}s: ${r.length}/$count working');
  for (final x in r.take(5)) {
    stdout.writeln('  ${x.ip}  ${x.ms} ms  ${x.colo}');
  }
}
