import '../flags/country.dart';
import '../tunnel/tunnel_state.dart';

/// The country the arcs point at. While connecting / connected / disconnecting: the REAL exit country
/// from the exit-IP check once the tunnel is verified, until then (and if that check says nothing)
/// the country of the server config; null when neither is known. Disconnected: null (no arcs).
String? globeTarget({
  required TunnelState state,
  required bool verified,
  required String? exitCountry,
  required String? serverName,
}) {
  if (state == TunnelState.disconnected || state == TunnelState.failed) return null;
  final exit = verified ? flagCode(exitCountry) : null;
  return exit ?? (serverName == null ? null : countryFromName(serverName));
}

/// How the tunnel state looks on the globe.
String globePhaseName(TunnelState s) => switch (s) {
  TunnelState.connecting => 'connecting',
  TunnelState.connected => 'connected',
  TunnelState.disconnecting => 'disconnecting',
  _ => 'idle',
};
