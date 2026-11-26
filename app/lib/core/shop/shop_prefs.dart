import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../security/device_security.dart' as sec;
import '../settings/providers.dart';

const _kSecure = 'shop.secure', _kLock = 'shop.lock';

/// "Block screenshots on the login and payment screens" (Settings > Security and privacy). Off by default.
class ShopSecureScreens extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).get(_kSecure) == '1';

  Future<void> set({required bool on}) async {
    state = on;
    await ref.read(settingsRepositoryProvider).set(_kSecure, on ? '1' : '0');
  }
}

final shopSecureScreensProvider = NotifierProvider<ShopSecureScreens, bool>(ShopSecureScreens.new);

/// "Lock the account area" with the phone's own screen lock / fingerprint. Off by default.
class ShopAccountLock extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).get(_kLock) == '1';

  /// Turning it on needs a phone with a screen lock and one successful check; false = could not be turned on.
  Future<bool> set({required bool on, required String title}) async {
    if (on) {
      final dev = ref.read(sec.devicePlatformProvider);
      if (!(await dev.deviceSecure() && await dev.authenticate(title))) return false;
    }
    state = on;
    await ref.read(settingsRepositoryProvider).set(_kLock, on ? '1' : '0');
    return true;
  }
}

final shopAccountLockProvider = NotifierProvider<ShopAccountLock, bool>(ShopAccountLock.new);

/// True once the customer passed the check in this run of the app (cleared on logout).
class ShopUnlocked extends Notifier<bool> {
  @override
  bool build() => false;

  /// Asks the phone's lock screen. Always true when the lock setting is off.
  Future<bool> ensure(String title) async {
    if (!ref.read(shopAccountLockProvider) || state) return true;
    final ok = await ref.read(sec.devicePlatformProvider).authenticate(title);
    state = ok;
    return ok;
  }

  void lock() => state = false;
}

final shopUnlockedProvider = NotifierProvider<ShopUnlocked, bool>(ShopUnlocked.new);
