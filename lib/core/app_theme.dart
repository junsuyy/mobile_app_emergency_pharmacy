import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Encapsulation: builds light and dark ThemeData solely from DESIGN.md tokens without Flutter defaults.
class AppTheme {
  const AppTheme._();

  static const String fontFamily = 'AtkinsonHyperlegible';

  static final ThemeData light = _build(Brightness.light, AppColors.light);
  static final ThemeData dark = _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final TextTheme textTheme = _buildTextTheme(colors);
    final ColorScheme colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.hijau,
      onPrimary: colors.diAtasHijau,
      secondary: colors.hijau,
      onSecondary: colors.diAtasHijau,
      error: colors.darurat,
      onError: colors.diAtasHijau,
      surface: colors.permukaan,
      onSurface: colors.teks,
      onSurfaceVariant: colors.teks2,
      outline: colors.garis,
      surfaceContainerHighest: colors.permukaan2,
    );

    final ButtonStyle baseButtonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 56)),
      elevation: const WidgetStatePropertyAll<double>(0),
      shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      textStyle: WidgetStatePropertyAll<TextStyle>(textTheme.labelLarge!),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.latar,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.latar,
        foregroundColor: colors.teks,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      dividerTheme: DividerThemeData(
        color: colors.garis,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: baseButtonStyle.copyWith(
          backgroundColor: WidgetStatePropertyAll<Color>(colors.hijau),
          foregroundColor: WidgetStatePropertyAll<Color>(colors.diAtasHijau),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: baseButtonStyle.copyWith(
          foregroundColor: WidgetStatePropertyAll<Color>(colors.hijau),
          side: WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: colors.hijau, width: 1.5),
          ),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[colors],
    );
  }

  static TextTheme _buildTextTheme(AppColors colors) {
    // Smallest token size is 14 per DESIGN.md legibility rules.
    const double minHeight14 = 20 / 14;
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        height: 36 / 32,
        fontWeight: FontWeight.w700,
        color: colors.teks,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        height: 34 / 28,
        fontWeight: FontWeight.w700,
        color: colors.teks,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        height: 26 / 20,
        fontWeight: FontWeight.w700,
        color: colors.teks,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: colors.teks,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        height: minHeight14,
        fontWeight: FontWeight.w400,
        color: colors.teks2,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        height: minHeight14,
        fontWeight: FontWeight.w400,
        color: colors.teks2,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 17,
        height: 20 / 17,
        fontWeight: FontWeight.w700,
        color: colors.diAtasHijau,
      ),
    );
  }
}
