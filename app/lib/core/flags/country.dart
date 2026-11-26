import 'flag_codes.g.dart';

/// "de" / "DE " -> "DE" when a bundled flag exists for it, else null.
String? flagCode(String? code) {
  final c = code?.trim().toUpperCase() ?? '';
  if (c.length != 2) return null;
  return flagCodes.contains(c) ? c : null;
}

const _ri = 0x1F1E6; // regional indicator A

/// The country a server NAME announces: a flag emoji, a country or city name (English or
/// Persian), or a bare upper-case code such as "DE-1" / "NL | Amsterdam". Null when the name says
/// nothing (custom configs, "Server 3"...): the UI then shows a neutral card, never a guess.
String? countryFromName(String name) {
  // 1) flag emoji: two regional indicator letters
  final runes = name.runes.toList();
  for (var i = 0; i + 1 < runes.length; i++) {
    final a = runes[i], b = runes[i + 1];
    if (a >= _ri && a < _ri + 26 && b >= _ri && b < _ri + 26) {
      final code = String.fromCharCodes([0x41 + a - _ri, 0x41 + b - _ri]);
      final ok = flagCode(code);
      if (ok != null) return ok;
    }
  }
  // 2) names (English words / Persian substrings)
  final lower = name.toLowerCase();
  for (final e in _english) {
    if (RegExp('(^|[^a-z])${e.$1}([^a-z]|\$)').hasMatch(lower)) return e.$2;
  }
  for (final e in _persian) {
    if (name.contains(e.$1)) return e.$2;
  }
  // 3) upper-case ISO code as its own token: "DE-1", "NL | x", "x - FI"
  for (final m in RegExp(r'(?<![A-Za-z])([A-Z]{2})(?![A-Za-z])').allMatches(name)) {
    final code = m.group(1)!;
    final mapped = code == 'UK' ? 'GB' : code;
    if (_codeTokens.contains(mapped)) return flagCode(mapped);
  }
  return null;
}

/// Codes accepted as a bare token: the places VPN servers are commonly in. (Not every ISO code:
/// "IN", "IS", "NO", "AT", "BE"... would also be ordinary words, so they must be upper case AND
/// separate AND in this list.)
const _codeTokens = <String>{
  'DE',
  'NL',
  'FI',
  'FR',
  'GB',
  'SE',
  'NO',
  'DK',
  'PL',
  'CZ',
  'AT',
  'CH',
  'IT',
  'ES',
  'PT',
  'IE',
  'BE',
  'LU',
  'RO',
  'BG',
  'HU',
  'GR',
  'TR',
  'AE',
  'US',
  'CA',
  'JP',
  'SG',
  'HK',
  'KR',
  'IN',
  'AU',
  'BR',
  'RU',
  'UA',
  'IR',
  'IL',
  'EE',
  'LV',
  'LT',
  'RS',
  'MD',
  'CY',
  'IS',
  'GE',
  'AM',
  'KZ',
  'TW',
  'VN',
  'TH',
  'ID',
  'MY',
  'MX',
  'AR',
  'CL',
  'ZA',
  'EG',
  'SA',
  'QA',
  'KW',
  'BH',
  'IQ',
  'PK',
  'AZ',
  'AL',
  'HR',
  'SK',
  'SI',
  'BY',
  'NZ',
};

