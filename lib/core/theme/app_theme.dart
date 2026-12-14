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

/// Soft, warm-tinted elevation — the prototype's single biggest visual
/// departure from a flat/bordered card: everything floats on a soft shadow
/// instead of a hard outline.
class AppShadows {
  const AppShadows._();

  static const card = <BoxShadow>[
    BoxShadow(color: Color(0x1A6E411E), blurRadius: 10, offset: Offset(0, 2), spreadRadius: -4),
    BoxShadow(color: Color(0x0C6E411E), blurRadius: 0, offset: Offset(0, 0)),
  ];

  static const raised = <BoxShadow>[
    BoxShadow(color: Color(0x386E411E), blurRadius: 34, offset: Offset(0, 14), spreadRadius: -14),
    BoxShadow(color: Color(0x0D6E411E), blurRadius: 0, offset: Offset(0, 0)),
  ];

  static const modal = <BoxShadow>[
    BoxShadow(color: Color(0x59462814), blurRadius: 60, offset: Offset(0, 28), spreadRadius: -22),
  ];
}

/// Text style for figures (amounts, counts) — fixed-width digits so numbers
/// don't shift horizontally as they animate/update, matching the prototype's
/// `font-variant-numeric: tabular-nums` convention.
const kTabularNums = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

class AppTheme {
  static ThemeData get lightTheme => _buildTheme(
        colors: _ThemeColors.light,
        brightness: Brightness.light,
      );

  static ThemeData get darkTheme => _buildTheme(
        colors: _ThemeColors.dark,
        brightness: Brightness.dark,
      );

  static ThemeData _buildTheme({required _ThemeColors colors, required Brightness brightness}) {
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
      extensions: [colors],
    );
  }
}

/// Theme-aware color bundle — register as a [ThemeExtension] so any widget
/// can do `Theme.of(context).extension<_ThemeColors>()` if it needs the
/// *current* brightness's colors without an `if (dark) ... else ...` at every
/// call site. Most call sites instead just reference [AppColors] directly
/// (the common, light-first case) or [AppColorsDark] when explicitly inside
/// a brightness-aware builder.
class _ThemeColors extends ThemeExtension<_ThemeColors> {
  const _ThemeColors({
    required this.primary,
    required this.primaryBtn,
    required this.danger,
    required this.success,
    required this.background,
    required this.surface,
    required this.surface2,
    required this.border,
    required this.hairline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.sunken,
  });

  final Color primary;
  final Color primaryBtn;
  final Color danger;
  final Color success;
  final Color background;
  final Color surface;
  final Color surface2;
  final Color border;
  final Color hairline;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color sunken;

  static const light = _ThemeColors(
    primary: AppColors.primary,
    primaryBtn: AppColors.primaryBtn,
    danger: AppColors.danger,
    success: AppColors.success,
    background: AppColors.background,
    surface: AppColors.surface,
    surface2: AppColors.surface2,
    border: AppColors.border,
    hairline: AppColors.hairline,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textTertiary: AppColors.textTertiary,
    sunken: AppColors.sunken,
  );

  static const dark = _ThemeColors(
    primary: AppColorsDark.primary,
    primaryBtn: AppColorsDark.primaryBtn,
    danger: AppColorsDark.danger,
    success: AppColorsDark.success,
    background: AppColorsDark.background,
    surface: AppColorsDark.surface,
    surface2: AppColorsDark.surface2,
    border: AppColorsDark.border,
    hairline: AppColorsDark.hairline,
    textPrimary: AppColorsDark.textPrimary,
    textSecondary: AppColorsDark.textSecondary,
    textTertiary: AppColorsDark.textTertiary,
    sunken: AppColorsDark.sunken,
  );

  @override
  _ThemeColors copyWith() => this;

  @override
  ThemeExtension<_ThemeColors> lerp(covariant ThemeExtension<_ThemeColors>? other, double t) => this;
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
