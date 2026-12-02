import 'package:flutter/material.dart';

/// One set of colours for the whole app.
class Palette {
  const Palette({
    required this.brightness,
    required this.night,
    required this.surface,
    required this.panel,
    required this.panel2,
    required this.line,
    required this.text,
    required this.muted,
    required this.dawn,
    required this.glow,
    required this.onDawn,
    required this.sage,
    required this.rose,
    required this.quranInk,
  });

  final Brightness brightness;
  final Color night, surface, panel, panel2, line, text, muted, dawn, glow, onDawn, sage, rose, quranInk;

  /// The sky before Fajr, with first light as the one accent.
  static const dark = Palette(
    brightness: Brightness.dark,
    night: Color(0xFF0B0F1E),
    surface: Color(0xFF0D1226),
    panel: Color(0xFF121830),
    panel2: Color(0xFF1A2142),
    line: Color(0xFF2A3259),
    text: Color(0xFFECEAF4),
    muted: Color(0xFF9397B6),
    dawn: Color(0xFFF4B860),
    glow: Color(0xFFFFD98A),
    onDawn: Color(0xFF241604),
    sage: Color(0xFF7FD1AE),
    rose: Color(0xFFF0908A),
    quranInk: Color(0xFFE9E4D6),
  );

  /// Morning paper: the same accents, deepened enough to read on light.
  static const light = Palette(
    brightness: Brightness.light,
    night: Color(0xFFFBF8F1),
    surface: Color(0xFFF6F1E7),
    panel: Color(0xFFFFFDF8),
    panel2: Color(0xFFEDE5D5),
    line: Color(0xFFE0D6C2),
    text: Color(0xFF1E2236),
    muted: Color(0xFF6A6E86),
    dawn: Color(0xFFA9650F),
    glow: Color(0xFFC9821E),
    onDawn: Color(0xFFFFFBF2),
    sage: Color(0xFF2E7D5B),
    rose: Color(0xFFB8433B),
    quranInk: Color(0xFF2A2418),
  );
}

/// The current palette's colours. The app swaps the palette when the theme
/// changes and rebuilds every widget, so screens read these directly.
abstract final class AppColors {
  static Palette current = Palette.dark;

  static Color get night => current.night;
  static Color get surface => current.surface;
  static Color get panel => current.panel;
  static Color get panel2 => current.panel2;
  static Color get line => current.line;
  static Color get text => current.text;
  static Color get muted => current.muted;
  static Color get dawn => current.dawn;
  static Color get glow => current.glow;
  static Color get onDawn => current.onDawn;
  static Color get sage => current.sage;
  static Color get rose => current.rose;
  static Color get quranInk => current.quranInk;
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
          {Color? color, double? height}) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        fontWeight: w,
        fontVariations: [FontVariation.weight(w.value.toDouble())],
        color: color ?? AppColors.text,
        height: height,
      );

  static TextStyle display(double size, {FontWeight w = FontWeight.w600, Color? color}) =>
      _s(AppFonts.display, size, w, color: color, height: 1.25);

  static TextStyle body(double size, {FontWeight w = FontWeight.w400, Color? color}) =>
      _s(AppFonts.body, size, w, color: color, height: 1.5);

  static TextStyle muted(double size, {FontWeight w = FontWeight.w400}) =>
      body(size, w: w, color: AppColors.muted);

  static TextStyle quran(double size, {double height = 2.1}) => TextStyle(
        fontFamily: AppFonts.quran,
        color: AppColors.quranInk,
        height: height,
        fontSize: size,
      );
}

ThemeData buildTheme(Palette palette) {
  AppColors.current = palette;
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.dawn, brightness: palette.brightness).copyWith(
    surface: AppColors.surface,
    primary: AppColors.dawn,
    onPrimary: AppColors.onDawn,
    secondary: AppColors.sage,
    error: AppColors.rose,
    onSurface: AppColors.text,
    outline: AppColors.line,
    outlineVariant: AppColors.line,
    surfaceContainerHighest: AppColors.panel2,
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
    dividerTheme: DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(iconColor: AppColors.muted),
  );
}
