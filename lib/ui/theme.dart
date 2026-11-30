import 'package:flutter/material.dart';
import 'package:save_pass/ui/colors.dart';
import 'package:save_pass/ui/text_styles.dart';

const _smallTextScaleFactor = 0.80;
const _largeTextScaleFactor = 1.20;

/// Namespace for the App [ThemeData].
class AppTheme {
  /// Dark `ThemeData` for App UI.
  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: AppColors.white,
        secondary: AppColors.secondary,
        onSecondary: AppColors.black900,
        error: AppColors.red,
        surface: AppColors.black900,
        onSurface: AppColors.white,
      ),
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.black900,
      appBarTheme: _appBarTheme,
      elevatedButtonTheme: _elevatedButtonTheme,
      outlinedButtonTheme: _outlinedButtonTheme,
      textTheme: _textTheme,
      dialogTheme: _dialogTheme,
      tooltipTheme: _tooltipTheme,
      bottomSheetTheme: _bottomSheetTheme,
      tabBarTheme: _tabBarTheme,
      dividerTheme: _dividerTheme,
      snackBarTheme: _snackBarTheme,
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.accent,
        selectionHandleColor: AppColors.accent,
      ),
      useMaterial3: true,
    );
  }

  /// `ThemeData` for App UI for small screens.
  static ThemeData get small {
    return dark.copyWith(textTheme: _scaledTextTheme(_smallTextScaleFactor));
  }

  /// `ThemeData` for App UI for medium screens.
  static ThemeData get medium {
    return dark.copyWith(textTheme: _scaledTextTheme(_smallTextScaleFactor));
  }

  /// `ThemeData` for App UI for large screens.
  static ThemeData get large {
    return dark.copyWith(textTheme: _scaledTextTheme(_largeTextScaleFactor));
  }

  static TextTheme get _textTheme => _scaledTextTheme(1);

  static TextTheme _scaledTextTheme(double factor) {
    TextStyle scale(TextStyle style) =>
        style.copyWith(fontSize: style.fontSize! * factor);
    return TextTheme(
      displayLarge: scale(AppTextStyle.headline1),
      displayMedium: scale(AppTextStyle.headline2),
      displaySmall: scale(AppTextStyle.headline3),
      headlineMedium: scale(AppTextStyle.headline4),
      headlineSmall: scale(AppTextStyle.headline5),
      titleLarge: scale(AppTextStyle.headline6),
      titleMedium: scale(AppTextStyle.subtitle1),
      titleSmall: scale(AppTextStyle.subtitle2),
      bodyLarge: scale(AppTextStyle.bodyText1),
      bodyMedium: scale(AppTextStyle.bodyText2),
      bodySmall: scale(AppTextStyle.caption),
      labelSmall: scale(AppTextStyle.overline),
      labelLarge: scale(AppTextStyle.button),
    );
  }

  static AppBarTheme get _appBarTheme {
    return AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      titleTextStyle: AppTextStyle.headline6,
    );
  }

  static ElevatedButtonThemeData get _elevatedButtonTheme {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(30)),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        fixedSize: const Size(208, 54),
      ),
    );
  }

  static OutlinedButtonThemeData get _outlinedButtonTheme {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(30)),
        ),
        side: const BorderSide(color: AppColors.white, width: 2),
        fixedSize: const Size(208, 54),
      ),
    );
  }

  static TooltipThemeData get _tooltipTheme {
    return const TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.black800,
        borderRadius: BorderRadius.all(Radius.circular(5)),
      ),
      padding: EdgeInsets.all(10),
      textStyle: TextStyle(color: AppColors.white),
    );
  }

  static DialogThemeData get _dialogTheme {
    return DialogThemeData(
      backgroundColor: AppColors.black900,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  static BottomSheetThemeData get _bottomSheetTheme {
    return const BottomSheetThemeData(
      backgroundColor: AppColors.black900,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
    );
  }

  static TabBarThemeData get _tabBarTheme {
    return const TabBarThemeData(
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(
          width: 2,
          color: AppColors.primary,
        ),
      ),
      labelColor: AppColors.primary,
      unselectedLabelColor: AppColors.black25,
      indicatorSize: TabBarIndicatorSize.tab,
    );
  }

  static DividerThemeData get _dividerTheme {
    return const DividerThemeData(
      space: 0,
      thickness: 1,
      color: AppColors.black25,
    );
  }

  static SnackBarThemeData get _snackBarTheme {
    return SnackBarThemeData(
      backgroundColor: AppColors.black800,
      contentTextStyle: AppTextStyle.bodyText2,
      behavior: SnackBarBehavior.floating,
    );
  }
}
