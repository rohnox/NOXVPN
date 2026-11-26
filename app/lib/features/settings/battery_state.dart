import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/advanced/advanced_settings.dart';

/// Whether Android lets the app run in the background (battery optimisation off for it):
/// true / false, or null while unknown or when the phone gave no answer. Both the "Running in the
/// background" row and the "open Wi-Fi" row of Settings > Connection read it; the page calls
/// [refresh] when it opens and when the app returns from the system dialog.
class BatteryController extends Notifier<bool?> {
  @override
  bool? build() {
    unawaited(refresh());
    return null;
  }

  Future<void> refresh() async {
    bool? v;
    try {
      v = await ref.read(powerPlatformProvider).batteryUnrestricted();
    } on Object {
      v = null; // no native side (tests / desktop)
    }
    if (ref.mounted) state = v;
  }

  Future<void> ask() async {
    try {
      await ref.read(powerPlatformProvider).requestUnrestricted();
    } on Object {
      // no native side
    }
  }
}

final batteryUnrestrictedProvider = NotifierProvider<BatteryController, bool?>(BatteryController.new);
