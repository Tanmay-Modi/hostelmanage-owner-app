import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Brand + semantic color tokens — matches the "Hostel Manage iOS Premium"
/// design prototype (warm terracotta palette, soft off-white surfaces)
/// instead of a generic Material blue, so the app reads as its own product.
/// Every screen should reference these instead of raw `Colors.*` literals.
class AppColors {
  const AppColors._();

  static const primary = Color(0xFFB4461A);
  static const primaryDark = Color(0xFF8F3714); // "primary-strong" in the prototype
  static const primarySoft = Color(0xFFFCE9DC);
  static const primaryBtn = Color(0xFFBF4E1E); // slightly brighter, solid-button fill
  static const primaryInk = Color(0xFF8F3714); // text/icon color sitting on `primarySoft`/glass chips

  // Neutral scale (background → text), lightest to darkest.
  static const background = Color(0xFFFBF6F0);
  static const surface = Colors.white;
  static const surface2 = Color(0xFFFDF8F3); // "card-2" — slightly tinted surface
  static const sunken = Color(0xFFF4ECE2); // recessed/track backgrounds (toggles, progress tracks)
  static const border = Color(0xFFEBDFD2);
  static const hairline = Color(0x145A3719); // rgba(90,55,25,.08) divider
  static const textPrimary = Color(0xFF2B1D14);
  static const textSecondary = Color(0xFF6B5A4E);
  static const textTertiary = Color(0xFF8C7A6C); // placeholders, least-emphasis labels

  // Semantic status colors — StatusChip and any status-driven UI should use these.
  // The plain `success`/`warning`/`danger` are text/icon-on-soft-bg colors; the
  // `*Fill` variants are the stronger, solid version used on stat-bars/rings/badges.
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

  // Extra soft tint backgrounds used by icon chips (IconTile), hero gradients,
  // and category/avatar coloring — gives each module/person a distinct but
  // harmonious accent instead of one repeated primary color everywhere.
  static const peach = Color(0xFFFFE9DA);
  static const peach2 = Color(0xFFFFDCC4);
  static const butter = Color(0xFFFFF3D6);
  static const mint = Color(0xFFE3F4EA);
  static const sky = Color(0xFFE6F0F7);
  static const blush = Color(0xFFFBE7EC);
  static const lilac = Color(0xFFF1E9F6);
  static const violet = Color(0xFF7F3F70);
  static const violetSoft = Color(0xFFF6E8F2);
  static const teal = Color(0xFF1F6F69);
  static const tealSoft = Color(0xFFE2F3F1);
  static const blue = Color(0xFF2F6690); // alias of `info` — kept for existing call sites
  static const blueSoft = Color(0xFFE6F0F7); // alias of `infoSoft`

  // `--glass` — translucent overlay for icon chips sitting on top of a
  // tinted/gradient background (e.g. the hero card, Needs Attention tiles).
  static const glass = Color(0xB3FFFFFF); // rgba(255,255,255,.7)

  // `--navy` — the "dark" solid button variant's background (inverts in dark theme).
  static const navy = Color(0xFF2B1D14);

  // `--tabbar-bg` — floating tab bar's translucent backdrop (behind a blur).
  static const tabbarBg = Color(0xE6FFFFFF); // rgba(255,255,255,.90)

  // `--overlay` — scrim behind sheets/dialogs.
  static const overlay = Color(0x5C2B1D14); // rgba(43,29,20,.36)

  // Segmented-control sliding pill, search-field fill, toggle-off track.
  static const segPill = Color(0xFFFFFFFF);
  static const searchBg = Color(0xFFF4ECE2);
  static const toggleOff = Color(0xFFE2D6C9);

  // Hero-card's own glass tones (distinct alpha from the general `glass` token).
  static const heroStat = Color(0x9EFFFFFF);
  static const heroCircle = Color(0x59FFFFFF);

  // Toast pill background/foreground (inverted from the page's own bg/text).
  static const toastBg = Color(0xFF2B1D14);
  static const toastFg = Color(0xFFFFFFFF);
}

/// Dark-theme counterpart of [AppColors] — copied value-for-value from the
/// design spec's dark palette (not independently recomputed), so dark mode
/// actually matches the prototype instead of just "looking plausible".
class AppColorsDark {
  const AppColorsDark._();

  static const primary = Color(0xFFF2956A);
  static const primaryDark = Color(0xFFF7B08E); // "primary-strong"
  static const primarySoft = Color(0x26F2956A); // rgba(242,149,106,.15)
  static const primaryBtn = Color(0xFFC4531F);
  static const primaryInk = Color(0xFFF7B08E);

