import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../servers/server_repository.dart' show SubscriptionRow;
import '../settings/providers.dart';

/// The numbers the home-screen widgets show next to the connect button: remaining days and data of the
/// subscription Home shows. The app pushes them to the phone side (only when they change), because a widget
/// has to work while the app is closed. Nothing is invented: a figure the panel never sent is absent.
class WidgetInfo {
  const WidgetInfo({
    this.expireAtMs = 0,
    this.unlimitedTime = false,
    this.remainingBytes = -1,
    this.unlimitedData = false,
  });

  /// Nothing known (no subscription with numbers).
  static const none = WidgetInfo();

  /// Epoch milliseconds of the end of the subscription; 0 = not known.
  final int expireAtMs;
  final bool unlimitedTime;

  /// Remaining traffic in bytes; -1 = not known.
  final int remainingBytes;
  final bool unlimitedData;

  bool get isEmpty => expireAtMs <= 0 && !unlimitedTime && remainingBytes < 0 && !unlimitedData;

  /// Same rules as the Home usage pill (`UsageView`): total 0 = unlimited data, expire 0 = no end date.
  static WidgetInfo of(SubscriptionRow? sub) {
    if (sub == null) return none;
    final u = sub.usage;
    final expire = u.expire;
    final total = u.total;
    final unlimitedTime = u.unlimitedTime;
    final unlimitedData = total != null && u.unlimitedData;
    return WidgetInfo(
      expireAtMs: expire == null || unlimitedTime ? 0 : expire.millisecondsSinceEpoch,
      unlimitedTime: unlimitedTime,
      remainingBytes: total == null || unlimitedData ? -1 : (total - (u.used ?? 0)).clamp(0, total),
      unlimitedData: unlimitedData,
    );
  }

  /// The JSON the phone side stores; null when there is nothing to show (clears the old numbers).
  String? toJson() => isEmpty
      ? null
      : jsonEncode({
          'expireAtMs': expireAtMs,
          'unlimitedTime': unlimitedTime,
          'remainingBytes': remainingBytes,
          'unlimitedData': unlimitedData,
        });

  @override
  bool operator ==(Object other) =>
      other is WidgetInfo &&
      other.expireAtMs == expireAtMs &&
      other.unlimitedTime == unlimitedTime &&
      other.remainingBytes == remainingBytes &&
      other.unlimitedData == unlimitedData;

  @override
  int get hashCode => Object.hash(expireAtMs, unlimitedTime, remainingBytes, unlimitedData);
}

/// What lives outside the app window: the home-screen widgets, the Quick Settings tile, the launcher shortcuts
/// and the persistent notification. Abstract so tests can fake it.
abstract interface class SystemSurfaces {
  /// Tells the widgets the usage numbers (null / empty clears them).
  Future<void> setWidgetInfo(WidgetInfo info);

  /// "Show live speeds in the notification" (off by default). Kept on the phone side, so the notification
  /// service knows it even when the app is closed.
  Future<void> setNotificationSpeeds({required bool on});
}

class ChannelSystemSurfaces implements SystemSurfaces {
  static const _m = MethodChannel('app.vpnclient/tunnel');

  @override
  Future<void> setWidgetInfo(WidgetInfo info) async {
    try {
      await _m.invokeMethod<void>('setWidgetInfo', {'json': info.toJson()});
    } on MissingPluginException {
      // no native side (tests / desktop)
    } on PlatformException {
      // a widget that cannot be updated must never break the app
    }
  }

  @override
  Future<void> setNotificationSpeeds({required bool on}) async {
    try {
      await _m.invokeMethod<void>('setNotificationSpeeds', {'on': on});
    } on MissingPluginException {
      // no native side (tests / desktop)
    } on PlatformException {
      // the setting is still stored; the next start sends it again
    }
  }
}

final systemSurfacesProvider = Provider<SystemSurfaces>((ref) => ChannelSystemSurfaces());

const _kSpeeds = 'notif.speeds';

/// Settings > Notifications > "Show live speeds in the notification" (default off: it keeps the core reporting
/// traffic in the background, a little slower than on screen, so it is the user's choice).
class NotificationSpeeds extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).get(_kSpeeds) == '1';

  Future<void> set({required bool on}) async {
    state = on;
    await ref.read(settingsRepositoryProvider).set(_kSpeeds, on ? '1' : '0');
    await ref.read(systemSurfacesProvider).setNotificationSpeeds(on: on);
  }
}

final notificationSpeedsProvider = NotifierProvider<NotificationSpeeds, bool>(NotificationSpeeds.new);
