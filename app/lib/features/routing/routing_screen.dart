import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routing/net_controller.dart';
import '../../core/routing/net_settings.dart';
import '../../core/routing/rule_lists.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/widgets.dart';
import '../settings/group_page.dart';
import '../settings/settings_registry.dart' show SettingGroup;
import 'apps_screen.dart';
import 'dns_screen.dart';
import 'leak_test_screen.dart';
import 'routing_widgets.dart';
import 'rule_editor.dart';

/// Settings > Routing: mode, profile, rules (with priority), "why?", and links to per-app,
/// DNS, connection / kill switch and the leak test.
class RoutingScreen extends ConsumerWidget {
  const RoutingScreen({super.key});

  /// Opens it as its own page (it lives in Settings since 0.11; it was a bottom tab before).
  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const Scaffold(
        body: ThemedBackground(child: SafeArea(child: RoutingScreen())),
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(netSettingsProvider);
    final p = s.profile;
    final ctl = ref.read(netSettingsProvider.notifier);
    void push(Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        TopBar(title: l.navRouting),
        const SizedBox(height: 4),
        const ReconnectBanner(),
        SectionLabel(l.routingMode),
        for (final m in RoutingMode.values) ...[
          _ModeCard(
            mode: m,
            selected: p.mode == m,
            onTap: () => ctl.updateProfile((x) => x.copyWith(mode: m)),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 6),
        SectionLabel(l.routingProfile),
        _Profiles(settings: s),
        const SizedBox(height: 12),
        ListGroup(
          children: [
            ListRow(
              leading: Icons.block_rounded,
              title: l.routingBlockAds,
              subtitle: l.routingBlockAdsBody,
              trailing: Switch(
                value: p.blockAds,
                onChanged: (v) => ctl.updateProfile((x) => x.copyWith(blockAds: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: SectionLabel(l.routingRules)),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: context.tokens.tx),
              onPressed: () async {
                final r = await editRule(context);
                if (r != null) await ctl.updateProfile((x) => x.copyWith(rules: [...x.rules, r]));
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l.ruleAdd),
            ),
          ],
        ),
        if (p.rules.isEmpty)
          AppCard(child: Text(l.routingNoRules, style: Theme.of(context).textTheme.bodySmall))
        else
          _RuleList(rules: p.rules),
        const SizedBox(height: 14),
        SectionLabel(l.routingWhy),
        const _WhyBox(),
        const SizedBox(height: 14),
        ListGroup(
          children: [
            ListRow(
              leading: Icons.apps_rounded,
              title: l.appsTitle,
              subtitle: switch (s.appMode) {
                AppSplitMode.off => l.appsModeOff,
                AppSplitMode.include => l.appsIncludeCount(s.apps.length),
                AppSplitMode.exclude => l.appsExcludeCount(s.apps.length),
              },
              onTap: () => push(const AppsScreen()),
            ),
            ListRow(
              leading: Icons.dns_outlined,
              title: l.settingsDns,
              subtitle: s.dns.remoteServer.label,
              onTap: () => push(const DnsScreen()),
            ),
            ListRow(
              leading: Icons.shield_outlined,
              title: l.connTitle,
              subtitle: s.conn.killSwitch ? l.killSwitchOn : l.killSwitchOff,
              onTap: () => openSettingsGroup(context, SettingGroup.connection, focusRow: 'kill'),
            ),
            ListRow(leading: Icons.policy_outlined, title: l.leakTitle, onTap: () => push(const LeakTestScreen())),
          ],
        ),
      ],
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.mode, required this.selected, required this.onTap});

  final RoutingMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return AppCard(
      highlighted: selected,
      onTap: onTap,
      child: Row(
        children: [
          Icon(switch (mode) {
            RoutingMode.global => Icons.public_rounded,
            RoutingMode.smart => Icons.auto_awesome_rounded,
            RoutingMode.direct => Icons.near_me_outlined,
          }, color: t.tx),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(modeTitle(l, mode), style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(modeBody(l, mode), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: t.tx),
        ],
      ),
    );
  }
}

class _Profiles extends ConsumerWidget {
  const _Profiles({required this.settings});

  final NetSettings settings;

  Future<String?> _askName(BuildContext context, AppLocalizations l, {String initial = ''}) {
    final c = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.routingProfileName),
        content: TextField(controller: c, autofocus: true, maxLength: 30),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l.commonCancel)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(c.text.trim()), child: Text(l.ruleSave)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ctl = ref.read(netSettingsProvider.notifier);
    final active = settings.profile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in settings.profiles)
              ChoiceChip(
                label: Text(profileName(l, p)),
                selected: p.id == active.id,
                onSelected: (_) => ctl.update((s) => s.copyWith(activeProfile: p.id)),
              ),
            ActionChip(
              avatar: const Icon(Icons.add_rounded, size: 18),
              label: Text(l.routingNewProfile),
              onPressed: () async {
                final name = await _askName(context, l);
                if (name == null || name.isEmpty) return;
                final id = 'p${DateTime.now().millisecondsSinceEpoch}';
                // a new profile starts as a copy of the current one
                await ctl.update(
                  (s) => s.copyWith(
                    profiles: [
                      ...s.profiles,
                      RoutingProfile(
                        id: id,
                        name: name,
                        mode: active.mode,
                        rules: active.rules,
                        blockAds: active.blockAds,
                      ),
                    ],
                    activeProfile: id,
                  ),
                );
              },
            ),
          ],
        ),
        if (active.id != defaultProfileId)
          Row(
            children: [
              TextButton(
                style: TextButton.styleFrom(foregroundColor: context.tokens.tx),
                onPressed: () async {
                  final name = await _askName(context, l, initial: active.name);
                  if (name != null && name.isNotEmpty) await ctl.updateProfile((x) => x.copyWith(name: name));
                },
                child: Text(l.routingRename),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: context.tokens.tx),
                onPressed: () => ctl.update(
                  (s) => s.copyWith(
                    profiles: [
                      for (final x in s.profiles)
                        if (x.id != active.id) x,
                    ],
                    activeProfile: defaultProfileId,
                  ),
                ),
                child: Text(l.routingDeleteProfile),
              ),
            ],
          ),
      ],
    );
  }
}