  static const background = Color(0xFF16110D);
  static const surface = Color(0xFF211913);
  static const surface2 = Color(0xFF29201A);
  static const sunken = Color(0xFF1C1511);
  static const border = Color(0xFF3B2F26);
  static const hairline = Color(0x14FFEBD7); // rgba(255,235,215,.08)
  static const textPrimary = Color(0xFFF6EEE6);
  static const textSecondary = Color(0xFFC4B4A6);
  static const textTertiary = Color(0xFFA08E80);

  static const success = Color(0xFF7DD3A0);
  static const successFill = Color(0xFF3FA36B); // same as light
  static const successSoft = Color(0x293FA36B); // rgba(63,163,107,.16)
  static const warning = Color(0xFFF6C46E);
  static const warningFill = Color(0xFFEFA43A); // same as light
  static const warningSoft = Color(0x26EFA43A); // rgba(239,164,58,.15)
  static const danger = Color(0xFFF59A90);
  static const dangerFill = Color(0xFFE0574D); // same as light
  static const dangerSoft = Color(0x29E0574D); // rgba(224,87,77,.16)
  static const info = Color(0xFF9CC3E0);
  static const infoSoft = Color(0x266EA0C8); // rgba(110,160,200,.15)

  static const peach = Color(0xFF3A251A);
  static const peach2 = Color(0xFF4A2E1F);
  static const butter = Color(0xFF3A2F18);
  static const mint = Color(0xFF1C3326);
  static const sky = Color(0xFF1B2C38);
  static const blush = Color(0xFF3A2026);
  static const lilac = Color(0xFF30233A);
  static const violet = Color(0xFFE0A9D3);
  static const violetSoft = Color(0x29B464A0); // rgba(180,100,160,.16)
  static const teal = Color(0xFF7FD6CC);
  static const tealSoft = Color(0x2928968C); // rgba(40,150,140,.16)
  static const blue = Color(0xFF9CC3E0); // alias of `info`
  static const blueSoft = Color(0x266EA0C8); // alias of `infoSoft`

  static const glass = Color(0x17FFEBD7); // rgba(255,235,215,.09)

  // `.btn-dark` inverts in dark theme: light background, dark text.
  static const navy = Color(0xFFF6EEE6);

  static const tabbarBg = Color(0xEB211913); // rgba(33,25,19,.92)

  static const overlay = Color(0x8C000000); // rgba(0,0,0,.55)

  static const segPill = Color(0xFF3A2D24);
  static const searchBg = Color(0xFF241B15);
  static const toggleOff = Color(0xFF4A3B30);

  static const heroStat = Color(0x0FFFFFFF);
  static const heroCircle = Color(0x0AFFFFFF);

  static const toastBg = Color(0xFFF6EEE6);
  static const toastFg = Color(0xFF2B1D14);
}

/// Fixed (theme-independent) tokens that never change between light/dark —
/// solid status colors, the logo gradient, chart/toast colors, etc.
class AppFixedColors {
  const AppFixedColors._();

  static const dangerSolid = Color(0xFFC2362B);
  static const successSolid = Color(0xFF1E7149);
  static const toggleOn = Color(0xFF3FA36B);

  static const logoGradientStart = Color(0xFFE2733C);
  static const logoGradientEnd = Color(0xFFB4461A);
  static const logoAccent = Color(0xFFFFD3B6);

  // Toast icon-circle colors, per [ToastKind].
  static const toastSuccess = Color(0xFF3FA36B);
  static const toastInfo = Color(0xFFBF4E1E);
  static const toastError = Color(0xFFE0574D);
  static const toastWarn = Color(0xFFEFA43A);

  static const chartLine = Color(0xFF3FA36B);

  // Stacked rent bar (Home hero / Payments month hero).
  static const rentCollected = AppColors.primaryBtn;
  static const rentDue = Color(0xFFEFA43A);
  static const rentOverdue = Color(0xFFE0574D);

  // Expenses module's category palette, in order.
  static const expensePalette = <Color>[
    Color(0xFFBF4E1E),
    Color(0xFFEFA43A),
    Color(0xFF3FA36B),
    Color(0xFFE0574D),
    Color(0xFF2F6690),
  ];

  static const splashBackground = Color(0xFFFBF6F0);
  static const offlineBannerBackground = Color(0xFF2B1D14);
  static const offlineBannerRetry = Color(0xFFFFD3B6);
}

