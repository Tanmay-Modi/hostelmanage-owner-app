import 'dart:ui' show FontVariation;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../shared/ui/hm_core.dart' show HmIcon;

/// Hostel Manage design tokens.
///
/// Every value in this file is copied from the approved prototype
/// (`hostel-manage-ios-premium-prototype.html`, the `:root` and
/// `[data-theme="dark"]` blocks plus component rules). Change them only with
/// design approval.

// ─── Motion ────────────────────────────────────────────────────────────────
// --ease: cubic-bezier(.2,.8,.2,1)   --spring: cubic-bezier(.32,.72,0,1)
const kEase = Cubic(0.2, 0.8, 0.2, 1);
const kSpring = Cubic(0.32, 0.72, 0, 1);

class AppDurations {
  const AppDurations._();
  static const pushIn = Duration(milliseconds: 340); // .screen.enter
  static const pushOut = Duration(milliseconds: 300); // .screen.leave
  static const fadeIn = Duration(milliseconds: 220); // .screen.fade
  static const press = Duration(milliseconds: 140); // .pressable / .btn
  static const tabPill = Duration(milliseconds: 350); // #tabbar .t-pill
  static const tabIcon = Duration(milliseconds: 250); // #tabbar .ic
  static const tabbarHide = Duration(milliseconds: 300); // #tabbar.hidden
  static const sheet = Duration(milliseconds: 380); // .sheet
  static const scrim = Duration(milliseconds: 300); // .scrim
  static const dialog = Duration(milliseconds: 240); // .dialog
  static const toastIn = Duration(milliseconds: 320);
  static const toastOut = Duration(milliseconds: 220);
  static const toastHold = Duration(milliseconds: 3200);

  /// Error and warning toasts stay longer, and long messages longer still
  /// (~60ms a character), so there is time to read them. Capped at 10s; a tap
  /// dismisses a toast early.
  static Duration toastHoldFor(String msg, {required bool important}) {
    if (!important) return toastHold;
    final ms = (msg.length * 60).clamp(5000, 10000);
    return Duration(milliseconds: ms);
  }
  static const shimmer = Duration(milliseconds: 1100);
  static const bar = Duration(milliseconds: 900); // .bar > i / .stackbar i
  static const chartBar = Duration(milliseconds: 800);
  static const chartLine = Duration(milliseconds: 1200);
  static const ring = Duration(milliseconds: 1100);
  static const count = Duration(milliseconds: 800); // animateNumbers
  static const theme = Duration(milliseconds: 300);
  static const seg = Duration(milliseconds: 280);
  static const toggle = Duration(milliseconds: 250);
  static const topbar = Duration(milliseconds: 200);
  static const stagger = Duration(milliseconds: 380);
  static const shake = Duration(milliseconds: 400);
}

// Kept for older call sites.
const kPushIn = AppDurations.pushIn;
const kPushOut = AppDurations.pushOut;
const kFadeIn = AppDurations.fadeIn;
const kSheetDuration = AppDurations.sheet;

// ─── Radius ────────────────────────────────────────────────────────────────
class AppRadius {
  const AppRadius._();
  static const xs = 10.0;
  static const sm = 14.0;
  static const md = 18.0;
  static const lg = 24.0;
  static const xl = 28.0;
  static const xxl = 34.0;
  static const pill = 999.0;
}

