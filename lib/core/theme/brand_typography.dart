import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'brand_colors.dart';

/// Onest (SIL OFL 1.1), the same variable font as Vandery's `BrandTypography`.
///
/// The bundled font's default instance is Regular (wght 400), so every style
/// sets an explicit `wght` axis. Onest has no `opsz` axis. Former Playfair
/// Display 600 and 700 both map to Onest 700. Former Plus Jakarta Sans UI
/// text keeps its weight, drawn in Onest.
abstract final class BrandTypography {
  static const family = 'Onest';

  /// Variable font bundled from google/fonts `ofl/onest`.
  static const fontAsset = 'assets/fonts/Onest[wght].ttf';

  /// Uppercase Czech carons (Ž, Ř, Ů, Ď, Ť) need at least this line height.
  static const minLineHeight = 1.2;

  static const licenseAsset = 'assets/licenses/OFL.txt';

  /// −1% from 24 sp up, 0 below.
  static double letterSpacingFor(double fontSize) =>
      fontSize >= 24 ? fontSize * -0.01 : 0;

  /// Former Playfair Display weight. 600 and 700 both become Onest 700.
  static FontWeight mapHeadingWeight(FontWeight weight) =>
      weight == FontWeight.w600 || weight == FontWeight.w700
      ? FontWeight.w700
      : weight;

  static TextStyle text({
    required double fontSize,
    FontWeight weight = FontWeight.w400,
    Color color = BrandColors.forest,
    double height = 1.25,
    double? letterSpacing,
    List<FontFeature>? features,
  }) {
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: const ['Roboto'],
      fontSize: fontSize,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: height < minLineHeight ? minLineHeight : height,
      letterSpacing: letterSpacing ?? letterSpacingFor(fontSize),
      color: color,
      fontFeatures: features,
    );
  }

  /// Headings and card titles.
  static TextStyle heading({
    required double fontSize,
    FontWeight weight = FontWeight.w700,
    Color color = BrandColors.forest,
    double height = minLineHeight,
    List<FontFeature>? features,
  }) => text(
    fontSize: fontSize,
    weight: mapHeadingWeight(weight),
    color: color,
    height: height,
    features: features,
  );
}

bool _onestLicenseRegistered = false;

/// Registers the Onest OFL with [LicenseRegistry]. Safe to call once.
void registerOnestLicense() {
  if (_onestLicenseRegistered) return;
  _onestLicenseRegistered = true;
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString(BrandTypography.licenseAsset);
    yield LicenseEntryWithLineBreaks(const ['Onest'], text);
  });
}
