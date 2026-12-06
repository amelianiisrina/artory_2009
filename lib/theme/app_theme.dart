import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return _buildTheme(
      isDark: false,
      background: AppColors.pearl,
      surface: AppColors.white,
      text: AppColors.deepPlum,
      secondaryText: AppColors.secondaryText,
      border: AppColors.border,
    );
  }

  static ThemeData get darkTheme {
    return _buildTheme(
      isDark: true,
      background: const Color(0xFF171320),
      surface: const Color(0xFF241D30),
      text: const Color(0xFFF5EFFB),
      secondaryText: const Color(0xFFC1B5D0),
      border: const Color(0xFF40354F),
    );
  }

  static ThemeData _buildTheme({
    required bool isDark,
    required Color background,
    required Color surface,
    required Color text,
    required Color secondaryText,
    required Color border,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.orchid,
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: isDark ? AppColors.softViolet : AppColors.orchid,
      secondary: AppColors.rosePink,
      surface: surface,
      error: AppColors.coralRed,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: background,
      fontFamily: AppTextStyles.body.fontFamily,
      colorScheme: colorScheme,

      textTheme: ThemeData(
        brightness: isDark ? Brightness.dark : Brightness.light,
      ).textTheme.apply(
        bodyColor: text,
        displayColor: text,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        titleTextStyle: AppTextStyles.sectionHeading.copyWith(
          color: text,
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: isDark
            ? AppColors.royalViolet
            : AppColors.lavender,
        labelTextStyle: WidgetStatePropertyAll(
          AppTextStyles.caption.copyWith(
            color: text,
          ),
        ),
      ),

      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
      ),

      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: AppTextStyles.caption.copyWith(
          color: secondaryText,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.orchid,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepPlum,
          foregroundColor: AppColors.white,
          textStyle: AppTextStyles.button,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}