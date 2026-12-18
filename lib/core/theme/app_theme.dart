import 'package:material_ui/material_ui.dart';

import 'brand_colors.dart';
import 'brand_typography.dart';
import 'locardo_colors.dart';

/// UI text in Onest. Weights match the former Plus Jakarta Sans styles.
TextStyle onest({
  required double fontSize,
  FontWeight weight = FontWeight.w400,
  Color color = BrandColors.forest,
  double height = 1.25,
  List<FontFeature>? features,
}) => BrandTypography.text(
  fontSize: fontSize,
  weight: weight,
  color: color,
  height: height,
  features: features,
);

/// Headings and card titles. Former Playfair 600/700 both become Onest 700.
TextStyle onestHeading({
  required double fontSize,
  FontWeight weight = FontWeight.w700,
  Color color = BrandColors.forest,
  double height = BrandTypography.minLineHeight,
  List<FontFeature>? features,
}) => BrandTypography.heading(
  fontSize: fontSize,
  weight: weight,
  color: color,
  height: height,
  features: features,
);

/// Streak and score figures stay tabular.
TextStyle onestFigures({
  required double fontSize,
  FontWeight weight = FontWeight.w700,
  Color color = BrandColors.forest,
}) => onest(
  fontSize: fontSize,
  weight: weight,
  color: color,
  height: BrandTypography.minLineHeight,
  features: const [FontFeature.tabularFigures()],
);

/// Light paper theme. Dark mode is intentionally absent (OQ-1).
ThemeData buildAppTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: BrandColors.forest,
        brightness: Brightness.light,
      ).copyWith(
        primary: BrandColors.forest,
        onPrimary: BrandColors.cream,
        secondary: BrandColors.sage,
        onSecondary: BrandColors.forest,
        error: BrandColors.error,
        onError: BrandColors.neutral,
        surface: BrandColors.cream,
        onSurface: BrandColors.forest,
        surfaceContainerLowest: BrandColors.neutral,
        surfaceContainerLow: BrandColors.neutral,
        surfaceContainer: BrandColors.cream,
        surfaceContainerHigh: BrandColors.neutral,
        surfaceContainerHighest: BrandColors.neutral,
        outline: BrandColors.bark,
        outlineVariant: BrandColors.beige,
      );

  final text = TextTheme(
    displayLarge: onestHeading(fontSize: 48),
    displayMedium: onestHeading(fontSize: 40),
    displaySmall: onestHeading(fontSize: 32),
    headlineLarge: onestHeading(fontSize: 28),
    headlineMedium: onestHeading(fontSize: 24),
    headlineSmall: onestHeading(fontSize: 22),
    titleLarge: onest(fontSize: 20, weight: FontWeight.w700, height: 1.2),
    titleMedium: onest(fontSize: 16, weight: FontWeight.w600),
    titleSmall: onest(fontSize: 14, weight: FontWeight.w600),
    bodyLarge: onest(fontSize: 16),
    bodyMedium: onest(fontSize: 14),
    bodySmall: onest(fontSize: 12, color: BrandColors.bark),
    labelLarge: onest(fontSize: 14, weight: FontWeight.w600),
    labelMedium: onest(fontSize: 12, weight: FontWeight.w600),
    labelSmall: onest(fontSize: 12, weight: FontWeight.w600),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    fontFamily: BrandTypography.family,
    scaffoldBackgroundColor: BrandColors.cream,
    textTheme: text,
    extensions: [LocardoColors.light],
    appBarTheme: AppBarTheme(
      backgroundColor: BrandColors.shellFill,
      foregroundColor: BrandColors.cream,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: onest(
        fontSize: 20,
        weight: FontWeight.w700,
        color: BrandColors.cream,
        height: 1.2,
      ),
      iconTheme: const IconThemeData(color: BrandColors.cream, size: 24),
    ),
    cardTheme: CardThemeData(
      color: BrandColors.neutral,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: BrandColors.beige),
      ),
    ),
    dialogTheme: const DialogThemeData(backgroundColor: BrandColors.neutral),
    dividerColor: BrandColors.beige,
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: BrandColors.forest,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: BrandColors.forest,
      contentTextStyle: onest(fontSize: 14, color: BrandColors.cream),
    ),
  );
}
