import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../brand/brand_config.g.dart';
import '../security/secret_store.dart';

/// What the phone tells about itself. [rawId] is the platform's own hardware-bound id (Android: ANDROID_ID).
/// It is only ever hashed by [DeviceIdentity]; it is never stored, logged or sent.
class DeviceFacts {
  const DeviceFacts({this.rawId, this.model = '', this.osName = 'Android', this.osVersion = ''});

  final String? rawId;
  final String model;
  final String osName;
  final String osVersion;
}

/// The platform side of the device identity. Android is implemented below; iOS (identifierForVendor),
/// Windows (MachineGuid), Linux (/etc/machine-id) and macOS (IOPlatformUUID) only have to return their
/// own raw id in [DeviceFacts.rawId]: hashing, the fallback and the install id are shared.
abstract interface class DevicePlatform {
  Future<DeviceFacts> facts();
}

/// Android: one call to the app's own native side (no permission needed).
class ChannelDevicePlatform implements DevicePlatform {
  static const _m = MethodChannel('app.vpnclient/tunnel');

  @override
  Future<DeviceFacts> facts() async {
    try {
      final m = await _m.invokeMapMethod<String, Object?>('deviceFacts');
      if (m == null) return const DeviceFacts();
      return DeviceFacts(
        rawId: m['androidId'] as String?,
        model: (m['model'] as String?) ?? '',
        osName: (m['osName'] as String?) ?? 'Android',
        osVersion: (m['osVersion'] as String?) ?? '',
      );
    } on Object {
      return const DeviceFacts();
    }
  }
}

/// Readable device information for the "This device" row and the headers.
class DeviceInfo {
  const DeviceInfo({
    required this.hwid,
    required this.model,
    required this.osName,
    required this.osVersion,
    required this.appVersion,
  });

  /// 64 hex characters (SHA-256).
  final String hwid;
  final String model;
  final String osName;
  final String osVersion;
  final String appVersion;

  /// First 8 characters of [hwid]: enough for support to find the device, not enough to be used as the id.
  String get shortId => hwid.substring(0, 8);
}

/// Values the Android ID is known to take on broken devices and emulators; they are the same on many phones, so they
/// cannot identify one.
const badAndroidIds = {'9774d56d682e549c', 'null', 'unknown', 'android_id', '0000000000000000', 'ffffffffffffffff'};

bool isBadDeviceId(String? raw) {
  final v = raw?.trim().toLowerCase() ?? '';
  if (v.length < 8) return true;
  if (badAndroidIds.contains(v)) return true;
  return v.split('').toSet().length == 1; // all the same character
}

String _uuid4() {
  final r = Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  String h(int i) => b[i].toRadixString(16).padLeft(2, '0');
  return '${h(0)}${h(1)}${h(2)}${h(3)}-${h(4)}${h(5)}-${h(6)}${h(7)}-${h(8)}${h(9)}-'
      '${h(10)}${h(11)}${h(12)}${h(13)}${h(14)}${h(15)}';
}

/// The single source of truth for "which device is this".
///
///  * [hwid]: stable hardware-bound id for the subscription panel's device limit = SHA-256(rawId + brand salt),
///    in hex. If the platform gives no usable raw id, a random UUID is made once and kept in the secure store.
///  * [installId]: random UUIDv4 per installation, for the shop and account API. A separate concept.
///
/// Never used: IMEI, MAC address, serial number, advertising id. No permission is needed.
class DeviceIdentity {
  DeviceIdentity({
    required this.platform,
    required this.secrets,
    this.salt = BrandConfig.deviceIdSalt,
    Future<String> Function()? appVersion,
  }) : _appVersion = appVersion ?? _packageVersion;

  final DevicePlatform platform;
  final SecretStore secrets;
  final String salt;
  final Future<String> Function() _appVersion;

  static const kInstall = 'device.install';
  static const kFallback = 'device.fallback';

  /// The shop's old random id; adopted as the install id so existing shop sessions survive.
  static const kLegacyShop = 'store.device';

  static Future<String> _packageVersion() async {
    try {
      return (await PackageInfo.fromPlatform()).version;
    } on Object {
      return '';
    }
  }

  Future<DeviceFacts>? _facts;
  String? _hwid;
  String? _install;

  Future<DeviceFacts> _readFacts() => _facts ??= platform.facts();

  /// SHA-256(rawId + salt) in hex; cached after the first call.
  Future<String> hwid() async {
    final known = _hwid;
    if (known != null) return known;
    final f = await _readFacts();
    var raw = f.rawId;
    if (isBadDeviceId(raw)) {
      var fallback = await secrets.read(kFallback);
      if (fallback == null || fallback.length < 32) {
        fallback = _uuid4();
        await secrets.write(kFallback, fallback);
      }
      raw = fallback;
    }
    final digest = await Sha256().hash(utf8.encode('${raw!.trim()}$salt'));
    return _hwid = [for (final b in digest.bytes) b.toRadixString(16).padLeft(2, '0')].join();
  }

  /// Random per installation. Taken from the shop's old id once, so nothing the shop remembers is lost.
  Future<String> installId() async {
    final known = _install;
    if (known != null) return known;
    var id = await secrets.read(kInstall);
    if (id == null || id.length < 32) {
      final legacy = await secrets.read(kLegacyShop);
      id = (legacy != null && legacy.length >= 32) ? legacy : _uuid4();
      await secrets.write(kInstall, id);
      if (legacy != null) await secrets.delete(kLegacyShop);
    }
    return _install = id;
  }

  Future<DeviceInfo> info() async {
    final f = await _readFacts();
    return DeviceInfo(
      hwid: await hwid(),
      model: f.model,
      osName: f.osName,
      osVersion: f.osVersion,
      appVersion: await _appVersion(),
    );
  }
}
