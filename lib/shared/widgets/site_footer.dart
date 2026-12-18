import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../features/game/open_link.dart';

const _siteUrl = 'https://www.limitlessdreams.cz/';

/// Slim bar in the same fill as the app bar. One centered copyright line.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final quiet = onest(
      fontSize: 13,
      weight: FontWeight.w500,
      color: BrandColors.cream,
      height: 1.2,
    );
    final link =
        onest(
          fontSize: 13,
          weight: FontWeight.w700,
          color: BrandColors.cream,
          height: 1.2,
        ).copyWith(
          decoration: TextDecoration.underline,
          decorationColor: BrandColors.cream,
        );
    return Material(
      color: BrandColors.shellFill,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('© 2026 ', style: quiet),
                Semantics(
                  link: true,
                  button: true,
                  label: 'Limitless Dreams',
                  child: InkWell(
                    onTap: () => openExternalLink(_siteUrl),
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 2,
                      ),
                      child: ExcludeSemantics(
                        child: Text('Limitless Dreams', style: link),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
