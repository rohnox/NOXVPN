import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routing/net_controller.dart';
import '../../core/routing/net_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_platform.dart';
import '../../ui/widgets.dart';
import 'routing_widgets.dart';

final installedAppsProvider = FutureProvider.autoDispose<List<AppInfo>>(
  (ref) => ref.read(tunnelPlatformProvider).listApps(),
);

/// Per-app split tunnel: "only these apps use the VPN" or "all apps except these".
class AppsScreen extends ConsumerStatefulWidget {
  const AppsScreen({super.key});

  @override
  ConsumerState<AppsScreen> createState() => _AppsScreenState();
}

class _AppsScreenState extends ConsumerState<AppsScreen> {
  String _q = '';
  bool _system = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final s = ref.watch(netSettingsProvider);
    final ctl = ref.read(netSettingsProvider.notifier);
    final apps = ref.watch(installedAppsProvider);
    final chosen = s.apps.toSet();

    Future<void> toggle(String pkg, bool on) => ctl.update(
      (x) => x.copyWith(apps: on ? [...x.apps.where((a) => a != pkg), pkg] : [...x.apps.where((a) => a != pkg)]),
    );

    return SubPage(
      title: l.appsTitle,
      children: [
        const ReconnectBanner(),
        SegmentedButton<AppSplitMode>(
          segments: [
            ButtonSegment(value: AppSplitMode.off, label: Text(l.appsOff)),
            ButtonSegment(value: AppSplitMode.include, label: Text(l.appsInclude)),
            ButtonSegment(value: AppSplitMode.exclude, label: Text(l.appsExclude)),
          ],
          selected: {s.appMode},
          onSelectionChanged: (v) => ctl.update((x) => x.copyWith(appMode: v.first)),
        ),
        Text(switch (s.appMode) {
          AppSplitMode.off => l.appsOffBody,
          AppSplitMode.include => l.appsIncludeBody,
          AppSplitMode.exclude => l.appsExcludeBody,
        }, style: Theme.of(context).textTheme.bodySmall),
        if (s.appMode != AppSplitMode.off) ...[
          GhostButton(
            label: l.appsIranPreset,
            icon: Icons.flag_outlined,
            onPressed: () {
              final installed = apps.value ?? const <AppInfo>[];
              final ir = [
                for (final a in installed)
                  if (looksIranian(a.package)) a.package,
              ];
              ctl.update((x) => x.copyWith(appMode: AppSplitMode.exclude, apps: {...x.apps, ...ir}.toList()));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.appsIranAdded(ir.length))));
            },
          ),
          Text(l.appsIranNote, style: Theme.of(context).textTheme.bodySmall),
          TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: l.appsSearch,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
          ),
          Row(
            children: [
              Expanded(child: Text(l.appsShowSystem)),
              Switch(value: _system, onChanged: (v) => setState(() => _system = v)),
            ],
          ),
          switch (apps) {
            AsyncData(:final value) => ListGroup(
              children: [
                for (final a in value)
                  if ((_system || !a.system || chosen.contains(a.package)) &&
                      (_q.isEmpty || a.label.toLowerCase().contains(_q) || a.package.contains(_q)))
                    InkWell(
                      onTap: () => toggle(a.package, !chosen.contains(a.package)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: Row(
                          children: [
                            if (a.icon != null)
                              Image.memory(a.icon!, width: 36, height: 36, gaplessPlayback: true)
                            else
                              Icon(Icons.android_rounded, size: 36, color: t.tx2),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(a.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Text(
                                    a.package,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textDirection: TextDirection.ltr,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Checkbox(
                              value: chosen.contains(a.package),
                              onChanged: (v) => toggle(a.package, v ?? false),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
            AsyncError() => AppCard(child: Text(l.appsLoadFailed)),
            _ => const Center(
              child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
            ),
          },
        ],
      ],
    );
  }
}
