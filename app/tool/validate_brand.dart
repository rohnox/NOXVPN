// Checks brand/ without changing anything. Fails with plain-language messages.
//   dart run tool/validate_brand.dart            checks
//   dart run tool/validate_brand.dart --strict   release check: "still a placeholder" warnings become errors
// (tool/apply_brand.dart runs the same checks before it generates anything.)
import 'dart:io';

import 'brand_validation.dart';

void main(List<String> args) {
  final r = validateBrand(Directory('${Directory.current.path}/../brand'), strict: args.contains('--strict'));
  exit(reportIssues(r.issues) ? 0 : 2);
}
