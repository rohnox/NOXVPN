// The device-limit headers on EVERY subscription request path, and what a refused device does.
// A real loopback server stands in for the panel, so the actual HTTP client is exercised.
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/device/device_headers.dart';
import 'package:vpn_app/core/device/device_identity.dart';
import 'package:vpn_app/core/device/panel_profile.dart';
import 'package:vpn_app/core/security/config_cipher.dart';
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/servers/server_repository.dart';
import 'package:vpn_app/core/servers/servers_controller.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/tunnel/tunnel_controller.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

import '../fakes.dart';
import '../helpers.dart';

const _tr = 'trojan://pw@tr.example.com:443?security=tls#TR';
const _hy = 'hysteria2://pw@hy.example.com:8443?sni=hy.example.com#HY';
const _rawId = 'a1b2c3d4e5f60718';

Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 10));

/// What the "panel" saw.
class _Seen {
  _Seen(this.path, this.headers, this.userAgent);

  final String path;
  final Map<String, String> headers;
  final String? userAgent;
}

class _Panel {
  late HttpServer server;
  final seen = <_Seen>[];

  /// What the next requests get: (status, body, extra headers). Last one repeats.
  final answers = <(int, String, Map<String, String>)>[(200, '$_tr\n$_hy', {})];

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    unawaited(
      server.forEach((req) async {
        final h = <String, String>{};
        req.headers.forEach((n, v) => h[n] = v.join(','));
        seen.add(_Seen(req.uri.path, h, req.headers.value('user-agent')));
        if (req.uri.path == '/redirect') {
          req.response
            ..statusCode = 302
            ..headers.set('location', req.uri.queryParameters['to']!);
          await req.response.close();
          return;
        }
        final a = answers.length > 1 ? answers.removeAt(0) : answers.first;
        req.response.statusCode = a.$1;
        a.$3.forEach(req.response.headers.set);
        req.response.write(a.$2);
        await req.response.close();
      }),
    );
  }

  String url([String path = '/sub/abc']) => 'http://127.0.0.1:${server.port}$path';
  Future<void> stop() => server.close(force: true);
}