class AppSpacing {
  const AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

// ─── Shadows ───────────────────────────────────────────────────────────────
/// Converts a CSS `box-shadow` into a Flutter [BoxShadow] that renders the
/// same. CSS blur radius B is a Gaussian with sigma B/2; Flutter's
/// `blurRadius` r maps to sigma r*0.57735+0.5, so r is solved from that.
BoxShadow cssShadow(double x, double y, double blur, double spread, Color color) {
  final r = blur <= 0 ? 0.0 : ((blur / 2) - 0.5) / 0.57735;
  return BoxShadow(color: color, offset: Offset(x, y), blurRadius: r < 0 ? 0 : r, spreadRadius: spread);
}

class AppShadows {
  const AppShadows._();
  // --sh-1: 0 2px 10px -4px rgba(110,65,30,.10),0 0 0 1px rgba(110,65,30,.045)
  static final sh1 = [cssShadow(0, 2, 10, -4, const Color.fromRGBO(110, 65, 30, .10)), cssShadow(0, 0, 0, 1, const Color.fromRGBO(110, 65, 30, .045))];
  // --sh-2: 0 14px 34px -14px rgba(110,65,30,.22),0 0 0 1px rgba(110,65,30,.05)
  static final sh2 = [cssShadow(0, 14, 34, -14, const Color.fromRGBO(110, 65, 30, .22)), cssShadow(0, 0, 0, 1, const Color.fromRGBO(110, 65, 30, .05))];
  // --sh-3: 0 28px 60px -22px rgba(70,40,20,.35)
  static final sh3 = [cssShadow(0, 28, 60, -22, const Color.fromRGBO(70, 40, 20, .35))];
  // dark --sh-1 / --sh-2
  static final sh1Dark = [cssShadow(0, 0, 0, 1, const Color.fromRGBO(255, 235, 215, .06))];
  static final sh2Dark = [cssShadow(0, 14, 30, -12, const Color.fromRGBO(0, 0, 0, .6)), cssShadow(0, 0, 0, 1, const Color.fromRGBO(255, 235, 215, .07))];
  // .btn-primary: 0 10px 22px -10px rgba(191,78,30,.65)
  static final btnPrimary = [cssShadow(0, 10, 22, -10, const Color.fromRGBO(191, 78, 30, .65))];
  // .hero: 0 18px 40px -22px rgba(191,78,30,.45)
  static final hero = [cssShadow(0, 18, 40, -22, const Color.fromRGBO(191, 78, 30, .45))];
  // .chip.on: 0 6px 14px -8px rgba(191,78,30,.7)
  static final chipOn = [cssShadow(0, 6, 14, -8, const Color.fromRGBO(191, 78, 30, .7))];
  // .seg-pill: 0 2px 6px rgba(90,55,25,.14)
  static final segPill = [cssShadow(0, 2, 6, 0, const Color.fromRGBO(90, 55, 25, .14))];
  // .toggle .th: 0 2px 6px rgba(0,0,0,.2)
  static final toggleThumb = [cssShadow(0, 2, 6, 0, const Color.fromRGBO(0, 0, 0, .2))];
  // .logo: 0 10px 24px -10px rgba(191,78,30,.75) (+ inset highlight drawn separately)
  static final logo = [cssShadow(0, 10, 24, -10, const Color.fromRGBO(191, 78, 30, .75))];
  // #tabbar: 0 14px 34px -12px rgba(110,65,30,.28),0 0 0 1px var(--hair)
  static List<BoxShadow> tabbar(Color hair) => [cssShadow(0, 14, 34, -12, const Color.fromRGBO(110, 65, 30, .28)), cssShadow(0, 0, 0, 1, hair)];

