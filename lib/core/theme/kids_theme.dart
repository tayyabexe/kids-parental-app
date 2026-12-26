import 'package:kids_cartoon_hub/ui/material.dart';

class KidsTheme {
  static const Color primaryColor = Color(0xFFFFB703); // Sunburst Amber / Yellow
  static const Color secondaryColor = Color(0xFF02C39A); // Vibrant Aqua Teal
  static const Color accentColor = Color(0xFFFB8500); // Tangerine Orange
  static const Color funPinkColor = Color(0xFFFF006E); // Bubblegum Pink
  static const Color backgroundColor = Color(0xFFFFFBEB); // Warm Cream
  static const Color surfaceColor = Colors.white;

  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: funPinkColor,
        surface: surfaceColor,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Color(0xFF1E293B),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1E293B),
          letterSpacing: 0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFFDE68A), width: 2),
        ),
        margin: const EdgeInsets.all(12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: secondaryColor,
          foregroundColor: Colors.white,
          elevation: 4,
          minimumSize: const Size(120, 56), // Minimum 56dp touch targets for children
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ),
      iconTheme: const IconThemeData(
        size: 32, // Large touchable icons
        color: Color(0xFF0F172A),
      ),
    );
  }
}
