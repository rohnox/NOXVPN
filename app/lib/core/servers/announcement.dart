import 'dart:convert';

/// Stable identity of an announcement (text + link), FNV-1a over the UTF-8 bytes, 64 bit. The banner
/// cannot be dismissed; the hash only tells a changed announcement from the same one.
String announcementHash(String text, String? url) {
  var h = 0xcbf29ce484222325;
  for (final b in utf8.encode('$text\u0000${url ?? ''}')) {
    h ^= b;
    h = (h * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
  }
  return h.toUnsigned(64).toRadixString(16).padLeft(16, '0');
}

/// True when the first letter that has a direction is Hebrew / Arabic / Persian script.
bool isRtlText(String text) {
  for (final r in text.runes) {
    if (r >= 0x0590 && r <= 0x08FF || r >= 0xFB1D && r <= 0xFDFF || r >= 0xFE70 && r <= 0xFEFF) return true;
    final latin =
        r >= 0x41 && r <= 0x5A || r >= 0x61 && r <= 0x7A || r >= 0xC0 && r <= 0x24F || r >= 0x370 && r <= 0x58F;
    if (latin || r >= 0x3040 && r <= 0x9FFF) return false;
  }
  return false;
}
