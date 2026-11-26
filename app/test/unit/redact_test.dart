import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/security/secret_store.dart';

void main() {
  test('share links, UUIDs and IPs never reach a report', () {
    const raw =
        'error on vless://0b8a1f2c-1111-4a2b-9c3d-123456789abc@vl7.example.com:443?security=reality#DE '
        'sub https://sub.example.com/abc/token host 81.12.34.39 id 0b8a1f2c-1111-4a2b-9c3d-123456789abc';
    final out = redact(raw);
    expect(out, isNot(contains('0b8a1f2c')));
    expect(out, isNot(contains('example.com')));
    expect(out, isNot(contains('81.12.34.39')));
    expect(out, contains('vless://[redacted]'));
    expect(out, contains('[ip]'));
  });

  test('memory secret store round trip', () async {
    final s = MemorySecretStore();
    await s.write('k', 'v');
    expect(await s.read('k'), 'v');
    await s.delete('k');
    expect(await s.read('k'), isNull);
  });
}
