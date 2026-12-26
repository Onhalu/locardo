import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../features/game/open_link.dart';
import '../../l10n/app_localizations.dart';
import '../../services/analytics_config.dart';
import '../../services/analytics_service.dart';

/// Compact, non-blocking GDPR cookie consent card docked at the bottom of the
/// viewport so it never overlaps the support pill, language flags, lives
/// indicator, or gameplay buttons on any screen size.
class CookieConsentBanner extends ConsumerWidget {
  const CookieConsentBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider);
    if (!analytics.showBanner) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 680;

    final copy = Text.rich(
      TextSpan(
        style: onest(
          fontSize: 13,
          weight: FontWeight.w500,
          height: 1.35,
        ),
        children: [
          TextSpan(text: '${l10n.cookieBannerText} '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Semantics(
              link: true,
              button: true,
              label: l10n.cookieBannerPrivacyLink,
              child: InkWell(
                key: const Key('cookie-privacy-link'),
                onTap: () => openExternalLink(privacyPolicyUrl),
                borderRadius: BorderRadius.circular(4),
                child: Text(
                  l10n.cookieBannerPrivacyLink,
                  style: onest(
                    fontSize: 13,
                    weight: FontWeight.w700,
                    height: 1.35,
                  ).copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: BrandColors.forest,
                  ),
                ),
              ),
            ),
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );

    final buttons = Row(
      mainAxisSize: wide ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (wide) ...[
          SizedBox(
            width: 124,
            child: _ConsentButton(
              key: const Key('cookie-reject'),
              label: l10n.cookieBannerReject,
              onPressed: () => ref.read(analyticsProvider.notifier).reject(),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 124,
            child: _ConsentButton(
              key: const Key('cookie-accept'),
              label: l10n.cookieBannerAccept,
              onPressed: () => ref.read(analyticsProvider.notifier).accept(),
            ),
          ),
        ] else ...[
          Expanded(
            child: _ConsentButton(
              key: const Key('cookie-reject'),
              label: l10n.cookieBannerReject,
              onPressed: () => ref.read(analyticsProvider.notifier).reject(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ConsentButton(
              key: const Key('cookie-accept'),
              label: l10n.cookieBannerAccept,
              onPressed: () => ref.read(analyticsProvider.notifier).accept(),
            ),
          ),
        ],
      ],
    );

    return ColoredBox(
      color: BrandColors.cream,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Semantics(
                container: true,
                liveRegion: true,
                child: Material(
                  key: const Key('cookie-consent-banner'),
                  color: BrandColors.neutral,
                  elevation: 2,
                  shadowColor: BrandColors.forest.withValues(alpha: 0.16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(
                      color: BrandColors.forest,
                      width: 1.5,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    child: wide
                        ? Row(
                            children: [
                              Expanded(child: copy),
                              const SizedBox(width: 16),
                              buttons,
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              copy,
                              const SizedBox(height: 10),
                              buttons,
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Equal-weight button used for both Accept and Reject to satisfy GDPR
/// symmetry requirements (no dark patterns).
class _ConsentButton extends StatelessWidget {
  const _ConsentButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: BrandColors.forest,
        backgroundColor: BrandColors.cream,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        side: const BorderSide(color: BrandColors.forest, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: onest(fontSize: 14, weight: FontWeight.w700, height: 1.1),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, maxLines: 1),
      ),
    );
  }
}
