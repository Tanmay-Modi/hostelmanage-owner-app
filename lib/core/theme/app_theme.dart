import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
  static const success = Color(0xFF1E7149);
  static const successSoft = Color(0xFFE3F4EA);
  static const warning = Color(0xFF9A520A);
  static const warningSoft = Color(0xFFFFF1D9);
  static const danger = Color(0xFFB42318);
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
  static const blue = Color(0xFF2F6690);
  static const blueSoft = Color(0xFFE6F0F7);

  // `--glass` — translucent overlay for icon chips sitting on top of a
  // tinted/gradient background (e.g. the hero card, Needs Attention tiles).
  static const glass = Color(0xB3FFFFFF); // rgba(255,255,255,.7)

  // `--navy` — the "dark" solid button variant's background (inverts in dark theme).
  static const navy = Color(0xFF2B1D14);

  // `--tabbar-bg` — floating tab bar's translucent backdrop (behind a blur).
  static const tabbarBg = Color(0xE6FFFFFF); // rgba(255,255,255,.90)

  // `--overlay` — scrim behind sheets/dialogs.
  static const overlay = Color(0x5C2B1D14); // rgba(43,29,20,.36)
}

/// Dark-theme counterpart of [AppColors] — same warm hue family, inverted for
/// a dark surface. The prototype defines a full `[data-theme="dark"]` block;
/// values not spelled out there are chosen to stay consistent with it.
class AppColorsDark {
  const AppColorsDark._();

  static const primary = Color(0xFFF2956A);
  static const primaryDark = Color(0xFFF2956A);
  static const primarySoft = Color(0xFF3A2A1E);
  static const primaryBtn = Color(0xFFE2733C);

  static const background = Color(0xFF16110D);
  static const surface = Color(0xFF211913);
  static const surface2 = Color(0xFF291F18);
  static const sunken = Color(0xFF1C1611);
  static const border = Color(0xFF3A2E24);
  static const hairline = Color(0x1AF2E6DA);
  static const textPrimary = Color(0xFFF3E9DF);
  static const textSecondary = Color(0xFFC9B9AB);
  static const textTertiary = Color(0xFF9C8B7C);

  static const success = Color(0xFF3FA36B);
  static const successSoft = Color(0xFF1C2E24);
  static const warning = Color(0xFFEFA43A);
  static const warningSoft = Color(0xFF332512);
  static const danger = Color(0xFFE0574D);
  static const dangerSoft = Color(0xFF34201D);
  static const info = Color(0xFF6FA3C6);
  static const infoSoft = Color(0xFF1E2B33);

  static const peach = Color(0xFF3A2A1E);
  static const peach2 = Color(0xFF43301F);
  static const butter = Color(0xFF332A17);
  static const mint = Color(0xFF1C2E24);
  static const sky = Color(0xFF1E2B33);
  static const blush = Color(0xFF332025);
  static const lilac = Color(0xFF2A2230);
  static const violet = Color(0xFFBB7FAD);
  static const violetSoft = Color(0xFF2E2130);
  static const teal = Color(0xFF5FB3AB);
  static const tealSoft = Color(0xFF1A2E2B);
  static const blue = Color(0xFF6FA3C6);
  static const blueSoft = Color(0xFF1E2B33);

  static const glass = Color(0x17FFEBD7); // rgba(255,235,215,.09)

  // `.btn-dark` inverts in dark theme: light background, dark text.
  static const navy = Color(0xFFF6EEE6);

  static const tabbarBg = Color(0xEB211913); // rgba(33,25,19,.92)

  static const overlay = Color(0x8C000000); // rgba(0,0,0,.55)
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
}

/// Shared easing curves + durations (spec A10) — use these instead of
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
  static const dialog = Duration(milliseconds: 240);
  static const toastIn = Duration(milliseconds: 320);
  static const toastOut = Duration(milliseconds: 220);
  static const themeCrossFade = Duration(milliseconds: 300);
  static const press = Duration(milliseconds: 140);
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
    BoxShadow(color: Color(0x0C6E411E), blurRadius: 0, offset: Offset(0, 0), spreadRadius: 1),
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
const kTabularNums = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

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

  static ThemeData _buildTheme({required AppThemeColors colors, required AppThemeShadows shadows, required Brightness brightness}) {
    final textTheme = GoogleFonts.nunitoTextTheme().apply(
      bodyColor: colors.textPrimary,
      displayColor: colors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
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
        titleTextStyle: GoogleFonts.nunito(fontSize: 19, fontWeight: FontWeight.w800, color: colors.textPrimary),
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
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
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
  });

  final Color primary;
  final Color primaryDark;
  final Color primarySoft;
  final Color primaryBtn;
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
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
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

  static const light = AppThemeColors(
    primary: AppColors.primary,
    primaryDark: AppColors.primaryDark,
    primarySoft: AppColors.primarySoft,
    primaryBtn: AppColors.primaryBtn,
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
    successSoft: AppColors.successSoft,
    warning: AppColors.warning,
    warningSoft: AppColors.warningSoft,
    danger: AppColors.danger,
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
  );

  static const dark = AppThemeColors(
    primary: AppColorsDark.primary,
    primaryDark: AppColorsDark.primaryDark,
    primarySoft: AppColorsDark.primarySoft,
    primaryBtn: AppColorsDark.primaryBtn,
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
    successSoft: AppColorsDark.successSoft,
    warning: AppColorsDark.warning,
    warningSoft: AppColorsDark.warningSoft,
    danger: AppColorsDark.danger,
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
      successSoft: c(successSoft, other.successSoft),
      warning: c(warning, other.warning),
      warningSoft: c(warningSoft, other.warningSoft),
      danger: c(danger, other.danger),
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

class _FadeSlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const _FadeSlidePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}
