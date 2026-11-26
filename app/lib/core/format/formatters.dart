import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

enum DigitStyle { local, latin }

enum CalendarKind { jalali, gregorian }

const _persianDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
const _arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// Replaces ASCII digits with the digits of [lang] (fa → Persian, ar → Arabic-Indic).
/// Other languages, or [DigitStyle.latin], keep ASCII digits.
String localizeDigits(String s, String lang, DigitStyle style) {
  if (style == DigitStyle.latin) return s;
  final table = switch (lang) {
    'fa' => _persianDigits,
    'ar' => _arabicDigits,
    _ => null,
  };
  if (table == null) return s;
  final b = StringBuffer();
  for (final ch in s.runes) {
    b.write(ch >= 0x30 && ch <= 0x39 ? table[ch - 0x30] : String.fromCharCode(ch));
  }
  return b.toString();
}

/// Converts Persian / Arabic-Indic digits typed by the user back to ASCII.
String normalizeDigits(String s) {
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final p = _persianDigits.indexOf(ch);
    final a = _arabicDigits.indexOf(ch);
    b.write(p >= 0 ? '$p' : (a >= 0 ? '$a' : ch));
  }
  return b.toString();
}

const _jalaliMonthsFa = [
  'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور', //
  'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند',
];
const _jalaliMonthsLatin = [
  'Farvardin', 'Ordibehesht', 'Khordad', 'Tir', 'Mordad', 'Shahrivar', //
  'Mehr', 'Aban', 'Azar', 'Dey', 'Bahman', 'Esfand',
];

/// Long date, e.g. "۲۶ آبان ۱۴۰۵" or "17 November 2026".
String formatDate(DateTime dt, {required String lang, required CalendarKind calendar, required DigitStyle digits}) {
  final local = dt.toLocal();
  String out;
  if (calendar == CalendarKind.jalali) {
    final j = Jalali.fromDateTime(local);
    final months = lang == 'fa' ? _jalaliMonthsFa : _jalaliMonthsLatin;
    out = '${j.day} ${months[j.month - 1]} ${j.year}';
  } else {
    out = DateFormat.yMMMMd(_intlLocale(lang)).format(local);
    out = normalizeDigits(out);
  }
  return localizeDigits(out, lang, digits);
}

/// Number with grouping (1,234,567) in the digits of [lang].
String formatNumber(num n, {required String lang, required DigitStyle digits, int decimals = 0}) {
  final f = NumberFormat.decimalPatternDigits(locale: 'en', decimalDigits: decimals);
  var s = f.format(n);
  if (lang == 'fa' && digits == DigitStyle.local) s = s.replaceAll(',', '٬').replaceAll('.', '٫');
  return localizeDigits(s, lang, digits);
}

/// Bytes as B / KB / MB / GB / TB (1024-based), e.g. "12.6 GB".
String formatBytes(int bytes, {required String lang, required DigitStyle digits}) {
  const unitsEn = ['B', 'KB', 'MB', 'GB', 'TB'];
  const unitsFa = ['بایت', 'کیلوبایت', 'مگابایت', 'گیگابایت', 'ترابایت'];
  var v = bytes.toDouble();
  var i = 0;
  while (v >= 1024 && i < unitsEn.length - 1) {
    v /= 1024;
    i++;
  }
  final num = formatNumber(v, lang: lang, digits: digits, decimals: (i == 0 || v >= 100) ? 0 : 1);
  return '$num ${lang == 'fa' ? unitsFa[i] : unitsEn[i]}';
}

/// Short form for tight spots (the usage pill): "45 GB", fa "۴۵ گیگ".
String formatBytesCompact(int bytes, {required String lang, required DigitStyle digits}) {
  const unitsEn = ['B', 'KB', 'MB', 'GB', 'TB'];
  const unitsFa = ['بایت', 'کیلو', 'مگ', 'گیگ', 'ترا'];
  var v = bytes.toDouble();
  var i = 0;
  while (v >= 1024 && i < unitsEn.length - 1) {
    v /= 1024;
    i++;
  }
  final num = formatNumber(
    v,
    lang: lang,
    digits: digits,
    decimals: (i == 0 || v >= 100 || v == v.roundToDouble()) ? 0 : 1,
  );
  return '$num ${lang == 'fa' ? unitsFa[i] : unitsEn[i]}';
}

String _intlLocale(String lang) => switch (lang) {
  'zh' => 'zh_CN',
  _ => lang,
};
