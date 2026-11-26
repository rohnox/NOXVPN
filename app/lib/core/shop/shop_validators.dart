/// Checks done in the app before anything is sent (the server still has the last word).
///
/// An email here is: one `@`, something before it, a dotted domain after it, no spaces, at most 254 characters. It is
/// deliberately simple: it only catches typos, the server decides whether the address really exists.
final _email = RegExp(r'^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$');

bool isValidEmail(String value) {
  final v = value.trim();
  return v.length <= 254 && _email.hasMatch(v);
}
