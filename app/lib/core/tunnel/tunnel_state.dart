/// The five connection states of the spec.
enum TunnelState { disconnected, connecting, connected, disconnecting, failed }

const _legal = <TunnelState, Set<TunnelState>>{
  TunnelState.disconnected: {TunnelState.connecting},
  TunnelState.connecting: {
    TunnelState.connected,
    TunnelState.failed,
    TunnelState.disconnecting,
    TunnelState.disconnected,
  },
  TunnelState.connected: {TunnelState.disconnecting, TunnelState.failed, TunnelState.disconnected},
  TunnelState.disconnecting: {TunnelState.disconnected, TunnelState.failed},
  TunnelState.failed: {TunnelState.connecting, TunnelState.disconnected},
};

/// True when the app may move from [from] to [to]. Staying in the same state is allowed.
bool isLegalTransition(TunnelState from, TunnelState to) => from == to || (_legal[from]?.contains(to) ?? false);

TunnelState tunnelStateFromName(String? name) => switch (name) {
  'connecting' => TunnelState.connecting,
  'connected' => TunnelState.connected,
  'disconnecting' => TunnelState.disconnecting,
  'failed' => TunnelState.failed,
  _ => TunnelState.disconnected,
};

/// Everything the UI shows about the connection. Only real values.
class TunnelStatus {
  const TunnelStatus({
    this.state = TunnelState.disconnected,
    this.verified = false,
    this.error,
    this.errorDetail,
    this.profileName,
    this.connectedAt,
    this.uplinkTotal = 0,
    this.downlinkTotal = 0,
    this.uplink = 0,
    this.downlink = 0,
    this.trafficAvailable = false,
    this.ipBefore,
    this.ipAfter,
    this.countryAfter,
    this.fallbackFrom,
    this.triedCount,
  });

  /// The fallback chain replaced this server (it did not answer) with [profileName].
  final String? fallbackFrom;

  /// After automatic connection (failover) gave up: how many servers were tried.
  final int? triedCount;

  final TunnelState state;

  /// The post-connect health check passed (traffic really goes through the server).
  final bool verified;

  /// Error code (see TunnelErrors) and raw detail from the core, if any.
  final String? error;
  final String? errorDetail;
  final String? profileName;
  final DateTime? connectedAt;
  final int uplinkTotal, downlinkTotal, uplink, downlink;
  final bool trafficAvailable;
  final String? ipBefore, ipAfter, countryAfter;

  /// What the connect button, hero card and texts show. Stays in `connecting` until the real
  /// tunnel health check succeeds (exit IP verified) or live traffic starts flowing.
  TunnelState get shown =>
      (state == TunnelState.connected && !verified && ipAfter == null && downlink <= 0 && uplink <= 0)
      ? TunnelState.connecting
      : state;

  TunnelStatus copyWith({
    TunnelState? state,
    bool? verified,
    String? error,
    String? errorDetail,
    bool clearError = false,
    String? profileName,
    DateTime? connectedAt,
    bool clearConnectedAt = false,
    int? uplinkTotal,
    int? downlinkTotal,
    int? uplink,
    int? downlink,
    bool? trafficAvailable,
    String? ipBefore,
    String? ipAfter,
    String? countryAfter,
    bool clearIpAfter = false,
    String? fallbackFrom,
    int? triedCount,
  }) => TunnelStatus(
    fallbackFrom: fallbackFrom ?? this.fallbackFrom,
    triedCount: clearError ? null : (triedCount ?? this.triedCount),
    state: state ?? this.state,
    verified: verified ?? this.verified,
    error: clearError ? null : (error ?? this.error),
    errorDetail: clearError ? null : (errorDetail ?? this.errorDetail),
    profileName: profileName ?? this.profileName,
    connectedAt: clearConnectedAt ? null : (connectedAt ?? this.connectedAt),
    uplinkTotal: uplinkTotal ?? this.uplinkTotal,
    downlinkTotal: downlinkTotal ?? this.downlinkTotal,
    uplink: uplink ?? this.uplink,
    downlink: downlink ?? this.downlink,
    trafficAvailable: trafficAvailable ?? this.trafficAvailable,
    ipBefore: ipBefore ?? this.ipBefore,
    ipAfter: clearIpAfter ? null : (ipAfter ?? this.ipAfter),
    countryAfter: clearIpAfter ? null : (countryAfter ?? this.countryAfter),
  );
}

/// Error codes shown to the user (texts live in the ARB files).
abstract final class TunnelErrors {
  static const noProfile = 'no_profile';
  static const permissionDenied = 'permission_denied';
  static const startFailed = 'start_failed';
  static const noResponse = 'no_response';
  static const revoked = 'revoked';

  /// Automatic connection tried several servers of the subscription and none answered.
  static const failoverFailed = 'failover_failed';

  /// The server stopped answering and the kill switch keeps traffic blocked.
  static const blocked = 'blocked';

  /// WireGuard did not answer the handshake (network blocks WireGuard, or wrong server / key).
  static const wgNoHandshake = 'wg_no_handshake';

  /// WireGuard handshake done, but no traffic comes back (file's Address / AllowedIPs, or the
  /// server's own internet).
  static const wgNoTraffic = 'wg_no_traffic';

  /// WireGuard failed; the log level does not show the handshake (turn on the detailed log).
  static const wgNeedDetail = 'wg_need_detail';

  // OpenVPN 3 engine failures (only when that engine runs; see openvpn_engine.dart).
  /// The server refused the user name / password (or asked for something the app cannot answer).
  static const ovpnAuthFailed = 'ovpn_auth_failed';

  /// The server did not answer in time (blocked, wrong address or port, server down).
  static const ovpnNoResponse = 'ovpn_no_response';

  /// The TLS handshake failed (certificate, protocol version, ciphers, tls-auth / tls-crypt key).
  static const ovpnTls = 'ovpn_tls';

  /// The phone could not create the VPN interface the server asked for.
  static const ovpnTun = 'ovpn_tun';

  /// Client and server found no data-channel cipher both support (the server may report this as "auth failed").
  static const ovpnCipher = 'ovpn_cipher';

  /// The OpenVPN 3 core did not accept the profile.
  static const ovpnConfig = 'ovpn_config';

  /// The OpenVPN engine is switched on but not part of this build.
  static const ovpnEngineMissing = 'ovpn_engine_missing';
}
