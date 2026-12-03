import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/flags/country.dart';
import '../../core/format/formatters.dart';
import '../../core/servers/openvpn_core.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/home_settings.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/widgets.dart';
import '../flags/dot_flag.dart';
import '../servers/server_badges.dart';
import 'details_screen.dart';

/// The country whose flag the box shows: as soon as the REAL exit country is known (from the exit-IP
/// check; in Auto mode too), otherwise what the server's name announces; else none.
String? configBoxCountry({required String? serverName, required bool checked, required String? exitCountry}) {
  final exit = flagCode(exitCountry);
  if (checked && exit != null) return exit;
  return serverName == null ? null : countryFromName(serverName);
}

/// hh:mm:ss for a connection that lasted [d] (tabular digits are applied by the caller).
String formatDuration(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours;
  return '${two(h)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}

/// Home's config box: the selected server, or the connected one while connected, on the flag of its
/// country (the same [FlagCard] the Servers cards use). Rows: name and the green "Connected" word
/// (the only status text on Home); core badge and ping; exit IP (tap to copy); live connection
/// time; a thin divider; live upload / download speed with the session totals.
/// Not connected: IP and time show "-", speeds 0.
class ConfigBox extends ConsumerWidget {
  const ConfigBox({super.key, this.height});

  /// The height the Home sizing function gave the box (about 150 - 190 dp); null = as tall as its content.
  final double? height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final s = ref.watch(serversProvider);
    final status = ref.watch(tunnelProvider);
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final showIp = ref.watch(showExitIpProvider);
    final row = s.selected ?? s.liveAuto;
    final connected = status.state == TunnelState.connected;
    final checked = connected && status.verified;
    // the flag follows the exit country the moment it is known (also in Auto), not only after the health check
    final country = configBoxCountry(serverName: row?.name, checked: connected, exitCountry: status.countryAfter);
    final groupName = switch (s.group) {
      AllGroup() => l.serversAllGroup,
      ManualGroup() => l.serversManualGroup,
      ProfilesGroup() => l.serversFilesGroup,
      SubscriptionGroup() => s.activeSubscription?.name ?? l.serversManualGroup,
    };

    final ms = row?.lastDelayMs ?? row?.lastTcpMs;
    final (String msText, Color msColor) = switch (ms) {
      null => (l.serversNotTested, t.tx2),
      < 0 => (l.serversNoAnswer, ThemeTokens.err),
      final v => (
        l.serversMs(localizeDigits('$v', lang, digits)),
        v < 300
            ? ThemeTokens.ok
            : v < 800
            ? ThemeTokens.warn
            : ThemeTokens.err,
      ),
    };

    final name = row?.name ?? l.homeAutoServer(groupName);
    final ip = checked ? status.ipAfter : null;
    const dash = '—';
    String rate(int v) => l.cfgPerSecond(formatBytes(v, lang: lang, digits: digits));
    final live = checked && status.trafficAvailable;

    // Compact layout (Home prompt): text inside the box scales at most 1.3 x; the box has the height the
    // sizing function gave it (about 150 - 190 dp) and never overflows - if the content is still taller it is
    // scaled down a little instead of being cut.
    final mq = MediaQuery.of(context);
    final tight = height != null && height! < 165;
    final padH = tight ? 12.0 : 14.0;
    final rowGap = tight ? 5.0 : 8.0;

    Widget statusAndBadges() => Row(
      children: [
        if (connected)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: ThemeTokens.ok.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: ThemeTokens.ok.withValues(alpha: .42)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ThemeTokens.ok,
                    boxShadow: [BoxShadow(color: ThemeTokens.ok.withValues(alpha: .7), blurRadius: 8)],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  l.homeConnectedWord,
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(color: ThemeTokens.ok, fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ],
            ),
          )
        else if (status.state == TunnelState.connecting)
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ThemeTokens.aqua,
              boxShadow: [BoxShadow(color: ThemeTokens.aqua.withValues(alpha: .65), blurRadius: 8)],
            ),
          ),
        // the core badge and the ping, at the end of the row; they shrink a little before they can overflow
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppBadge(
                    row == null ? l.serversAuto : coreLabelFor(row, openvpnCore: ref.watch(openVpnCoreVisibleProvider)),
                  ),
                  if (row != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: t.base.withValues(alpha: flagPillAlpha),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: t.line2),
                      ),
                      child: Text(
                        msText,
                        maxLines: 1,
                        style: TextStyle(
                          color: msColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          fontFeatures: tabular,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );

    Widget panel() => DecoratedBox(
      // Frosted dark glass telemetry panel matching NOX web dashboard tiles
      decoration: BoxDecoration(
        color: Color.alphaBlend(t.card, t.base).withValues(alpha: .90),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: connected ? ThemeTokens.ok.withValues(alpha: .38) : t.line),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: tight ? 6 : 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // exit IP | connection time
            Row(
              children: [
                if (showIp)
                  Expanded(
                    child: _InfoCell(
                      label: l.cfgExitIp,
                      value: ip ?? dash,
                      ltr: true,
                      onTap: ip == null
                          ? null
                          : () {
                              unawaited(Clipboard.setData(ClipboardData(text: ip)));
                              ScaffoldMessenger.maybeOf(context)
                                ?..hideCurrentSnackBar()
                                ..showSnackBar(SnackBar(content: Text(l.cfgCopied)));
                            },
                      trailing: ip == null ? null : Icon(Icons.copy_rounded, size: 13, color: t.tx2),
                    ),
                  ),
                Expanded(
                  child: _InfoCell(
                    label: l.detailsDuration,
                    value: null,
                    valueWidget: LiveDuration(
                      since: connected ? status.connectedAt : null,
                      now: ref.watch(clockProvider),
                      format: (d) => localizeDigits(formatDuration(d), lang, digits),
                      placeholder: dash,
                    ),
                  ),
                ),
              ],
            ),
            Divider(height: tight ? 10 : 12, thickness: 1, color: t.line),
            // download | upload: the live speed and the session total
            Row(
              children: [
                Expanded(
                  child: _Speed(
                    icon: Icons.arrow_downward_rounded,
                    tint: ThemeTokens.aqua,
                    label: l.cfgDownSpeed,
                    rate: live ? rate(status.downlink) : (checked ? dash : rate(0)),
                    total: live ? l.cfgTotalOf(formatBytes(status.downlinkTotal, lang: lang, digits: digits)) : null,
                  ),
                ),
                Container(width: 1, height: 28, color: t.line),
                Expanded(
                  child: _Speed(
                    icon: Icons.arrow_upward_rounded,
                    tint: t.a3,
                    label: l.cfgUpSpeed,
                    rate: live ? rate(status.uplink) : (checked ? dash : rate(0)),
                    total: live ? l.cfgTotalOf(formatBytes(status.uplinkTotal, lang: lang, digits: digits)) : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    Widget content(double width) => SizedBox(
      width: width,
      child: Padding(
        padding: EdgeInsets.all(padH),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // row 1: green status with its dot at the start; core badge and ping at the end. Not connected:
            // no status word, the badge and ping alone.
            statusAndBadges(),
            SizedBox(height: tight ? 4 : 6),
            // row 2: server name + subtle chevron indicating details screen
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16.5),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 18, color: t.tx2.withValues(alpha: .75)),
              ],
            ),
            SizedBox(height: rowGap),
            panel(),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      label: [if (connected) l.homeConnectedWord, name].join(', '),
      excludeSemantics: true,
      child: MediaQuery(
        data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.3)),
        child: FlagCard(
          country: country,
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DetailsScreen())),
          child: height == null
              ? LayoutBuilder(builder: (context, c) => content(c.maxWidth))
              : LayoutBuilder(
                  builder: (context, c) => SizedBox(
                    height: height,
                    child: FittedBox(fit: BoxFit.scaleDown, child: content(c.maxWidth)),
                  ),
                ),
        ),
      ),
    );
  }
}

