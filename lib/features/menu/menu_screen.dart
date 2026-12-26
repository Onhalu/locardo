import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../services/analytics_service.dart';
import '../../shared/widgets/locardo_button.dart';
import '../../shared/widgets/site_footer.dart';
import '../game/game_controller.dart';
import '../game/open_link.dart';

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
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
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
                          style: onestFigures(
                            fontSize: 16,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Row(
                children: [
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: _SupportPill(),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  _FlagLanguagePicker(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const SiteFooter(),
    );
  }
}

class _SupportPill extends ConsumerWidget {
  const _SupportPill();

  static const _url = 'https://buymeacoffee.com/limitlessdreams';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = AppLocalizations.of(context).menuSupport;
    return Semantics(
      link: true,
      button: true,
      label: label,
      child: Material(
        color: BrandColors.neutral,
        shape: const StadiumBorder(
          side: BorderSide(color: BrandColors.forest, width: 1.5),
        ),
        child: InkWell(
          key: const Key('support-link'),
          onTap: () {
            ref.read(analyticsProvider.notifier).trackSupportClick(
              language: ref.read(localeProvider).languageCode,
            );
            openExternalLink(_url);
          },
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  size: 18,
                  color: BrandColors.forest,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: onest(
                    fontSize: 13,
                    weight: FontWeight.w700,
                    height: 1.2,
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

class _FlagLanguagePicker extends ConsumerWidget {
  const _FlagLanguagePicker();

  static const _labels = {'cs': 'Čeština', 'de': 'Deutsch', 'en': 'English'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider).languageCode;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final code in supportedLanguageCodes) ...[
          if (code != supportedLanguageCodes.first) const SizedBox(width: 6),
          _FlagButton(
            code: code,
            label: _labels[code]!,
            selected: current == code,
            onPressed: () => ref.read(localeProvider.notifier).select(code),
          ),
        ],
      ],
    );
  }
}

class _FlagButton extends StatelessWidget {
  const _FlagButton({
    required this.code,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String code;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // Selected: 42 px outer, 3 px forest stroke, 2 px cream gap, 32 px flag.
    final outer = selected ? 42.0 : 34.0;
    final flag = selected ? 32.0 : 26.0;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: SizedBox(
          width: outer,
          height: outer,
          child: Material(
            color: BrandColors.cream,
            shape: CircleBorder(
              side: BorderSide(
                color: selected ? BrandColors.forest : BrandColors.beige,
                width: selected ? 3 : 1,
              ),
            ),
            child: InkWell(
              key: Key('lang-$code'),
              onTap: onPressed,
              customBorder: const CircleBorder(),
              child: Center(
                child: Opacity(
                  opacity: selected ? 1 : 0.55,
                  child: ClipOval(
                    child: SizedBox(
                      width: flag,
                      height: flag,
                      child: CustomPaint(painter: _FlagPainter(code)),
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

/// Miniature vector flags. Emoji flags render as letter pairs in Chromium.
class _FlagPainter extends CustomPainter {
  const _FlagPainter(this.code);

  final String code;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide * 0.18)),
    );
    switch (code) {
      case 'de':
        _germany(canvas, size);
      case 'en':
        _unitedKingdom(canvas, size);
      default:
        _czechia(canvas, size);
    }
    canvas.restore();
  }

  void _czechia(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h / 2),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h / 2, w, h / 2),
      Paint()..color = const Color(0xFFD7141A),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(w * 0.46, h / 2)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF11457E),
    );
  }

  void _germany(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final band = h / 3;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, band),
      Paint()..color = const Color(0xFF000000),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, band, w, band),
      Paint()..color = const Color(0xFFDD0000),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, band * 2, w, band),
      Paint()..color = const Color(0xFFFFCE00),
    );
  }

  void _unitedKingdom(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const blue = Color(0xFF012169);
    const white = Color(0xFFFFFFFF);
    const red = Color(0xFFC8102E);
    canvas.drawRect(Offset.zero & size, Paint()..color = blue);

    void line(Offset a, Offset b, Color color, double width) {
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.square,
      );
    }

    line(Offset(0, 0), Offset(w, h), white, h * 0.28);
    line(Offset(w, 0), Offset(0, h), white, h * 0.28);
    line(Offset(0, 0), Offset(w, h), red, h * 0.1);
    line(Offset(w, 0), Offset(0, h), red, h * 0.1);
    line(Offset(w / 2, 0), Offset(w / 2, h), white, w * 0.34);
    line(Offset(0, h / 2), Offset(w, h / 2), white, h * 0.34);
    line(Offset(w / 2, 0), Offset(w / 2, h), red, w * 0.18);
    line(Offset(0, h / 2), Offset(w, h / 2), red, h * 0.18);
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.code != code;
}
