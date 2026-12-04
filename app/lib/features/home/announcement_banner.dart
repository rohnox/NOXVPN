import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/servers/announcement.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/widgets.dart';

final _urlRe = RegExp(r'https?://[^\s<>"]+');

/// The subscription's announcement (`announce` / `announce-url` headers) at the very top of Home:
/// a glass card, a small icon, two lines, tap to expand and a link button (asks before opening).
/// It has NO dismiss button: the user cannot remove it. The text direction follows the text itself,
/// not the app language.
class AnnouncementBanner extends ConsumerStatefulWidget {
  const AnnouncementBanner({super.key, required this.text, this.url});

  final String text;
  final String? url;

  @override
  ConsumerState<AnnouncementBanner> createState() => _AnnouncementBannerState();
}

class _AnnouncementBannerState extends ConsumerState<AnnouncementBanner> {
  bool _open = false;

  Future<void> _openLink(String url) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.announceOpenTitle),
        content: Directionality(
          textDirection: TextDirection.ltr,
          child: SelectableText(url, style: const TextStyle(fontSize: 13)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.commonCancel)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.announceOpen)),
        ],
      ),
    );
    if (ok == true) await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final text = widget.text;
    final url = widget.url ?? _urlRe.firstMatch(text)?.group(0);
    final rtl = isRtlText(text);
    final long = text.length > 64 || text.contains('\n');

    final iconStyle = IconButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: EdgeInsets.zero,
      foregroundColor: t.tx2,
    );

    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Semantics(
        container: true,
        label: l.subsAnnounce,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: t.card,
            border: Border.all(color: t.line2.withValues(alpha: .72)),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: long ? () => setState(() => _open = !_open) : null,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 8, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: t.hi.withValues(alpha: .85),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: t.line2.withValues(alpha: .6)),
                      ),
                      child: Icon(Icons.campaign_rounded, size: 18, color: t.tx),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l.subsAnnounce.toUpperCase(),
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: t.tx),
                          ),
                          const SizedBox(height: 3),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 180),
                            alignment: AlignmentDirectional.topStart,
                            child: Text(
                              // links stay whole inside right-to-left text (LRI … PDI)
                              text.replaceAllMapped(_urlRe, (m) => '\u2066${m[0]}\u2069'),
                              maxLines: _open ? null : 2,
                              overflow: _open ? TextOverflow.visible : TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, height: 1.42),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (long)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Icon(
                          _open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                          size: 18,
                          color: t.tx2,
                        ),
                      ),
                    if (url != null)
                      IconButton(
                        style: iconStyle,
                        tooltip: l.announceOpenLink,
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        onPressed: () => _openLink(url),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
