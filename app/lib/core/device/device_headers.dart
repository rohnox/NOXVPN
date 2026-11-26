import 'device_identity.dart';
import 'panel_profile.dart';

/// What a subscription request adds for the device limit: the device headers and, when the panel profile asks
/// for it, a brand User-Agent.
class DeviceRequestParts {
  const DeviceRequestParts(this.headers, this.userAgent);

  final Map<String, String> headers;

  /// null = keep the fetcher's own User-Agent.
  final String? userAgent;
}

/// Builds [DeviceRequestParts] for the subscription fetcher. One place, so every request path (first import, update
/// on app open, refresh icon, retry through the tunnel, timed update, link change, renewal refresh) sends the same.
class DeviceRequestHeaders {
  DeviceRequestHeaders({required this.identity, required this.profile, required this.enabled});

  final DeviceIdentity identity;
  final PanelProfile profile;

  /// "Send device info to the subscription provider". Off = nothing is added.
  final bool Function() enabled;

  Future<DeviceRequestParts?> build() async {
    if (!enabled()) return null;
    final info = await identity.info();
    return DeviceRequestParts(
      profile.headersFor(info),
      profile.brandUserAgent ? profile.brandUserAgentFor(info) : null,
    );
  }
}