  static List<BoxShadow> get card => sh1;
  static List<BoxShadow> get raised => sh2;
}

// ─── Typography ────────────────────────────────────────────────────────────
/// Browsers render the prototype with Google Fonts' static instances
/// (400–900), so CSS weights in between snap per the CSS font-matching rules:
/// 550→600, 650→700, 750→800, 780→800. We reproduce that snapping.
double snapWeight(double w) {
  if (w <= 400) return 400;
  if (w <= 500) return w <= 450 ? 400 : 500;
  const steps = [600.0, 700.0, 800.0, 900.0];
  for (final s in steps) {
    if (s >= w) return s;
  }
  return 900;
}

FontWeight _fw(double w) => FontWeight.values[((w / 100).round() - 1).clamp(0, 8)];

/// Nunito text style. [w] accepts CSS numeric weights (e.g. 650); [ls] is
/// letter-spacing in em, as written in the CSS.
TextStyle hmText(
  double size, {
  double w = 400,
  Color? color,
  double? ls,
  double? height,
  TextDecoration? decoration,
  bool tabular = false,
}) {
  final sw = snapWeight(w);
  return TextStyle(
    fontFamily: 'Nunito',
    fontSize: size,
    fontWeight: _fw(sw),
    fontVariations: [FontVariation('wght', sw)],
    color: color,
    letterSpacing: ls == null ? null : ls * size,
    height: height,
    decoration: decoration,
    decorationColor: color,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

/// Legacy helper kept for existing call sites.
TextStyle nunito({
  double fontSize = 15,
  FontWeight fontWeight = FontWeight.w400,
  Color? color,
  double? letterSpacing,
  double? height,
  TextDecoration? decoration,
}) {
  final s = hmText(fontSize, w: fontWeight.value.toDouble(), color: color, height: height, decoration: decoration);
  return letterSpacing == null ? s : s.copyWith(letterSpacing: letterSpacing);
}

// ─── Palette (light + dark) ────────────────────────────────────────────────
@immutable
class HmPalette extends ThemeExtension<HmPalette> {
  const HmPalette({
    required this.isDark,
    required this.primary,
    required this.primaryStrong,
    required this.primaryBtn,
    required this.primarySoft,
    required this.primaryInk,
    required this.peach,
    required this.peach2,
    required this.butter,
    required this.mint,
    required this.sky,
    required this.blush,
    required this.lilac,
    required this.blue,
    required this.blueSoft,
    required this.navy,
    required this.navy2,
    required this.bg,
    required this.card,
    required this.card2,
    required this.sunken,
    required this.text,
    required this.text2,
    required this.text3,
    required this.border,
    required this.hair,
    required this.success,
    required this.successFill,
    required this.successSoft,
    required this.warning,
    required this.warningFill,
    required this.warningSoft,
    required this.danger,
    required this.dangerFill,
    required this.dangerSoft,
    required this.info,
    required this.infoSoft,
    required this.violet,
    required this.violetSoft,
    required this.teal,
    required this.tealSoft,
    required this.tabbarBg,
    required this.glass,
    required this.overlay,
    required this.sh1,
    required this.sh2,
    required this.sh3,
    required this.searchBg,
    required this.segPill,
    required this.toggleTrack,
    required this.toastBg,
    required this.toastFg,
    required this.btnDarkBg,
    required this.btnDarkFg,
    required this.heroGrid,
    required this.heroStat,
    required this.chipOnCnt,
    required this.avatarBg,
    required this.avatarFg,
  });

  final bool isDark;
  final Color primary, primaryStrong, primaryBtn, primarySoft, primaryInk;
  final Color peach, peach2, butter, mint, sky, blush, lilac, blue, blueSoft, navy, navy2;
  final Color bg, card, card2, sunken, text, text2, text3, border, hair;
  final Color success, successFill, successSoft, warning, warningFill, warningSoft;
  final Color danger, dangerFill, dangerSoft, info, infoSoft, violet, violetSoft, teal, tealSoft;
  final Color tabbarBg, glass, overlay;
  final List<BoxShadow> sh1, sh2, sh3;
  final Color searchBg, segPill, toggleTrack, toastBg, toastFg, btnDarkBg, btnDarkFg, heroGrid, heroStat, chipOnCnt;
  final List<Color> avatarBg, avatarFg;

  static final light = HmPalette(
    isDark: false,
    primary: const Color(0xFFB4461A),
    primaryStrong: const Color(0xFF8F3714),
    primaryBtn: const Color(0xFFBF4E1E),
    primarySoft: const Color(0xFFFCE9DC),
    primaryInk: const Color(0xFF8F3714),
    peach: const Color(0xFFFFE9DA),
    peach2: const Color(0xFFFFDCC4),
    butter: const Color(0xFFFFF3D6),
    mint: const Color(0xFFE3F4EA),
    sky: const Color(0xFFE6F0F7),
    blush: const Color(0xFFFBE7EC),
    lilac: const Color(0xFFF1E9F6),
    blue: const Color(0xFF2F6690),
    blueSoft: const Color(0xFFE6F0F7),
    navy: const Color(0xFF2B1D14),
    navy2: const Color(0xFF3B2A1F),
    bg: const Color(0xFFFBF6F0),
    card: const Color(0xFFFFFFFF),
    card2: const Color(0xFFFDF8F3),
    sunken: const Color(0xFFF4ECE2),
    text: const Color(0xFF2B1D14),
    text2: const Color(0xFF6B5A4E),
    text3: const Color(0xFF8C7A6C),
    border: const Color(0xFFEBDFD2),
    hair: const Color.fromRGBO(90, 55, 25, .08),
    success: const Color(0xFF1E7149),
    successFill: const Color(0xFF3FA36B),
    successSoft: const Color(0xFFE3F4EA),
    warning: const Color(0xFF9A520A),
    warningFill: const Color(0xFFEFA43A),
    warningSoft: const Color(0xFFFFF1D9),
    danger: const Color(0xFFB42318),
    dangerFill: const Color(0xFFE0574D),
    dangerSoft: const Color(0xFFFDEBE8),
    info: const Color(0xFF2F6690),
    infoSoft: const Color(0xFFE6F0F7),
    violet: const Color(0xFF7F3F70),
    violetSoft: const Color(0xFFF6E8F2),
    teal: const Color(0xFF1F6F69),
    tealSoft: const Color(0xFFE2F3F1),
    tabbarBg: const Color.fromRGBO(255, 255, 255, .9),
    glass: const Color.fromRGBO(255, 255, 255, .7),
    overlay: const Color.fromRGBO(43, 29, 20, .36),
    sh1: AppShadows.sh1,
    sh2: AppShadows.sh2,
    sh3: AppShadows.sh3,
    searchBg: const Color(0xFFF4ECE2),
    segPill: const Color(0xFFFFFFFF),
    toggleTrack: const Color(0xFFE2D6C9),
    toastBg: const Color(0xFF2B1D14),
    toastFg: const Color(0xFFFFFFFF),
    btnDarkBg: const Color(0xFF2B1D14),
    btnDarkFg: const Color(0xFFFFFFFF),
    heroGrid: const Color.fromRGBO(255, 255, 255, .35),
    heroStat: const Color.fromRGBO(255, 255, 255, .62),
    chipOnCnt: const Color.fromRGBO(255, 255, 255, .18),
    avatarBg: const [Color(0xFFFCE3D3), Color(0xFFE2EEF6), Color(0xFFDFF1E6), Color(0xFFFFEBC7), Color(0xFFF9E1E7), Color(0xFFEEE3F4), Color(0xFFDDF1EE), Color(0xFFF6E6DA)],
    avatarFg: const [Color(0xFF8F3714), Color(0xFF2F5A7D), Color(0xFF1E6B44), Color(0xFF86500F), Color(0xFF8C2F47), Color(0xFF6A3A7E), Color(0xFF1E6660), Color(0xFF7A4A2A)],
  );

  static final dark = HmPalette(
    isDark: true,
    primary: const Color(0xFFF2956A),
    primaryStrong: const Color(0xFFF7B08E),
    primaryBtn: const Color(0xFFC4531F),
    primarySoft: const Color.fromRGBO(242, 149, 106, .15),
    primaryInk: const Color(0xFFF7B08E),
    peach: const Color(0xFF3A251A),
    peach2: const Color(0xFF4A2E1F),
    butter: const Color(0xFF3A2F18),
    mint: const Color(0xFF1C3326),
    sky: const Color(0xFF1B2C38),
    blush: const Color(0xFF3A2026),
    lilac: const Color(0xFF30233A),
    blue: const Color(0xFF9CC3E0),
    blueSoft: const Color.fromRGBO(110, 160, 200, .15),
    navy: const Color(0xFFF6EEE6),
    navy2: const Color(0xFFE9DCCF),
    bg: const Color(0xFF16110D),
    card: const Color(0xFF211913),
    card2: const Color(0xFF29201A),
    sunken: const Color(0xFF1C1511),
    text: const Color(0xFFF6EEE6),
    text2: const Color(0xFFC4B4A6),
    text3: const Color(0xFFA08E80),
    border: const Color(0xFF3B2F26),
    hair: const Color.fromRGBO(255, 235, 215, .08),
    success: const Color(0xFF7DD3A0),
    successFill: const Color(0xFF3FA36B),
    successSoft: const Color.fromRGBO(63, 163, 107, .16),
    warning: const Color(0xFFF6C46E),
    warningFill: const Color(0xFFEFA43A),
    warningSoft: const Color.fromRGBO(239, 164, 58, .15),
    danger: const Color(0xFFF59A90),
    dangerFill: const Color(0xFFE0574D),
    dangerSoft: const Color.fromRGBO(224, 87, 77, .16),
    info: const Color(0xFF9CC3E0),
    infoSoft: const Color.fromRGBO(110, 160, 200, .15),
    violet: const Color(0xFFE0A9D3),
    violetSoft: const Color.fromRGBO(180, 100, 160, .16),
    teal: const Color(0xFF7FD6CC),
    tealSoft: const Color.fromRGBO(40, 150, 140, .16),
    tabbarBg: const Color.fromRGBO(33, 25, 19, .92),
    glass: const Color.fromRGBO(255, 235, 215, .09),
    overlay: const Color.fromRGBO(0, 0, 0, .55),
    sh1: AppShadows.sh1Dark,
    sh2: AppShadows.sh2Dark,
    sh3: AppShadows.sh3,
    searchBg: const Color(0xFF241B15),
    segPill: const Color(0xFF3A2D24),
    toggleTrack: const Color(0xFF4A3B30),
    toastBg: const Color(0xFFF6EEE6),
    toastFg: const Color(0xFF2B1D14),
    btnDarkBg: const Color(0xFFF6EEE6),
    btnDarkFg: const Color(0xFF2B1D14),
    heroGrid: const Color.fromRGBO(255, 255, 255, .04),
    heroStat: const Color.fromRGBO(255, 255, 255, .06),
    chipOnCnt: const Color.fromRGBO(255, 255, 255, .2),
    avatarBg: const [Color(0xFF5A2E1B), Color(0xFF23415A), Color(0xFF1D4A33), Color(0xFF5A3E12), Color(0xFF5A2333), Color(0xFF45284F), Color(0xFF1D4A46), Color(0xFF4F3322)],
    avatarFg: const [Color(0xFFFCE3D3), Color(0xFFE2EEF6), Color(0xFFDFF1E6), Color(0xFFFFEBC7), Color(0xFFF9E1E7), Color(0xFFEEE3F4), Color(0xFFDDF1EE), Color(0xFFF6E6DA)],
  );

  @override
  HmPalette copyWith() => this;

  @override
  HmPalette lerp(ThemeExtension<HmPalette>? other, double t) {
    if (other is! HmPalette) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> cl(List<Color> a, List<Color> b) => [for (var i = 0; i < a.length; i++) c(a[i], b[i])];
    List<BoxShadow> sl(List<BoxShadow> a, List<BoxShadow> b) => BoxShadow.lerpList(a, b, t)!;
    return HmPalette(
      isDark: t < .5 ? isDark : other.isDark,
      primary: c(primary, other.primary),
      primaryStrong: c(primaryStrong, other.primaryStrong),
      primaryBtn: c(primaryBtn, other.primaryBtn),
      primarySoft: c(primarySoft, other.primarySoft),
      primaryInk: c(primaryInk, other.primaryInk),
      peach: c(peach, other.peach),
      peach2: c(peach2, other.peach2),
      butter: c(butter, other.butter),
      mint: c(mint, other.mint),
      sky: c(sky, other.sky),
      blush: c(blush, other.blush),
      lilac: c(lilac, other.lilac),
      blue: c(blue, other.blue),
      blueSoft: c(blueSoft, other.blueSoft),
      navy: c(navy, other.navy),
      navy2: c(navy2, other.navy2),
      bg: c(bg, other.bg),
      card: c(card, other.card),
      card2: c(card2, other.card2),
      sunken: c(sunken, other.sunken),
      text: c(text, other.text),
      text2: c(text2, other.text2),
      text3: c(text3, other.text3),
      border: c(border, other.border),
      hair: c(hair, other.hair),
      success: c(success, other.success),
      successFill: c(successFill, other.successFill),
      successSoft: c(successSoft, other.successSoft),
      warning: c(warning, other.warning),
      warningFill: c(warningFill, other.warningFill),
      warningSoft: c(warningSoft, other.warningSoft),
      danger: c(danger, other.danger),
      dangerFill: c(dangerFill, other.dangerFill),
      dangerSoft: c(dangerSoft, other.dangerSoft),
      info: c(info, other.info),
      infoSoft: c(infoSoft, other.infoSoft),
      violet: c(violet, other.violet),
      violetSoft: c(violetSoft, other.violetSoft),
      teal: c(teal, other.teal),
      tealSoft: c(tealSoft, other.tealSoft),
      tabbarBg: c(tabbarBg, other.tabbarBg),
      glass: c(glass, other.glass),
      overlay: c(overlay, other.overlay),
      sh1: sl(sh1, other.sh1),
      sh2: sl(sh2, other.sh2),
      sh3: sl(sh3, other.sh3),
      searchBg: c(searchBg, other.searchBg),
      segPill: c(segPill, other.segPill),
      toggleTrack: c(toggleTrack, other.toggleTrack),
      toastBg: c(toastBg, other.toastBg),
      toastFg: c(toastFg, other.toastFg),
      btnDarkBg: c(btnDarkBg, other.btnDarkBg),
      btnDarkFg: c(btnDarkFg, other.btnDarkFg),
      heroGrid: c(heroGrid, other.heroGrid),
      heroStat: c(heroStat, other.heroStat),
      chipOnCnt: c(chipOnCnt, other.chipOnCnt),
      avatarBg: cl(avatarBg, other.avatarBg),
      avatarFg: cl(avatarFg, other.avatarFg),
    );
  }
}

extension HmThemeX on BuildContext {
  HmPalette get c => Theme.of(this).extension<HmPalette>() ?? HmPalette.light;
}

/// Light-theme constants, kept for code that has no BuildContext.
class AppColors {
  const AppColors._();
  static const primary = Color(0xFFB4461A);
  static const primaryStrong = Color(0xFF8F3714);
  static const primaryBtn = Color(0xFFBF4E1E);
  static const primarySoft = Color(0xFFFCE9DC);
  static const primaryInk = Color(0xFF8F3714);
  static const peach = Color(0xFFFFE9DA);
  static const peach2 = Color(0xFFFFDCC4);
  static const butter = Color(0xFFFFF3D6);
  static const mint = Color(0xFFE3F4EA);
  static const sky = Color(0xFFE6F0F7);
  static const blush = Color(0xFFFBE7EC);
  static const lilac = Color(0xFFF1E9F6);
  static const background = Color(0xFFFBF6F0);
  static const card = Color(0xFFFFFFFF);
  static const card2 = Color(0xFFFDF8F3);
  static const sunken = Color(0xFFF4ECE2);
  static const text = Color(0xFF2B1D14);
  static const text2 = Color(0xFF6B5A4E);
  static const text3 = Color(0xFF8C7A6C);
  static const border = Color(0xFFEBDFD2);
  static const hair = Color.fromRGBO(90, 55, 25, .08);
  static const success = Color(0xFF1E7149);
  static const successFill = Color(0xFF3FA36B);
  static const successSoft = Color(0xFFE3F4EA);
  static const warning = Color(0xFF9A520A);
  static const warningFill = Color(0xFFEFA43A);
  static const warningSoft = Color(0xFFFFF1D9);
  static const danger = Color(0xFFB42318);
  static const dangerFill = Color(0xFFE0574D);
  static const dangerSoft = Color(0xFFFDEBE8);
  static const info = Color(0xFF2F6690);
  static const infoSoft = Color(0xFFE6F0F7);
  static const violet = Color(0xFF7F3F70);
  static const violetSoft = Color(0xFFF6E8F2);
  static const teal = Color(0xFF1F6F69);
  static const tealSoft = Color(0xFFE2F3F1);
  static const textPrimary = text;
  static const textSecondary = text2;
  static const surface = card;
}

// ─── ThemeData ─────────────────────────────────────────────────────────────
class AppTheme {
  const AppTheme._();

  static ThemeData get lightTheme => _build(HmPalette.light);
  static ThemeData get darkTheme => _build(HmPalette.dark);

  static ThemeData _build(HmPalette p) {
    final brightness = p.isDark ? Brightness.dark : Brightness.light;
    final body = hmText(15, color: p.text, height: 1.45);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Nunito',
      extensions: [p],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: p.primary,
        onPrimary: Colors.white,
        secondary: p.primaryBtn,
        onSecondary: Colors.white,
        error: p.dangerFill,
        onError: Colors.white,
        surface: p.card,
        onSurface: p.text,
      ),
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      // No Material ink ripples: the prototype uses scale/background press states.
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      hoverColor: Colors.transparent,
      textSelectionTheme: TextSelectionThemeData(cursorColor: p.primary, selectionColor: p.primarySoft, selectionHandleColor: p.primary),
      cupertinoOverrideTheme: CupertinoThemeData(primaryColor: p.primary, brightness: brightness),
      textTheme: TextTheme(bodyMedium: body, bodyLarge: body, bodySmall: hmText(13, color: p.text2), titleMedium: hmText(16, w: 600, color: p.text), labelLarge: hmText(15, w: 700, color: p.text)),
      dividerTheme: DividerThemeData(color: p.hair, space: 1, thickness: 1),
      // ── Legacy Material widgets, styled to match the prototype ──────────
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: hmText(17, w: 700, color: p.text),
        iconTheme: IconThemeData(color: p.primary, size: 22),
        actionsIconTheme: IconThemeData(color: p.primary, size: 22),
      ),
      iconTheme: IconThemeData(color: p.text2, size: 20),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => HmIcon('left', size: 26, sw: 2.2, color: p.primary),
        closeButtonIconBuilder: (_) => HmIcon('x', size: 22, sw: 2.2, color: p.primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.card,
        isDense: false,
        contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: hmText(15, w: 600, color: p.text2),
        floatingLabelStyle: hmText(14, w: 600, color: p.text2),
        hintStyle: hmText(16, color: p.text3),
        helperStyle: hmText(12.5, color: p.text2),
        errorStyle: hmText(13, w: 500, color: p.danger),
        prefixIconColor: p.text2,
        suffixIconColor: p.text2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: p.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: p.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: p.primary, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: p.dangerFill, width: 1.5)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: p.dangerFill, width: 2)),
        disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: p.hair)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primaryBtn,
          foregroundColor: Colors.white,
          disabledBackgroundColor: p.primaryBtn.withValues(alpha: .45),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: const StadiumBorder(),
          textStyle: hmText(15, w: 750),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primaryBtn,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          textStyle: hmText(15, w: 750),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: p.card,
          foregroundColor: p.text,
          side: BorderSide(color: p.border),
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: const StadiumBorder(),
          textStyle: hmText(15, w: 700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: p.primary, textStyle: hmText(15, w: 700), shape: const StadiumBorder()),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.primaryBtn,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: const CircleBorder(),
      ),
      cardTheme: CardThemeData(
        color: p.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.text2,
        textColor: p.text,
        titleTextStyle: hmText(15, w: 700, color: p.text),
        subtitleTextStyle: hmText(13, color: p.text2),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? const Color(0xFF3FA36B) : p.toggleTrack),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.primaryBtn : Colors.transparent),
        side: BorderSide(color: p.text3, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
      radioTheme: RadioThemeData(fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.primaryBtn : p.text3)),
      chipTheme: ChipThemeData(
        backgroundColor: p.card,
        selectedColor: p.btnDarkBg,
        labelStyle: hmText(14, w: 600, color: p.text),
        secondaryLabelStyle: hmText(14, w: 600, color: p.btnDarkFg),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        showCheckmark: false,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.text,
        unselectedLabelColor: p.text2,
        labelStyle: hmText(14, w: 700),
        unselectedLabelStyle: hmText(14, w: 600),
        indicatorColor: p.primary,
        dividerColor: p.hair,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        titleTextStyle: hmText(18, w: 700, color: p.text),
        contentTextStyle: hmText(15, color: p.text2, height: 1.45),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.border,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.toastBg,
        contentTextStyle: hmText(14, w: 600, color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        elevation: 0,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.primaryBtn, linearTrackColor: p.hair, circularTrackColor: Colors.transparent),
      popupMenuTheme: PopupMenuThemeData(
        color: p.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: hmText(15, w: 600, color: p.text),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: p.peach,
        headerForegroundColor: p.text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
      timePickerTheme: TimePickerThemeData(backgroundColor: p.card, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
      dropdownMenuTheme: DropdownMenuThemeData(textStyle: hmText(16, color: p.text)),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
    );
  }
}
