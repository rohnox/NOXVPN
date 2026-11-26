import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand/brand_config.g.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import 'theme_names.dart';

class ThemeScreen extends ConsumerWidget {
  const ThemeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final selected = ref.watch(themeIdProvider);
    final ids = BrandConfig.themes.where((id) => id != 'oled').toList();
    final hasOled = BrandConfig.themes.contains('oled');
    return SubPage(
      title: l.themeTitle,
      children: [
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 176,
          ),
          children: [
            for (final id in ids)
              _ThemeTile(
                tokens: ThemeTokens.byId(id),
                name: themeName(l, id),
                selected: id == selected,
                onTap: () => ref.read(themeIdProvider.notifier).select(id),
              ),
          ],
        ),
        if (hasOled)
          _ThemeTile(
            tokens: ThemeTokens.oled,
            name: themeName(l, 'oled'),
            hint: l.themeOledHint,
            wide: true,
            selected: selected == 'oled',
            onTap: () => ref.read(themeIdProvider.notifier).select('oled'),
          ),
        Text(l.themeNote, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.tokens,
    required this.name,
    required this.selected,
    required this.onTap,
    this.hint,
    this.wide = false,
  });

  final ThemeTokens tokens;
  final String name;
  final String? hint;
  final bool selected;
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = context.tokens;
    final swatch = Container(
      width: wide ? 50 : 56,
      height: wide ? 50 : 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-.32, -.4),
          colors: [tokens.a1, tokens.a2, tokens.a3],
          stops: const [0, .45, .85],
        ),
        boxShadow: [
          BoxShadow(color: tokens.base, spreadRadius: 4),
          BoxShadow(color: tokens.line2, spreadRadius: 6),
          BoxShadow(color: tokens.glow, blurRadius: 22),
        ],
      ),
    );
    final label = Text(
      name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: wide ? TextAlign.start : TextAlign.center,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, height: 1.35),
    );
    final radius = BorderRadius.circular(20);
    return Semantics(
      selected: selected,
      button: true,
      label: name,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [tokens.hi, active.card],
              stops: const [0, .65],
            ),
            border: Border.all(color: selected ? active.a2 : active.line, width: selected ? 2 : 1),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: wide
                  ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
                  : const EdgeInsets.fromLTRB(6, 14, 6, 10),
              child: wide
                  ? Row(
                      children: [
                        swatch,
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              label,
                              if (hint != null) Text(hint!, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        if (selected) AppBadge(context.l10n.themeSelected),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        swatch,
                        const SizedBox(height: 12),
                        label,
                        if (selected) ...[const SizedBox(height: 4), AppBadge(context.l10n.themeSelected)],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
