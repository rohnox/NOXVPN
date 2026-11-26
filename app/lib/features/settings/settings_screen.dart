import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../ui/widgets.dart';
import 'appearance_screen.dart' show Segmented;
import 'group_page.dart';
import 'settings_mode.dart';
import 'settings_registry.dart';

/// The Settings tab: a search field and the Simple / Advanced switch stay on top; below them the
/// ten groups, each opening its own page. Search looks at every setting (title and description),
/// opens the right page and lights up the row.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final advanced = ref.watch(settingsAdvancedProvider);
    final q = _search.text.trim();
    final entries = searchEntries(l, q, available: (r) => r.available?.call(ref) ?? true);
    final groups = searchGroups(l, q);
    final searching = q.isNotEmpty;

    Widget groupTile(SettingGroup g) => ListRow(
      customLeading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: t.a2.withValues(alpha: .18), borderRadius: BorderRadius.circular(12)),
        child: Icon(groupIcon(g), color: t.tx, size: 22),
      ),
      title: groupTitle(l, g),
      subtitle: groupSummary(l, g),
      onTap: () => openSettingsGroup(context, g),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
          child: Column(
            children: [
              TopBar(title: l.settingsTitle, showBack: false),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l.settingsSearch,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l.commonClear,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(_search.clear),
                        ),
                  isDense: true,
                  filled: true,
                  fillColor: t.card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
              if (!searching) ...[
                const SizedBox(height: 10),
                Segmented<bool>(
                  value: advanced,
                  options: {false: l.settingsModeSimple, true: l.settingsAdvanced},
                  onChanged: (v) => ref.read(settingsAdvancedProvider.notifier).setAdvanced(v),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(18, 12, 18, 24 + MediaQuery.paddingOf(context).bottom),
            children: [
              if (!searching) ...[
                ListGroup(children: [for (final g in SettingGroup.values) groupTile(g)]),
                if (!advanced)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(l.settingsSimpleHint, style: Theme.of(context).textTheme.bodySmall),
                  ),
              ] else if (entries.isEmpty && groups.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Text(
                    l.settingsNoMatch,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                )
              else ...[
                if (groups.isNotEmpty) ListGroup(children: [for (final g in groups) groupTile(g)]),
                if (groups.isNotEmpty && entries.isNotEmpty) const SizedBox(height: 12),
                if (entries.isNotEmpty)
                  ListGroup(
                    children: [
                      for (final e in entries)
                        ListRow(
                          title: e.title(l),
                          subtitle: [groupTitle(l, rowById(e.row).group), ?e.body?.call(l)].join(' · '),
                          badge: rowById(e.row).advanced ? l.settingsAdvanced : null,
                          onTap: () => openSettingsGroup(context, rowById(e.row).group, focusRow: e.row),
                        ),
                    ],
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
