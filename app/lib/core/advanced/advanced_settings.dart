import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show BuildContext, MediaQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';

/// How much the home screen moves (battery profile).
///  full  – everything (default)
///  saver – the ring only turns while connecting; once connected the picture stands still
///  off   – no motion at all (same as Android's "remove animations")
enum MotionLevel { full, saver, off }

class AdvancedSettings {
  const AdvancedSettings({this.detailedLog = false, this.motion = MotionLevel.full, this.openWifi = false});

  /// Core log with every connection (info) instead of problems only (warning).
  final bool detailedLog;
  final MotionLevel motion;

  /// Connect automatically when the phone joins a Wi-Fi without a password.
  final bool openWifi;

  AdvancedSettings copyWith({bool? detailedLog, MotionLevel? motion, bool? openWifi}) => AdvancedSettings(
    detailedLog: detailedLog ?? this.detailedLog,
    motion: motion ?? this.motion,
    openWifi: openWifi ?? this.openWifi,
  );
}

/// Phone-side parts of the advanced settings (battery optimisation, open Wi-Fi watch).
/// Abstract so tests can fake it.
abstract interface class PowerPlatform {
  /// True when Android does NOT put the app to sleep (battery optimisation off for it).
  Future<bool> batteryUnrestricted();

  /// Asks Android to stop optimising the app (system dialog / settings page).
  Future<void> requestUnrestricted();

  /// Starts / stops watching for Wi-Fi networks without a password (works with the app closed).
  Future<void> setOpenWifiConnect(bool on);

  /// True while Android's battery saver is on.
  Future<bool> powerSaveMode();
}

class ChannelPowerPlatform implements PowerPlatform {
  static const _m = MethodChannel('app.vpnclient/tunnel');

  @override
  Future<bool> batteryUnrestricted() async => (await _m.invokeMethod<bool>('batteryUnrestricted')) ?? false;

  @override
  Future<void> requestUnrestricted() => _m.invokeMethod<void>('requestUnrestricted');

  @override
  Future<void> setOpenWifiConnect(bool on) => _m.invokeMethod<void>('setOpenWifiConnect', {'on': on});

  @override
  Future<bool> powerSaveMode() async => (await _m.invokeMethod<bool>('powerSaveMode')) ?? false;
}

final powerPlatformProvider = Provider<PowerPlatform>((ref) => ChannelPowerPlatform());

const _kLog = 'adv.log', _kMotion = 'adv.motion', _kWifi = 'adv.wifi';

class AdvancedController extends Notifier<AdvancedSettings> {
  @override
  AdvancedSettings build() {
    final s = ref.read(settingsRepositoryProvider);
    return AdvancedSettings(
      detailedLog: s.get(_kLog) == '1',
      motion: MotionLevel.values.where((m) => m.name == s.get(_kMotion)).firstOrNull ?? MotionLevel.full,
      openWifi: s.get(_kWifi) == '1',
    );
  }

  Future<void> setDetailedLog(bool on) async {
    await ref.read(settingsRepositoryProvider).set(_kLog, on ? '1' : '0');
    state = state.copyWith(detailedLog: on);
  }

  Future<void> setMotion(MotionLevel m) async {
    await ref.read(settingsRepositoryProvider).set(_kMotion, m.name);
    state = state.copyWith(motion: m);
  }

  Future<void> setOpenWifi(bool on) async {
    try {
      await ref.read(powerPlatformProvider).setOpenWifiConnect(on);
    } on Object {
      // no native side (tests / desktop)
    }
    await ref.read(settingsRepositoryProvider).set(_kWifi, on ? '1' : '0');
    state = state.copyWith(openWifi: on);
  }
}

final advancedProvider = NotifierProvider<AdvancedController, AdvancedSettings>(AdvancedController.new);

/// Android's battery saver. While it is on, decorative animations (silk flags, globe) stand still.
/// Read at start and again whenever the app returns to the foreground.
class PowerSaveController extends Notifier<bool> {
  @override
  bool build() {
    unawaited(refresh());
    return false;
  }

  Future<void> refresh() async {
    try {
      state = await ref.read(powerPlatformProvider).powerSaveMode();
    } on Object {
      state = false; // no native side (tests / desktop)
    }
  }
}

final powerSaveProvider = NotifierProvider<PowerSaveController, bool>(PowerSaveController.new);

/// Decorative motion runs only on the full profile, without the system's "remove animations"
/// and without battery saver. Everything else shows a still, baked frame.
bool decorativeMotionOn(WidgetRef ref, BuildContext context) =>
    ref.watch(advancedProvider).motion == MotionLevel.full &&
    !ref.watch(powerSaveProvider) &&
    !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
