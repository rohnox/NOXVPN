import 'share_link.dart';
import 'subscription.dart';

/// What a piece of text (pasted, scanned, opened from another app, read from a file) contains.
sealed class ImportPlan {
  const ImportPlan();
}

class SubscriptionPlan extends ImportPlan {
  const SubscriptionPlan(this.url);

  final String url;
}

class LinksPlan extends ImportPlan {
  const LinksPlan(this.specs, this.errors);

  final List<ServerSpec> specs;

  /// One entry per link that could not be used (code + detail of [ShareLinkException]).
  final List<ShareLinkException> errors;
}

/// Classifies [text]. Null when it is empty.
ImportPlan? planImport(String text) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final lines = t.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  if (lines.length == 1 && RegExp(r'^https?://', caseSensitive: false).hasMatch(lines.single)) {
    return SubscriptionPlan(lines.single);
  }
  // one or more share links, a base64 block, or sing-box JSON
  final decoded = decodeSubscription(t);
  final errors = [for (final s in decoded.skipped) ShareLinkException(s.code, s.scheme)];
  if (decoded.servers.isEmpty && errors.isEmpty) {
    // a single unknown thing: report why
    try {
      parseShareLink(lines.first);
    } on ShareLinkException catch (e) {
      return LinksPlan(const [], [e]);
    }
  }
  return LinksPlan(decoded.servers, errors);
}
