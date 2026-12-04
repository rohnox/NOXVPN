import 'package:flutter/painting.dart';

/// Color tokens of one theme. Every widget reads colors ONLY from here
/// (through [AppColors]); screens contain no fixed colors.
///
/// Values come from the approved design (canvas, themes.css). Button and
/// power-icon colors were adjusted where WCAG contrast was too low
/// (see test/theme_tokens_test.dart).
class ThemeTokens {
  const ThemeTokens({
    required this.id,
    required this.a1,
    required this.a2,
    required this.a3,
    required this.tx,
    required this.tx2,
    required this.tint,
    required this.tint2,
    required this.tint3,
    required this.base,
    required this.base2,
    required this.card,
    required this.hi,
    required this.line,
    required this.line2,
    required this.glow,
    required this.glow2,
    required this.btn1,
    required this.btn2,
    required this.btx,
  });

  /// Stable id stored in settings and in brand.yaml.
  final String id;

  /// Accent ramp: light, mid, deep.
  final Color a1, a2, a3;

  /// Accent text and soft text.
  final Color tx, tx2;

  /// Background tints (top glow, second stop, bottom corner).
  final Color tint, tint2, tint3;

  /// Page background and a slightly lighter base (disc shade, deep surfaces).
  final Color base, base2;

  /// Card surface, highlighted card, hairlines.
  final Color card, hi, line, line2;

  /// Glows behind the cards and primary controls.
  final Color glow, glow2;

  /// Primary button gradient (top, bottom) and its text color.
  final Color btn1, btn2, btx;

  // Shared, theme-independent colors (aligned with the NOX Aurora Dark Glass web palette).
  static const Color text = Color(0xFFF8FAFC);
  static const Color muted = Color(0xFFB8C0D4); // 4.5:1 on every theme's glow (theme_tokens_test)
  static const Color ok = Color(0xFFA4EBCA);
  static const Color warn = Color(0xFFF2D293);
  static const Color err = Color(0xFFF3B9AE);

  /// Bottom bar, tabs not selected (icon, label). Checked for contrast in theme_tokens_test.
  static const Color navIcon = Color(0xFF94A3B8);
  static const Color navLabel = Color(0xFFA8B5CC);

  // Floating connect orb (NOX Deep Blue & Luminous Blue Glass). Theme-independent so state meaning stays unmistakable.
  /// Off: deep ocean frosted glass gradient with luminous blue hairline border and crisp icon.
  static const Color fabOffTop = Color(0xFF0F2044);
  static const Color fabOffBottom = Color(0xFF071229);
  static const Color fabOffBorder = Color(0x6660A5FA);
  static const Color fabIcon = Color(0xFFFFFFFF);
  static const Color fabOnBorder = Color(0x59FFFFFF);
  static const Color fabShadow = Color(0x80020614);
  static const Color pillButtonFill = Color(0x18FFFFFF);

  /// Connected: emerald gradient, halo ring and breathing glow.
  static const Color fabOnTop = Color(0xFF10B981);
  static const Color fabOnBottom = Color(0xFF059669);
  static const Color fabHalo = Color(0x3D10B981);
  static const Color fabGlow = Color(0x7A10B981);

  /// Connecting: NOX signature Deep Blue -> Luminous Sky Blue gradient with ice-blue ring.
  static const Color fabConnTop = Color(0xFF1D4ED8);
  static const Color fabConnBottom = Color(0xFF0EA5E9);
  static const Color fabConnBorder = Color(0x73FFFFFF);
  static const Color fabConnRing = Color(0xFF7DD3FC);
  static const Color fabConnGlow = Color(0x661D4ED8);

  /// Failed ring (warm, short) and the Ping pill.
  static const Color fabFailed = Color(0xFFE8935A);
  static const Color fabPingFill = Color(0xE60B1834);
  static const Color fabPingBorder = Color(0x5238BDF8);

