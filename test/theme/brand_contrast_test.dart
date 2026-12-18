import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/core/theme/brand_colors.dart';
import 'package:locardo/core/theme/contrast.dart';
import 'package:locardo/core/theme/map_zone_colors.dart';

void main() {
  test('brand pairs meet the WCAG table', () {
    void expectRatio(Color foreground, Color background, double ratio) {
      expect(
        contrastRatio(foreground, background),
        closeTo(ratio, 0.2),
        reason: '$foreground on $background',
      );
    }

    expectRatio(BrandColors.forest, BrandColors.cream, 8.53);
    expectRatio(BrandColors.forest, BrandColors.neutral, 9.22);
    expectRatio(BrandColors.cream, BrandColors.forest, 8.53);
    expectRatio(BrandColors.forest, BrandColors.beige, 6.23);
    expectRatio(BrandColors.forest, BrandColors.sage, 3.42);
    expectRatio(BrandColors.bark, BrandColors.cream, 4.84);
    expectRatio(BrandColors.bark, BrandColors.neutral, 5.23);
    expectRatio(BrandColors.error, BrandColors.cream, 5.63);
    expectRatio(BrandColors.error, BrandColors.neutral, 6.08);
    expectRatio(BrandColors.neutral, BrandColors.answerYes, 5.98);
    expectRatio(BrandColors.neutral, BrandColors.error, 6.08);
    expectRatio(BrandColors.cream, BrandColors.shellFill, 3.17);

    expect(
      contrastRatio(BrandColors.forest, BrandColors.sage),
      greaterThanOrEqualTo(3),
    );
    expect(
      contrastRatio(BrandColors.bark, BrandColors.neutral),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(BrandColors.neutral, BrandColors.answerYes),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('neighbouring map zones stay distinguishable', () {
    for (var zone = 1; zone < 4; zone++) {
      expect(
        deltaE76(mapZoneFill(zone), mapZoneFill(zone + 1)),
        greaterThanOrEqualTo(12),
        reason: 'Z$zone to Z${zone + 1}',
      );
    }
    expect(mapZoneFill(1), BrandColors.mapZ1);
    expect(mapZoneFill(2), BrandColors.mapZ2);
    expect(mapZoneFill(3), BrandColors.mapZ3);
    expect(mapZoneFill(4), BrandColors.mapZ4);
  });
}
