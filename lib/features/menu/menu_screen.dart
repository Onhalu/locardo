import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/locardo_button.dart';
import '../../shared/widgets/site_footer.dart';
import '../game/game_controller.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final best = ref.watch(bestStreakProvider);

    final logoWidth = math.min(240.0, MediaQuery.sizeOf(context).width - 64);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/logo/locardo_logo.png',
                    key: const Key('locardo-logo'),
                    width: logoWidth,
                    height: logoWidth * 512 / 507,
                    fit: BoxFit.contain,
                    semanticLabel: l10n.appTitle,
                    filterQuality: FilterQuality.high,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.appTagline,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: BrandColors.bark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 32),
                  LocardoButton(
                    autofocus: true,
                    label: l10n.menuPlay,
                    icon: Icons.play_arrow,
                    onPressed: () {
                      ref.read(gameControllerProvider.notifier).newGame();
                      context.go('/play');
                    },
                  ),
                  const SizedBox(height: 12),
                  LocardoButton(
                    variant: LocardoButtonVariant.secondary,
                    label: l10n.menuHowToPlay,
                    icon: Icons.help_outline,
                    onPressed: () => context.go('/how-to-play'),
                  ),
                  const SizedBox(height: 12),
                  LocardoButton(
                    variant: LocardoButtonVariant.secondary,
                    label: l10n.menuAbout,
                    icon: Icons.info_outline,
                    onPressed: () => context.go('/about'),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.bestScore(best),
                    textAlign: TextAlign.center,
                    style: onestFigures(fontSize: 16, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 24),
                  const _LanguagePicker(),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const SiteFooter(),
    );
  }
}

class _LanguagePicker extends ConsumerWidget {
  const _LanguagePicker();

  static const _labels = {'cs': 'Čeština', 'de': 'Deutsch', 'en': 'English'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(localeProvider).languageCode;
    return Column(
      children: [
        Text(l10n.menuLanguage, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final code in supportedLanguageCodes)
              _LanguageChip(
                label: _labels[code]!,
                selected: current == code,
                onPressed: () => ref.read(localeProvider.notifier).select(code),
              ),
          ],
        ),
      ],
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? BrandColors.forest : BrandColors.neutral,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: BrandColors.forest, width: 1.5),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              label,
              style: onest(
                fontSize: 14,
                weight: FontWeight.w600,
                color: selected ? BrandColors.cream : BrandColors.forest,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