/// A label over a value (tap-able when [onTap] is set), one of the cells of the stats panel.
class _InfoCell extends StatelessWidget {
  const _InfoCell({
    required this.label,
    required this.value,
    this.valueWidget,
    this.ltr = false,
    this.onTap,
    this.trailing,
  });

  final String label;
  final String? value;
  final Widget? valueWidget;
  final bool ltr;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 15,
      height: 1.15,
      color: t.tx,
      fontFeatures: tabular,
    );
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11, height: 1.2),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: valueWidget != null
                    ? DefaultTextStyle.merge(style: style, child: valueWidget!)
                    : Text(
                        value ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: ltr ? TextDirection.ltr : null,
                        style: style,
                      ),
              ),
              if (trailing != null) ...[const SizedBox(width: 5), trailing!],
            ],
          ),
        ],
      ),
    );
    return onTap == null ? content : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: content);
  }
}

class _Speed extends StatelessWidget {
  const _Speed({required this.icon, required this.tint, required this.label, required this.rate, required this.total});

  final IconData icon;
  final Color tint;
  final String label, rate;
  final String? total;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(color: tint.withValues(alpha: .14), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 14, color: tint),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // a value never gets an ellipsis: it shrinks to fit its cell
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    rate,
                    maxLines: 1,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      height: 1.15,
                      color: t.tx,
                      fontFeatures: tabular,
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    total ?? label,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(fontSize: 11, height: 1.2, fontFeatures: tabular),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Elapsed time since [since], redrawn once a second right after each second boundary (a timer, not
/// a per-frame ticker, so an idle Home costs one tiny rebuild per second and nothing in between). It
/// stops while the screen is covered or the tab is hidden (TickerMode) and does not run without a
/// start time.
class LiveDuration extends StatefulWidget {
  const LiveDuration({super.key, required this.since, required this.format, required this.placeholder, this.now});

  final DateTime? since;
  final String Function(Duration) format;
  final String placeholder;

  /// Test hook: the clock.
  final DateTime Function()? now;

  @override
  State<LiveDuration> createState() => _LiveDurationState();
}

class _LiveDurationState extends State<LiveDuration> {
  Timer? _timer;
  bool _visible = true;

  DateTime _now() => (widget.now ?? DateTime.now)();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final on = TickerMode.valuesOf(context).enabled;
    if (on != _visible) {
      _visible = on;
      _sync();
    }
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(LiveDuration old) {
    super.didUpdateWidget(old);
    if (old.since != widget.since) _sync();
  }

  void _sync() {
    _timer?.cancel();
    _timer = null;
    if (widget.since != null && _visible) _schedule();
  }

  void _schedule() {
    final since = widget.since;
    if (since == null) return;
    final into = _now().difference(since).inMilliseconds % 1000;
    _timer = Timer(Duration(milliseconds: 1000 - into + 5), () {
      if (!mounted) return;
      setState(() {});
      _schedule();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final since = widget.since;
    final d = since == null ? null : _now().difference(since);
    return Text(d == null || d.isNegative ? widget.placeholder : widget.format(d), textDirection: TextDirection.ltr);
  }
}
