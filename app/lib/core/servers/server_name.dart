/// A readable server name for cards: panels decorate names with flags, shields, rockets and
/// separators. The flag is shown as a real flag anyway, so the name keeps only its words.
///
/// "🇩🇪 | Germany-1 🔰" -> "Germany-1";  "🚀 NOX · Fast 02" -> "NOX · Fast 02". When nothing is left
/// the original is returned (a name is never lost).
String cleanServerName(String name) {
  var s = name;
  // regional indicators (flag emoji), variation selectors, joiners, keycaps
  s = s.replaceAll(RegExp(r'[\u{1F1E6}-\u{1F1FF}\u{FE0F}\u{200D}\u{20E3}]', unicode: true), ' ');
  // pictographs: emoticons, symbols, transport, supplemental symbols, dingbats, misc symbols
  s = s.replaceAll(
    RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{1F000}-\u{1F2FF}]', unicode: true),
    ' ',
  );
  // directional marks and zero-width characters
  s = s.replaceAll(RegExp(r'[\u200B-\u200F\u202A-\u202E\u2066-\u2069]', unicode: true), '');
  s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
  // separators left dangling at either end
  s = s.replaceAll(RegExp(r'^[\s|·•\-–—_:/\\]+'), '').replaceAll(RegExp(r'[\s|·•\-–—_:/\\]+$'), '');
  s = s.trim();
  return s.isEmpty ? name.trim() : s;
}
