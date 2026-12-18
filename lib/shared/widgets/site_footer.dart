import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../features/game/open_link.dart';
import '../../l10n/app_localizations.dart';

const _siteUrl = 'https://www.limitlessdreams.cz/';
const _privacyUrl = 'https://www.limitlessdreams.cz/ochrana-osobnich-udaju/';
const _email = 'ahoj@limitlessdreams.cz';

/// Slim bar in the same fill as the app bar. One row on a wide window,
/// wraps on a phone.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final quiet = onest(
      fontSize: 12,
      weight: FontWeight.w500,
      color: BrandColors.cream,
      height: 1.2,
    );
    return Material(
      color: BrandColors.shellFill,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 2,
            runSpacing: 0,
            children: [
              _FooterLink(
                label: 'limitlessdreams.cz',
                onTap: () => openExternalLink(_siteUrl),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                child: Text('© 2026 Limitless Dreams', style: quiet),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                child: Text('IČO 22512195', style: quiet),
              ),
              _FooterLink(
                label: _email,
                onTap: () => openExternalLink('mailto:$_email'),
              ),
              _FooterLink(
                label: l10n.menuAbout,
                onTap: () => context.go('/about'),
              ),
              _FooterLink(
                label: l10n.footerPrivacy,
                onTap: () => openExternalLink(_privacyUrl),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: ExcludeSemantics(
            child: Text(
              label,
              style:
                  onest(
                    fontSize: 12,
                    weight: FontWeight.w600,
                    color: BrandColors.cream,
                    height: 1.2,
                  ).copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: BrandColors.cream,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
