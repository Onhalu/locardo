import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/locardo_button.dart';
import '../game/game_controller.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final best = ref.watch(bestStreakProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.appTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displayMedium,
                  ),
                  const SizedBox(height: 8),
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
                    style: jakartaFigures(
                      fontSize: 16,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _LanguagePicker(),
                ],
              ),
            ),
          ),
        ),
      ),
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
              style: jakarta(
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
