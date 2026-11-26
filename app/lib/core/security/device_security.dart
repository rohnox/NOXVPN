import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';

/// Phone-level features: app lock (Android's own lock screen check), screenshot blocking and
/// "connect when the phone starts". Abstract so tests can fake it.
abstract interface class DevicePlatform {
  /// True when the phone has a screen lock (PIN, pattern, password, fingerprint…).
  Future<bool> deviceSecure();

  /// Shows Android's lock screen check. True = the owner confirmed.
  Future<bool> authenticate(String title);

  Future<void> secureScreen(bool on);
  Future<void> setConnectOnBoot(bool on);
}

class ChannelDevicePlatform implements DevicePlatform {
  static const _m = MethodChannel('app.vpnclient/tunnel');

  @override
  Future<bool> deviceSecure() async => (await _m.invokeMethod<bool>('deviceSecure')) ?? false;

  @override
  Future<bool> authenticate(String title) async {
    try {
      return (await _m.invokeMethod<bool>('authenticate', {'title': title})) ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> secureScreen(bool on) => _m.invokeMethod<void>('secureScreen', {'on': on});

  @override
  Future<void> setConnectOnBoot(bool on) => _m.invokeMethod<void>('setConnectOnBoot', {'on': on});
}

final devicePlatformProvider = Provider<DevicePlatform>((ref) => ChannelDevicePlatform());

class SecuritySettings {
  const SecuritySettings({this.appLock = false, this.secureScreen = false, this.connectOnBoot = false});

  final bool appLock;
  final bool secureScreen;
  final bool connectOnBoot;
}

const _kLock = 'sec.lock', _kSecure = 'sec.screen', _kBoot = 'sec.boot';

class SecurityController extends Notifier<SecuritySettings> {
  @override
  SecuritySettings build() {
    final s = ref.read(settingsRepositoryProvider);
    final v = SecuritySettings(
      appLock: s.get(_kLock) == '1',
      secureScreen: s.get(_kSecure) == '1',
      connectOnBoot: s.get(_kBoot) == '1',
    );
    if (v.secureScreen) Future.microtask(() => _try(() => ref.read(devicePlatformProvider).secureScreen(true)));
    return v;
  }

  static Future<void> _try(Future<void> Function() f) async {
    try {
      await f();
    } on Object {
      // no native side (tests / desktop)
    }
  }

  /// Turning the lock on needs a phone with a screen lock and one successful check.
  /// Returns false when it could not be turned on.
  Future<bool> setAppLock(bool on, String title) async {
    final dev = ref.read(devicePlatformProvider);
    if (on && !(await dev.deviceSecure() && await dev.authenticate(title))) return false;
    await ref.read(settingsRepositoryProvider).set(_kLock, on ? '1' : '0');
    state = SecuritySettings(appLock: on, secureScreen: state.secureScreen, connectOnBoot: state.connectOnBoot);
    return true;
  }

  Future<void> setSecureScreen(bool on) async {
    await _try(() => ref.read(devicePlatformProvider).secureScreen(on));
    await ref.read(settingsRepositoryProvider).set(_kSecure, on ? '1' : '0');
    state = SecuritySettings(appLock: state.appLock, secureScreen: on, connectOnBoot: state.connectOnBoot);
  }

  Future<void> setConnectOnBoot(bool on) async {
    await _try(() => ref.read(devicePlatformProvider).setConnectOnBoot(on));
    await ref.read(settingsRepositoryProvider).set(_kBoot, on ? '1' : '0');
    state = SecuritySettings(appLock: state.appLock, secureScreen: state.secureScreen, connectOnBoot: on);
  }
}

final securityProvider = NotifierProvider<SecurityController, SecuritySettings>(SecurityController.new);
