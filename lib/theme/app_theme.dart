import 'package:material_ui/material_ui.dart';

/// Chipotle-inspired colour palette.
class AppColors {
  AppColors._();

  static const Color adoboBrown = Color(0xFF451400);
  static const Color chiliRed = Color(0xFFA81612);
  static const Color cream = Color(0xFFF7F2E7);
  static const Color kraft = Color(0xFFE5D3B3);
  static const Color avocado = Color(0xFF6B8E23);
}

/// Builds the Material 3 theme used throughout the app.
ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.adoboBrown,
    primary: AppColors.adoboBrown,
    secondary: AppColors.chiliRed,
    surface: AppColors.cream,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.adoboBrown,
      foregroundColor: Colors.white,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
        color: Colors.white,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.chiliRed,
      foregroundColor: Colors.white,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.kraft,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(backgroundColor: AppColors.chiliRed),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      filled: true,
      fillColor: Colors.white,
    ),
  );
}
