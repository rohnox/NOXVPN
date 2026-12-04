import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import '../subscriptions/subscriptions_screen.dart';
import '../subscriptions/usage_card.dart' show daysLeft, runningOut;
import 'usage_row.dart' show quotaSubscription;

/// Refined NOX Subscription Data Card (24 dp radius) in Deep Blue Dark Glass:
/// Clean 96 dp remaining-share circular ring gauge paired with structured remaining volume,
/// total quota, subtle progress bar, remaining-days pill, and expiry date.
class DataRingCard extends ConsumerWidget {
  const DataRingCard({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final fa = lang == 'fa';
    final digits = ref.watch(digitsProvider);
    final cal = ref.watch(calendarProvider);
    final s = ref.watch(serversProvider);
    final sub = quotaSubscription(s) ?? s.groupSubscriptions.firstOrNull;
    if (sub == null) return const SizedBox.shrink();

    final now = DateTime.now();
    final used = sub.usage.used;
    final total = sub.usage.total;
    final unlimitedData = sub.usage.unlimitedData || total == null || total <= 0;
    final remainingBytes = (!unlimitedData && used != null) ? math.max(0, total - used) : null;
    final remainingRatio = (!unlimitedData && remainingBytes != null) ? (remainingBytes / total).clamp(0.0, 1.0) : 1.0;
    final remainingPct = (remainingRatio * 100).round();
    final days = daysLeft(sub, now);
    final low = runningOut(sub, now);

    final bigValue = unlimitedData
        ? '∞'
        : remainingBytes != null
        ? formatBytesCompact(remainingBytes, lang: lang, digits: digits)
        : l.detailsUnknown;
    final totalText = unlimitedData
        ? l.subsUnlimited
        : fa
        ? 'از ${formatBytesCompact(total, lang: lang, digits: digits)}'
        : 'of ${formatBytesCompact(total, lang: lang, digits: digits)}';
    final daysChipText = sub.usage.unlimitedTime
        ? l.subsNoExpiry
        : days == null
        ? null
        : days < 0
        ? l.subsExpired
        : l.subsDaysLeft(days);
    final expireText = (sub.usage.expire != null && !sub.usage.unlimitedTime)
        ? formatDate(sub.usage.expire!, lang: lang, calendar: cal, digits: digits)
        : null;

    final accentStart = low ? ThemeTokens.warn : t.btn1;
    final accentEnd = low ? ThemeTokens.err : ThemeTokens.aqua;
    final r = BorderRadius.circular(24);

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [Color.alphaBlend(t.hi.withValues(alpha: .22), t.card), t.card],
          ),
          border: Border.all(color: low ? ThemeTokens.warn.withValues(alpha: .48) : t.line2.withValues(alpha: .55)),
          boxShadow: const [BoxShadow(color: Color(0x47020614), blurRadius: 18, offset: Offset(0, 8))],
        ),
        child: InkWell(
          borderRadius: r,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => SubscriptionDetailScreen(subscriptionId: sub.id))),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Start: 96 dp remaining-share circular ring gauge
                SizedBox(
                  width: 96,
                  height: 96,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size.square(96),
                        painter: _RingGaugePainter(
                          fraction: remainingRatio,
                          trackColor: t.line.withValues(alpha: .95),
                          startColor: accentStart,
                          endColor: accentEnd,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                unlimitedData ? '∞' : '${localizeDigits('$remainingPct', lang, digits)}%',
                                style: const TextStyle(
                                  fontSize: 20,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: tabular,
                                ),
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                fa ? 'باقی‌مانده' : 'left',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  height: 1.15,
                                  color: ThemeTokens.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 15),
                // End: structured remaining data + progress bar + days chip & expiry date
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              fa ? 'حجم باقی‌مانده' : 'Data remaining',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: ThemeTokens.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: ThemeTokens.muted.withValues(alpha: .8),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              bigValue,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                height: 1.12,
                                fontFeatures: tabular,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              totalText,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: ThemeTokens.muted,
                                fontWeight: FontWeight.w500,
                                fontFeatures: tabular,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Slim horizontal progress track reinforcing the ring gauge
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: SizedBox(
                          height: 5,
                          child: LayoutBuilder(
                            builder: (context, c) => Stack(
                              fit: StackFit.expand,
                              children: [
                                ColoredBox(color: t.line.withValues(alpha: .9)),
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Container(
                                    width: c.maxWidth * remainingRatio,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(99),
                                      gradient: LinearGradient(colors: [accentStart, accentEnd]),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 8,
                        runSpacing: 5,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (daysChipText != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: low ? ThemeTokens.warn.withValues(alpha: .16) : t.hi.withValues(alpha: .85),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: low ? ThemeTokens.warn.withValues(alpha: .45) : t.line2.withValues(alpha: .72),
                                ),
                              ),
                              child: Text(
                                localizeDigits(daysChipText, lang, digits),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: low ? ThemeTokens.warn : t.tx,
                                  fontFeatures: tabular,
                                ),
                              ),
                            ),
                          if (expireText != null)
                            Text(
                              expireText,
                              style: const TextStyle(fontSize: 11.5, color: ThemeTokens.muted, fontFeatures: tabular),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingGaugePainter extends CustomPainter {
  const _RingGaugePainter({
    required this.fraction,
    required this.trackColor,
    required this.startColor,
    required this.endColor,
  });

  final double fraction;
  final Color trackColor;
  final Color startColor;
  final Color endColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = trackColor;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    final sweep = (fraction.clamp(0.0, 1.0)) * math.pi * 2;
    if (sweep <= 0.01) return;
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: [startColor, endColor, startColor],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, sweep, false, arcPaint);
  }

  @override
  bool shouldRepaint(_RingGaugePainter old) =>
      old.fraction != fraction ||
      old.trackColor != trackColor ||
      old.startColor != startColor ||
      old.endColor != endColor;
}
