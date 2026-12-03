import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/tokens.dart';
import '../l10n/gen/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
}

/// Page background: two soft radial tints over the theme base color.
class ThemedBackground extends StatelessWidget {
  const ThemedBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(color: t.base),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -1.15),
                radius: 1.25,
                colors: [t.tint, t.tint2, t.tint2.withValues(alpha: 0)],
                stops: const [0, .42, .75],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(1.2, 1.15),
                radius: .95,
                colors: [t.tint3, t.tint3.withValues(alpha: 0)],
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Rounded surface used for every card.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.highlighted = false, this.padding, this.onTap});

  final Widget child;
  final bool highlighted;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final radius = BorderRadius.circular(22);
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          color: highlighted ? null : t.card,
          gradient: highlighted
              ? LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [t.hi, t.card],
                  stops: const [0, .68],
                )
              : null,
          border: Border.all(color: highlighted ? t.line2 : t.line),
          boxShadow: [
            BoxShadow(
              color: highlighted ? t.glow2.withValues(alpha: .36) : const Color(0x40000000),
              blurRadius: highlighted ? 24 : 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 15), child: child),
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
    final r = BorderRadius.circular(small ? 12 : 16);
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
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [t.btn1, t.btn2],
              ),
              boxShadow: [BoxShadow(color: t.glow2, blurRadius: 28, offset: const Offset(0, 10))],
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
    final r = BorderRadius.circular(small ? 12 : 16);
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
            border: Border.all(color: t.line2),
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
    final (bg, fg) = switch (tone) {
      BadgeTone.accent => (t.hi, t.tx),
      BadgeTone.ok => (const Color(0x24A4EBCA), ThemeTokens.ok),
      BadgeTone.warn => (const Color(0x29E6B45A), ThemeTokens.warn),
      BadgeTone.off => (const Color(0x24A096BE), const Color(0xFFB9B3CF)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700, height: 1.5),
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
