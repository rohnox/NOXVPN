import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';
import 'device_identity.dart';
import 'panel_profile.dart';

/// Overridden in tests with a fake platform.
final devicePlatformProvider = Provider<DevicePlatform>((ref) => ChannelDevicePlatform());

/// Overridden in main() so the subscription fetcher and the shop share ONE identity object.
final deviceIdentityProvider = Provider<DeviceIdentity>(
  (ref) => DeviceIdentity(platform: ref.watch(devicePlatformProvider), secrets: ref.watch(secretStoreProvider)),
);

final panelProfileProvider = Provider<PanelProfile>((ref) => const PanelProfile());

/// Stored value of "Send device info to the subscription provider" ('0' = off, anything else = on).
const sendDeviceInfoKey = 'sub.sendDevice';

bool sendDeviceInfoStored(String? v) => v != '0';

/// Settings > Account and subscription > "Send device info to the subscription provider" (default on).
class SendDeviceInfo extends Notifier<bool> {
  @override
  bool build() => sendDeviceInfoStored(ref.read(settingsRepositoryProvider).get(sendDeviceInfoKey));

  Future<void> set(bool on) async {
    state = on;
    await ref.read(settingsRepositoryProvider).set(sendDeviceInfoKey, on ? '1' : '0');
  }
}

final sendDeviceInfoProvider = NotifierProvider<SendDeviceInfo, bool>(SendDeviceInfo.new);

/// For the "This device" row.
final deviceInfoProvider = FutureProvider<DeviceInfo>((ref) => ref.watch(deviceIdentityProvider).info());