/// 8px-based spacing scale — use instead of ad hoc `EdgeInsets`/`SizedBox` values.
class AppSpacing {
  const AppSpacing._();

  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

/// Corner-radius scale — matches the design prototype's token set. Buttons,
/// chips, search bars, and toggles are fully pill-shaped ([pill]); cards use
/// [lg].
class AppRadius {
  const AppRadius._();

  static const xs = 10.0;
  static const sm = 14.0;
  static const md = 18.0;
  static const lg = 24.0;
  static const xl = 28.0;
  static const xxl = 34.0; // bottom-sheet top corners
  static const pill = 999.0;

  // Per-component overrides (spec 2.3) that don't fit the generic scale above.
  static const hero = 30.0;
  static const trendCard = 28.0;
  static const field = 20.0;
  static const upload = 22.0;
  static const otpBox = 18.0;
  static const sheetTop = 34.0;
  static const dialog = 30.0;
  static const receipt = 28.0;
  static const bedPlan = 30.0;
  static const bedSlot = 22.0;
  static const logoSmall = 17.0;
  static const logoLarge = 24.0;
}

/// Shared easing curves + durations (spec 2.3) — use these instead of
/// ad hoc `Curves.*`/one-off `Duration`s so every animation in the app moves
/// the same way.
class AppMotion {
  const AppMotion._();

  static const ease = Cubic(0.2, 0.8, 0.2, 1.0);
  static const spring = Cubic(0.32, 0.72, 0.0, 1.0);

  static const push = Duration(milliseconds: 340);
  static const pop = Duration(milliseconds: 300);
  static const tabFade = Duration(milliseconds: 220);
  static const sheet = Duration(milliseconds: 380);
  static const scrim = Duration(milliseconds: 300);
  static const dialog = Duration(milliseconds: 240);
  static const toastIn = Duration(milliseconds: 320);
  static const toastOut = Duration(milliseconds: 220);
  static const toastHold = Duration(milliseconds: 2400);
  static const themeCrossFade = Duration(milliseconds: 300);
  static const press = Duration(milliseconds: 140);
  static const countUp = Duration(milliseconds: 800);
  static const ring = Duration(milliseconds: 1100);
  static const barGrow = Duration(milliseconds: 800);
  static const barGrowStagger = Duration(milliseconds: 40);
  static const lineDraw = Duration(milliseconds: 1200);
  static const progress = Duration(milliseconds: 900);

  /// Respects the OS "reduce motion" accessibility setting (spec:
  /// `MediaQuery.disableAnimations` or an in-app "Reduce motion" toggle —
  /// the in-app toggle is wired once Settings is rebuilt in Phase E; for now
  /// this only checks the OS signal).
  static Duration of(BuildContext context, Duration normal) {
    return MediaQuery.maybeOf(context)?.disableAnimations ?? false ? Duration.zero : normal;
  }
}

/// Fixed (theme-independent) swipe-action colors (spec A3) — a swipeable
/// row's revealed action buttons keep the same color in light and dark mode,
/// unlike most of the app's palette.
class AppSwipeColors {
  const AppSwipeColors._();

  static const blue = Color(0xFF2F6690);
  static const amber = Color(0xFFC9771C);
  static const green = Color(0xFF2E8A57);
  static const red = Color(0xFFC2362B);
  static const slate = Color(0xFF7A685B);
}

/// A (background, foreground) color pair for the spec's `AppTone` concept —
/// every tone-driven component (`ToneTile`, badges, chips) reads its colors
/// through this instead of ad hoc per-widget color-switch logic.
enum AppTone { indigo, blue, green, amber, red, violet, teal, slate }

(Color bg, Color fg) appToneColors(BuildContext context, AppTone tone) {
  final c = context.colors;
  return switch (tone) {
    AppTone.indigo => (c.primarySoft, c.primary),
    AppTone.blue => (c.infoSoft, c.info),
    AppTone.green => (c.successSoft, c.success),
    AppTone.amber => (c.warningSoft, c.warning),
    AppTone.red => (c.dangerSoft, c.danger),
    AppTone.violet => (c.violetSoft, c.violet),
    AppTone.teal => (c.tealSoft, c.teal),
    AppTone.slate => (c.sunken, c.textSecondary),
  };
}

/// Soft, warm-tinted elevation — the prototype's single biggest visual
/// departure from a flat/bordered card: everything floats on a soft shadow
/// instead of a hard outline. Light-theme values only; see [AppThemeShadows]
/// for the theme-aware accessor (`context.shadows.x`) that most call sites
/// should use instead, since dark mode drops the blur on `card`/sh1 entirely
/// per spec A8.
class AppShadows {
  const AppShadows._();

