import '../brand/brand_config.g.dart';
import 'device_identity.dart';

/// How the app talks to the subscription panel about the device limit. Every value comes from
/// brand/brand.yaml (`panel_profile`), nothing is hard-coded here (docs/device-identity.md).
class PanelProfile {
  const PanelProfile({
    this.hwidHeader = BrandConfig.panelHwidHeader,
    this.osHeader = BrandConfig.panelOsHeader,
    this.osVersionHeader = BrandConfig.panelOsVersionHeader,
    this.modelHeader = BrandConfig.panelModelHeader,
    this.brandUserAgent = BrandConfig.panelBrandUserAgent,
    this.limitStatus = BrandConfig.panelLimitStatus,
    this.limitHeader = BrandConfig.panelLimitHeader,
    this.limitHeaderValue = BrandConfig.panelLimitHeaderValue,
    this.limitBodyContains = BrandConfig.panelLimitBodyContains,
  });

  final String hwidHeader, osHeader, osVersionHeader, modelHeader;

  /// false = the User-Agent stays exactly what it was before the device limit existed.
  final bool brandUserAgent;

  /// 0 / empty = that part of the limit answer is not used.
  final int limitStatus;
  final String limitHeader, limitHeaderValue, limitBodyContains;

  /// True when the profile says anything about how the panel answers a device-limit request.
  bool get limitConfigured => limitStatus != 0 || limitHeader.isNotEmpty || limitBodyContains.isNotEmpty;

  /// The device headers of [info], under the configured names. Empty values are left out.
  Map<String, String> headersFor(DeviceInfo info) =>
      {hwidHeader: info.hwid, osHeader: info.osName, osVersionHeader: info.osVersion, modelHeader: info.model}
        ..removeWhere((_, v) => v.trim().isEmpty);

  /// `<BrandName>/<appVersion> (Android <osVersion>; <model>)`.
  String brandUserAgentFor(DeviceInfo info) {
    String clean(String s) => s.replaceAll(RegExp(r'[^A-Za-z0-9 ._+-]'), '').trim();
    final v = info.appVersion.isEmpty ? '0' : clean(info.appVersion);
    final os = clean(info.osVersion);
    final model = clean(info.model);
    return '${BrandConfig.userAgentToken}/$v (${info.osName}${os.isEmpty ? '' : ' $os'}${model.isEmpty ? '' : '; $model'})';
  }

  /// Does this answer mean "device limit reached"? Every part that is configured must match; with nothing
  /// configured it never matches (the panel's format has not been given yet).
  bool isLimitAnswer({required int status, required String? Function(String name) header, required String body}) {
    if (!limitConfigured) return false;
    if (limitStatus != 0 && status != limitStatus) return false;
    if (limitHeader.isNotEmpty) {
      final v = header(limitHeader);
      if (v == null) return false;
      if (limitHeaderValue.isNotEmpty && !v.toLowerCase().contains(limitHeaderValue.toLowerCase())) return false;
    }
    if (limitBodyContains.isNotEmpty && !body.toLowerCase().contains(limitBodyContains.toLowerCase())) return false;
    return true;
  }
}
