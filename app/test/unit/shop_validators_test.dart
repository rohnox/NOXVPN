import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_app/core/shop/shop_validators.dart';

void main() {
  test('isValidEmail accepts ordinary addresses (and ignores surrounding spaces)', () {
    for (final ok in ['sara@example.com', ' sara@example.com ', 'a.b+c@mail.example.co.uk', 'x_y-z@d-1.org']) {
      expect(isValidEmail(ok), isTrue, reason: ok);
    }
  });

  test('isValidEmail rejects typos', () {
    for (final bad in [
      '',
      'sara',
      'sara@',
      '@example.com',
      'sara@example',
      'sara@@example.com',
      'sa ra@example.com',
      'sara@example..com',
      'sara@.example.com',
      '09123456789',
      '${'a' * 250}@example.com',
    ]) {
      expect(isValidEmail(bad), isFalse, reason: bad);
    }
  });
}
