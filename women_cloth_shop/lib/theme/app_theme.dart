import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Every shared colour in the app. Change a colour here to change it everywhere.
abstract final class AppColors {
  static const Color background = Color(0xFFF9F7F2);
  static const Color surfaceMuted = Color(0xFFF6F1EB);
  static const Color border = Color(0xFFE6DCD0);

  /// Dark enough for white text on top, and for small text on white.
  static const Color accent = Color(0xFF8A6A4B);
  static const Color accentSoft = Color(0xFFE8D5C4);

  static const Color text = Color(0xFF2D2926);
  static const Color textMuted = Color(0xFF6E655B);

  static const Color star = Color(0xFFFFB800);
  static const Color success = Color(0xFF3B7A57);
  static const Color error = Color(0xFFC0392B);
}

/// The five text sizes.
abstract final class AppText {
  static const double caption = 11;
  static const double body = 13;
  static const double title = 16;
  static const double heading = 20;
  static const double display = 28;
}

/// The three corner sizes: small controls, fields and buttons, cards.
abstract final class AppRadius {
  static const double small = 8;
  static const double medium = 14;
  static const double large = 24;
}

/// Widest the page content gets on large screens.
const double maxContentWidth = 1200;

/// Side padding that keeps content centred at [maxWidth] on wide screens.
double pagePadding(
  BuildContext context, {
  double min = 20,
  double maxWidth = maxContentWidth,
}) {
  final spare = (MediaQuery.sizeOf(context).width - maxWidth) / 2;
  return spare > min ? spare : min;
}

/// Products per row for a grid of this width.
int productColumns(double width) => width < 560
    ? 2
    : width < 860
        ? 3
        : 4;

/// Headings and the logo use Comfortaa; everything else uses Inter.
ThemeData buildAppTheme() {
  final colors = ColorScheme.fromSeed(seedColor: AppColors.accent).copyWith(
    primary: AppColors.accent,
    onPrimary: Colors.white,
    surface: AppColors.background,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textMuted,
    outlineVariant: AppColors.border,
    error: AppColors.error,
  );
  final base = ThemeData(colorScheme: colors, useMaterial3: true);
  final buttonText = GoogleFonts.inter(
    fontSize: AppText.body,
    fontWeight: FontWeight.w600,
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.comfortaa(
        fontSize: AppText.title,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        textStyle: buttonText,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        elevation: 0,
        textStyle: buttonText,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.text,
      contentTextStyle: GoogleFonts.inter(
        fontSize: AppText.body,
        color: Colors.white,
      ),
    ),
  );
}
