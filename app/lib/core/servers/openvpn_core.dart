import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../brand/brand_config.g.dart';
import '../settings/providers.dart';

const _kVerified = 'openvpn.verified';

/// True once a REAL tunnel through the OpenVPN engine passed the health check with a real `.ovpn`
/// server. Nothing else may set it: the OpenVPN core is never shown as working on a guess.
class OpenVpnVerified extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).get(_kVerified) == '1';

  /// Called by the connection code ONLY after the health check through an OpenVPN-engine tunnel passed.
  Future<void> markVerified() async {
    state = true;
    await ref.read(settingsRepositoryProvider).set(_kVerified, '1');
  }
}

final openVpnVerifiedProvider = NotifierProvider<OpenVpnVerified, bool>(OpenVpnVerified.new);

/// Overridden in tests.
final openVpnFlagProvider = Provider<bool>((ref) => BrandConfig.openvpnEnabled);

/// The OpenVPN core (its chip, its badge) is visible only when the flag is on AND a real tunnel was
/// verified. With the flag off, or before the first verified connection, OpenVPN files run on
/// sing-box and say so.
final openVpnCoreVisibleProvider = Provider<bool>(
  (ref) => ref.watch(openVpnFlagProvider) && ref.watch(openVpnVerifiedProvider),
);
