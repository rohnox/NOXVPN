import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/servers/info_entry.dart';
import 'package:vpn_app/core/servers/server_name.dart';
import 'package:vpn_app/core/servers/share_link.dart';
import 'package:vpn_app/core/servers/subscription.dart';

import '../fakes.dart';
import '../helpers.dart';

const _uuid = '0b8a1f2c-1111-4a2b-9c3d-123456789abc';

String _vless(String host, String name, {int port = 443}) =>
    'vless://$_uuid@$host:$port?type=tcp&security=tls&sni=$host#${Uri.encodeComponent(name)}';

void main() {
  group('information entries of a subscription', () {
    test('name patterns: label + colon, in English and Persian, or a quota / expiry emoji', () {
      for (final n in [
        '🔰 USER code: abc123',
        'User: sepehr',
        'Remaining: 12.5 GB',
        'Expire: 2026-12-01',
        'expires in: 12 days',
        'Traffic left: 3 GB',
        'Data: 20 GB',
        'Support: @my_support',
        'Status: active',
        'حجم باقی‌مانده: ۱۲ گیگ',
        'کد کاربر: ۱۲۳',
        'انقضا: ۱۴۰۵/۰۹/۱۰',
        '📊 12.5 / 50 GB',
        '⏳ 12 days left',
      ]) {
        expect(nameLooksLikeInfo(n), isTrue, reason: n);
      }
    });

    test('ordinary server names are NOT information', () {
      for (final n in [
        'Germany-1',
        '🇩🇪 Frankfurt 02',
        'NOX · Fast',
        'Data Center 1',
        'Sub-Netherlands',
        'ID-Server',
        'User1 Server',
        'آلمان ۱',
        'Left Coast',
        'Status Quo VPN',
        '',
      ]) {
        expect(nameLooksLikeInfo(n), isFalse, reason: n);
      }
    });

    test('unusable addresses: 0.0.0.0, 127.0.0.1, localhost, port 0/1', () {
      for (final host in ['0.0.0.0', '127.0.0.1', 'localhost', '[::1]']) {
        expect(isInfoServer(parseShareLink(_vless(host, 'Germany-1'))), isTrue, reason: host);
      }
      expect(isInfoServer(parseShareLink(_vless('real.example.com', 'Germany-1', port: 1))), isTrue);
      expect(isInfoServer(parseShareLink(_vless('real.example.com', 'Germany-1'))), isFalse);
    });

    test('decoding: info entries leave the server list and are kept as text', () {
      final body = [
        _vless('0.0.0.0', '🔰 USER code: abc123', port: 1),
        _vless('127.0.0.1', 'Remaining: 5 GB'),
        _vless('de.example.com', '🇩🇪 Germany-1'),
        'trojan://pw@tr.example.com:443?security=tls#${Uri.encodeComponent('⏳ Expire: 2026-12-01')}',
        'trojan://pw@nl.example.com:443?security=tls#Netherlands-2',
      ].join('\n');
      final d = decodeSubscription(body);
      expect(d.servers.map((s) => s.name), ['🇩🇪 Germany-1', 'Netherlands-2']);
      expect(d.infos.map((i) => i.text), ['🔰 USER code: abc123', 'Remaining: 5 GB', '⏳ Expire: 2026-12-01']);
      expect(d.skipped, isEmpty);
    });

    test('an unparsable entry whose name is information is info, not an error; otherwise it stays an error', () {
      final body = [
        'vless://not-a-uuid@host.example.com:443#${Uri.encodeComponent('User: x')}',
        'vless://not-a-uuid@host.example.com:443#Germany-9',
        _vless('de.example.com', 'Germany-1'),
      ].join('\n');
      final d = decodeSubscription(body);
      expect(d.servers, hasLength(1));
      expect(d.infos.map((i) => i.text), ['User: x']);
      expect(d.skipped, hasLength(1));
    });

    test(
      'stored with the subscription (never as servers), replaced on update, cleared when the panel stops sending',
      () async {
        final body = [_vless('0.0.0.0', 'USER code: abc', port: 1), _vless('de.example.com', 'Germany-1')].join('\n');
        final repo = await memoryRepo(
          fetcher: FakeFetcher([
            FetchedSubscription(decoded: decodeSubscription(body), title: 'Panel'),
            FetchedSubscription(decoded: decodeSubscription(_vless('de.example.com', 'Germany-1')), title: 'Panel'),
          ]),
        );
        final id = await repo.addSubscription('https://sub.example.com/sub/x'); // the first download
        var sub = (await repo.subscriptions()).single;
        expect(sub.infoEntries, ['USER code: abc']);
        expect(sub.serverCount, 1, reason: 'the info entry is not a server');
        expect(await repo.servers(subscriptionId: id), hasLength(1));
        await repo.refresh(id);
        sub = (await repo.subscriptions()).single;
        expect(sub.infoEntries, isEmpty);
      },
    );

    test('automatic connection is on by default for a subscription and can be switched', () async {
      final repo = await memoryRepo(
        fetcher: FakeFetcher([
          FetchedSubscription(decoded: decodeSubscription(_vless('de.example.com', 'G')), title: 'P'),
        ]),
      );
      final id = await repo.addSubscription('https://sub.example.com/sub/x');
      expect((await repo.subscriptions()).single.failover, isTrue);
      await repo.setFailover(id, enabled: false);
      expect((await repo.subscriptions()).single.failover, isFalse);
      await repo.setFailover(id, enabled: true);
      expect((await repo.subscriptions()).single.failover, isTrue);
    });
  });

  group('cleaned server names', () {
    test('flags, decorations and dangling separators go; the words stay', () {
      expect(cleanServerName('🇩🇪 | Germany-1 🔰'), 'Germany-1');
      expect(cleanServerName('🚀 NOX · Fast 02'), 'NOX · Fast 02');
      expect(cleanServerName('🇳🇱 Netherlands'), 'Netherlands');
      expect(cleanServerName('⭐ ⚡ Finland 3 ✅'), 'Finland 3');
      expect(cleanServerName('آلمان ۱ 🇩🇪'), 'آلمان ۱');
      expect(cleanServerName('  - Server  A  -  '), 'Server A');
      expect(cleanServerName('‏سرور‏ ۲'), 'سرور ۲');
    });

    test('a name made only of decoration is kept, never emptied', () {
      expect(cleanServerName('🇩🇪'), '🇩🇪');
      expect(cleanServerName('🔰🔰'), '🔰🔰');
      expect(cleanServerName(''), '');
    });
  });
}
