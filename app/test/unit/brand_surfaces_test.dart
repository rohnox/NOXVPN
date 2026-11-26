// The brand on the surfaces outside the app window: notification, widgets, Quick Settings tile, launcher shortcuts.
// The Android classes cannot run in a Dart test, so this checks how they are built (the pure rules - notification
// text without IP addresses, widget state mapping - have JVM tests in android/app/src/test, run with
// `gradlew :app:testDebugUnitTest`).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String p) => File(p).readAsStringSync();

const _kt = 'android/app/src/main/kotlin/app/vpnclient/core';
const _res = 'android/app/src/main/res';
const _langs = ['', '-fa', '-ar', '-de', '-fr', '-ru', '-tr', '-zh'];

Set<String> _keys(String path) =>
    RegExp(r'<string name="([a-z_0-9]+)"').allMatches(_read(path)).map((m) => m.group(1)!).toSet();

void main() {
  group('B4 notification', () {
    final svc = _read('$_kt/TunnelService.kt');

    test('title is the brand name, icon and colour come from the brand, never an inline name or colour', () {
      expect(svc, contains('.setContentTitle(getString(R.string.app_name))'));
      expect(svc, contains('.setSmallIcon(R.drawable.ic_stat_brand)'));
      expect(svc, contains('.setColor(getColor(R.color.brand_notification))'));
      expect(svc, isNot(contains('ic_stat_tunnel')));
    });

    test('the server name only goes through the address filter', () {
      expect(svc, contains('NotificationText.connectedLine(getString(R.string.tile_connected), profileName)'));
      // profileName is never handed to the builder as is
      expect(RegExp(r'setContentText\([^)]*profileName(?!\))').hasMatch(svc), isFalse);
      expect(svc, isNot(contains('setContentText(profileName')));
    });

    test('system chronometer, ongoing, a Disconnect action, speeds only when switched on', () {
      expect(svc, contains('.setUsesChronometer(true)'));
      expect(svc, contains('.setOngoing(true)'));
      expect(svc, contains('R.string.notif_disconnect'));
      expect(svc, contains('Surfaces.speeds(this)'));
      expect(svc, contains('NotificationText.SPEED_MIN_INTERVAL_MS'));
    });

    test('nothing sensitive reaches the notification (no IP, link, key or config)', () {
      final build = svc.substring(
        svc.indexOf('private fun buildNotification'),
        svc.indexOf('private fun showNotification'),
      );
      for (final bad in ['config', 'xray', 'hostAddress', 'address', 'subscription']) {
        expect(build.toLowerCase().contains(bad.toLowerCase()), isFalse, reason: 'buildNotification mentions "$bad"');
      }
    });

    test('channel name and description are localized and carry the brand name', () {
      expect(svc, contains('getString(R.string.notif_channel, getString(R.string.app_name))'));
      expect(svc, contains('getString(R.string.notif_channel_desc, getString(R.string.app_name))'));
      for (final l in _langs) {
        final xml = _read('$_res/values$l/strings.xml');
        expect(xml, contains('name="notif_channel"'), reason: 'values$l');
        expect(xml, contains('%1\$s'), reason: 'values$l has the brand name placeholder');
      }
    });
  });

  group('B5 to B6 widgets, tile, shortcuts', () {
    final manifest = _read('android/app/src/main/AndroidManifest.xml');

    test('both widgets exist, resizable, with previews, and are never woken by a timer', () {
      for (final info in ['widget_tunnel_info', 'widget_button_info']) {
        final xml = _read('$_res/xml/$info.xml');
        expect(xml, contains('android:updatePeriodMillis="0"'), reason: info);
        expect(xml, contains('android:resizeMode="horizontal|vertical"'), reason: info);
        expect(xml, contains('android:previewImage='), reason: info);
        expect(xml, contains('android:description='), reason: info);
      }
      expect(manifest, contains('.core.TunnelWidget'));
      expect(manifest, contains('.core.TunnelButtonWidget'));
    });

    test('no alarm, work manager, job, wake lock or timer in the surfaces', () {
      const forbidden = [
        'AlarmManager',
        'WorkManager',
        'JobScheduler',
        'WakeLock',
        'Timer',
        'postDelayed',
        'Thread.sleep',
      ];
      for (final f in [
        'Surfaces',
        'WidgetViews',
        'TunnelWidget',
        'TunnelButtonWidget',
        'QuickTile',
        'WidgetModel',
        'NotificationText',
      ]) {
        final src = _read('$_kt/$f.kt');
        for (final bad in forbidden) {
          expect(src.contains(bad), isFalse, reason: '$f.kt uses $bad');
        }
      }
    });

    test(
      'widgets use brand colours and text colours that fit the brand surface (no inline colours in the layouts)',
      () {
        for (final f in ['layout/widget_tunnel.xml', 'layout/widget_button.xml', 'drawable/widget_bg.xml']) {
          expect(RegExp(r'#[0-9A-Fa-f]{6,8}').hasMatch(_read('$_res/$f')), isFalse, reason: f);
        }
        expect(_read('$_res/layout/widget_tunnel.xml'), contains('@color/brand_widget_text'));
        expect(_read('$_res/drawable/widget_btn_connected.xml'), contains('@color/brand_accent'));
      },
    );

    test('four distinct button looks', () {
      final looks = [
        for (final s in ['idle', 'connecting', 'connected', 'failed']) _read('$_res/drawable/widget_btn_$s.xml'),
      ];
      expect(looks.toSet().length, 4);
    });

    test('the tile is labelled with the short name, has the brand glyph and opens the app on a long press', () {
      final tile = _read('$_kt/QuickTile.kt');
      expect(tile, contains('getString(R.string.app_short_name)'));
      expect(tile, contains('R.drawable.ic_tile_brand'));
      expect(manifest, contains('android:icon="@drawable/ic_tile_brand"'));
      expect(manifest, contains('android.service.quicksettings.action.QS_TILE_PREFERENCES'));
    });

    test('shortcuts: connect/disconnect (label follows the state) and servers, with brand icons', () {
      final s = _read('$_kt/Surfaces.kt');
      expect(s, contains('R.string.shortcut_disconnect'));
      expect(s, contains('R.string.shortcut_connect'));
      expect(s, contains('R.string.shortcut_servers'));
      expect(s, contains('R.drawable.ic_shortcut_toggle'));
      expect(s, contains('R.drawable.ic_shortcut_servers'));
    });

    test('state changes redraw tile, widgets and shortcuts; nothing else does', () {
      final t = _read('$_kt/Tunnel.kt');
      expect(t, contains('Surfaces.refreshAll(ctx)'));
      expect(t, contains('if (s.state != before)'));
    });

    test('the same native strings exist in all eight languages', () {
      final base = _keys('$_res/values/strings.xml');
      for (final l in _langs.skip(1)) {
        expect(_keys('$_res/values$l/strings.xml'), base, reason: 'values$l/strings.xml has other keys than values/');
      }
      // every string the surfaces use exists
      final used = <String>{};
      for (final f in Directory(_kt).listSync().whereType<File>()) {
        for (final m in RegExp(r'R\.string\.([a-z_0-9]+)').allMatches(f.readAsStringSync())) {
          used.add(m.group(1)!);
        }
      }
      used.removeAll({'app_name', 'app_short_name'}); // generated from brand.yaml
      expect(base.containsAll(used), isTrue, reason: 'missing: ${used.difference(base)}');
    });
  });
}