class _RuleList extends ConsumerWidget {
  const _RuleList({required this.rules});

  final List<RouteRule> rules;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final ctl = ref.read(netSettingsProvider.notifier);
    Future<void> set(List<RouteRule> next) => ctl.updateProfile((x) => x.copyWith(rules: next));
    return Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: rules.length,
        onReorderItem: (from, to) {
          final next = [...rules];
          next.insert(to, next.removeAt(from));
          set(next);
        },
        itemBuilder: (context, i) {
          final r = rules[i];
          return Material(
            key: ValueKey(r.id),
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () async {
                final e = await editRule(context, rule: r);
                if (e != null) await set([for (final x in rules) x.id == r.id ? e : x]);
              },
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 10, 6),
                child: Row(
                  children: [
                    ReorderableDragStartListener(
                      index: i,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(Icons.drag_indicator_rounded, color: t.tx2, size: 20),
                      ),
                    ),
                    Text('${i + 1}', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  ruleTypeText(l, r.type),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              const SizedBox(width: 6),
                              AppBadge(actionText(l, r.action), tone: r.enabled ? actionTone(r.action) : BadgeTone.off),
                            ],
                          ),
                          if (!r.isList)
                            Text(
                              r.value,
                              textDirection: TextDirection.ltr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: r.enabled ? null : t.tx2.withValues(alpha: .5),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Switch(
                      value: r.enabled,
                      onChanged: (v) => set([for (final x in rules) x.id == r.id ? x.copyWith(enabled: v) : x]),
                    ),
                    IconButton(
                      tooltip: l.ruleDelete,
                      icon: Icon(Icons.delete_outline_rounded, color: t.tx2, size: 20),
                      onPressed: () => set([
                        for (final x in rules)
                          if (x.id != r.id) x,
                      ]),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// "Why?": type a site or an IP, see where it goes and which rule decided it.
class _WhyBox extends ConsumerStatefulWidget {
  const _WhyBox();

  @override
  ConsumerState<_WhyBox> createState() => _WhyBoxState();
}

class _WhyBoxState extends ConsumerState<_WhyBox> {
  final _c = TextEditingController();
  RouteDecision? _d;
  bool _busy = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final text = _c.text.trim();
    if (text.isEmpty) return;
    setState(() => _busy = true);
    try {
      final lists = await ref.read(ruleListsProvider.future);
      var host = text.toLowerCase();
      final u = Uri.tryParse(host.contains('://') ? host : 'x://$host');
      if (u != null && u.host.isNotEmpty) host = u.host;
      var ips = const <InternetAddress>[];
      if (InternetAddress.tryParse(host) == null) {
        try {
          ips = await InternetAddress.lookup(host).timeout(const Duration(seconds: 4));
        } on Object {
          ips = const [];
        }
      }
      final d = explainRoute(host, ref.read(netSettingsProvider), lists, resolved: ips);
      if (mounted) setState(() => _d = d);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _reason(AppLocalizations l, RouteDecision d) => switch (d.reason) {
    RouteReason.lan => l.whyLan,
    RouteReason.ipv6Off => l.whyIpv6Off,
    RouteReason.userRule => l.whyRule(d.ruleIndex! + 1, ruleLabel(l, d.rule!)),
    RouteReason.ads => l.whyAds(d.matched ?? ''),
    RouteReason.iranSite => l.whyIranSite(d.matched ?? ''),
    RouteReason.iranIp => l.whyIranIp(d.matched ?? ''),
    RouteReason.modeGlobal => l.whyGlobal,
    RouteReason.modeSmart => l.whySmartRest,
    RouteReason.modeDirect => l.whyDirectMode,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final d = _d;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _c,
                  textDirection: TextDirection.ltr,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(hintText: l.whyHint, isDense: true, border: InputBorder.none),
                  onSubmitted: (_) => _check(),
                ),
              ),
              SizedBox(
                width: 96,
                child: PrimaryButton(small: true, label: l.whyCheck, onPressed: _busy ? null : _check),
              ),
            ],
          ),
          if (d != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                AppBadge(actionText(l, d.action), tone: actionTone(d.action)),
                const SizedBox(width: 8),
                Expanded(child: Text(_reason(l, d), style: const TextStyle(fontSize: 13))),
              ],
            ),
            if (d.ips.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  d.ips.take(3).map((a) => a.address).join('  '),
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
