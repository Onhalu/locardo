import 'dart:math' as math;
import 'dart:ui';

/// WCAG 2 relative luminance. [Color] channels are 0–1.
double relativeLuminance(Color color) {
  double linear(double channel) => channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * linear(color.r) +
      0.7152 * linear(color.g) +
      0.0722 * linear(color.b);
}

/// Contrast ratio in the range 1–21.
double contrastRatio(Color foreground, Color background) {
  final lighter = math.max(
    relativeLuminance(foreground),
    relativeLuminance(background),
  );
  final darker = math.min(
    relativeLuminance(foreground),
    relativeLuminance(background),
  );
  return (lighter + 0.05) / (darker + 0.05);
}

/// CIE76 ΔE. Used to keep neighbouring map zones distinguishable.
double deltaE76(Color a, Color b) {
  final labA = _lab(a);
  final labB = _lab(b);
  final dL = labA.$1 - labB.$1;
  final dA = labA.$2 - labB.$2;
  final dB = labA.$3 - labB.$3;
  return math.sqrt(dL * dL + dA * dA + dB * dB);
}

(double, double, double) _lab(Color color) {
  double linear(double channel) => channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  final r = linear(color.r);
  final g = linear(color.g);
  final b = linear(color.b);
  final x = r * 0.4124564 + g * 0.3575761 + b * 0.1804375;
  final y = r * 0.2126729 + g * 0.7151522 + b * 0.0721750;
  final z = r * 0.0193339 + g * 0.1191920 + b * 0.9503041;
  const xn = 0.95047;
  const yn = 1.0;
  const zn = 1.08883;
  double f(double t) {
    const delta = 6 / 29;
    return t > delta * delta * delta
        ? math.pow(t, 1 / 3).toDouble()
        : t / (3 * delta * delta) + 4 / 29;
  }

  final fx = f(x / xn);
  final fy = f(y / yn);
  final fz = f(z / zn);
  return (116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz));
}
