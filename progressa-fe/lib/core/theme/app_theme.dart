import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF2563EB); // Blue 600
  static const Color accentColor = Color(0xFF60A5FA); // Blue 400
  static const Color backgroundColor = Color(0xFF18181B); // Zinc 950
  static const Color cardColor = Color(0xFF27272A); // Zinc 800
  static const Color textColor = Colors.white;
  static const Color subtextColor = Color(0xFFA1A1AA); // Zinc 400
  static const Color surfaceColor = Color(
    0xFF27272A,
  ); // Zinc 800 (equivalent to cardColor)
  static const Color borderColor = Color(0xFF3F3F46); // Zinc 700 (Solid)

  // Status Colors
  static const Color success = Color(0xFF10B981); // Emerald 500
  static const Color warning = Color(0xFFF59E0B); // Amber 500
  static const Color danger = Color(0xFFEF4444); // Red 500
  static const Color info = Color(0xFF3B82F6); // Blue 500

  // Stat Reference Colors
  static const Color statsGrades = Color(0xFF34D399); // Emerald 400
  static const Color statsAttendance = Color(0xFFFB7185); // Rose 400
  static const Color statsExams = Color(0xFF818CF8); // Indigo 400
  static const Color statsSchedule = Color(0xFF22D3EE); // Cyan 400

  // Timetable Palette
  static const List<Color> timetablePalette = [
    Color(0xFF6C63FF),
    Color(0xFF00BFA6),
    Color(0xFFFF6B6B),
    Color(0xFFFFB74D),
    Color(0xFF42A5F5),
    Color(0xFFAB47BC),
  ];

  static Color getScoreColor(double score, {Color? seedColor}) {
    if (score >= 15) return const Color(0xFF4ADE80); // Green 400
    if (score >= 10) return seedColor ?? primaryColor;
    if (score >= 7) return const Color(0xFFFBBF24); // Amber 400
    return const Color(0xFFF87171); // Red 400
  }

  static Color getSubjectColor(String subjectName, {Color? seedColor}) {
    final name = subjectName.toLowerCase();
    if (name.contains('math')) return const Color(0xFF3B82F6); // Blue 500
    if (name.contains('physique') || name.contains('scien')) {
      return const Color(0xFF8B5CF6); // Violet 500
    }
    if (name.contains('fran') ||
        name.contains('arab') ||
        name.contains('angl')) {
      return const Color(0xFFF59E0B); // Amber 500
    }
    if (name.contains('technique') || name.contains('info')) {
      return const Color(0xFF10B981); // Emerald 500
    }
    if (name.contains('hist') ||
        name.contains('géo') ||
        name.contains('philo')) {
      return const Color(0xFF8B4513); // Saddle Brown
    }
    return seedColor ?? primaryColor;
  }

  /// Returns the appropriate theme based on locale and optional primary color
  static ThemeData getTheme(
    Brightness brightness,
    String locale, {
    Color? seedColor,
    bool useDarkAccent = false,
  }) {
    final effectiveSeedColor = seedColor ?? primaryColor;
    final baseTheme = brightness == Brightness.light
        ? getLightTheme(effectiveSeedColor)
        : getDarkTheme(effectiveSeedColor, useAccent: useDarkAccent);

    return baseTheme.copyWith(
      textTheme: GoogleFonts.cairoTextTheme(baseTheme.textTheme),
    );
  }

  static ThemeData getLightTheme(Color seedColor) => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
      surface: Colors.white,
      onSurface: const Color(0xFF18181B), // Zinc 900
      secondary: seedColor,
    ).copyWith(primary: seedColor, secondary: seedColor, surface: Colors.white),
    scaffoldBackgroundColor: const Color(0xFFFAFAFA), // Zinc 50
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: const Color(0xFFE4E4E7), width: 1), // Zinc 200
      ),
    ),
    dividerColor: const Color(0xFFE4E4E7), // Zinc 200
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: Color(0xFF18181B), // Zinc 900
        fontWeight: FontWeight.bold,
      ),
      bodyLarge: TextStyle(color: Color(0xFF18181B)), // Zinc 900
      bodyMedium: TextStyle(color: Color(0xFF71717A)), // Zinc 500
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Color(0xFF18181B), // Zinc 900
      ),
      iconTheme: IconThemeData(color: Color(0xFF18181B)),
    ),
    splashFactory: NoSplash.splashFactory, // Remove ripple "glow"
    hoverColor: Colors.transparent,
    highlightColor: Colors.transparent,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      prefixIconColor: seedColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE4E4E7)), // Zinc 200
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE4E4E7)), // Zinc 200
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: seedColor, width: 2),
      ),
      hintStyle: const TextStyle(color: Color(0xFF71717A)), // Zinc 500
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: seedColor,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorColor: seedColor,
      labelColor: seedColor,
      unselectedLabelColor: const Color(0xFF71717A), // Zinc 500
      indicatorSize: TabBarIndicatorSize.label,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: seedColor,
      foregroundColor: Colors.white,
      elevation: 0,
      hoverElevation: 0,
      focusElevation: 0,
      highlightElevation: 0,
    ),
  );

  static ThemeData getDarkTheme(Color seedColor, {bool useAccent = false}) {
    Color effectivePrimary = seedColor;

    if (useAccent) {
      // Derive a lighter accent version of the primary color
      final hsl = HSLColor.fromColor(seedColor);
      effectivePrimary = hsl
          .withLightness((hsl.lightness + 0.15).clamp(0.0, 0.9))
          .withSaturation((hsl.saturation + 0.1).clamp(0.0, 1.0))
          .toColor();
    }

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: effectivePrimary,
        brightness: Brightness.dark,
        surface: cardColor,
        onSurface: textColor,
      ).copyWith(primary: effectivePrimary, secondary: effectivePrimary),
      primaryColor: effectivePrimary,
      scaffoldBackgroundColor: backgroundColor,
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      dividerColor: borderColor,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(color: textColor),
        bodyMedium: TextStyle(color: subtextColor),
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
      splashFactory: NoSplash.splashFactory, // Remove ripple "glow"
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        prefixIconColor: effectivePrimary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: effectivePrimary, width: 2),
        ),
        hintStyle: const TextStyle(color: subtextColor),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: effectivePrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: effectivePrimary,
        labelColor: effectivePrimary,
        unselectedLabelColor: subtextColor,
        indicatorSize: TabBarIndicatorSize.label,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: effectivePrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        hoverElevation: 0,
        focusElevation: 0,
        highlightElevation: 0,
      ),
    );
  }
}
