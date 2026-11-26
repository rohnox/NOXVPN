import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/servers/server_repository.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/servers/usage_view.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import '../config/texts.dart';
import '../subscriptions/subscriptions_screen.dart';

/// The subscription whose usage Home shows: the first of the group with real numbers.
SubscriptionRow? quotaSubscription(ServersState s) => s.groupSubscriptions
    .where((sub) => sub.usage.total != null || sub.usage.expire != null || sub.usage.unlimitedTime)
    .firstOrNull;

/// The usage pill, directly under the announcement banner, at the PHYSICAL LEFT of the screen in
/// every language (RTL included): a compact glass pill (37 dp, fully rounded) with a 1 px aqua
/// outline, the subscription refresh button inside it on the wall side (the left screen edge),
/// then remaining days and remaining data separated by a thin vertical line. Zero height when
/// there is no subscription.
class UsageRow extends ConsumerStatefulWidget {
  const UsageRow({super.key});

  @override
  ConsumerState<UsageRow> createState() => _UsageRowState();
}

class _UsageRowState extends ConsumerState<UsageRow> with SingleTickerProviderStateMixin {
  static const pillHeight = 37.0;

  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  Timer? _tickTimer;
  bool _tick = false;

  @override
  void initState() {
    super.initState();
    if (ref.read(serversProvider).updating) unawaited(_spin.repeat());
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _spin.dispose();
    super.dispose();
  }

  void _onUpdating(bool? was, bool now) {
    if (now) {
      _tickTimer?.cancel();
      setState(() => _tick = false);
      unawaited(_spin.repeat());
      return;
    }
    _spin
      ..stop()
      ..value = 0;
    final failed = (activeSubscription(ref.read(serversProvider))?.lastError) != null;
    if (was == true && !failed) {
      setState(() => _tick = true);
      _tickTimer?.cancel();
      _tickTimer = Timer(const Duration(milliseconds: 1600), () {
        if (mounted) setState(() => _tick = false);
      });
    }
  }

  /// The subscription the row belongs to: the one with usage numbers, else the first of the group.
  static SubscriptionRow? activeSubscription(ServersState s) =>
      quotaSubscription(s) ?? s.groupSubscriptions.firstOrNull;

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(serversProvider.select((s) => s.updating), _onUpdating);
    final s = ref.watch(serversProvider);
    final sub = activeSubscription(s);
    if (sub == null) return const SizedBox.shrink();
    final l = context.l10n;
    final view = UsageView.of(sub, DateTime.now());
    final failed = sub.lastError != null;

    final (IconData icon, String tip, Color? color) = s.updating
        ? (Icons.sync_rounded, l.serversUpdating, null)
        : _tick
        ? (Icons.check_rounded, l.usageRefreshed, ThemeTokens.ok)
        : failed
        ? (Icons.sync_problem_rounded, l.usageRefreshFailed(fetchErrorText(l, sub.lastError!, null)), ThemeTokens.warn)
        : (Icons.sync_rounded, l.homeRefreshSub, null);

    final outline = switch (view.worst) {
      _ when view.isEmpty => ThemeTokens.aqua,
      UsageLevel.normal => ThemeTokens.aqua,
      UsageLevel.low => ThemeTokens.warn,
      UsageLevel.finished => ThemeTokens.err,
    };

    // physical left in every language: the row lays out left-to-right whatever the app language
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: _Pill(
            outline: outline,
            refresh: _RefreshButton(
              icon: icon,
              tooltip: tip,
              color: color,
              spin: s.updating ? _spin : null,
              onTap: s.updating ? null : () => unawaited(ref.read(serversProvider.notifier).refreshGroup()),
            ),
            usage: view.isEmpty ? null : _UsageText(sub: sub, view: view),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.outline, required this.refresh, required this.usage});

  final Color outline;
  final Widget refresh;
  final Widget? usage;

  @override
  Widget build(BuildContext context) => Container(
    height: _UsageRowState.pillHeight,
    padding: const EdgeInsets.only(left: 4, right: 14),
    decoration: BoxDecoration(
      color: ThemeTokens.pillFill,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: outline.withValues(alpha: .85)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        refresh,
        if (usage != null) ...[const SizedBox(width: 10), Flexible(child: usage!)],
        if (usage == null) const SizedBox(width: 10),
      ],
    ),
  );
}

/// A 29 dp round refresh button; the touch target is the full 37 dp pill height.
class _RefreshButton extends StatelessWidget {
  const _RefreshButton({required this.icon, required this.tooltip, required this.color, this.spin, this.onTap});

  final IconData icon;
  final String tooltip;
  final Color? color;
  final Animation<double>? spin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final glyph = Icon(icon, color: color ?? t.tx2, size: 18);
    return Semantics(
      button: true,
      label: tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 37,
            height: 37,
            child: Center(
              child: Container(
                width: 29,
                height: 29,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ThemeTokens.pillButtonFill,
                  border: Border.all(color: color == ThemeTokens.warn ? ThemeTokens.warn : t.line2),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: KeyedSubtree(
                    key: ValueKey(icon),
                    child: Center(
                      child: spin == null ? glyph : RotationTransition(turns: spin!, child: glyph),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color _levelColor(BuildContext context, UsageLevel level, {required Color normal}) => switch (level) {
  UsageLevel.normal => normal,
  UsageLevel.low => ThemeTokens.warn,
  UsageLevel.finished => ThemeTokens.err,
};

/// "45 GB | 24 d": remaining data in aqua, remaining days in the primary text colour, one thin
/// divider between them. The panel's own numbers only; unlimited is the ∞ sign (one ∞ when both are).
class _UsageText extends ConsumerWidget {
  const _UsageText({required this.sub, required this.view});

  final SubscriptionRow sub;
  final UsageView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);

    final parts = <Widget>[];
    Widget number(String text, Color color) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, height: 1.1, color: color, fontFeatures: tabular),
    );

    if (view.fullyUnlimited) {
      parts.add(number('∞', ThemeTokens.aqua));
    } else {
      final g = view.data, d = view.days;
      if (g != null) {
        parts.add(
          number(
            g.unlimited ? '∞' : formatBytesCompact(g.value!, lang: lang, digits: digits),
            _levelColor(context, g.level, normal: ThemeTokens.aqua),
          ),
        );
      }
      if (d != null) {
        parts.add(
          number(
            d.unlimited ? '∞' : l.usageDaysUnit(localizeDigits('${d.value}', lang, digits)),
            _levelColor(context, d.level, normal: t.tx),
          ),
        );
      }
    }

    final summary = [
      for (final s in [view.days, view.data])
        if (s != null) s.unlimited ? l.usageUnlimited : '${s.value}',
    ].join(', ');

    return Semantics(
      button: true,
      label: '${sub.name}: $summary',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => SubscriptionDetailScreen(subscriptionId: sub.id))),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < parts.length; i++) ...[
              if (i > 0)
                Container(width: 1, height: 18, margin: const EdgeInsets.symmetric(horizontal: 10), color: t.line2),
              Flexible(child: parts[i]),
            ],
          ],
        ),
      ),
    );
  }
}
