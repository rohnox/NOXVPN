import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the system answered when asked to add the tile / widget / shortcut.
enum AddResult { added, already, asked, notAdded, unsupported }

/// Settings > Android features: asks Android itself to add the Quick Settings tile, the
/// home-screen widget and the launcher shortcut, and opens the system's VPN / notification pages.
/// Abstract so tests can fake it.
abstract interface class AndroidFeatures {
  Future<AddResult> addTile();
  Future<AddResult> pinWidget();
  Future<AddResult> pinShortcut();
  Future<bool> openVpnSettings();
  Future<bool> openNotificationSettings();
}

class ChannelAndroidFeatures implements AndroidFeatures {
  static const _m = MethodChannel('app.vpnclient/tunnel');

  static AddResult _result(String? s) => switch (s) {
    'added' => AddResult.added,
    'already' => AddResult.already,
    'asked' => AddResult.asked,
    'not_added' => AddResult.notAdded,
    _ => AddResult.unsupported,
  };

  Future<AddResult> _ask(String method) async {
    try {
      return _result(await _m.invokeMethod<String>(method));
    } on Object {
      return AddResult.unsupported;
    }
  }

  @override
  Future<AddResult> addTile() => _ask('requestAddTile');

  @override
  Future<AddResult> pinWidget() => _ask('requestPinWidget');

  @override
  Future<AddResult> pinShortcut() => _ask('requestPinShortcut');

  @override
  Future<bool> openVpnSettings() async {
    try {
      return await _m.invokeMethod<bool>('openVpnSettings') ?? false;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> openNotificationSettings() async {
    try {
      return await _m.invokeMethod<bool>('openNotificationSettings') ?? false;
    } on Object {
      return false;
    }
  }
}

final androidFeaturesProvider = Provider<AndroidFeatures>((ref) => ChannelAndroidFeatures());
