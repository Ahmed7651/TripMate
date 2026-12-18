import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color primary = Color(0xFF187566);
  static const Color darkTeal = Color(0xFF103F3B);
  static const Color mint = Color(0xFFDDF0E7);
  static const Color background = Color(0xFFF8F7F2);
  static const Color textDark = Color(0xFF243A36);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: background,
      fontFamily: 'Roboto',
    );
  }
}
