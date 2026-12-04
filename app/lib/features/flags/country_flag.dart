import 'dart:ui' show ImageFilter;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/flags/country.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';

/// Crisp rounded real country flag badge rendered from bundled SVG flag assets.
/// Falls back to a clean server icon tile when the country is unknown.
class CountryFlagTile extends StatelessWidget {
  const CountryFlagTile({
    super.key,
    required this.countryCode,
    this.width = 38,
    this.height = 28,
    this.radius = 9,
    this.borderColor,
  });

  final String? countryCode;
  final double width;
  final double height;
  final double radius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final cc = flagCode(countryCode);
    final br = BorderRadius.circular(radius);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: br,
        color: t.base2,
        border: Border.all(color: borderColor ?? t.line2.withValues(alpha: .72), width: 1),
        boxShadow: const [BoxShadow(color: Color(0x3D020614), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1),
        child: cc != null
            ? SvgPicture.asset(
                'assets/flags/${cc.toLowerCase()}.svg',
                fit: BoxFit.cover,
                width: width,
                height: height,
                placeholderBuilder: (_) => ColoredBox(color: t.base2),
              )
            : Center(child: Icon(Icons.dns_rounded, size: height * .58, color: t.tx2)),
      ),
    );
  }
}

/// Full-bleed blurred real country flag backdrop for the Home config hero card, layered under a
/// NOX Deep Blue glass scrim so foreground white typography always keeps >= 7:1 contrast.
class CountryFlagBackdrop extends StatelessWidget {
  const CountryFlagBackdrop({super.key, required this.countryCode, required this.connected});

  final String? countryCode;
  final bool connected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final cc = flagCode(countryCode);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Base deep ocean gradient
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [Color.alphaBlend(t.hi.withValues(alpha: .82), t.base2), t.base2, t.base],
              stops: const [0, .55, 1],
            ),
          ),
        ),
        // Real SVG flag softly blurred across the card whenever a country is known
        if (cc != null)
          Opacity(
            opacity: connected ? .74 : .46,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 13, sigmaY: 13),
              child: Transform.scale(
                scale: 1.14,
                child: SvgPicture.asset(
                  'assets/flags/${cc.toLowerCase()}.svg',
                  fit: BoxFit.cover,
                  placeholderBuilder: (_) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        // Directional deep navy glass scrim preserving flag hue while guaranteeing crisp readability
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: cc != null
                  ? [
                      Color(connected ? 0x8F040A18 : 0xA8040A18),
                      Color(connected ? 0xB8040A18 : 0xCC040A18),
                    ]
                  : const [Color(0x2E040A18), Color(0x52040A18)],
            ),
          ),
        ),
        // Subtle luminous accent sheen on top-start when connected
        if (connected)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: AlignmentDirectional.topStart,
                radius: 1.25,
                colors: [ThemeTokens.aqua.withValues(alpha: .16), Colors.transparent],
              ),
            ),
          ),
      ],
    );
  }
}
