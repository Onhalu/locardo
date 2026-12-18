import 'package:material_ui/material_ui.dart';

/// Lightens [color] by [amount] in HSL lightness (0–1). Used for hover fills.
Color lighten(Color color, [double amount = 0.06]) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
}