  // sh1 — cards, lists, chips, fields.
  static const card = <BoxShadow>[
    BoxShadow(color: Color(0x1A6E411E), blurRadius: 10, offset: Offset(0, 2), spreadRadius: -4),
    BoxShadow(color: Color(0x0B6E411E), blurRadius: 0, offset: Offset(0, 0), spreadRadius: 1),
  ];

  // sh2 — receipt, pull-to-refresh bubble.
  static const raised = <BoxShadow>[
    BoxShadow(color: Color(0x386E411E), blurRadius: 34, offset: Offset(0, 14), spreadRadius: -14),
    BoxShadow(color: Color(0x0D6E411E), blurRadius: 0, offset: Offset(0, 0), spreadRadius: 1),
  ];

  // sh3 — sheets, dialogs, toasts. Same in both themes (no dark override in spec A8).
  static const modal = <BoxShadow>[
    BoxShadow(color: Color(0x59462814), blurRadius: 60, offset: Offset(0, 28), spreadRadius: -22),
  ];

  // Fixed (theme-independent; spec gives no dark override for these five).
  static const primaryGlow = <BoxShadow>[
    BoxShadow(color: Color(0xA6BF4E1E), blurRadius: 22, offset: Offset(0, 10), spreadRadius: -10),
  ];
  static const chipGlow = <BoxShadow>[
    BoxShadow(color: Color(0xB3BF4E1E), blurRadius: 14, offset: Offset(0, 6), spreadRadius: -8),
  ];
  static const heroGlow = <BoxShadow>[
    BoxShadow(color: Color(0x73BF4E1E), blurRadius: 40, offset: Offset(0, 18), spreadRadius: -22),
  ];
  static const tabbar = <BoxShadow>[
    BoxShadow(color: Color(0x476E411E), blurRadius: 34, offset: Offset(0, 14), spreadRadius: -12),
    BoxShadow(color: Color(0x145A3719), blurRadius: 0, offset: Offset(0, 0), spreadRadius: 1),
  ];
  static const segPill = <BoxShadow>[
    BoxShadow(color: Color(0x245A3719), blurRadius: 6, offset: Offset(0, 2)),
  ];
}

/// Dark-theme counterpart of [AppShadows] — spec A8: dark sh1 drops the soft
/// blur entirely (ring only); dark sh2 keeps a blur but switches to a
/// near-black color and a slightly stronger ring.
class AppShadowsDark {
  const AppShadowsDark._();

  static const card = <BoxShadow>[
    BoxShadow(color: Color(0x0FFFEBD7), blurRadius: 0, offset: Offset(0, 0), spreadRadius: 1),
  ];

  static const raised = <BoxShadow>[
    BoxShadow(color: Color(0x99000000), blurRadius: 30, offset: Offset(0, 12), spreadRadius: -12),
    BoxShadow(color: Color(0x12FFEBD7), blurRadius: 0, offset: Offset(0, 0), spreadRadius: 1),
  ];

  static const modal = AppShadows.modal;
}

/// Text style for figures (amounts, counts) — fixed-width digits so numbers
/// don't shift horizontally as they animate/update, matching the prototype's
/// `font-variant-numeric: tabular-nums` convention.
const kTabularNums = TextStyle(fontFeatures: [FontFeature.tabularFigures()], letterSpacing: -0.15);

/// Every named text style from spec 2.2, theme-aware (color resolved from
/// `context.colors`) and responsive where the spec calls for a smaller size
/// under 360px width. Prefer `AppText.x(context)` over ad hoc `TextStyle`s
/// in any rebuilt screen.
class AppText {
  const AppText._();

  static bool _narrow(BuildContext context) => MediaQuery.sizeOf(context).width <= 360;

