import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/servers/importer.dart';
import 'package:vpn_app/core/servers/subscription.dart';

import '../helpers.dart';

void main() {
  test('3x-ui style base64 body (fixture with made-up values)', () {
    final body = base64.encode(
      utf8.encode(
        '$sampleRealityLink\n'
        'trojan://pw@tr.example.com:443?security=tls#TR\n'
        '$sampleRealityLink\n' // duplicate
        'wireguard://k@1.2.3.4:51820#WG\n',
      ),
    );
    final d = decodeSubscription(body);
    expect(d.servers.map((s) => s.protocol), ['vless', 'trojan']);
    expect(d.skipped.single.code, 'bad_link'); // WireGuard link with a made-up (invalid) key
  });

  test('plain list and sing-box JSON bodies', () {
    expect(decodeSubscription('$sampleRealityLink\n').servers, hasLength(1));
    final json = jsonEncode({
      'outbounds': [
        {
          'type': 'vless',
          'tag': 'DE-1',
          'server': 'de.example.com',
          'server_port': 443,
          'uuid': '0b8a1f2c-1111-4a2b-9c3d-123456789abc',
        },
        {'type': 'direct', 'tag': 'direct'},
        {
          'type': 'selector',
          'tag': 'proxy',
          'outbounds': ['DE-1'],
        },
      ],
    });
    final d = decodeSubscription(json);
    expect(d.servers.single.name, 'DE-1');
    expect(d.servers.single.outbound.containsKey('tag'), isFalse);
  });

  test('subscription-userinfo header (3x-ui / Marzban format)', () {
    final u = parseUserInfo('upload=2750; download=5028727; total=2147483648; expire=1795195292')!;
    expect(u.used, 2750 + 5028727);
    expect(u.total, 2147483648);
    expect(u.expire, DateTime.fromMillisecondsSinceEpoch(1795195292000, isUtc: true));
    expect(parseUserInfo('upload=0; download=0; total=0; expire=0')!.unlimitedData, isTrue);
    expect(parseUserInfo(null), isNull);
  });

  test('announce: plain, base64 and percent-encoded; empty means none', () {
    expect(decodeAnnounce('Maintenance at 22:00'), 'Maintenance at 22:00');
    expect(
      decodeAnnounce('base64:${base64.encode(utf8.encode('سرورها امشب به‌روز می‌شوند'))}'),
      'سرورها امشب به‌روز می‌شوند',
    );
    expect(decodeAnnounce(Uri.encodeComponent('تمدید با ۲۰٪ تخفیف')), 'تمدید با ۲۰٪ تخفیف');
    expect(decodeAnnounce('100% uptime'), '100% uptime');
    expect(decodeAnnounce('   '), isNull);
    expect(decodeAnnounce('x' * 900)!.length, 501);
  });

  test('raw UTF-8 in a header (read as Latin-1 by dart:io) is decoded again', () {
    const persian = 'اطلاعیه';
    final asLatin1 = String.fromCharCodes(utf8.encode(persian));
    expect(headerText(asLatin1), persian);
    expect(headerText('plain'), 'plain');
    expect(headerText(persian), persian); // already fine
  });

  test('profile-title can be base64', () {
    expect(decodeProfileTitle('base64:${base64.encode(utf8.encode('اشتراک من'))}'), 'اشتراک من');
    expect(decodeProfileTitle('Plain'), 'Plain');
  });

  test('importer: subscription URL vs links vs garbage', () {
    expect(planImport('https://sub.example.com/sub/abc'), isA<SubscriptionPlan>());
    final links = planImport('$sampleRealityLink\ntrojan://pw@tr.example.com:443#TR') as LinksPlan;
    expect(links.specs, hasLength(2));
    final bad = planImport('vless://not-a-uuid@a.b:1') as LinksPlan;
    expect(bad.specs, isEmpty);
    expect(bad.errors.single.code, 'bad_uuid');
    expect(planImport('   '), isNull);
  });
}