void main() {
  late _Panel panel;
  late DeviceIdentity identity;
  late bool sendOn;
  late PanelProfile profile;

  HttpSubscriptionFetcher fetcher({PanelProfile? p}) {
    final pr = p ?? profile;
    return HttpSubscriptionFetcher(
      profile: pr,
      device: DeviceRequestHeaders(identity: identity, profile: pr, enabled: () => sendOn),
    );
  }

  Future<ServerRepository> repo([HttpSubscriptionFetcher? f]) async =>
      ServerRepository(await memoryDb(), await ConfigCipher.open(MemorySecretStore()), f ?? fetcher());

  setUp(() async {
    panel = _Panel();
    await panel.start();
    identity = testIdentity(MemorySecretStore(), FakeDevicePlatform(rawId: _rawId, model: 'Pixel 7', osVersion: '14'));
    sendOn = true;
    profile = const PanelProfile();
  });
  tearDown(() => panel.stop());

  Future<void> expectDeviceHeaders(_Seen s) async {
    final info = await identity.info();
    expect(s.headers['x-hwid'], info.hwid);
    expect(s.headers['x-device-os'], 'Android');
    expect(s.headers['x-ver-os'], '14');
    expect(s.headers['x-device-model'], 'Pixel 7');
    expect(s.headers.values.join(' '), isNot(contains(_rawId)), reason: 'only the hash is sent');
  }

  group('every request path carries the device headers (one test per path)', () {
    test('first import (add a subscription)', () async {
      final r = await repo();
      await r.addSubscription(panel.url());
      expect(panel.seen, hasLength(1));
      await expectDeviceHeaders(panel.seen.single);
    });

    test('the manual refresh icon / "Update now" (repository.refresh)', () async {
      final r = await repo();
      final id = await r.addSubscription(panel.url());
      panel.seen.clear();
      expect((await r.refresh(id)).ok, isTrue);
      await expectDeviceHeaders(panel.seen.single);
    });

    test('changing a subscription link', () async {
      final r = await repo();
      final id = await r.addSubscription(panel.url());
      panel.seen.clear();
      await r.changeSubscriptionUrl(id, panel.url('/sub/other'));
      expect(panel.seen.single.path, '/sub/other');
      await expectDeviceHeaders(panel.seen.single);
    });

    group('through the controller', () {
      late ProviderContainer c;
      late FakeTunnelPlatform platform;

      Future<void> start() async {
        platform = FakeTunnelPlatform();
        final r = await repo();
        await r.addSubscription(panel.url());
        c = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(await memorySettings()),
            serverRepositoryProvider.overrideWithValue(r),
            tunnelPlatformProvider.overrideWithValue(platform),
            ipCheckerProvider.overrideWithValue(
              FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('9.9.9.9', 'NL')]),
            ),
          ],
        );
        addTearDown(c.dispose);
        c.read(tunnelProvider);
        await c.read(serversProvider.notifier).reload();
        await pump();
        panel.seen.clear();
      }

      test('update on app open', () async {
        await start();
        await c.read(serversProvider.notifier).refreshOnOpen();
        expect(panel.seen, isNotEmpty);
        for (final s in panel.seen) {
          await expectDeviceHeaders(s);
        }
      });

      test('the refresh button of the group', () async {
        await start();
        await c.read(serversProvider.notifier).refreshGroup();
        expect(panel.seen, hasLength(1));
        await expectDeviceHeaders(panel.seen.single);
      });

      test('timed update (refreshDue)', () async {
        await start();
        await c.read(serversProvider.notifier).refreshDue(now: DateTime.now().add(const Duration(days: 3)));
        expect(panel.seen, hasLength(1));
        await expectDeviceHeaders(panel.seen.single);
      });

      test('the retry through the tunnel after a failed direct download', () async {
        await start();
        panel.answers
          ..clear()
          ..addAll([(500, 'boom', {}), (200, '$_tr\n$_hy', {})]);
        await c.read(tunnelProvider.notifier).connect();
        platform.emit('connected');
        await pump();
        expect(c.read(tunnelProvider).verified, isTrue);
        panel.seen.clear();
        await c.read(serversProvider.notifier).refreshGroup();
        expect(panel.seen, hasLength(2), reason: 'direct try, then the tunnel retry');
        for (final s in panel.seen) {
          await expectDeviceHeaders(s);
        }
      });
    });
  });

  group('privacy', () {
    test('the setting off sends no device header at all, and the old User-Agent', () async {
      sendOn = false;
      final r = await repo();
      await r.addSubscription(panel.url());
      final s = panel.seen.single;
      expect(s.headers.keys, isNot(contains('x-hwid')));
      expect(s.headers.keys, isNot(contains('x-device-os')));
      expect(s.headers.keys, isNot(contains('x-ver-os')));
      expect(s.headers.keys, isNot(contains('x-device-model')));
      expect(s.userAgent, contains('sing-box'));
    });

    test('a redirect to ANOTHER host is followed without the device headers', () async {
      final other = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => other.close(force: true));
      final seenOther = <Map<String, String>>[];
      unawaited(
        other.forEach((req) async {
          final h = <String, String>{};
          req.headers.forEach((n, v) => h[n] = v.join(','));
          seenOther.add(h);
          req.response.write('$_tr\n$_hy');
          await req.response.close();
        }),
      );
      // 127.0.0.1 and "localhost" are different hosts for the redirect rule
      final to = Uri.encodeComponent('http://localhost:${other.port}/x');
      final r = await repo();
      await r.addSubscription(panel.url('/redirect?to=$to'));
      await expectDeviceHeaders(panel.seen.single);
      expect(seenOther, hasLength(1));
      expect(seenOther.single.keys, isNot(contains('x-hwid')));
      expect(seenOther.single.keys, isNot(contains('x-device-model')));
    });

    test('a redirect inside the same host keeps the headers (http -> same host path)', () async {
      final to = Uri.encodeComponent(panel.url('/sub/final'));
      final r = await repo();
      await r.addSubscription(panel.url('/redirect?to=$to'));
      expect(panel.seen.map((s) => s.path), ['/redirect', '/sub/final']);
      await expectDeviceHeaders(panel.seen.last);
    });

    test('header names come from the panel profile', () async {
      const custom = PanelProfile(
        hwidHeader: 'X-My-Id',
        osHeader: 'X-My-Os',
        osVersionHeader: 'X-My-V',
        modelHeader: 'X-My-M',
      );
      final r = await repo(fetcher(p: custom));
      await r.addSubscription(panel.url());
      final h = panel.seen.single.headers;
      expect(h['x-my-id'], (await identity.info()).hwid);
      expect(h['x-my-os'], 'Android');
      expect(h['x-my-v'], '14');
      expect(h['x-my-m'], 'Pixel 7');
      expect(h.keys, isNot(contains('x-hwid')));
    });
  });

  group('User-Agent', () {
    test('default: unchanged (the value every panel already accepts)', () async {
      final r = await repo();
      await r.addSubscription(panel.url());
      expect(panel.seen.single.userAgent, matches(RegExp(r'^[A-Za-z0-9._-]+/0\.3 \(sing-box 1\.14\.4\)$')));
    });

    test('profile flag on: <Brand>/<appVersion> (Android <osVersion>; <model>)', () async {
      const p = PanelProfile(brandUserAgent: true);
      final r = await repo(fetcher(p: p));
      await r.addSubscription(panel.url());
      expect(panel.seen.single.userAgent, matches(RegExp(r'^[A-Za-z0-9._-]+/1\.2\.3 \(Android 14; Pixel 7\)$')));
    });
  });

  group('device limit reached', () {
    const limit = PanelProfile(limitStatus: 403, limitBodyContains: 'device limit');

    test('nothing configured: a 403 is a plain HTTP error, never "device limit"', () async {
      panel.answers
        ..clear()
        ..add((403, 'device limit exceeded', {}));
      final r = await repo();
      await expectLater(
        r.addSubscription(panel.url()),
        throwsA(isA<SubscriptionFetchException>().having((e) => e.code, 'code', 'http_status')),
      );
    });

    test('the configured answer is recognised on a first import (nothing is stored)', () async {
      panel.answers
        ..clear()
        ..add((403, '{"error":"Device limit exceeded"}', {}));
      final r = await repo(fetcher(p: limit));
      await expectLater(
        r.addSubscription(panel.url()),
        throwsA(isA<SubscriptionFetchException>().having((e) => e.code, 'code', 'device_limit')),
      );
      expect(await r.subscriptions(), isEmpty);
    });

    test('an update that is refused keeps the old servers and marks the subscription', () async {
      final r = await repo(fetcher(p: limit));
      final id = await r.addSubscription(panel.url());
      expect((await r.servers(subscriptionId: id)), hasLength(2));
      panel.answers
        ..clear()
        ..add((403, 'Device limit exceeded', {}));
      final res = await r.refresh(id);
      expect(res.ok, isFalse);
      expect(res.error!.code, 'device_limit');
      expect(await r.servers(subscriptionId: id), hasLength(2), reason: 'the last good configuration stays');
      final sub = (await r.subscriptions()).single;
      expect(sub.deviceLimit, isTrue);
      expect(sub.lastError, 'device_limit');
      // and once the panel accepts the device again, the state clears
      panel.answers
        ..clear()
        ..add((200, '$_tr\n$_hy', {}));
      expect((await r.refresh(id)).ok, isTrue);
      expect((await r.subscriptions()).single.deviceLimit, isFalse);
    });

    test('a limit signalled by a header on a 200 answer is recognised too', () async {
      const byHeader = PanelProfile(limitHeader: 'x-device-limit', limitHeaderValue: 'reached');
      final r = await repo(fetcher(p: byHeader));
      final id = await r.addSubscription(panel.url());
      panel.answers
        ..clear()
        ..add((200, '$_tr\n$_hy', {'x-device-limit': 'reached'}));
      final res = await r.refresh(id);
      expect(res.error?.code, 'device_limit');
      expect(await r.servers(subscriptionId: id), hasLength(2));
    });

    group('no aggressive retrying', () {
      late ProviderContainer c;
      late FakeTunnelPlatform platform;

      Future<void> start() async {
        platform = FakeTunnelPlatform();
        final r = await repo(fetcher(p: limit));
        await r.addSubscription(panel.url());
        c = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(await memorySettings()),
            serverRepositoryProvider.overrideWithValue(r),
            tunnelPlatformProvider.overrideWithValue(platform),
            ipCheckerProvider.overrideWithValue(
              FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('9.9.9.9', 'NL')]),
            ),
          ],
        );
        addTearDown(c.dispose);
        c.read(tunnelProvider);
        await c.read(serversProvider.notifier).reload();
        await pump();
        panel.answers
          ..clear()
          ..add((403, 'device limit', {}));
        panel.seen.clear();
      }

      test('not through the tunnel either: a refusal is final for this attempt', () async {
        await start();
        await c.read(tunnelProvider.notifier).connect();
        platform.emit('connected');
        await pump();
        expect(c.read(tunnelProvider).verified, isTrue);
        panel.seen.clear();
        await c.read(serversProvider.notifier).refreshGroup();
        expect(panel.seen, hasLength(1));
      });

      test('the timed update leaves a refused subscription alone', () async {
        await start();
        await c.read(serversProvider.notifier).refreshGroup(); // refused once
        expect(c.read(serversProvider).subscriptions.single.deviceLimit, isTrue);
        panel.seen.clear();
        await c.read(serversProvider.notifier).refreshDue(now: DateTime.now().add(const Duration(days: 30)));
        expect(panel.seen, isEmpty);
      });

      test('update on open backs off for 30 minutes; the manual refresh always asks', () async {
        await start();
        await c.read(serversProvider.notifier).refreshGroup(); // refused once, now
        panel.seen.clear();
        await c.read(serversProvider.notifier).refreshOnOpen(now: DateTime.now().add(const Duration(minutes: 5)));
        expect(panel.seen, isEmpty, reason: 'inside the backoff');
        await c.read(serversProvider.notifier).refreshGroup(); // the user taps the icon
        expect(panel.seen, hasLength(1));
      });
    });
  });
}