  static TextStyle largeTitle(BuildContext context) => TextStyle(
        fontSize: _narrow(context) ? 27 : 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.12,
        color: context.colors.textPrimary,
      );
  static TextStyle subtitle(BuildContext context) =>
      TextStyle(fontSize: 14, height: 1.45, color: context.colors.textSecondary);
  static TextStyle topbarTitle(BuildContext context) =>
      TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.colors.textPrimary);
  static TextStyle greet(BuildContext context) =>
      TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: context.colors.textSecondary);
  static TextStyle dashName(BuildContext context) => TextStyle(
        fontSize: _narrow(context) ? 23 : 28,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.56,
        height: 1.1,
        color: context.colors.textPrimary,
      );
  static TextStyle heroAmount(BuildContext context) =>
      TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -0.72, height: 1.1, color: context.colors.textPrimary);
  static TextStyle bigCount(BuildContext context) =>
      TextStyle(fontSize: 44, fontWeight: FontWeight.w900, height: 1.0, color: context.colors.textPrimary);
  static TextStyle attCount(Color tone) => TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: tone);
  static TextStyle moneyXl(BuildContext context) =>
      TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.6, height: 1.1, color: context.colors.textPrimary);
  static TextStyle moneyL(BuildContext context) =>
      TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: context.colors.textPrimary);
  static TextStyle sectionTitle(BuildContext context) =>
      TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.29, color: context.colors.textPrimary);
  static TextStyle sectionLink(BuildContext context) =>
      TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: context.colors.primary);
  static TextStyle sheetTitle(BuildContext context) =>
      TextStyle(fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: -0.29, color: context.colors.textPrimary);
  static TextStyle dialogTitle(BuildContext context) =>
      TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.colors.textPrimary);
  static TextStyle successTitle(BuildContext context) =>
      TextStyle(fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: -0.42, color: context.colors.textPrimary);
  static TextStyle listTitle(BuildContext context) =>
      TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.3, color: context.colors.textPrimary);
  static TextStyle listSub(BuildContext context) =>
      TextStyle(fontSize: 13, height: 1.35, color: context.colors.textSecondary);
  static TextStyle label(BuildContext context) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.72,
        color: context.colors.textSecondary,
      );
  static TextStyle body(BuildContext context) =>
      TextStyle(fontSize: 15, height: 1.45, color: context.colors.textPrimary);
  static TextStyle small(BuildContext context) => TextStyle(fontSize: 13, color: context.colors.textPrimary);
  static TextStyle xs(BuildContext context) => TextStyle(fontSize: 12, color: context.colors.textPrimary);
  static TextStyle badge(Color tone) => TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, letterSpacing: 0.12, color: tone);
  static TextStyle button(BuildContext context) => TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.colors.textPrimary);
  static TextStyle buttonMd(BuildContext context) => TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: context.colors.textPrimary);
  static TextStyle buttonSm(BuildContext context) => TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: context.colors.textPrimary);
  static TextStyle tabLabel(BuildContext context) =>
      TextStyle(fontSize: _narrow(context) ? 9.5 : 10.5, fontWeight: FontWeight.w600, color: context.colors.textPrimary);
  static TextStyle fieldLabel(BuildContext context) =>
      TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textSecondary);
  static TextStyle fieldInput(BuildContext context) => TextStyle(fontSize: 16, color: context.colors.textPrimary);
  static TextStyle authH1(BuildContext context) => TextStyle(
        fontSize: _narrow(context) ? 28 : 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.96,
        height: 1.1,
        color: context.colors.textPrimary,
      );
  static TextStyle authLead(BuildContext context) =>
      TextStyle(fontSize: 15.5, height: 1.45, color: context.colors.textSecondary);
  static TextStyle brandName(BuildContext context) =>
      TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.38, height: 1.1, color: context.colors.textPrimary);
  static TextStyle brandTag(BuildContext context) =>
      TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, letterSpacing: 0.69, color: context.colors.textSecondary);
  static TextStyle phoneInput(BuildContext context) =>
      TextStyle(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 0.72, color: context.colors.textPrimary);
  static TextStyle otpDigit(BuildContext context) =>
      TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: context.colors.textPrimary);
  static TextStyle amountInput(BuildContext context) =>
      TextStyle(fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -0.72, color: context.colors.textPrimary);
}

class AppTheme {
  static ThemeData get lightTheme => _buildTheme(
        colors: AppThemeColors.light,
        shadows: AppThemeShadows.light,
        brightness: Brightness.light,
      );

  static ThemeData get darkTheme => _buildTheme(
        colors: AppThemeColors.dark,
        shadows: AppThemeShadows.dark,
        brightness: Brightness.dark,
      );