// Order matters: longer names first ("south korea" before "korea").
const _english = <(String, String)>[
  ('united kingdom', 'GB'), ('great britain', 'GB'), ('england', 'GB'), ('britain', 'GB'),
  ('united states', 'US'), ('america', 'US'), ('usa', 'US'),
  ('united arab emirates', 'AE'), ('emirates', 'AE'), ('uae', 'AE'),
  ('south korea', 'KR'), ('korea', 'KR'), ('south africa', 'ZA'), ('new zealand', 'NZ'),
  ('hong kong', 'HK'), ('saudi arabia', 'SA'), ('czech republic', 'CZ'), ('czechia', 'CZ'),
  ('germany', 'DE'), ('netherlands', 'NL'), ('holland', 'NL'), ('finland', 'FI'), ('france', 'FR'),
  ('sweden', 'SE'), ('norway', 'NO'), ('denmark', 'DK'), ('poland', 'PL'), ('austria', 'AT'),
  ('switzerland', 'CH'), ('italy', 'IT'), ('spain', 'ES'), ('portugal', 'PT'), ('ireland', 'IE'),
  ('belgium', 'BE'), ('luxembourg', 'LU'), ('romania', 'RO'), ('bulgaria', 'BG'), ('hungary', 'HU'),
  ('greece', 'GR'), ('turkey', 'TR'), ('turkiye', 'TR'), ('türkiye', 'TR'), ('canada', 'CA'),
  ('japan', 'JP'), ('singapore', 'SG'), ('india', 'IN'), ('australia', 'AU'), ('brazil', 'BR'),
  ('russia', 'RU'), ('ukraine', 'UA'), ('iran', 'IR'), ('israel', 'IL'), ('estonia', 'EE'),
  ('latvia', 'LV'), ('lithuania', 'LT'), ('serbia', 'RS'), ('moldova', 'MD'), ('cyprus', 'CY'),
  ('iceland', 'IS'), ('georgia', 'GE'), ('armenia', 'AM'), ('kazakhstan', 'KZ'), ('taiwan', 'TW'),
  ('vietnam', 'VN'), ('thailand', 'TH'), ('indonesia', 'ID'), ('malaysia', 'MY'), ('mexico', 'MX'),
  ('argentina', 'AR'), ('chile', 'CL'), ('egypt', 'EG'), ('qatar', 'QA'), ('kuwait', 'KW'),
  ('bahrain', 'BH'), ('iraq', 'IQ'), ('pakistan', 'PK'), ('azerbaijan', 'AZ'), ('albania', 'AL'),
  ('croatia', 'HR'), ('slovakia', 'SK'), ('slovenia', 'SI'), ('belarus', 'BY'),
  // cities VPN servers are named after
  ('frankfurt', 'DE'), ('falkenstein', 'DE'), ('nuremberg', 'DE'), ('berlin', 'DE'), ('amsterdam', 'NL'),
  ('london', 'GB'), ('paris', 'FR'), ('helsinki', 'FI'), ('stockholm', 'SE'), ('warsaw', 'PL'),
  ('zurich', 'CH'), ('istanbul', 'TR'), ('dubai', 'AE'), ('tokyo', 'JP'), ('ashburn', 'US'),
  ('new york', 'US'), ('los angeles', 'US'), ('dallas', 'US'), ('miami', 'US'), ('toronto', 'CA'),
  ('mumbai', 'IN'), ('sydney', 'AU'), ('moscow', 'RU'), ('tehran', 'IR'), ('milan', 'IT'),
  ('madrid', 'ES'), ('vienna', 'AT'), ('oslo', 'NO'), ('copenhagen', 'DK'), ('prague', 'CZ'),
];

const _persian = <(String, String)>[
  ('آلمان', 'DE'),
  ('هلند', 'NL'),
  ('فنلاند', 'FI'),
  ('فرانسه', 'FR'),
  ('انگلیس', 'GB'),
  ('بریتانیا', 'GB'),
  ('سوئد', 'SE'),
  ('نروژ', 'NO'),
  ('دانمارک', 'DK'),
  ('لهستان', 'PL'),
  ('اتریش', 'AT'),
  ('سوئیس', 'CH'),
  ('ایتالیا', 'IT'),
  ('اسپانیا', 'ES'),
  ('پرتغال', 'PT'),
  ('ایرلند', 'IE'),
  ('بلژیک', 'BE'),
  ('رومانی', 'RO'),
  ('بلغارستان', 'BG'),
  ('مجارستان', 'HU'),
  ('یونان', 'GR'),
  ('ترکیه', 'TR'),
  ('امارات', 'AE'),
  ('آمریکا', 'US'),
  ('کانادا', 'CA'),
  ('ژاپن', 'JP'),
  ('سنگاپور', 'SG'),
  ('هنگ کنگ', 'HK'),
  ('کره', 'KR'),
  ('هند', 'IN'),
  ('استرالیا', 'AU'),
  ('برزیل', 'BR'),
  ('روسیه', 'RU'),
  ('اوکراین', 'UA'),
  ('ایران', 'IR'),
  ('اسرائیل', 'IL'),
  ('استونی', 'EE'),
  ('لتونی', 'LV'),
  ('لیتوانی', 'LT'),
  ('صربستان', 'RS'),
  ('قبرس', 'CY'),
  ('ایسلند', 'IS'),
  ('گرجستان', 'GE'),
  ('ارمنستان', 'AM'),
  ('قزاقستان', 'KZ'),
  ('تایوان', 'TW'),
  ('ویتنام', 'VN'),
  ('تایلند', 'TH'),
  ('اندونزی', 'ID'),
  ('مالزی', 'MY'),
  ('عراق', 'IQ'),
  ('قطر', 'QA'),
  ('کویت', 'KW'),
  ('جمهوری چک', 'CZ'),
];
