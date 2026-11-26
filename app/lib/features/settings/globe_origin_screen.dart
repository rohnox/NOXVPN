import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/flags/country.dart';
import '../../core/globe/globe_data.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/widgets.dart';

/// Settings > Globe origin: the country the globe's arcs start from (default Iran, Tehran).
class GlobeOriginScreen extends ConsumerStatefulWidget {
  const GlobeOriginScreen({super.key});

  @override
  ConsumerState<GlobeOriginScreen> createState() => _GlobeOriginScreenState();
}

class _GlobeOriginScreenState extends ConsumerState<GlobeOriginScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = Localizations.localeOf(context).languageCode;
    final current = ref.watch(globeOriginProvider);
    final q = _q.trim().toLowerCase();
    final codes = originChoices(lang).where((c) {
      if (q.isEmpty) return true;
      return countryName(c, lang).toLowerCase().contains(q) ||
          countryName(c, 'en').toLowerCase().contains(q) ||
          c.toLowerCase() == q;
    }).toList();

    Widget leading(String code) {
      final f = flagCode(code);
      return SizedBox(
        width: 32,
        height: 24,
        child: f == null
            ? Icon(Icons.public_rounded, size: 20, color: t.tx2)
            : ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SvgPicture.asset('assets/flags/${f.toLowerCase()}.svg', fit: BoxFit.cover),
              ),
      );
    }

    return SubPage(
      title: l.settingsGlobeOrigin,
      children: [
        Text(l.settingsGlobeOriginBody, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 10),
        TextField(
          onChanged: (v) => setState(() => _q = v),
          decoration: InputDecoration(
            hintText: l.globeOriginSearch,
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
            for (final c in codes)
              ListRow(
                customLeading: leading(c),
                title: countryName(c, lang),
                trailing: c == current ? Icon(Icons.check_rounded, color: t.tx) : const SizedBox(width: 24),
                chevron: false,
                onTap: () => ref.read(globeOriginProvider.notifier).select(c),
              ),
          ],
        ),
      ],
    );
  }
}
