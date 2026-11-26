import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../core/format/formatters.dart';
import '../../core/settings/providers.dart';
import '../../core/stats/stats_controller.dart';
import '../../core/stats/stats_policy.dart';
import '../../core/theme/app_theme.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/widgets.dart';

/// Bottom tab "Stats": real traffic counted by the core, per day, per server, per connection.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  /// A page of its own since revision 4 (opened from Settings; it was a bottom tab before).
  @override
  Widget build(BuildContext context, WidgetRef ref) => _TrafficDemandKeeper(
    child: Scaffold(
      body: ThemedBackground(child: SafeArea(child: _content(context, ref))),
    ),
  );

  Widget _content(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final cal = ref.watch(calendarProvider);
    final data = ref.watch(statsProvider);
    final status = ref.watch(tunnelProvider);
    String bytes(int b) => formatBytes(b, lang: lang, digits: digits);

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(statsProvider),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          TopBar(
            title: l.navStats,
            trailing: IconBox(
              icon: Icons.refresh_rounded,
              tooltip: l.statsRefresh,
              onTap: () => ref.invalidate(statsProvider),
            ),
          ),
          if (status.state == TunnelState.connected && status.trafficAvailable) ...[
            AppCard(
              highlighted: true,
              child: Row(
                children: [
                  Icon(Icons.bolt_rounded, color: context.tokens.tx),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l.statsNow, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  Text(
                    '${l.statsDown(bytes(status.downlinkTotal))} · ${l.statsUp(bytes(status.uplinkTotal))}',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          switch (data) {
            AsyncData(:final value) => _Body(data: value, bytes: bytes, lang: lang, digits: digits, cal: cal),
            AsyncError() => AppCard(child: Text(l.statsFailed)),
            _ => const Center(
              child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()),
            ),
          },
        ],
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.data, required this.bytes, required this.lang, required this.digits, required this.cal});

  final StatsData data;
  final String Function(int) bytes;
  final String lang;
  final DigitStyle digits;
  final CalendarKind cal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    String n(String s) => localizeDigits(s, lang, digits);
    final maxDay = data.days.fold<int>(1, (m, d) => d.total > m ? d.total : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (label, v) in [(l.statsToday, data.today), (l.stats7, data.week), (l.stats30, data.month)]) ...[
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(bytes(v.total), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      Text(l.statsDown(bytes(v.down)), style: Theme.of(context).textTheme.bodySmall),
                      Text(l.statsUp(bytes(v.up)), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              if (label != l.stats30) const SizedBox(width: 8),
            ],
          ],
        ),
        const SizedBox(height: 14),
        SectionLabel(l.statsDaily),
        AppCard(
          child: SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final d in data.days)
                  Expanded(
                    child: Tooltip(
                      message: '${n(d.day)}\n${bytes(d.total)}',
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: d.total == 0 ? 2 : 2 + 118 * d.total / maxDay,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: d.total == 0 ? t.line : t.a2,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(n(dayNumber(d.day, cal)), style: const TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Text(l.statsDailyNote, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 14),
        SectionLabel(l.statsServers),
        if (data.servers.isEmpty)
          AppCard(child: Text(l.statsEmpty, style: Theme.of(context).textTheme.bodySmall))
        else
          ListGroup(
            children: [
              for (final s in data.servers)
                ListRow(
                  title: s.name ?? (s.serverId == 0 ? l.statsAutoServer : l.statsDeletedServer),
                  subtitle: '${l.statsDown(bytes(s.down))} · ${l.statsUp(bytes(s.up))}',
                  trailing: Text(bytes(s.total), style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
            ],
          ),
        const SizedBox(height: 14),
        SectionLabel(l.statsSessions),
        if (data.sessions.isEmpty)
          AppCard(child: Text(l.statsEmpty, style: Theme.of(context).textTheme.bodySmall))
        else
          ListGroup(
            children: [
              for (final s in data.sessions)
                ListRow(
                  title:
                      '${formatDate(s.startedAt, lang: lang, calendar: cal, digits: digits)} ${n('${s.startedAt.hour.toString().padLeft(2, '0')}:${s.startedAt.minute.toString().padLeft(2, '0')}')}',
                  subtitle: [
                    s.serverName ?? l.statsAutoServer,
                    if (s.duration != null) l.statsDuration(n('${s.duration!.inMinutes}')) else l.statsRunning,
                  ].join(' · '),
                  trailing: Text(bytes(s.up + s.down)),
                ),
            ],
          ),
        const SizedBox(height: 14),
        GhostButton(
          label: l.statsReset,
          icon: Icons.delete_sweep_outlined,
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                content: Text(l.statsResetConfirm),
                actions: [
                  TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.commonCancel)),
                  TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.statsReset)),
                ],
              ),
            );
            if (ok == true) {
              await ref.read(statsRepositoryProvider)?.reset();
              ref.invalidate(statsProvider);
            }
          },
        ),
      ],
    );
  }
}

/// Day of month of "yyyy-MM-dd" in the chosen calendar (Jalali by default).
String dayNumber(String day, CalendarKind cal) {
  final p = day.split('-').map(int.parse).toList();
  final d = DateTime(p[0], p[1], p[2]);
  return cal == CalendarKind.jalali ? '${Jalali.fromDateTime(d).day}' : '${d.day}';
}

/// While the Stats screen is open the core reports traffic every second (see statsIntervalFor).
class _TrafficDemandKeeper extends ConsumerStatefulWidget {
  const _TrafficDemandKeeper({required this.child});

  final Widget child;

  @override
  ConsumerState<_TrafficDemandKeeper> createState() => _TrafficDemandKeeperState();
}

class _TrafficDemandKeeperState extends ConsumerState<_TrafficDemandKeeper> {
  late final TrafficDemand _demand;

  @override
  void initState() {
    super.initState();
    _demand = ref.read(trafficDemandProvider.notifier);
    Future.microtask(_demand.acquire);
  }

  @override
  void dispose() {
    // not while the tree is being torn down (a provider may not change then)
    Future.microtask(_demand.release);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
