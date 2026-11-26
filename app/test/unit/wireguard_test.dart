import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/profiles/vpn_file.dart';
import 'package:vpn_app/core/protocols/protocol_settings.dart';
import 'package:vpn_app/core/routing/route_config.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/tunnel/singbox_config.dart';

// made-up keys (never real ones): 32 bytes each, standard base64 WITH padding
final _priv = base64.encode(List.filled(32, 1));
final _pub = base64.encode(List.filled(32, 2));
final _psk = base64.encode(List.filled(32, 3));

String _conf({String iface = '', String peer = '', String nl = '\n'}) {
  final text =
      '[Interface]\nPrivateKey = $_priv\nAddress = 10.7.0.2/32\n$iface\n'
      '[Peer]\nPublicKey = $_pub\nEndpoint = wg.example.com:51820\nAllowedIPs = 0.0.0.0/0\n$peer\n';
  return text.replaceAll('\n', nl);
}

Map<String, Object?> _ep(String text) => wireGuardEndpoint(text).$1;

Matcher _code(String c, [String? detail]) => throwsA(
  isA<VpnFileException>().having((e) => e.code, 'code', c).having((e) => e.detail, 'detail', detail ?? anything),
);

void main() {
  group('wg-quick .conf parser: edge cases', () {
    test('line endings: LF, CRLF, classic-Mac CR, and a BOM at the start', () {
      for (final nl in ['\n', '\r\n', '\r']) {
        final o = _ep(_conf(nl: nl));
        expect(o['address'], ['10.7.0.2/32'], reason: 'nl=${nl.codeUnits}');
      }
      expect(_ep('\uFEFF${_conf()}')['private_key'], _priv);
      expect(_ep('\uFEFF${_conf(nl: '\r\n')}')['private_key'], _priv);
    });

    test('comments, blank lines, tabs and spaces around "="', () {
      final text =
          '# my phone\n\n[Interface]   # the interface\n'
          'PrivateKey\t=\t$_priv\n'
          'Address=10.7.0.2/32   # inline note\n'
          'DNS =   1.1.1.1 , 8.8.8.8 # two resolvers\n\n'
          '   [Peer]\n# the server\nPublicKey = $_pub\nEndpoint= wg.example.com:51820 # host\nAllowedIPs =0.0.0.0/0\n';
      final o = _ep(text);
      expect(o['address'], ['10.7.0.2/32']);
      final peer = (o['peers']! as List).single as Map;
      expect(peer['address'], 'wg.example.com');
      expect(peer['port'], 51820);
    });

    test('section names: any case, spaces inside the brackets', () {
      final text =
          '[ interface ]\nPrivateKey = $_priv\nAddress = 10.7.0.2\n[PEER]\nPublicKey = $_pub\nEndpoint = 1.2.3.4:51820\n';
      expect(_ep(text)['address'], ['10.7.0.2/32']);
    });

    test('multiple DNS values (IPv4 + IPv6, with search domains) never break the import and are not used', () {
      final o = _ep(_conf(iface: 'DNS = 1.1.1.1, 2606:4700:4700::1111, example.com'));
      expect(o.containsKey('dns'), isFalse);
    });

    test('keys: missing "=" padding, spaces inside, URL-safe characters are repaired', () {
      final good = base64.encode(List<int>.generate(32, (i) => 250 - i)); // has + and / characters after encoding
      final noPad = good.replaceAll('=', '');
      final urlSafe = good.replaceAll('+', '-').replaceAll('/', '_');
      final broken = '${good.substring(0, 10)} ${good.substring(10, 20)}  ${good.substring(20)}';
      for (final k in [good, noPad, urlSafe, broken, '  $good  ']) {
        final o = _ep(_conf().replaceFirst(_priv, k));
        expect(o['private_key'], good, reason: 'key "$k"');
      }
      expect(normalizeWireGuardKey(noPad), good);
      expect(normalizeWireGuardKey('$good=='), good, reason: 'extra padding');
    });

    test('keys that are not exactly 32 bytes of base64 are refused, naming the field', () {
      expect(
        () => _ep(_conf().replaceFirst(_priv, base64.encode(List.filled(31, 1)))),
        _code('wg_bad_key', 'PrivateKey'),
      );
      expect(
        () => _ep(_conf().replaceFirst(_priv, base64.encode(List.filled(33, 1)))),
        _code('wg_bad_key', 'PrivateKey'),
      );
      expect(() => _ep(_conf().replaceFirst(_pub, 'not a key!')), _code('wg_bad_key', 'PublicKey'));
      expect(() => _ep(_conf(peer: 'PresharedKey = AAAA')), _code('wg_bad_key', 'PresharedKey'));
      expect(normalizeWireGuardKey(''), isNull);
      expect(normalizeWireGuardKey('****'), isNull);
    });

    test('Address: several lines / values, IPv6, no mask', () {
      final o = _ep(_conf(iface: 'Address = fd00::2/128\nAddress = 10.8.0.3'));
      expect(o['address'], ['10.7.0.2/32', 'fd00::2/128', '10.8.0.3/32']);
      expect(_ep(_conf().replaceFirst('10.7.0.2/32', 'fd00::5'))['address'], ['fd00::5/128']);
    });

    test('Endpoint: host, IPv4, [IPv6], bad and missing values', () {
      Map<String, Object?> peerOf(String endpoint) =>
          (_ep(_conf().replaceFirst('wg.example.com:51820', endpoint))['peers']! as List).single
              as Map<String, Object?>;
      expect(peerOf('1.2.3.4:443')['address'], '1.2.3.4');
      expect(peerOf('[2001:db8::1]:51820')['address'], '2001:db8::1');
      expect(peerOf('[2001:db8::1]:51820')['port'], 51820);
      expect(peerOf('VPN.Example.COM:51820')['address'], 'VPN.Example.COM');
      expect(() => peerOf('wg.example.com:0'), _code('bad_port'));
      expect(() => peerOf('wg.example.com:70000'), _code('bad_port'));
      expect(() => peerOf('wg.example.com'), _code('wg_missing', 'Endpoint'));
      expect(() => _ep(_conf().replaceFirst('Endpoint = wg.example.com:51820\n', '')), _code('wg_missing', 'Endpoint'));
    });

    test('several peers, AllowedIPs over several lines, default AllowedIPs', () {
      final text =
          '${_conf(peer: 'AllowedIPs = 10.9.0.0/24')}[Peer]\nPublicKey = $_pub\nEndpoint = b.example.com:51821\n';
      final peers = (_ep(text)['peers']! as List).cast<Map<String, Object?>>();
      expect(peers, hasLength(2));
      expect(peers[0]['allowed_ips'], ['0.0.0.0/0', '10.9.0.0/24']);
      expect(peers[1]['allowed_ips'], ['0.0.0.0/0', '::/0'], reason: 'none given = everything');
    });

    test('PersistentKeepalive, PresharedKey, Reserved, MTU', () {
      Map<String, Object?> peer(String extra, {String iface = ''}) =>
          (_ep(_conf(iface: iface, peer: extra))['peers']! as List).single as Map<String, Object?>;
      expect(peer('PersistentKeepalive = 25')['persistent_keepalive_interval'], 25);
      expect(peer('PersistentKeepalive = off').containsKey('persistent_keepalive_interval'), isFalse);
      expect(peer('PersistentKeepalive = 0').containsKey('persistent_keepalive_interval'), isFalse);
      expect(peer('PresharedKey = $_psk')['pre_shared_key'], _psk);
      expect(peer('Reserved = 1, 2, 3')['reserved'], [1, 2, 3]);
      expect(peer('Reserved = 1, 2').containsKey('reserved'), isFalse, reason: 'needs exactly three bytes');
      expect(peer('Reserved = 1, 2, 300').containsKey('reserved'), isFalse);
      expect(_ep(_conf(iface: 'MTU = 1420'))['mtu'], 1420);
      expect(_ep(_conf(iface: 'MTU = 1280'))['mtu'], 1280);
      expect(_ep(_conf(iface: 'MTU = 100')).containsKey('mtu'), isFalse, reason: 'absurd values are ignored');
      expect(_ep(_conf()).containsKey('mtu'), isFalse, reason: 'no MTU in the file: the core decides');
    });

    test('AmneziaWG obfuscation fields are refused (another engine)', () {
      expect(() => _ep(_conf(iface: 'Jc = 4\nJmin = 40\nJmax = 70')), _code('wg_amnezia'));
    });

    test('missing pieces say which one', () {
      expect(() => _ep('[Peer]\nPublicKey = $_pub\nEndpoint = a.example.com:1\n'), _code('wg_missing', 'Interface'));
      expect(() => _ep(_conf().replaceFirst('PrivateKey = $_priv\n', '')), _code('wg_missing', 'PrivateKey'));
      expect(() => _ep(_conf().replaceFirst('Address = 10.7.0.2/32\n', '')), _code('wg_missing', 'Address'));
      expect(() => _ep(_conf().replaceFirst('PublicKey = $_pub\n', '')), _code('wg_missing', 'PublicKey'));
      expect(() => _ep('[Interface]\nPrivateKey = $_priv\nAddress = 10.0.0.2\n'), _code('wg_missing', 'Peer'));
    });

    test('wireguard:// links: URL-encoded keys, missing padding', () {
      final enc = Uri.encodeComponent(_priv);
      final s = parseShareLink(
        'wireguard://$enc@wg.example.com:51820?publickey=${Uri.encodeComponent(_pub.replaceAll('=', ''))}'
        '&address=10.7.0.2&mtu=1280#home',
      );
      expect(s.outbound['private_key'], _priv);
      expect(((s.outbound['peers']! as List).single as Map)['public_key'], _pub);
      expect(s.outbound['mtu'], 1280);
      expect(s.name, 'home');
    });

    test('the file the owner used on the phone (3x-ui WireGuard inbound, MTU 1280, IPv4 only) parses', () {
      final real = File('D:/alieasy/nexus-test/nexus-test.conf');
      if (!real.existsSync()) return; // only on the owner's PC
      final o = _ep(real.readAsStringSync());
      expect(o['type'], 'wireguard');
      expect((o['address']! as List).every((a) => !'$a'.contains(':')), isTrue);
    });
  });

  group('generated sing-box config for WireGuard (1.14 endpoint format)', () {
    ServerSpec wg({String iface = ''}) => VpnFile.parse(_conf(iface: iface), fileName: 'home.conf').toSpec();
    Map<String, Object?> cfg(ServerSpec s, {NetOptions net = const NetOptions()}) => tunnelConfigMap([s], net: net);

    test('an ENDPOINT, never the legacy outbound (removed from sing-box 1.13)', () {
      final c = cfg(wg());
      final eps = (c['endpoints']! as List).cast<Map<String, Object?>>();
      expect(eps, hasLength(1));
      expect(eps.single['type'], 'wireguard');
      expect(eps.single['tag'], 's0');
      expect(eps.single['address'], ['10.7.0.2/32']);
      expect(eps.single['private_key'], _priv);
      final peer = (eps.single['peers']! as List).single as Map;
      expect(peer, containsPair('public_key', _pub));
      expect(peer, containsPair('address', 'wg.example.com'));
      expect(peer, containsPair('port', 51820));
      final outbounds = (c['outbounds']! as List).cast<Map<String, Object?>>();
      expect(outbounds.where((o) => o['type'] == 'wireguard'), isEmpty);
      expect(c['outbounds'].toString(), isNot(contains('peers')));
    });

    test('its own direct hop (one UDP socket straight to the server): the IPv4/IPv6 split-socket bug of 0.12.1', () {
      final c = cfg(wg());
      final ep = (c['endpoints']! as List).single as Map;
      expect(ep['detour'], wireGuardDirectTag);
      final hop = (c['outbounds']! as List).cast<Map<String, Object?>>().firstWhere(
        (o) => o['tag'] == wireGuardDirectTag,
      );
      expect(hop['type'], 'direct');
      expect(hop['connect_timeout'], '15s');
    });

    test('the endpoint is reachable by name before the tunnel exists: default resolver is the system one, route uses the physical interface', () {
      final c = cfg(wg());
      final route = c['route']! as Map;
      expect(route['default_domain_resolver'], 'system');
      expect(route['auto_detect_interface'], isTrue);
    });

    test('IPv4-only file (3x-ui style): IPv6 is refused at once and DNS asks for IPv4 only', () {
      final c = cfg(wg());
      expect((c['dns']! as Map)['strategy'], 'ipv4_only');
      final rules = ((c['route']! as Map)['rules']! as List).cast<Map<String, Object?>>();
      expect(rules.any((r) => r['ip_version'] == 6 && r['action'] == 'reject'), isTrue);
    });

    test('file with an IPv6 address keeps IPv6 and DNS strategy untouched', () {
      int rejects(Map<String, Object?> c) => ((c['route']! as Map)['rules']! as List)
          .cast<Map<String, Object?>>()
          .where((r) => r['ip_version'] == 6 && r['action'] == 'reject')
          .length;
      final v4 = cfg(wg()), v6 = cfg(wg(iface: 'Address = fd00::2/128'));
      expect((v4['dns']! as Map)['strategy'], 'ipv4_only');
      expect((v6['dns']! as Map)['strategy'], isNot('ipv4_only'));
      expect(rejects(v4), rejects(v6) + 1, reason: 'only the IPv4-only file gets the extra IPv6 refusal');
    });
    test('MTU from the file reaches the endpoint; the app setting (e.g. 1280 / 1420) overrides it', () {
      expect(((cfg(wg(iface: 'MTU = 1420'))['endpoints']! as List).single as Map)['mtu'], 1420);
      for (final mtu in [1000, 1280, 1420]) {
        final c = cfg(
          wg(iface: 'MTU = 1420'),
          net: NetOptions(protocols: ProtocolSettings(wgMtu: mtu)),
        );
        expect(((c['endpoints']! as List).single as Map)['mtu'], mtu);
      }
    });

    test('keepalive: from the file, or set / switched off in the app settings', () {
      ServerSpec withKeepalive() => VpnFile.parse(_conf(peer: 'PersistentKeepalive = 25')).toSpec();
      Map<String, Object?> firstPeer(Map<String, Object?> c) {
        final ep = (c['endpoints']! as List).single as Map<String, Object?>;
        return (ep['peers']! as List).single as Map<String, Object?>;
      }

      expect(firstPeer(cfg(withKeepalive()))['persistent_keepalive_interval'], 25);
      final off = cfg(withKeepalive(), net: const NetOptions(protocols: ProtocolSettings(wgKeepalive: 0)));
      expect(firstPeer(off).containsKey('persistent_keepalive_interval'), isFalse);
      final on = cfg(wg(), net: const NetOptions(protocols: ProtocolSettings(wgKeepalive: 25)));
      expect(firstPeer(on)['persistent_keepalive_interval'], 25);
    });
    test(
      'the unmodified config is accepted by the real sing-box 1.14.4 (desktop check; skipped without the exe)',
      () async {
        const exe = 'D:/nexusvpn-toolchain/downloads/singbox-win/sing-box-1.14.4-windows-amd64/sing-box.exe';
        if (!File(exe).existsSync()) return;
        final dir = Directory.systemTemp.createTempSync('wgcheck');
        addTearDown(() => dir.deleteSync(recursive: true));
        for (final iface in ['', 'MTU = 1280', 'Address = fd00::2/128']) {
          final f = File('${dir.path}/c.json')..writeAsStringSync(jsonEncode(cfg(wg(iface: iface))));
          final r = await Process.run(exe, ['check', '-c', f.path]);
          expect(r.exitCode, 0, reason: 'iface "$iface": ${r.stderr}${r.stdout}');
        }
      },
    );
  });
}
