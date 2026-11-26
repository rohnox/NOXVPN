// Fails (exit 1) when translations are inconsistent:
//   * a key in app_en.arb (the template) is missing from a TRANSLATED language (fa)
//   * a translated file has a key that the template does not have
//   * a template key is never used in lib/
// Languages listed in [pending] may be empty: they fall back to English and are
// shown as "translation pending" in the language picker.
//
//   dart run tool/check_l10n.dart
import 'dart:convert';
import 'dart:io';

const translated = ['fa', 'ar', 'tr', 'de', 'ru', 'fr', 'zh'];
const pending = <String>[];

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> m) => m.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  final problems = <String>[];
  final template = _keys(_arb('en'));

  for (final lang in translated) {
    final keys = _keys(_arb(lang));
    for (final k in template.difference(keys)) {
      problems.add('[$lang] missing "$k"');
    }
    for (final k in keys.difference(template)) {
      problems.add('[$lang] unknown key "$k" (not in app_en.arb)');
    }
  }
  for (final lang in pending) {
    final keys = _keys(_arb(lang));
    for (final k in keys.difference(template)) {
      problems.add('[$lang] unknown key "$k" (not in app_en.arb)');
    }
  }

  final source = StringBuffer();
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
    final p = f.path.replaceAll(r'\', '/');
    if (p.endsWith('.dart') && !p.contains('/l10n/gen/')) source.write(f.readAsStringSync());
  }
  final code = source.toString();
  for (final k in template) {
    if (!RegExp('\\b$k\\b').hasMatch(code)) problems.add('unused key "$k" (remove it from the ARB files)');
  }

  if (problems.isEmpty) {
    stdout.writeln(
      'l10n ok: ${template.length} keys, translated: ${translated.join(', ')}, pending: ${pending.join(', ')}',
    );
  } else {
    stderr.writeln('l10n problems:\n  ${problems.join('\n  ')}');
    exit(1);
  }
}
