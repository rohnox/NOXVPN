import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format/formatters.dart';
import '../../core/servers/server_repository.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../ui/widgets.dart';
import '../config/add_config_screen.dart';
import '../config/texts.dart';
import '../shell/shell.dart' show shellTabProvider, shopTab;
import 'subscription_edit_screen.dart';
import 'usage_card.dart';

VoidCallback? _renewCallback(BuildContext context, WidgetRef ref) {
  if (!ref.watch(shopEnabledProvider)) return null;
  return () {
    ref.read(shellTabProvider.notifier).go(shopTab);
    Navigator.of(context).popUntil((route) => route.isFirst);
  };
}

/// Design board 09: all subscriptions with their real usage.
class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(serversProvider);
    void push(Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));
    return SubPage(
      title: l.subsTitle,
      trailing: IconBox(icon: Icons.add, tooltip: l.subsAdd, onTap: () => push(const AddConfigScreen())),
      children: [
        if (s.subscriptions.isEmpty)
          AppCard(
            highlighted: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.serversEmpty, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 12),
                GhostButton(
                  small: true,
                  icon: Icons.add_rounded,
                  label: l.subsAdd,
                  onPressed: () => push(const AddConfigScreen()),
                ),
              ],
            ),
          ),
        for (final sub in s.subscriptions) ...[
          UsageCard(
            sub: sub,
            onTap: () => push(SubscriptionDetailScreen(subscriptionId: sub.id)),
            onRenew: _renewCallback(context, ref),
          ),
          SubscriptionActions(sub: sub),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}

/// Automatic update on/off and how often (the panel's interval or the user's own).
class _AutoUpdateBox extends ConsumerWidget {
  const _AutoUpdateBox({required this.sub, required this.when});

  final SubscriptionRow sub;
  final String Function(DateTime) when;

  static const _choices = [1, 3, 6, 12, 24];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final ctl = ref.read(serversProvider.notifier);
    String n(String s) => localizeDigits(s, lang, digits);
    Future<void> set({bool? enabled, int? hours, bool panel = false}) =>
        ctl.setAutoUpdate(sub.id, enabled: enabled ?? sub.autoUpdate, hours: panel ? null : (hours ?? sub.userHours));
    final next = sub.nextUpdateAt;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.subsAutoUpdate, style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              Switch(
                value: sub.autoUpdate,
                onChanged: (v) => set(enabled: v),
              ),
            ],
          ),
          if (!sub.autoUpdate)
            Text(l.subsAutoOff, style: Theme.of(context).textTheme.bodySmall)
          else ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (sub.updateHours != null)
                  ChoiceChip(
                    label: Text(n(l.subsIntervalPanel(sub.updateHours!))),
                    selected: sub.userHours == null,
                    onSelected: (_) => set(panel: true),
                  ),
                for (final h in _choices)
                  ChoiceChip(
                    label: Text(n(l.subsInterval(h))),
                    selected: sub.userHours == h || (sub.userHours == null && sub.updateHours == null && h == 12),
                    onSelected: (_) => set(hours: h),
                  ),
              ],
            ),
            if (next != null) ...[
              const SizedBox(height: 8),
              Text(
                l.subsNextUpdate(when(next.isBefore(DateTime.now()) ? DateTime.now() : next)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Design board 10: one subscription — usage, update now, history, support, delete.
class SubscriptionDetailScreen extends ConsumerStatefulWidget {
  const SubscriptionDetailScreen({super.key, required this.subscriptionId});

  final int subscriptionId;

  @override
  ConsumerState<SubscriptionDetailScreen> createState() => _SubscriptionDetailScreenState();
}

class _SubscriptionDetailScreenState extends ConsumerState<SubscriptionDetailScreen> {
  bool _busy = false;
  String? _message;
  late Future<List<UpdateHistoryRow>> _history = _load();

  Future<List<UpdateHistoryRow>> _load() => ref.read(serverRepositoryProvider).history(widget.subscriptionId);

  Future<void> _update() async {
    final l = context.l10n;
    setState(() => _busy = true);
    final r = await ref.read(serversProvider.notifier).refresh(widget.subscriptionId);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = r.ok ? l.subsServers(r.servers) : fetchExceptionText(l, r.error!);
      _history = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final cal = ref.watch(calendarProvider);
    final sub = ref.watch(serversProvider).subscriptions.where((s) => s.id == widget.subscriptionId).firstOrNull;
    if (sub == null) return SubPage(title: l.subsTitle, children: const []);
    String when(DateTime d) =>
        '${formatDate(d, lang: lang, calendar: cal, digits: digits)} ${localizeDigits('${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}', lang, digits)}';

    return SubPage(
      title: sub.name,
      children: [
        UsageCard(sub: sub, onRenew: _renewCallback(context, ref)),
        SubscriptionActions(
          sub: sub,
          onDeleted: () {
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
        Text(l.subsServers(sub.serverCount), style: Theme.of(context).textTheme.bodySmall),
        if (sub.lastSuccessAt != null)
          Text(l.subsUpdated(when(sub.lastSuccessAt!)), style: Theme.of(context).textTheme.bodySmall),
        PrimaryButton(
          label: _busy ? l.addAdding : l.subsUpdateNow,
          icon: Icons.sync_rounded,
          onPressed: _busy ? null : _update,
        ),
        if (_message != null) Text(_message!),
        if (sub.infoEntries.isNotEmpty) ...[
          SectionLabel(l.subsInfoTitle),
          ListGroup(
            children: [for (final text in sub.infoEntries) ListRow(leading: Icons.info_outline_rounded, title: text)],
          ),
        ],
        SectionLabel(l.subsAutoUpdate),
        _AutoUpdateBox(sub: sub, when: when),
        if ((sub.supportUrl ?? '').isNotEmpty)
          GhostButton(
            label: l.subsSupport,
            icon: Icons.support_agent_rounded,
            onPressed: () => launchUrl(Uri.parse(sub.supportUrl!), mode: LaunchMode.externalApplication),
          ),
        SectionLabel(l.subsHistory),
        FutureBuilder<List<UpdateHistoryRow>>(
          future: _history,
          builder: (context, snap) => ListGroup(
            children: [
              for (final h in snap.data ?? const <UpdateHistoryRow>[])
                ListRow(
                  leading: h.ok ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded,
                  title: when(h.at),
                  subtitle: h.ok
                      ? l.subsHistoryOk(h.servers ?? 0)
                      : fetchErrorText(l, (h.error ?? '').split(':').first),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
