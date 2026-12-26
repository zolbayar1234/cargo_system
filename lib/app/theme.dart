import 'package:material_ui/material_ui.dart';

class AppColors {
  static const blue = Color(0xFF185FA5);
  static const lightBlue = Color(0xFFE6F1FB);
  static const darkBlue = Color(0xFF0C447C);
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.blue,
        primary: AppColors.blue,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.lightBlue, width: 2),
        ),
      ),
    );
  }
}
