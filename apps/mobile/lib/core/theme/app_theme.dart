import 'package:flutter/material.dart';

/// Palette: the sky before Fajr, with first light as the one accent.
abstract final class AppColors {
  static const night = Color(0xFF0B0F1E);
  static const surface = Color(0xFF0D1226);
  static const panel = Color(0xFF121830);
  static const panel2 = Color(0xFF1A2142);
  static const line = Color(0xFF2A3259);
  static const text = Color(0xFFECEAF4);
  static const muted = Color(0xFF9397B6);
  static const dawn = Color(0xFFF4B860);
  static const glow = Color(0xFFFFD98A);
  static const onDawn = Color(0xFF241604);
  static const sage = Color(0xFF7FD1AE);
  static const rose = Color(0xFFF0908A);
  static const quranInk = Color(0xFFE9E4D6);
}

abstract final class AppFonts {
  static const body = 'ReadexPro';
  static const display = 'ReemKufi';
  static const quran = 'AmiriQuran';
}

/// Text styles. The bundled fonts are variable, so each weight also sets the
/// `wght` axis explicitly.
abstract final class AppText {
  static TextStyle _s(String family, double size, FontWeight w,
          {Color color = AppColors.text, double? height}) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        fontWeight: w,
        fontVariations: [FontVariation.weight(w.value.toDouble())],
        color: color,
        height: height,
      );

  static TextStyle display(double size, {FontWeight w = FontWeight.w600, Color color = AppColors.text}) =>
      _s(AppFonts.display, size, w, color: color, height: 1.25);

  static TextStyle body(double size, {FontWeight w = FontWeight.w400, Color color = AppColors.text}) =>
      _s(AppFonts.body, size, w, color: color, height: 1.5);

  static TextStyle muted(double size, {FontWeight w = FontWeight.w400}) =>
      body(size, w: w, color: AppColors.muted);

  static TextStyle quran(double size) => const TextStyle(
        fontFamily: AppFonts.quran,
        color: AppColors.quranInk,
        height: 2.1,
      ).copyWith(fontSize: size);
}

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    surface: AppColors.surface,
    primary: AppColors.dawn,
    onPrimary: AppColors.onDawn,
    secondary: AppColors.sage,
    error: AppColors.rose,
    onSurface: AppColors.text,
    outline: AppColors.line,
    outlineVariant: AppColors.line,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.surface,
    fontFamily: AppFonts.body,
    textTheme: TextTheme(
      headlineMedium: AppText.display(24),
      titleLarge: AppText.display(20),
      titleMedium: AppText.display(16),
      bodyLarge: AppText.body(15),
      bodyMedium: AppText.body(14),
      bodySmall: AppText.muted(12),
      labelLarge: AppText.body(14, w: FontWeight.w500),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: AppText.display(20),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.dawn.withValues(alpha: 0.14),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? AppColors.dawn : AppColors.muted,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => AppText.body(11.5,
          color: s.contains(WidgetState.selected) ? AppColors.dawn : AppColors.muted)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.text,
      contentTextStyle: AppText.body(14, w: FontWeight.w500, color: AppColors.night),
      actionTextColor: AppColors.onDawn,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerColor: AppColors.line,
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    listTileTheme: const ListTileThemeData(iconColor: AppColors.muted),
  );
}
