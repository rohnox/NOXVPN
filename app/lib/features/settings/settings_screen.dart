import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../ui/widgets.dart';
import 'group_page.dart';
import 'settings_registry.dart';

/// The Settings tab: a clean search field on top and all ten groups organized into four clear
/// sections below (every option is always visible with no Simple / Advanced split). Search looks
/// at every setting (title and description), opens the right page and highlights the row.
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
    final fa = context.lang == 'fa';
    final q = _search.text.trim();
    final entries = searchEntries(l, q, available: (r) => r.available?.call(ref) ?? true);
    final groups = searchGroups(l, q);
    final searching = q.isNotEmpty;

    final sections = <(String, List<SettingGroup>)>[
      (fa ? 'حساب و اتصال' : 'Essentials', [SettingGroup.account, SettingGroup.connection]),
      (fa ? 'شبکه و هسته‌ها' : 'Network & Engines', [SettingGroup.routing, SettingGroup.cores]),
      (
        fa ? 'شخصی‌سازی' : 'Personalization',
        [SettingGroup.floating, SettingGroup.appearance, SettingGroup.notifications],
      ),
      (fa ? 'امنیت و سیستم' : 'Security & System', [SettingGroup.security, SettingGroup.data, SettingGroup.support]),
    ];

    Widget groupTile(SettingGroup g) => ListRow(
      customLeading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [t.a3.withValues(alpha: .28), t.a2.withValues(alpha: .16)],
          ),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: t.line2.withValues(alpha: .65)),
        ),
        child: Icon(groupIcon(g), color: t.a1, size: 21),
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
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!searching) ...[
                  for (var i = 0; i < sections.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    SectionLabel(sections[i].$1),
                    ListGroup(children: [for (final g in sections[i].$2) groupTile(g)]),
                  ],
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
                            onTap: () => openSettingsGroup(context, rowById(e.row).group, focusRow: e.row),
                          ),
                      ],
                    ),
                ],
              ],
            ),
          ),
        ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom),
      ],
    );
  }
}