  /// System status/nav-bar styling per brightness (spec 2.1's "System UI
  /// overlay" rule) — wrap the app root in
  /// `AnnotatedRegion<SystemUiOverlayStyle>(value: AppTheme.systemOverlayFor(brightness), child: ...)`.
  static SystemUiOverlayStyle systemOverlayFor(Brightness brightness) {
    return brightness == Brightness.dark
        ? const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: Color(0xFF16110D),
            systemNavigationBarIconBrightness: Brightness.light,
          )
        : const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            systemNavigationBarColor: Color(0xFFFBF6F0),
            systemNavigationBarIconBrightness: Brightness.dark,
          );
  }

  static ThemeData _buildTheme({required AppThemeColors colors, required AppThemeShadows shadows, required Brightness brightness}) {
    final textTheme = Typography.material2021(platform: TargetPlatform.android).black.apply(
          fontFamily: 'Nunito',
          bodyColor: colors.textPrimary,
          displayColor: colors.textPrimary,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Nunito',
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.primary,
        brightness: brightness,
        primary: colors.primary,
        error: colors.danger,
        surface: colors.surface,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _FadeSlidePageTransitionsBuilder(),
          TargetPlatform.iOS: _FadeSlidePageTransitionsBuilder(),
        },
      ),
      textTheme: textTheme.copyWith(
        // "Large title" — prototype's page-header style.
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: colors.textPrimary,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: colors.textPrimary,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: colors.textPrimary),
        bodyMedium: textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.45, color: colors.textPrimary),
        bodySmall: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        // "Label" — uppercase section/category eyebrow text.
        labelSmall: textTheme.labelSmall?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: colors.textTertiary,
        ),
      ),
      scaffoldBackgroundColor: colors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: colors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface2,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.border, width: 1.4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.border, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.danger, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.danger, width: 2),
        ),
        labelStyle: TextStyle(color: colors.textSecondary),
        floatingLabelStyle: TextStyle(color: colors.primary, fontWeight: FontWeight.w700),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primaryBtn,
          foregroundColor: Colors.white,
          disabledBackgroundColor: colors.primaryBtn.withValues(alpha: 0.4),
          minimumSize: const Size.fromHeight(54),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill))),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          side: BorderSide(color: colors.border),
          minimumSize: const Size.fromHeight(54),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill))),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.sunken,
        selectedColor: colors.primary,
        side: BorderSide.none,
        labelStyle: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill))),
      ),
      dividerTheme: DividerThemeData(color: colors.hairline, space: 1),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? colors.success : colors.sunken,
        ),
      ),
      extensions: [colors, shadows],
    );
  }
}

