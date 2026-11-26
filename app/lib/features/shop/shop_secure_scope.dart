import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/device_security.dart' as sec;
import '../../core/shop/shop_prefs.dart';

/// While this screen is open and "block screenshots on login and payment screens" is on, the window is secure
/// (no screenshots, blank in the recents list). When it closes the global setting is restored.
class ShopSecureScope extends ConsumerStatefulWidget {
  const ShopSecureScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ShopSecureScope> createState() => _ShopSecureScopeState();
}

class _ShopSecureScopeState extends ConsumerState<ShopSecureScope> {
  bool _set = false;
  // `ref` cannot be used in dispose(): keep what is needed in fields
  late final ProviderContainer _container = ProviderScope.containerOf(context, listen: false);
  late final sec.DevicePlatform _device = _container.read(sec.devicePlatformProvider);
  bool _globalOn() => _container.read(sec.securityProvider).secureScreen;

  @override
  void initState() {
    super.initState();
    _device; // resolve both fields now: dispose() must not look anything up
    if (ref.read(shopSecureScreensProvider)) {
      _set = true;
      _try(true);
    }
  }

  @override
  void dispose() {
    if (_set) _try(_globalOn());
    super.dispose();
  }

  Future<void> _try(bool on) async {
    try {
      await _device.secureScreen(on);
    } on Object {
      // no native side (tests / desktop)
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
