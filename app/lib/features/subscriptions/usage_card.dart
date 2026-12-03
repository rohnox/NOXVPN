import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/brand/brand_config.g.dart';
import '../../core/format/formatters.dart';
import '../../core/servers/server_repository.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';

/// Remaining days, or null when unknown / unlimited.
int? daysLeft(SubscriptionRow s, DateTime now) {
  final e = s.usage.expire;
  if (e == null || s.usage.unlimitedTime) return null;
  // remaining days = ceil((expire - now) / 86400 s); -1 = already over
  final secs = e.toLocal().difference(now).inSeconds;
  return secs <= 0 ? -1 : (secs / 86400).ceil();
}

/// "Almost used up": 3 days or less, or under 10% of the data left (real panel values only).
bool runningOut(SubscriptionRow s, DateTime now) {
  final days = daysLeft(s, now);
  final used = s.usage.used, total = s.usage.total;
  final lowData = used != null && total != null && total > 0 && (total - used) / total < .1;
  return (days != null && days <= 3) || lowData;
}

/// The panel refused this device ("device limit reached"): a state of its own, not a plain update error. The servers
/// stay as they were; the box says what to do and links to support (the brand's link, else the panel's).
class DeviceLimitBox extends StatelessWidget {
  const DeviceLimitBox({super.key, required this.sub});

  final SubscriptionRow sub;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final support = BrandConfig.supportUrl.isNotEmpty ? BrandConfig.supportUrl : (sub.supportUrl ?? '');
    final uri = Uri.tryParse(support);
    final canOpen = uri != null && (uri.scheme == 'https' || uri.scheme == 'http') && uri.host.isNotEmpty;
    return Container(
      key: const Key('device-limit-box'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: ThemeTokens.warn.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ThemeTokens.warn.withValues(alpha: .45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.devices_other_rounded, size: 18, color: ThemeTokens.warn),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l.deviceLimitTitle,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: t.tx),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(l.deviceLimitBody, style: const TextStyle(fontSize: 13, height: 1.5)),
          if (canOpen)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: t.tx),
                onPressed: () => launchUrl(uri, mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.support_agent_rounded, size: 16),
                label: Text(l.deviceLimitContact),
              ),
            ),
        ],
      ),
    );
  }
}

final _urlRe = RegExp(r'https?://[^\s<>"]+');

/// The panel's announcement (`announce` header), exactly as sent; a link in it can be opened.
class AnnouncementBox extends StatelessWidget {
  const AnnouncementBox({super.key, required this.text, this.title});

  final String text;

  /// Shown after "Announcement" (e.g. the subscription name when several are listed).
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final url = _urlRe.firstMatch(text)?.group(0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: t.a2.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.a2.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.campaign_rounded, size: 18, color: t.tx),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title == null ? l.subsAnnounce : '${l.subsAnnounce} · $title',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Links are isolated left-to-right (LRI … PDI) so they stay whole inside Persian text.
          SelectableText(
            text.replaceAllMapped(_urlRe, (m) => '\u2066${m[0]}\u2069'),
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
          if (url != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: t.tx),
                onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: Text(Uri.parse(url).host),
              ),
            ),
        ],
      ),
    );
  }
}

/// Subscription usage exactly as the panel reported it; "unknown" when it did not.
/// The panel's announcement, if any, is shown inside the same box.
class UsageCard extends ConsumerWidget {
  const UsageCard({super.key, required this.sub, this.onTap, this.showAnnounce = true, this.onRenew});

  final SubscriptionRow sub;
  final VoidCallback? onTap;
  final bool showAnnounce;

  /// Shown as a "Renew" button when the subscription was bought in our shop.
  final VoidCallback? onRenew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final cal = ref.watch(calendarProvider);
    final now = DateTime.now();
    String bytes(int b) => formatBytes(b, lang: lang, digits: digits);
    final used = sub.usage.used, total = sub.usage.total;
    final days = daysLeft(sub, now);
    final ratio = used != null && total != null && total > 0 ? (used / total).clamp(0.0, 1.0) : null;
    final low = runningOut(sub, now);

    final usedText = used == null
        ? l.detailsUnknown
        : (sub.usage.unlimitedData || total == null)
        ? '${bytes(used)} · ${l.subsUnlimited}'
        : l.subsUsedOf(bytes(used), bytes(total));
    final daysText = sub.usage.unlimitedTime
        ? l.subsNoExpiry
        : days == null
        ? l.detailsUnknown
        : days < 0
        ? l.subsExpired
        : l.subsDaysLeft(days);

    return AppCard(
      highlighted: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  sub.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (low) AppBadge(l.subsRunningOut.split(':').first, tone: BadgeTone.warn),
              if (onRenew != null) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 92,
                  child: PrimaryButton(small: true, label: l.storeRenew, onPressed: onRenew),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(localizeDigits(usedText, lang, digits), style: const TextStyle(fontFeatures: tabular)),
          if (ratio != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: Container(
                height: 8,
                color: t.line.withValues(alpha: .95),
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: ratio,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      gradient: low
                          ? const LinearGradient(colors: [ThemeTokens.warn, ThemeTokens.err])
                          : LinearGradient(
                              begin: AlignmentDirectional.centerStart,
                              end: AlignmentDirectional.centerEnd,
                              colors: [t.a3, t.a2],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(localizeDigits(daysText, lang, digits), style: Theme.of(context).textTheme.bodySmall),
              ),
              if (sub.usage.expire != null && !sub.usage.unlimitedTime)
                Text(
                  l.subsExpires(formatDate(sub.usage.expire!, lang: lang, calendar: cal, digits: digits)),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
          if (sub.deviceLimit) ...[
            const SizedBox(height: 10),
            DeviceLimitBox(sub: sub),
          ] else if (sub.lastError != null) ...[
            const SizedBox(height: 6),
            Text(l.subsUpdateFailed, style: const TextStyle(color: ThemeTokens.err, fontSize: 12)),
          ],
          if (showAnnounce && (sub.announce ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            AnnouncementBox(text: sub.announce!),
          ],
        ],
      ),
    );
  }
}