/// Theme-aware color bundle — registered as a [ThemeExtension] so every
/// widget reads the *current* brightness's colors via `context.colors.x`
/// (see the [AppColorsContext] extension below) instead of the light-only
/// [AppColors] constants. This is the single source of truth color tokens
/// resolve through; [AppColors]/[AppColorsDark] exist only to define the
/// literal values for [light]/[dark] below.
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
    required this.primaryBtn,
    required this.primaryInk,
    required this.background,
    required this.surface,
    required this.surface2,
    required this.sunken,
    required this.border,
    required this.hairline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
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
    required this.peach,
    required this.peach2,
    required this.butter,
    required this.mint,
    required this.sky,
    required this.blush,
    required this.lilac,
    required this.violet,
    required this.violetSoft,
    required this.teal,
    required this.tealSoft,
    required this.blue,
    required this.blueSoft,
    required this.glass,
    required this.navy,
    required this.tabbarBg,
    required this.overlay,
    required this.segPill,
    required this.searchBg,
    required this.toggleOff,
    required this.heroStat,
    required this.heroCircle,
    required this.toastBg,
    required this.toastFg,
  });

  final Color primary;
  final Color primaryDark;
  final Color primarySoft;
  final Color primaryBtn;
  final Color primaryInk;
  final Color background;
  final Color surface;
  final Color surface2;
  final Color sunken;
  final Color border;
  final Color hairline;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color success;
  final Color successFill;
  final Color successSoft;
  final Color warning;
  final Color warningFill;
  final Color warningSoft;
  final Color danger;
  final Color dangerFill;
  final Color dangerSoft;
  final Color info;
  final Color infoSoft;
  final Color peach;
  final Color peach2;
  final Color butter;
  final Color mint;
  final Color sky;
  final Color blush;
  final Color lilac;
  final Color violet;
  final Color violetSoft;
  final Color teal;
  final Color tealSoft;
  final Color blue;
  final Color blueSoft;
  final Color glass;
  final Color navy;
  final Color tabbarBg;
  final Color overlay;
  final Color segPill;
  final Color searchBg;
  final Color toggleOff;
  final Color heroStat;
  final Color heroCircle;
  final Color toastBg;
  final Color toastFg;

  static const light = AppThemeColors(
    primary: AppColors.primary,
    primaryDark: AppColors.primaryDark,
    primarySoft: AppColors.primarySoft,
    primaryBtn: AppColors.primaryBtn,
    primaryInk: AppColors.primaryInk,
    background: AppColors.background,
    surface: AppColors.surface,
    surface2: AppColors.surface2,
    sunken: AppColors.sunken,
    border: AppColors.border,
    hairline: AppColors.hairline,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textTertiary: AppColors.textTertiary,
    success: AppColors.success,
    successFill: AppColors.successFill,
    successSoft: AppColors.successSoft,
    warning: AppColors.warning,
    warningFill: AppColors.warningFill,
    warningSoft: AppColors.warningSoft,
    danger: AppColors.danger,
    dangerFill: AppColors.dangerFill,
    dangerSoft: AppColors.dangerSoft,
    info: AppColors.info,
    infoSoft: AppColors.infoSoft,
    peach: AppColors.peach,
    peach2: AppColors.peach2,
    butter: AppColors.butter,
    mint: AppColors.mint,
    sky: AppColors.sky,
    blush: AppColors.blush,
    lilac: AppColors.lilac,
    violet: AppColors.violet,
    violetSoft: AppColors.violetSoft,
    teal: AppColors.teal,
    tealSoft: AppColors.tealSoft,
    blue: AppColors.blue,
    blueSoft: AppColors.blueSoft,
    glass: AppColors.glass,
    navy: AppColors.navy,
    tabbarBg: AppColors.tabbarBg,
    overlay: AppColors.overlay,
    segPill: AppColors.segPill,
    searchBg: AppColors.searchBg,
    toggleOff: AppColors.toggleOff,
    heroStat: AppColors.heroStat,
    heroCircle: AppColors.heroCircle,
    toastBg: AppColors.toastBg,
    toastFg: AppColors.toastFg,
  );

  static const dark = AppThemeColors(
    primary: AppColorsDark.primary,
    primaryDark: AppColorsDark.primaryDark,
    primarySoft: AppColorsDark.primarySoft,
    primaryBtn: AppColorsDark.primaryBtn,
    primaryInk: AppColorsDark.primaryInk,
    background: AppColorsDark.background,
    surface: AppColorsDark.surface,
    surface2: AppColorsDark.surface2,
    sunken: AppColorsDark.sunken,
    border: AppColorsDark.border,
    hairline: AppColorsDark.hairline,
    textPrimary: AppColorsDark.textPrimary,
    textSecondary: AppColorsDark.textSecondary,
    textTertiary: AppColorsDark.textTertiary,
    success: AppColorsDark.success,
    successFill: AppColorsDark.successFill,
    successSoft: AppColorsDark.successSoft,
    warning: AppColorsDark.warning,
    warningFill: AppColorsDark.warningFill,
    warningSoft: AppColorsDark.warningSoft,
    danger: AppColorsDark.danger,
    dangerFill: AppColorsDark.dangerFill,
    dangerSoft: AppColorsDark.dangerSoft,
    info: AppColorsDark.info,
    infoSoft: AppColorsDark.infoSoft,
    peach: AppColorsDark.peach,
    peach2: AppColorsDark.peach2,
    butter: AppColorsDark.butter,
    mint: AppColorsDark.mint,
    sky: AppColorsDark.sky,
    blush: AppColorsDark.blush,
    lilac: AppColorsDark.lilac,
    violet: AppColorsDark.violet,
    violetSoft: AppColorsDark.violetSoft,
    teal: AppColorsDark.teal,
    tealSoft: AppColorsDark.tealSoft,
    blue: AppColorsDark.blue,
    blueSoft: AppColorsDark.blueSoft,
    glass: AppColorsDark.glass,
    navy: AppColorsDark.navy,
    tabbarBg: AppColorsDark.tabbarBg,
    overlay: AppColorsDark.overlay,
    segPill: AppColorsDark.segPill,
    searchBg: AppColorsDark.searchBg,
    toggleOff: AppColorsDark.toggleOff,
    heroStat: AppColorsDark.heroStat,
    heroCircle: AppColorsDark.heroCircle,
    toastBg: AppColorsDark.toastBg,
    toastFg: AppColorsDark.toastFg,
  );

  @override
  AppThemeColors copyWith() => this;

  @override
  AppThemeColors lerp(covariant ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppThemeColors(
      primary: c(primary, other.primary),
      primaryDark: c(primaryDark, other.primaryDark),
      primarySoft: c(primarySoft, other.primarySoft),
      primaryBtn: c(primaryBtn, other.primaryBtn),
      primaryInk: c(primaryInk, other.primaryInk),
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surface2: c(surface2, other.surface2),
      sunken: c(sunken, other.sunken),
      border: c(border, other.border),
      hairline: c(hairline, other.hairline),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textTertiary: c(textTertiary, other.textTertiary),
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
      peach: c(peach, other.peach),
      peach2: c(peach2, other.peach2),
      butter: c(butter, other.butter),
      mint: c(mint, other.mint),
      sky: c(sky, other.sky),
      blush: c(blush, other.blush),
      lilac: c(lilac, other.lilac),
      violet: c(violet, other.violet),
      violetSoft: c(violetSoft, other.violetSoft),
      teal: c(teal, other.teal),
      tealSoft: c(tealSoft, other.tealSoft),
      blue: c(blue, other.blue),
      blueSoft: c(blueSoft, other.blueSoft),
      glass: c(glass, other.glass),
      navy: c(navy, other.navy),
      tabbarBg: c(tabbarBg, other.tabbarBg),
      overlay: c(overlay, other.overlay),
      segPill: c(segPill, other.segPill),
      searchBg: c(searchBg, other.searchBg),
      toggleOff: c(toggleOff, other.toggleOff),
      heroStat: c(heroStat, other.heroStat),
      heroCircle: c(heroCircle, other.heroCircle),
      toastBg: c(toastBg, other.toastBg),
      toastFg: c(toastFg, other.toastFg),
    );
  }
}

