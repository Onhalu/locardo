import 'package:material_ui/material_ui.dart';

import 'brand_colors.dart';
import 'locardo_colors.dart';

const playfairFamily = 'Playfair Display';
const jakartaFamily = 'Plus Jakarta Sans';

TextStyle playfair({
  required double fontSize,
  FontWeight weight = FontWeight.w700,
  Color color = BrandColors.forest,
  double height = 1.15,
}) => TextStyle(
  fontFamily: playfairFamily,
  fontWeight: weight,
  fontSize: fontSize,
  color: color,
  height: height,
);

TextStyle jakarta({
  required double fontSize,
  FontWeight weight = FontWeight.w400,
  Color color = BrandColors.forest,
  double height = 1.25,
  List<FontFeature>? features,
}) => TextStyle(
  fontFamily: jakartaFamily,
  fontWeight: weight,
  fontSize: fontSize,
  color: color,
  height: height,
  fontFeatures: features,
);

TextStyle jakartaFigures({
  required double fontSize,
  FontWeight weight = FontWeight.w700,
  Color color = BrandColors.forest,
}) => jakarta(
  fontSize: fontSize,
  weight: weight,
  color: color,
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
    displayLarge: playfair(fontSize: 48),
    displayMedium: playfair(fontSize: 40),
    displaySmall: playfair(fontSize: 32),
    headlineLarge: playfair(fontSize: 28),
    headlineMedium: playfair(fontSize: 24),
    headlineSmall: playfair(fontSize: 22, weight: FontWeight.w600),
    titleLarge: jakarta(fontSize: 20, weight: FontWeight.w700, height: 1.2),
    titleMedium: jakarta(fontSize: 16, weight: FontWeight.w600),
    titleSmall: jakarta(fontSize: 14, weight: FontWeight.w600),
    bodyLarge: jakarta(fontSize: 16),
    bodyMedium: jakarta(fontSize: 14),
    bodySmall: jakarta(fontSize: 12, color: BrandColors.bark),
    labelLarge: jakarta(fontSize: 14, weight: FontWeight.w600),
    labelMedium: jakarta(fontSize: 12, weight: FontWeight.w600),
    labelSmall: jakarta(fontSize: 12, weight: FontWeight.w600),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: BrandColors.cream,
    textTheme: text,
    extensions: [LocardoColors.light],
    appBarTheme: AppBarTheme(
      backgroundColor: BrandColors.shellFill,
      foregroundColor: BrandColors.cream,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: jakarta(
        fontSize: 20,
        weight: FontWeight.w700,
        color: BrandColors.cream,
        height: 1.1,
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
      contentTextStyle: jakarta(fontSize: 14, color: BrandColors.cream),
    ),
  );
}
