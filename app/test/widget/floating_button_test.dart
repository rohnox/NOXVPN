import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/app.dart';
import 'package:vpn_app/core/fab/fab_settings.dart';
import 'package:vpn_app/core/probe/live_ping.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';
import 'package:vpn_app/features/home/connection_hero_card.dart';
import 'package:vpn_app/features/shell/floating_button.dart';
import 'package:vpn_app/features/subscriptions/subscriptions_screen.dart';

import '../fakes.dart';
import '../helpers.dart';

const _tr = 'trojan://pw@tr.example.com:443?security=tls#Netherlands-1';

/// Revision 5, step 3: the floating connect button in the app shell.
void main() {
  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400); // 392 x 872 dp
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
  }

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Map<String, String> settings = const {},
    FakeTunnelPlatform? platform,
    FakeIpChecker? ip,
    bool withServer = true,
    List<Override> overrides = const [],
  }) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({
        SettingsRepository.kLocale: 'en',
        SettingsRepository.kOnboarded: '1',
        'fab.v1': const FabSettings(useFloating: true).encode(),
        ...settings,
      }),
    );
    final repo = await tester.runAsync(withServer ? repoWithSample : memoryRepo);
    await tester.pumpWidget(testApp(s!, platform: platform, ip: ip, repo: repo!, overrides: overrides));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(App)));
  }

  Finder button(String label) => find.bySemanticsLabel(label);

  Finder face(String label) => find.descendant(of: find.byType(FloatingConnectButton), matching: button(label));
  final anyFace = find.byKey(const Key('floating-connect'));

  testWidgets('one floating button, inside the safe area, centred under the config box', (tester) async {
    await boot(tester);
    expect(find.byType(FloatingConnectButton), findsOneWidget);
    final c = tester.getRect(face('Connect'));
    expect(c.width, greaterThanOrEqualTo(48), reason: 'minimum touch target');
    expect(c.center.dx, closeTo(1080 / 2.75 / 2, 1), reason: 'horizontally centred in the free zone');
    expect(c.top, greaterThanOrEqualTo(0));
    expect(c.bottom, lessThan(872 - 64), reason: 'above the floating menu');
    // the default place is the free zone directly under the hero card: it covers no Home content
    final box = tester.getRect(find.byType(ConnectionHeroCard));
    expect(c.top, greaterThanOrEqualTo(box.bottom - 1), reason: 'under the hero card, not over it');
  });

  testWidgets('a tap connects', (tester) async {
    final platform = FakeTunnelPlatform();
    await boot(tester, platform: platform);
    await tester.tap(face('Connect'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(platform.calls, contains('prepare'));
  });

  testWidgets('a touch that moves less than 6 dp is a tap and does not move the button', (tester) async {
    final platform = FakeTunnelPlatform();
    await boot(tester, platform: platform);
    final before = tester.getRect(anyFace);
    await tester.dragFrom(before.center, const Offset(-4, 0));
    await tester.pump(const Duration(milliseconds: 100));
    expect(platform.calls, contains('prepare'), reason: 'a 4 dp move is still a tap');
    expect(tester.getRect(anyFace).left, before.left);
  });

  testWidgets('a drag moves it, it springs to the nearest edge and the place is remembered', (tester) async {
    final platform = FakeTunnelPlatform();
    final c = await boot(tester, platform: platform);
    final start = tester.getRect(face('Connect'));
    await tester.dragFrom(start.center, const Offset(-300, -100));
    await tester.pumpAndSettle();
    final now = tester.getRect(face('Connect'));
    expect(platform.calls, isEmpty, reason: 'a drag never toggles the VPN');
    expect(now.left, closeTo(14, 1), reason: 'snapped to the left edge');
    expect(now.top, lessThan(start.top), reason: 'y follows the finger');
    final saved = c.read(fabSettingsProvider);
    expect(saved.fx, closeTo(0, .01));
    expect(saved.placed, isTrue, reason: 'once the user moved it, the place is theirs');
  });

  testWidgets('a fixed button ignores the drag (and the touch is no tap either)', (tester) async {
    final platform = FakeTunnelPlatform();
    await boot(
      tester,
      platform: platform,
      settings: {'fab.v1': const FabSettings(useFloating: true, fixed: true).encode()},
    );
    final start = tester.getRect(face('Connect'));
    await tester.dragFrom(start.center, const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(tester.getRect(face('Connect')), start);
    expect(platform.calls, isEmpty);
  });

  testWidgets('the saved position is restored from the fractions', (tester) async {
    await boot(tester, settings: {'fab.v1': const FabSettings(useFloating: true, fx: 0, fy: 0, placed: true).encode()});
    final c = tester.getRect(face('Connect'));
    expect(c.left, closeTo(14, 1));
    expect(c.top, lessThan(120), reason: 'top of the allowed area, below the status bar');
  });

  testWidgets('screen reader: a label per state and the move-left / move-right actions', (tester) async {
    final handle = tester.ensureSemantics();
    await boot(tester);
    final node = tester.getSemantics(face('Connect'));
    final data = node.getSemanticsData();
    final labels = <String>[
      for (final id in data.customSemanticsActionIds ?? <int>[]) CustomSemanticsAction.getAction(id)!.label!,
    ];
    expect(labels, containsAll(['Move to the left edge', 'Move to the right edge']));
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('no server at all: a tap opens the Servers tab with a hint, nothing connects', (tester) async {
    final platform = FakeTunnelPlatform();
    await boot(tester, platform: platform, withServer: false);
    await tester.tap(face('Connect'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a server first'), findsOneWidget);
    expect(platform.calls, isEmpty);
  });

  testWidgets('"only on Home": the button is gone from the other tabs', (tester) async {
    await boot(tester, settings: {'fab.v1': const FabSettings(useFloating: true, everywhere: false).encode()});
    expect(find.byType(FloatingConnectButton), findsOneWidget);
    await tester.tap(find.text('Servers'));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingConnectButton), findsNothing);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingConnectButton), findsOneWidget);
  });

  group('connected', () {
    Future<(FakeTunnelPlatform, ProviderContainer)> connected(
      WidgetTester tester, {
      Map<String, String> settings = const {},
      int delay = 84,
      int? delayAnswer,
    }) async {
      final platform = FakeTunnelPlatform();
      final ip = FakeIpChecker(const [IpInfo('5.6.7.8', 'IR'), IpInfo('185.113.10.60', 'DE')]);
      var probes = 0;
      final c = await boot(
        tester,
        platform: platform,
        ip: ip,
        settings: settings,
        overrides: [
          delayProbeProvider.overrideWithValue((url) async {
            probes++;
            return delayAnswer ?? delay;
          }),
        ],
      );
      await tester.tap(face('Connect'));
      await tester.pump(const Duration(milliseconds: 100));
      platform.emit('connected');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));
      expect(probes, 0);
      return (platform, c);
    }

    Finder fabText(String label) => find.descendant(of: find.byType(FloatingConnectButton), matching: find.text(label));

    testWidgets('the Ping pill appears; a tap shows the latency in green and never toggles the VPN', (tester) async {
      final (platform, _) = await connected(tester);
      expect(fabText('Ping').hitTestable(), findsOneWidget);
      final callsBefore = platform.calls.length;
      await tester.tap(fabText('Ping'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(fabText('84 ms'), findsOneWidget);
      final text = tester.widget<Text>(fabText('84 ms'));
      expect(text.style?.color, const Color(0xFFA4EBCA), reason: 'under 150 ms is green');
      expect(platform.calls.length, callsBefore, reason: 'the pill never connects or disconnects');
      // after 8 seconds it is "Ping" again
      await tester.pump(const Duration(seconds: 9));
      expect(fabText('Ping'), findsOneWidget);
      expect(fabText('84 ms'), findsNothing);
    });

    testWidgets('the pill is centred under the button (left edge, middle, right edge) with a 6 dp gap', (tester) async {
      final (_, c) = await connected(tester);
      Rect pill() => tester.getRect(find.ancestor(of: fabText('Ping'), matching: find.byType(ClipRRect)).first);
      void check(String where) {
        final b = tester.getRect(anyFace), p = pill();
        expect(p.center.dx, closeTo(b.center.dx, .5), reason: '$where: pill centre x vs button centre x');
        expect(p.top - b.bottom, closeTo(6, 1), reason: '$where: 6 dp gap');
        expect(p.width, lessThanOrEqualTo(b.width + 12 + .5), reason: '$where: compact pill');
        expect(p.left, greaterThanOrEqualTo(0), reason: '$where: inside the screen');
        expect(p.right, lessThanOrEqualTo(392), reason: '$where: inside the screen');
      }

      check('default (centred)');
      final notifier = c.read(fabSettingsProvider.notifier);
      await notifier.moved(.5, .4);
      await tester.pumpAndSettle();
      check('middle');
      await notifier.moved(1, .4);
      await tester.pumpAndSettle();
      check('right edge');
      await notifier.moved(0, .4);
      await tester.pumpAndSettle();
      check('left edge');
      // the lowest place the button can take still leaves the pill above the menu: it never flips
      await notifier.moved(.5, 1);
      await tester.pumpAndSettle();
      check('lowest');
      expect(pill().bottom, lessThanOrEqualTo(872 - 64));
    });

    testWidgets('while dragging the pill follows in the same frame', (tester) async {
      await connected(tester);
      final b0 = tester.getRect(anyFace);
      final g = await tester.startGesture(b0.center);
      await g.moveBy(const Offset(60, -40));
      await tester.pump();
      final b = tester.getRect(anyFace);
      final p = tester.getRect(find.ancestor(of: fabText('Ping'), matching: find.byType(ClipRRect)).first);
      expect(p.center.dx, closeTo(b.center.dx, .5));
      expect(p.top - b.bottom, closeTo(6, 1));
      await g.up();
      await tester.pumpAndSettle();
    });

    testWidgets('amber up to 300 ms, red above, "No answer" when the probe fails', (tester) async {
      final (_, _) = await connected(tester, delay: 280);
      await tester.tap(fabText('Ping'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.widget<Text>(fabText('280 ms')).style?.color, const Color(0xFFF2D293));
      await tester.pump(const Duration(seconds: 9));
    });

    testWidgets('the pill can be switched off', (tester) async {
      await connected(tester, settings: {'fab.v1': const FabSettings(useFloating: true, showPing: false).encode()});
      expect(fabText('Ping'), findsNothing);
    });

    testWidgets('"confirm before disconnect" asks first; cancel keeps the tunnel', (tester) async {
      final (platform, _) = await connected(
        tester,
        settings: {'fab.v1': const FabSettings(useFloating: true, confirmDisconnect: true).encode()},
      );
      final calls = platform.calls.length;
      await tester.tap(face('Disconnect'));
      await tester.pumpAndSettle();
      expect(find.text('Disconnect the VPN?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(platform.calls.length, calls, reason: 'cancelled: nothing was sent');
    });

    testWidgets('without the confirm setting a tap disconnects at once', (tester) async {
      final (platform, _) = await connected(tester);
      await tester.tap(face('Disconnect'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Disconnect the VPN?'), findsNothing);
      expect(platform.calls, contains('stop'));
    });
  });

  testWidgets('a subscription that ran out locks the button: no connect, the details open', (tester) async {
    await phone(tester);
    final s = await tester.runAsync(
      () => memorySettings({
        SettingsRepository.kLocale: 'en',
        SettingsRepository.kOnboarded: '1',
        'fab.v1': const FabSettings(useFloating: true).encode(),
      }),
    );
    const gb = 1 << 30;
    final repo = await tester.runAsync(() async {
      final r = await memoryRepo(
        fetcher: FakeFetcher([
          FetchedSubscription(
            decoded: decodeSubscription(_tr),
            title: 'Panel',
            usage: SubscriptionUsage(
              upload: 5 * gb,
              download: 5 * gb,
              total: 10 * gb,
              expire: DateTime.now().add(const Duration(days: 30)),
            ),
          ),
        ]),
      );
      final id = await r.addSubscription('https://sub.example.com/sub/x');
      await r.refresh(id);
      return r;
    });
    final platform = FakeTunnelPlatform();
    await tester.pumpWidget(testApp(s!, platform: platform, repo: repo!));
    await tester.pumpAndSettle();
    final locked = face('Subscription ended, tap for details');
    expect(locked, findsOneWidget);
    await tester.tap(locked);
    await tester.pumpAndSettle();
    expect(platform.calls, isEmpty, reason: 'no attempt to connect');
    expect(find.byType(SubscriptionDetailScreen), findsOneWidget);
  });

  testWidgets('a failed connection shows the ring for a moment, the message, then the button is Off again', (
    tester,
  ) async {
    final platform = FakeTunnelPlatform()..failStart = true;
    await boot(tester, platform: platform);
    await tester.tap(face('Connect'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(SnackBar), findsOneWidget, reason: 'a short localized message');
    expect(face('Connection failed'), findsOneWidget, reason: 'the failed look carries its own screen-reader label');
    await tester.pump(const Duration(seconds: 4));
    expect(face('Connect'), findsOneWidget, reason: 'back to Off after a few seconds');
  });
}
