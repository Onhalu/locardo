import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';

/// Branded 1080×1080 result artwork rendered off-screen for PNG export.
class ResultShareCard extends StatelessWidget {
  const ResultShareCard({
    super.key,
    required this.headline,
    required this.scoreLabel,
    required this.footer,
    this.recordLabel,
  });

  static const size = 1080.0;

  final String headline;
  final String scoreLabel;
  final String footer;
  final String? recordLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ColoredBox(
        color: BrandColors.cream,
        child: Padding(
          padding: const EdgeInsets.all(64),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: BrandColors.neutral,
              borderRadius: BorderRadius.circular(48),
              border: Border.all(color: BrandColors.forest, width: 10),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(56, 64, 56, 56),
              child: Column(
                children: [
                  Image.asset(
                    'assets/logo/locardo_logo.png',
                    height: 220,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                  const Spacer(),
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: onestHeading(fontSize: 52, color: BrandColors.forest),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    scoreLabel,
                    textAlign: TextAlign.center,
                    style: onestFigures(
                      fontSize: 72,
                      color: BrandColors.forest,
                    ),
                  ),
                  if (recordLabel != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      recordLabel!,
                      textAlign: TextAlign.center,
                      style: onest(
                        fontSize: 32,
                        weight: FontWeight.w700,
                        color: BrandColors.terracotta,
                      ),
                    ),
                  ],
                  const Spacer(),
                  Text(
                    footer,
                    textAlign: TextAlign.center,
                    style: onest(
                      fontSize: 28,
                      weight: FontWeight.w600,
                      color: BrandColors.bark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
