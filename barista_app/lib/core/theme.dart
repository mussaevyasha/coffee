import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Barista app palette — light/cream inverted (docs/DESIGN_TOKENS.md).
abstract final class BaristaColors {
  static const bg = Color(0xFFF5EDD8);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceWarm = Color(0xFFFDF8EC);
  static const border = Color(0xFFE4D5B8);
  static const text = Color(0xFF1A0F0A);
  static const muted = Color(0xFF8A6F52);
  static const amber = Color(0xFFD47C3A);
  static const amberLight = Color(0xFFE8954D);
  static const espresso = Color(0xFF2D1A11);
  static const green = Color(0xFF5E8862);
  static const red = Color(0xFFB85C50);
}

ThemeData buildBaristaTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: BaristaColors.bg,
    colorScheme: const ColorScheme.light(
      primary: BaristaColors.amber,
      onPrimary: BaristaColors.text,
      secondary: BaristaColors.espresso,
      onSecondary: BaristaColors.bg,
      surface: BaristaColors.surface,
      onSurface: BaristaColors.text,
      error: BaristaColors.red,
      onError: Colors.white,
      outline: BaristaColors.border,
    ),
  );

  final body = GoogleFonts.interTextTheme(base.textTheme).apply(
    bodyColor: BaristaColors.text,
    displayColor: BaristaColors.text,
  );
  final textTheme = body.copyWith(
    displayLarge: GoogleFonts.playfairDisplay(
        textStyle: body.displayLarge, fontWeight: FontWeight.w700, height: 1.15),
    displayMedium: GoogleFonts.playfairDisplay(
        textStyle: body.displayMedium, fontWeight: FontWeight.w700, height: 1.15),
    displaySmall: GoogleFonts.playfairDisplay(
        textStyle: body.displaySmall, fontWeight: FontWeight.w700, height: 1.15),
    headlineLarge: GoogleFonts.playfairDisplay(
        textStyle: body.headlineLarge, fontWeight: FontWeight.w600, height: 1.15),
    headlineMedium: GoogleFonts.playfairDisplay(
        textStyle: body.headlineMedium, fontWeight: FontWeight.w600, height: 1.15),
    headlineSmall: GoogleFonts.playfairDisplay(
        textStyle: body.headlineSmall, fontWeight: FontWeight.w600, height: 1.15),
    titleLarge: GoogleFonts.playfairDisplay(
        textStyle: body.titleLarge, fontWeight: FontWeight.w600, height: 1.2),
  );

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: BaristaColors.bg,
      foregroundColor: BaristaColors.text,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineSmall,
    ),
    cardTheme: CardThemeData(
      color: BaristaColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: BaristaColors.border, width: 1.5),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: BaristaColors.surface,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: BaristaColors.border, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: BaristaColors.border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: BaristaColors.amber, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: BaristaColors.red, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: BaristaColors.red, width: 1.5),
      ),
      labelStyle: const TextStyle(color: BaristaColors.muted),
      hintStyle: const TextStyle(color: BaristaColors.muted),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: BaristaColors.espresso,
        foregroundColor: BaristaColors.bg,
        minimumSize: const Size.fromHeight(52),
        elevation: 0,
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: BaristaColors.amber),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.white
            : BaristaColors.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? BaristaColors.green
            : BaristaColors.border,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    dividerTheme: const DividerThemeData(
      color: BaristaColors.border,
      thickness: 1,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: BaristaColors.bg,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: BaristaColors.espresso,
      contentTextStyle: GoogleFonts.inter(color: BaristaColors.bg),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: BaristaColors.surfaceWarm,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: textTheme.headlineSmall,
      contentTextStyle:
          body.bodyMedium?.copyWith(color: BaristaColors.text),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: BaristaColors.amber,
    ),
  );
}

/// Overline label style (Inter 12, letterSpacing, muted, uppercase source).
TextStyle overlineStyle(BuildContext context) => GoogleFonts.inter(
      fontSize: 12,
      letterSpacing: 1.5,
      fontWeight: FontWeight.w600,
      color: BaristaColors.muted,
    );
