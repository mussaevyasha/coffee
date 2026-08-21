import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// brewclub design tokens — dark espresso palette (docs/DESIGN_TOKENS.md).
class AppColors {
  AppColors._();

  static const bg = Color(0xFF1A0F0A);
  static const bgDeep = Color(0xFF0D0704);
  static const surface = Color(0xFF2D1A11);
  static const surfaceAlt = Color(0xFF1E1208);
  static const border = Color(0xFF3D2415);
  static const borderStrong = Color(0xFF5C3318);
  static const cream = Color(0xFFF5EDD8);
  static const muted = Color(0xFFA08060);
  static const amber = Color(0xFFD47C3A);
  static const amberLight = Color(0xFFE8954D);
  static const green = Color(0xFF7A9E7E);
  static const red = Color(0xFFC4756A);

  static const ctaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [amber, amberLight],
  );

  static const ctaShadow = [
    BoxShadow(
      color: Color(0x44D47C3A),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];
}

/// Text style helpers.
class AppText {
  AppText._();

  static TextStyle heading({
    double size = 24,
    Color color = AppColors.cream,
    FontWeight weight = FontWeight.w600,
  }) =>
      GoogleFonts.playfairDisplay(
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: 1.15,
      );

  static TextStyle body({
    double size = 14,
    Color color = AppColors.cream,
    FontWeight weight = FontWeight.w400,
    double? letterSpacing,
    double? height,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle overline({
    double size = 12,
    Color color = AppColors.muted,
    double letterSpacing = 1.5,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        color: color,
        fontWeight: FontWeight.w600,
        letterSpacing: letterSpacing,
      );
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.amber,
      secondary: AppColors.amberLight,
      surface: AppColors.surface,
      onPrimary: AppColors.bg,
      onSurface: AppColors.cream,
      error: AppColors.red,
      outline: AppColors.border,
    ),
    splashFactory: InkSparkle.splashFactory,
  );

  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: AppColors.cream,
      displayColor: AppColors.cream,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.cream,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: AppText.body(color: AppColors.borderStrong, size: 15),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:
            const BorderSide(color: AppColors.borderStrong, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.amber, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.red, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.red, width: 1.5),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surfaceAlt,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: AppText.heading(size: 20),
      contentTextStyle: AppText.body(color: AppColors.muted, size: 14),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surface,
      contentTextStyle: AppText.body(size: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border, width: 1.5),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? AppColors.bg
              : AppColors.muted),
      trackColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? AppColors.amber
              : AppColors.border),
      trackOutlineColor:
          const WidgetStatePropertyAll(Colors.transparent),
    ),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: AppColors.amber),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}

/// Standard card decoration: surface, radius 20, 1.5 border.
BoxDecoration cardDecoration({
  Color color = AppColors.surface,
  double radius = 20,
  Color borderColor = AppColors.border,
  Gradient? gradient,
}) =>
    BoxDecoration(
      color: gradient == null ? color : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1.5),
    );
