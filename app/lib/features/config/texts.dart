import '../../core/profiles/vpn_file.dart';
import '../../core/servers/share_link.dart';
import '../../core/servers/subscription.dart';
import '../../l10n/gen/app_localizations.dart';

String shareLinkErrorText(AppLocalizations l, ShareLinkException e) => switch (e.code) {
  'bad_uuid' => l.addErrUuid,
  'bad_host' => l.addErrHost,
  'bad_port' => l.addErrPort,
  'unsupported_transport' => l.addErrTransport(e.detail ?? ''),
  'unsupported_security' => l.addErrSecurity(e.detail ?? ''),
  'missing_reality_key' => l.addErrReality,
  'unsupported_encryption' => l.addErrEncryption(e.detail ?? ''),
  'unsupported_method' => l.addErrMethod(e.detail ?? ''),
  'unsupported_plugin' => l.addErrPlugin(e.detail ?? ''),
  'later_protocol' => l.addErrLater(e.detail ?? ''),
  'bad_link' => l.addErrBadLink,
  _ => l.addErrUnknownScheme,
};

String fetchErrorText(AppLocalizations l, String code, [String? detail]) => switch (code) {
  'bad_url' => l.fetchBadUrl,
  'http_status' => l.fetchHttp(detail ?? ''),
  'timeout' => l.fetchTimeout,
  'empty' => l.fetchEmpty,
  'device_limit' => l.deviceLimitTitle,
  'duplicate' => l.subsDuplicate,
  _ => l.fetchNetwork,
};

String fetchExceptionText(AppLocalizations l, SubscriptionFetchException e) => fetchErrorText(l, e.code, e.detail);

/// Why a WireGuard / OpenVPN file could not be used.
String vpnFileErrorText(AppLocalizations l, VpnFileException e) => switch (e.code) {
  'ovpn_file_ref' => l.profilesErrFileRef(e.detail ?? ''),
  'ovpn_tap' => l.profilesErrTap,
  'ovpn_no_remote' => l.profilesErrNoRemote,
  'ovpn_no_ca' => l.profilesErrNoCa,
  'ovpn_pkcs12' => l.profilesErrPkcs12,
  'ovpn_unsafe' => l.profilesErrUnsafe(e.detail ?? ''),
  'wg_missing' => l.profilesErrWgMissing(e.detail ?? ''),
  'wg_bad_key' => l.profilesErrWgKey(e.detail ?? ''),
  'wg_amnezia' => l.profilesErrAmnezia,
  'bad_port' => l.addErrPort,
  _ => l.profilesErrNotVpn,
};
