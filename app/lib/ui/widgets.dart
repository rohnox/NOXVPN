import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/tokens.dart';
import '../l10n/gen/app_localizations.dart';
import 'nox_motion.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
}

/// Page background: website-matched deep midnight gradient with two soft velvety aurora orbs.
class ThemedBackground extends StatelessWidget {
  const ThemedBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [t.base, t.base2]),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.55, -1.05),
                radius: 1.2,
                colors: [t.tint, t.tint2, t.tint2.withValues(alpha: 0)],
                stops: const [0, .44, .78],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.95, 1.05),
                radius: 1.05,
                colors: [t.tint3, t.tint3.withValues(alpha: 0)],
                stops: const [0, .75],
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Frosted dark-glass card surface matching NOX web `.glass-surface` and `.plan-featured-wrapper`.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.highlighted = false, this.padding, this.onTap});

  final Widget child;
  final bool highlighted;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final outerRadius = BorderRadius.circular(24);
    final innerRadius = BorderRadius.circular(23);
    final pad = padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 15);

    if (highlighted) {
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: outerRadius,
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [t.a3.withValues(alpha: .46), t.line.withValues(alpha: .85), t.a2.withValues(alpha: .40)],
            stops: const [0, .48, 1],
          ),
          boxShadow: [
            BoxShadow(color: t.glow.withValues(alpha: .20), blurRadius: 24, offset: const Offset(0, 10)),
            const BoxShadow(color: Color(0x5203050E), blurRadius: 18, offset: Offset(0, 8)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: innerRadius,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color.alphaBlend(t.hi.withValues(alpha: .55), t.card), t.card],
                  stops: const [0, .62],
                ),
              ),
              child: InkWell(
                borderRadius: innerRadius,
                onTap: onTap,
                child: Padding(padding: pad, child: child),
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: outerRadius,
          color: t.card,
          border: Border.all(color: t.line),
          boxShadow: const [BoxShadow(color: Color(0x4703050E), blurRadius: 18, offset: Offset(0, 8))],
        ),
        child: InkWell(
          borderRadius: outerRadius,
          onTap: onTap,
          child: Stack(
            children: [
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: NoxSpecularHighlight(opacity: 0.18),
              ),
              Padding(padding: pad, child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed, this.icon, this.small = false});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final h = small ? 48.0 : 52.0; // 48 dp: Android's minimum touch target
    final r = BorderRadius.circular(small ? 13 : 15);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: Opacity(
        opacity: onPressed == null ? .5 : 1,
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            height: h,
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [t.btn1, t.btn2],
              ),
              border: Border.all(color: const Color(0x26FFFFFF)),
              boxShadow: [BoxShadow(color: t.glow.withValues(alpha: .32), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: InkWell(
              borderRadius: r,
              onTap: onPressed,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[Icon(icon, size: 20, color: t.btx), const SizedBox(width: 8)],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: t.btx, fontWeight: FontWeight.w700, fontSize: small ? 13 : 15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  const GhostButton({super.key, required this.label, this.onPressed, this.icon, this.small = false});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(small ? 13 : 15);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          height: small ? 48 : 52, // 48 dp: Android's minimum touch target
          decoration: BoxDecoration(
            borderRadius: r,
            color: t.card,
            border: Border.all(color: t.line2.withValues(alpha: .7)),
          ),
          child: InkWell(
            borderRadius: r,
            onTap: onPressed,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 18, color: t.tx2), const SizedBox(width: 8)],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: t.tx2, fontWeight: FontWeight.w700, fontSize: small ? 13 : 15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum BadgeTone { accent, ok, warn, off }

class AppBadge extends StatelessWidget {
  const AppBadge(this.text, {super.key, this.tone = BadgeTone.accent});

  final String text;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg, border) = switch (tone) {
      BadgeTone.accent => (t.hi.withValues(alpha: .85), t.tx, t.line2.withValues(alpha: .55)),
      BadgeTone.ok => (const Color(0x1F10B981), ThemeTokens.ok, const Color(0x4D10B981)),
      BadgeTone.warn => (const Color(0x24F59E0B), ThemeTokens.warn, const Color(0x4DF59E0B)),
      BadgeTone.off => (const Color(0x1F94A3B8), const Color(0xFFCBD5E1), const Color(0x3394A3B8)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: border),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700, height: 1.45),
      ),
    );
  }
}

/// Top bar with a back button (on sub-pages) and a title.
class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.title, this.showBack = true, this.trailing});

  final String title;
  final bool showBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          if (showBack) ...[
            IconBox(
              icon: Icons.chevron_left, // mirrors itself in RTL (matchTextDirection)
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge, overflow: TextOverflow.ellipsis),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// 48×48 rounded icon button used in top bars (48 dp = Android's minimum touch target).
class IconBox extends StatelessWidget {
  const IconBox({super.key, required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = BorderRadius.circular(14);
    return Tooltip(
      message: tooltip,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            borderRadius: r,
            color: t.card,
            border: Border.all(color: t.line2),
          ),
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: Icon(icon, color: t.tx2, size: 22),
          ),
        ),
      ),
    );
  }
}

/// Grouped list with hairline separators (settings style).
class ListGroup extends StatelessWidget {
  const ListGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 6))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: 16, endIndent: 16, color: t.line.withValues(alpha: .7)),
            children[i],
          ],
        ],
      ),
    );
  }
}

class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.customLeading,
    this.trailing,
    this.onTap,
    this.chevron = true,
    this.badge,
  });

  final String title;
  final String? subtitle;
  final IconData? leading;

  /// A small tag after the title (the "Advanced" mark of Settings rows).
  final String? badge;

  /// Any widget in place of the icon (a flag, for instance).
  final Widget? customLeading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// The little arrow at the end of a tappable row.
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            children: [
              if (customLeading != null) ...[
                customLeading!,
                const SizedBox(width: 12),
              ] else if (leading != null) ...[
                Icon(leading, color: t.tx, size: 22),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (badge == null)
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))
                    else
                      Row(
                        children: [
                          Flexible(
                            child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          ),
                          const SizedBox(width: 8),
                          AppBadge(badge!, tone: BadgeTone.off),
                        ],
                      ),
                    if (subtitle != null) Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              ?trailing,
              if (onTap != null && chevron) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right, // mirrors itself in RTL (matchTextDirection)
                  color: ThemeTokens.navIcon,
                  size: 20,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 6, top: 8, bottom: 6),
    child: Text(
      text,
      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: context.tokens.tx),
    ),
  );
}

/// Standard scrollable sub-page: background + safe area + top bar + content.
class SubPage extends StatelessWidget {
  const SubPage({super.key, required this.title, required this.children, this.trailing});

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ThemedBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
                child: TopBar(title: title, trailing: trailing),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                  children: [
                    for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 14), children[i]],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
