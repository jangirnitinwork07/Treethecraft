import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Gallery palette: warm cream walls, charcoal type, earthy accents.
class AppColors {
  AppColors._();

  static const cream = Color(0xFFFAF8F5);
  static const paper = Color(0xFFFFFFFF);
  static const linen = Color(0xFFF1ECE4); // image placeholders, subtle panels
  static const charcoal = Color(0xFF1E1E1E);
  static const muted = Color(0xFF6E6862);
  static const border = Color(0xFFE6E0D7);
  static const terracotta = Color(0xFFC0643E);
  static const terracottaSoft = Color(0xFFF6E6DE);
  static const sage = Color(0xFF7D9172);
  static const sageSoft = Color(0xFFE7EDE3);
  static const ochre = Color(0xFFC99A3B);
  static const ochreSoft = Color(0xFFF7EDD8);
  static const error = Color(0xFFB3261E);
  static const scrim = Color(0x99000000);
}

class AppText {
  AppText._();

  static TextStyle display(BuildContext context) => GoogleFonts.cormorantGaramond(
        fontSize: _scale(context, 44, 60),
        fontWeight: FontWeight.w500,
        height: 1.05,
        color: AppColors.charcoal,
      );

  static TextStyle headline({double size = 32}) => GoogleFonts.cormorantGaramond(
        fontSize: size,
        fontWeight: FontWeight.w600,
        height: 1.15,
        color: AppColors.charcoal,
      );

  static TextStyle overline({Color color = AppColors.terracotta}) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.2,
        color: color,
      );

  static TextStyle body({double size = 15, Color color = AppColors.charcoal}) =>
      GoogleFonts.inter(fontSize: size, height: 1.6, color: color);

  static TextStyle label({double size = 13, Color color = AppColors.muted}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: FontWeight.w500, color: color);

  static double _scale(BuildContext context, double small, double large) =>
      MediaQuery.sizeOf(context).width < 600 ? small : large;
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.terracotta,
      brightness: Brightness.light,
      primary: AppColors.charcoal,
      onPrimary: AppColors.cream,
      secondary: AppColors.terracotta,
      onSecondary: Colors.white,
      tertiary: AppColors.sage,
      surface: AppColors.cream,
      onSurface: AppColors.charcoal,
      error: AppColors.error,
    );

    const radius = BorderRadius.all(Radius.circular(10));
    const buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 18);
    final buttonText = GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.3);

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: AppColors.charcoal,
        displayColor: AppColors.charcoal,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.charcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: AppText.headline(size: 22),
      ),
      dividerColor: AppColors.border,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.charcoal,
          foregroundColor: AppColors.cream,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.muted,
          padding: buttonPadding,
          textStyle: buttonText,
          shape: const RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.charcoal,
          side: const BorderSide(color: AppColors.charcoal),
          padding: buttonPadding,
          textStyle: buttonText,
          shape: const RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.charcoal,
          textStyle: buttonText,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paper,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: AppText.label(size: 14),
        floatingLabelStyle: AppText.label(size: 14, color: AppColors.charcoal),
        border: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.charcoal, width: 1.4),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.error),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.paper,
        selectedColor: AppColors.charcoal,
        side: const BorderSide(color: AppColors.border),
        labelStyle: AppText.label(color: AppColors.charcoal),
        secondaryLabelStyle: AppText.label(color: AppColors.cream),
        shape: const StadiumBorder(),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.charcoal,
        contentTextStyle: AppText.body(size: 14, color: AppColors.cream),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.terracotta),
    );
  }
}
