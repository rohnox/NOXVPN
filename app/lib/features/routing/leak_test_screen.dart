import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routing/leak_test.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/widgets.dart';

final leakTesterProvider = Provider<LeakTester>((ref) => LeakTester(ip: ref.read(ipCheckerProvider)));

/// Real leak checks: public IP, DNS leak, IPv6 leak. "Unknown" is shown as unknown, never as ok.
class LeakTestScreen extends ConsumerStatefulWidget {
  const LeakTestScreen({super.key});

  @override
  ConsumerState<LeakTestScreen> createState() => _LeakTestScreenState();
}

class _LeakTestScreenState extends ConsumerState<LeakTestScreen> {
  LeakReport? _r;
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      final r = await ref.read(leakTesterProvider).run();
      if (mounted) setState(() => _r = r);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final connected = ref.watch(tunnelProvider).state == TunnelState.connected;
    final r = _r;
    return SubPage(
      title: l.leakTitle,
      children: [
        Text(connected ? l.leakIntroOn : l.leakIntroOff, style: Theme.of(context).textTheme.bodySmall),
        PrimaryButton(
          label: _busy ? l.leakRunning : l.leakRun,
          icon: Icons.policy_outlined,
          onPressed: _busy ? null : _run,
        ),
        if (r != null) ...[
          _Row(
            title: l.leakIp,
            verdict: r.ip == null ? LeakVerdict.unknown : LeakVerdict.none,
            badge: r.ip?.country,
            detail: r.ip == null ? l.leakUnknown : r.ip!.ip,
            ltr: r.ip != null,
          ),
          _Row(
            title: l.leakDns,
            verdict: r.dns,
            detail: r.dnsServers.isEmpty
                ? _verdictText(l, r.dns)
                : r.dnsServers
                      .map((s) => '${s.ip} · ${s.country ?? '?'}${s.isp == null ? '' : ' · ${s.isp}'}')
                      .join('\n'),
            ltr: r.dnsServers.isNotEmpty,
          ),
          _Row(
            title: l.leakIpv6,
            verdict: r.ipv6,
            detail: r.ipv6Address == null ? _verdictText(l, r.ipv6) : '${r.ipv6Address} · ${r.ipv6Country ?? '?'}',
            ltr: r.ipv6Address != null,
          ),
          Text(l.leakSources, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}

String _verdictText(AppLocalizations l, LeakVerdict v) => switch (v) {
  LeakVerdict.ok => l.leakOk,
  LeakVerdict.leak => l.leakFound,
  LeakVerdict.none => l.leakNoIpv6,
  LeakVerdict.unknown => l.leakUnknown,
};

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.verdict, required this.detail, this.ltr = false, this.badge});

  final String title;
  final LeakVerdict verdict;
  final String detail;
  final bool ltr;

  /// Replaces the verdict text in the badge (the IP row shows the country there).
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (icon, color, tone) = switch (verdict) {
      LeakVerdict.ok => (Icons.check_circle_rounded, ThemeTokens.ok, BadgeTone.ok),
      LeakVerdict.none when badge != null => (Icons.public_rounded, context.tokens.tx, BadgeTone.accent),
      LeakVerdict.none => (Icons.remove_circle_outline_rounded, context.tokens.tx2, BadgeTone.off),
      LeakVerdict.leak => (Icons.error_rounded, ThemeTokens.err, BadgeTone.warn),
      LeakVerdict.unknown => (Icons.help_outline_rounded, ThemeTokens.warn, BadgeTone.off),
    };
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    AppBadge(badge ?? _verdictText(l, verdict), tone: tone),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  textDirection: ltr ? TextDirection.ltr : null,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
