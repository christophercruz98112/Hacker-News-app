import 'package:flutter/material.dart';

enum AppThemeMode { light, dark, system }

class AppThemeProvider extends ChangeNotifier {
  AppThemeMode _themeMode = AppThemeMode.dark;

  AppThemeMode get themeMode => _themeMode;

  ThemeMode get flutterThemeMode {
    switch (_themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  void setThemeMode(AppThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == AppThemeMode.dark ? AppThemeMode.light : AppThemeMode.dark;
    notifyListeners();
  }
}

class AppTheme {
  static const Color _orangeHN = Color(0xFFFF6600);
  static const Color _blueLink = Color(0xFF1F6FEB);

  // Dark Theme
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0D1117),
    primaryColor: _orangeHN,
    colorScheme: const ColorScheme.dark(
      primary: _orangeHN,
      secondary: _blueLink,
      surface: Color(0xFF161B22),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFFC9D1D9),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF161B22),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF30363D), width: 1),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF161B22),
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Color(0xFFF0F6FC),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: _orangeHN),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF30363D),
      thickness: 1,
      space: 0,
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(color: Color(0xFFF0F6FC), fontWeight: FontWeight.w600),
      titleMedium: TextStyle(color: Color(0xFF8B949E)),
      bodyLarge: TextStyle(color: Color(0xFFC9D1D9)),
      bodyMedium: TextStyle(color: Color(0xFF8B949E)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: _orangeHN,
    ),
  );

  // Light Theme - couleurs avec meilleur contraste
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF6F8FA),
    primaryColor: _orangeHN,
    colorScheme: const ColorScheme.light(
      primary: _orangeHN,
      secondary: _blueLink,
      surface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFF1F2328),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFD0D7DE), width: 1),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Color(0xFF1F2328),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: _orangeHN),
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFFD0D7DE),
      thickness: 1,
      space: 0,
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(color: Color(0xFF1F2328), fontWeight: FontWeight.w600),
      titleMedium: TextStyle(color: Color(0xFF57606A)),
      bodyLarge: TextStyle(color: Color(0xFF1F2328)),
      bodyMedium: TextStyle(color: Color(0xFF57606A)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: _orangeHN,
    ),
  );
}