/// `context.colors.x` — the brightness-aware way to read a design token.
/// Prefer this over the light-only [AppColors] constants in any widget
/// `build()` method.
extension AppColorsContext on BuildContext {
  AppThemeColors get colors => Theme.of(this).extension<AppThemeColors>()!;
  AppThemeShadows get shadows => Theme.of(this).extension<AppThemeShadows>()!;
}

/// Theme-aware shadow bundle — `context.shadows.card/raised/modal`. Prefer
/// this over the light-only [AppShadows] constants; dark mode genuinely
/// differs here (spec A8), not just a color swap.
class AppThemeShadows extends ThemeExtension<AppThemeShadows> {
  const AppThemeShadows({required this.card, required this.raised, required this.modal});

  final List<BoxShadow> card;
  final List<BoxShadow> raised;
  final List<BoxShadow> modal;

  static const light = AppThemeShadows(card: AppShadows.card, raised: AppShadows.raised, modal: AppShadows.modal);
  static const dark = AppThemeShadows(card: AppShadowsDark.card, raised: AppShadowsDark.raised, modal: AppShadowsDark.modal);

  @override
  AppThemeShadows copyWith() => this;

  @override
  AppThemeShadows lerp(covariant ThemeExtension<AppThemeShadows>? other, double t) => this;
}

/// Matches spec section 5's push/pop motion: the incoming screen slides in
/// from the right (spring curve); the outgoing screen already on top of the
/// stack shifts left -28% and dims slightly, rather than just sitting
/// static underneath. Note: this controls the transition's *shape*, not its
/// *duration* — `MaterialPageRoute` (used at every current call site) fixes
/// `transitionDuration`/`reverseTransitionDuration` at 300ms both ways, not
/// spec's 340ms push/300ms pop. Getting the exact durations needs routes
/// pushed via [AppPageRoute] instead of a bare `MaterialPageRoute(...)` —
/// adopt it screen-by-screen in Phase E; this builder's curve/shift/dim
/// already applies everywhere today regardless of which route class is used.
Widget _buildFadeSlideTransition(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
  final incoming = CurvedAnimation(parent: animation, curve: AppMotion.spring, reverseCurve: Curves.easeInCubic);
  final outgoing = CurvedAnimation(parent: secondaryAnimation, curve: AppMotion.spring, reverseCurve: Curves.easeInCubic);

  return SlideTransition(
    position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(incoming),
    child: AnimatedBuilder(
      animation: outgoing,
      builder: (context, child) {
        final t = outgoing.value;
        return Transform.translate(
          offset: Offset(-MediaQuery.sizeOf(context).width * 0.28 * t, 0),
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.04 * t), BlendMode.srcOver),
            child: child,
          ),
        );
      },
      child: child,
    ),
  );
}

class _FadeSlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const _FadeSlidePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      _buildFadeSlideTransition(context, animation, secondaryAnimation, child);
}

/// Pushes [page] with spec-accurate push/pop durations (340ms/300ms, spring
/// curve) instead of `MaterialPageRoute`'s fixed 300ms both ways. Prefer
/// this over a bare `MaterialPageRoute(builder: ...)` in rebuilt screens;
/// `fullscreenDialog: true` for modal presentations (Add tenant, Add room).
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({required WidgetBuilder builder, super.fullscreenDialog})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => builder(context),
          transitionDuration: AppMotion.push,
          reverseTransitionDuration: AppMotion.pop,
          transitionsBuilder: _buildFadeSlideTransition,
        );
}
