import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Encapsulation: builds light and dark ThemeData solely from DESIGN.md tokens without Flutter defaults.
class AppTheme {
  const AppTheme._();

  static const String fontFamily = 'PlusJakartaSans';

  static final ThemeData light = _build(Brightness.light, AppColors.light);
  static final ThemeData dark = _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final bool isDark = brightness == Brightness.dark;
    final TextTheme textTheme = _buildTextTheme(colors);
    // Keep error on darurat; rute stays separate on AppColors for map lines only.
    final ColorScheme colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.hijau,
      onPrimary: colors.diAtasHijau,
      primaryContainer: colors.tersediaBg,
      onPrimaryContainer: colors.tersediaFg,
      secondary: colors.hijau,
      onSecondary: colors.diAtasHijau,
      error: colors.darurat,
      onError: colors.diAtasHijau,
      surface: colors.permukaan,
      onSurface: colors.teks,
      onSurfaceVariant: colors.teks2,
      surfaceContainerLowest: colors.latar,
      surfaceContainerLow: colors.permukaan,
      surfaceContainer: colors.permukaan,
      surfaceContainerHigh: colors.permukaan2,
      surfaceContainerHighest: colors.permukaan2,
      outline: colors.garis,
      outlineVariant: colors.garis,
      shadow: Colors.transparent,
      surfaceTint: Colors.transparent,
    );

    final SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: colors.latar,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    );

    final ButtonStyle baseButtonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 56)),
      elevation: const WidgetStatePropertyAll<double>(0),
      shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      textStyle: WidgetStatePropertyAll<TextStyle>(textTheme.labelLarge!),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      canvasColor: colors.latar,
      cardColor: colors.permukaan,
      dividerColor: colors.garis,
      shadowColor: Colors.transparent,
      scaffoldBackgroundColor: colors.latar,
      iconTheme: IconThemeData(color: colors.teks, size: 24),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.latar,
        foregroundColor: colors.teks,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: overlayStyle,
      ),
      cardTheme: CardThemeData(
        color: colors.permukaan,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colors.garis),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.permukaan,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.permukaan,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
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
      textButtonTheme: TextButtonThemeData(
        style: baseButtonStyle.copyWith(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
          foregroundColor: WidgetStatePropertyAll<Color>(colors.hijau),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[colors],
    );
  }

  static TextTheme _buildTextTheme(AppColors colors) {
    // Smallest token size is 14 per DESIGN.md legibility rules.
    const double minHeight14 = 20 / 14;
    final TextStyle captionStyle = TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      height: minHeight14,
      fontWeight: FontWeight.w400,
      color: colors.teks2,
    );
    final TextStyle bodyStyle = TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w400,
      color: colors.teks,
    );
    final TextStyle buttonStyle = TextStyle(
      fontFamily: fontFamily,
      fontSize: 17,
      height: 20 / 17,
      fontWeight: FontWeight.w700,
    );

    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        height: 36 / 32,
        letterSpacing: -0.6,
        fontWeight: FontWeight.w700,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        color: colors.teks,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        height: 34 / 28,
        letterSpacing: -0.4,
        fontWeight: FontWeight.w700,
        color: colors.teks,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        height: 26 / 20,
        letterSpacing: -0.2,
        fontWeight: FontWeight.w700,
        color: colors.teks,
      ),
      titleMedium: bodyStyle.copyWith(fontWeight: FontWeight.w700),
      titleSmall: captionStyle.copyWith(fontWeight: FontWeight.w700, color: colors.teks),
      bodyLarge: bodyStyle,
      bodyMedium: captionStyle,
      bodySmall: captionStyle,
      labelLarge: buttonStyle,
      labelMedium: captionStyle.copyWith(fontWeight: FontWeight.w700),
      labelSmall: captionStyle,
    );
  }
}