  /// Usage pill on Home: luminous sky-blue outline and deep ocean glass fill.
  static const Color aqua = Color(0xFF7DD3FC);
  static const Color pillFill = Color(0xD90B1834);

  /// Flag cards: crisp sky-blue glass border and deep royal-blue ambient glow.
  static const Color flagBorder = Color(0x4760A5FA);
  static const Color flagGlow = Color(0xFF1D4ED8);

  static ThemeTokens byId(String id) => all.firstWhere((t) => t.id == id, orElse: () => softPurple);

  static final List<ThemeTokens> all = [softPurple, iceBlue, aurora, minimalBlue, minimalYellow, minimalPink, oled];

  static final softPurple = ThemeTokens(
    id: 'softPurple',
    a1: const Color(0xFFD6CBFF),
    a2: const Color(0xFF8566FF),
    a3: const Color(0xFF4825D6),
    tx: const Color(0xFFBBAAFF),
    tx2: const Color(0xFFDCD5F7),
    tint: _c(72, 37, 214, .55),
    tint2: _c(59, 27, 202, .2),
    tint3: _c(47, 40, 91, .75),
    base: const Color(0xFF040405),
    base2: const Color(0xFF110D22),
    card: _c(20, 16, 38, .76),
    hi: _c(72, 37, 214, .34),
    line: _c(170, 150, 255, .13),
    line2: _c(170, 150, 255, .26),
    glow: _c(123, 92, 255, .55),
    glow2: _c(72, 37, 214, .22),
    btn1: const Color(0xFF5B38F2),
    btn2: const Color(0xFF4825D6),
    btx: const Color(0xFFFFFFFF),
  );

  static final iceBlue = ThemeTokens(
    id: 'iceBlue',
    a1: const Color(0xFFE3F6FF),
    a2: const Color(0xFF79C9F2),
    a3: const Color(0xFF2D7DB6),
    tx: const Color(0xFFA6DBF6),
    tx2: const Color(0xFFD4ECF8),
    tint: _c(45, 125, 182, .55),
    tint2: _c(45, 125, 182, .2),
    tint3: _c(30, 60, 90, .7),
    base: const Color(0xFF03060A),
    base2: const Color(0xFF0B1520),
    card: _c(12, 24, 36, .78),
    hi: _c(45, 125, 182, .32),
    line: _c(140, 200, 240, .14),
    line2: _c(140, 200, 240, .26),
    glow: _c(121, 201, 242, .5),
    glow2: _c(45, 125, 182, .2),
    btn1: const Color(0xFF2A79AE),
    btn2: const Color(0xFF2368A0),
    btx: const Color(0xFFFFFFFF),
  );

  static final minimalBlue = ThemeTokens(
    id: 'minimalBlue',
    a1: const Color(0xFFDCE7F6),
    a2: const Color(0xFF8FA9D2),
    a3: const Color(0xFF4A6694),
    tx: const Color(0xFFB7CAE8),
    tx2: const Color(0xFFD6E0EF),
    tint: _c(74, 102, 148, .42),
    tint2: _c(74, 102, 148, .15),
    tint3: _c(40, 52, 74, .6),
    base: const Color(0xFF05070B),
    base2: const Color(0xFF0E141E),
    card: _c(16, 22, 32, .8),
    hi: _c(74, 102, 148, .28),
    line: _c(160, 185, 225, .13),
    line2: _c(160, 185, 225, .24),
    glow: _c(143, 169, 210, .38),
    glow2: _c(74, 102, 148, .16),
    btn1: const Color(0xFF56739F),
    btn2: const Color(0xFF4A6694),
    btx: const Color(0xFFFFFFFF),
  );

