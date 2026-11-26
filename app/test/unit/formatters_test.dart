import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vpn_app/core/format/formatters.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  group('digits', () {
    test('Persian and Arabic digits, Latin kept when asked', () {
      expect(localizeDigits('2026-11', 'fa', DigitStyle.local), '۲۰۲۶-۱۱');
      expect(localizeDigits('42', 'ar', DigitStyle.local), '٤٢');
      expect(localizeDigits('42', 'fa', DigitStyle.latin), '42');
      expect(localizeDigits('42', 'en', DigitStyle.local), '42');
    });

    test('user input is normalized back to ASCII', () {
      expect(normalizeDigits('۱۲۳ و ٤٥'), '123 و 45');
    });
  });

  group('Jalali calendar', () {
    test('known dates', () {
      String fa(DateTime d) => formatDate(d, lang: 'fa', calendar: CalendarKind.jalali, digits: DigitStyle.local);
      expect(fa(DateTime(2026, 11, 17, 12)), '۲۶ آبان ۱۴۰۵');
      expect(fa(DateTime(2025, 3, 21, 12)), '۱ فروردین ۱۴۰۴');
      expect(fa(DateTime(2025, 3, 20, 12)), '۳۰ اسفند ۱۴۰۳');
    });

    test('Latin month names outside Persian, Gregorian when asked', () {
      expect(
        formatDate(DateTime(2026, 11, 17, 12), lang: 'en', calendar: CalendarKind.jalali, digits: DigitStyle.local),
        '26 Aban 1405',
      );
      expect(
        formatDate(DateTime(2026, 11, 17, 12), lang: 'en', calendar: CalendarKind.gregorian, digits: DigitStyle.local),
        'November 17, 2026',
      );
    });
  });

  group('numbers and bytes', () {
    test('grouping', () {
      expect(formatNumber(1234567, lang: 'fa', digits: DigitStyle.local), '۱٬۲۳۴٬۵۶۷');
      expect(formatNumber(1234567, lang: 'en', digits: DigitStyle.local), '1,234,567');
    });

    test('byte units', () {
      expect(formatBytes(512, lang: 'en', digits: DigitStyle.latin), '512 B');
      expect(formatBytes(13529146982, lang: 'en', digits: DigitStyle.latin), '12.6 GB');
      expect(formatBytes(13529146982, lang: 'fa', digits: DigitStyle.local), '۱۲٫۶ گیگابایت');
    });
  });
}
