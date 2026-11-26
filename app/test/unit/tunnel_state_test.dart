import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';
import 'package:vpn_app/core/tunnel/tunnel_state.dart';

void main() {
  const d = TunnelState.disconnected,
      ing = TunnelState.connecting,
      on = TunnelState.connected,
      off = TunnelState.disconnecting,
      fail = TunnelState.failed;

  test('every legal transition of the spec is allowed', () {
    for (final (a, b) in [
      (d, ing),
      (ing, on),
      (ing, fail),
      (ing, off),
      (ing, d),
      (on, off),
      (on, fail),
      (on, d),
      (off, d),
      (off, fail),
      (fail, ing),
      (fail, d),
    ]) {
      expect(isLegalTransition(a, b), isTrue, reason: '$a -> $b');
    }
  });

  test('illegal shortcuts are rejected (no "connected" without connecting)', () {
    for (final (a, b) in [(d, on), (d, off), (d, fail), (off, on), (off, ing), (fail, on), (on, ing)]) {
      expect(isLegalTransition(a, b), isFalse, reason: '$a -> $b');
    }
  });

  test('connected is shown as soon as the core is up (the health check runs behind it)', () {
    expect(const TunnelStatus(state: TunnelState.connected).shown, TunnelState.connected);
    expect(const TunnelStatus(state: TunnelState.connected, verified: true).shown, TunnelState.connected);
    expect(const TunnelStatus(state: TunnelState.connecting).shown, TunnelState.connecting);
  });

  test('state names from the native side', () {
    expect(tunnelStateFromName('connected'), on);
    expect(tunnelStateFromName('failed'), fail);
    expect(tunnelStateFromName(null), d);
  });

  test('Cloudflare trace parsing', () {
    final info = parseTrace('fl=1\nh=1.1.1.1\nip=185.113.10.60\nts=1\nloc=DE\n');
    expect(info?.ip, '185.113.10.60');
    expect(info?.country, 'DE');
    expect(parseTrace('nothing'), isNull);
  });
}