  static final minimalYellow = ThemeTokens(
    id: 'minimalYellow',
    a1: const Color(0xFFFFF4D2),
    a2: const Color(0xFFE9C66E),
    a3: const Color(0xFFA8822F),
    tx: const Color(0xFFF1D693),
    tx2: const Color(0xFFEFE3C4),
    tint: _c(168, 130, 47, .38),
    tint2: _c(168, 130, 47, .13),
    tint3: _c(70, 55, 25, .6),
    base: const Color(0xFF070604),
    base2: const Color(0xFF17130A),
    card: _c(30, 25, 14, .78),
    hi: _c(168, 130, 47, .26),
    line: _c(240, 215, 150, .13),
    line2: _c(240, 215, 150, .24),
    glow: _c(233, 198, 110, .42),
    glow2: _c(168, 130, 47, .16),
    btn1: const Color(0xFFEBCB78),
    btn2: const Color(0xFFD9B55A),
    btx: const Color(0xFF1D1606),
  );

  static final minimalPink = ThemeTokens(
    id: 'minimalPink',
    a1: const Color(0xFFFFE3EC),
    a2: const Color(0xFFEA93B1),
    a3: const Color(0xFFA64B6F),
    tx: const Color(0xFFF4B8CC),
    tx2: const Color(0xFFF2DCE4),
    tint: _c(166, 75, 111, .42),
    tint2: _c(166, 75, 111, .15),
    tint3: _c(70, 30, 50, .6),
    base: const Color(0xFF080407),
    base2: const Color(0xFF1A0D14),
    card: _c(32, 16, 25, .78),
    hi: _c(166, 75, 111, .28),
    line: _c(240, 170, 200, .13),
    line2: _c(240, 170, 200, .24),
    glow: _c(234, 147, 177, .42),
    glow2: _c(166, 75, 111, .18),
    btn1: const Color(0xFFB4537A),
    btn2: const Color(0xFFA64B6F),
    btx: const Color(0xFFFFFFFF),
  );

  /// NOX Deep Blue & Luminous Blue Gradient Glass palette (#040A18 / #0A1836 + Royal Blue #1D4ED8 & Sky Blue #38BDF8).
  static final aurora = ThemeTokens(
    id: 'aurora',
    a1: const Color(0xFFE0F2FE),
    a2: const Color(0xFF7DD3FC),
    a3: const Color(0xFF3B82F6),
    tx: const Color(0xFF7DD3FC),
    tx2: const Color(0xFFDBEAFE),
    tint: _c(29, 78, 216, .36),
    tint2: _c(29, 78, 216, .14),
    tint3: _c(56, 189, 248, .24),
    base: const Color(0xFF040A18),
    base2: const Color(0xFF0A1836),
    card: _c(11, 24, 52, .76),
    hi: _c(29, 78, 216, .30),
    line: _c(147, 197, 253, .12),
    line2: _c(56, 189, 248, .32),
    glow: _c(29, 78, 216, .50),
    glow2: _c(56, 189, 248, .26),
    btn1: const Color(0xFF1D4ED8),
    btn2: const Color(0xFF0369A1),
    btx: const Color(0xFFFFFFFF),
  );

  static final oled = ThemeTokens(
    id: 'oled',
    a1: const Color(0xFFFFFFFF),
    a2: const Color(0xFFC9CCD6),
    a3: const Color(0xFF6E7382),
    tx: const Color(0xFFE3E5EC),
    tx2: const Color(0xFFD9DBE2),
    tint: const Color(0x00000000),
    tint2: const Color(0x00000000),
    tint3: const Color(0x00000000),
    base: const Color(0xFF000000),
    base2: const Color(0xFF0A0A0C),
    card: const Color(0xFF0B0B0D),
    hi: const Color(0xFF141418),
    line: _c(255, 255, 255, .08),
    line2: _c(255, 255, 255, .16),
    glow: _c(255, 255, 255, .2),
    glow2: _c(255, 255, 255, .05),
    btn1: const Color(0xFFF2F3F6),
    btn2: const Color(0xFFD8DAE0),
    btx: const Color(0xFF0A0A0C),
  );
}

Color _c(int r, int g, int b, double a) => Color.fromRGBO(r, g, b, a);
