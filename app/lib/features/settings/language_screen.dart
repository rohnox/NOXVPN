import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/languages.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/widgets.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final current = ref.watch(localeCodeProvider);
    final q = _q.trim().toLowerCase();
    final list = appLanguages
        .where((x) => q.isEmpty || x.nativeName.toLowerCase().contains(q) || x.code.contains(q))
        .toList();
    Widget check(bool on) => on ? Icon(Icons.check_rounded, color: t.tx) : const SizedBox(width: 24);
    return SubPage(
      title: l.languageTitle,
      children: [
        TextField(
          onChanged: (v) => setState(() => _q = v),
          decoration: InputDecoration(
            hintText: l.languageSearch,
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: t.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: t.line2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: t.line2),
            ),
          ),
        ),
        ListGroup(
          children: [
            ListRow(
              title: l.languageSystem,
              trailing: check(current == null),
              onTap: () => ref.read(localeCodeProvider.notifier).select(null),
            ),
            for (final lang in list)
              ListRow(
                title: lang.nativeName,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!lang.translated) ...[
                      AppBadge(l.languageNeedsTranslation, tone: BadgeTone.off),
                      const SizedBox(width: 8),
                    ],
                    check(current == lang.code),
                  ],
                ),
                onTap: () => ref.read(localeCodeProvider.notifier).select(lang.code),
              ),
          ],
        ),
      ],
    );
  }
}
