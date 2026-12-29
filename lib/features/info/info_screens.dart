import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/site_footer.dart';
import '../game/open_link.dart';
import 'how_to_carousel.dart';

class _InfoScaffold extends StatelessWidget {
  const _InfoScaffold({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      leading: BackButton(onPressed: () => context.go('/')),
    ),
    body: SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ),
    ),
    bottomNavigationBar: const SiteFooter(),
  );
}

const vyslapniUrl = 'https://www.vyslapni.cz/';

class _VyslapniParagraph extends StatelessWidget {
  const _VyslapniParagraph({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    const marker = 'Vyšlápni.cz';
    final index = text.indexOf(marker);
    final style = Theme.of(context).textTheme.bodyLarge;
    if (index < 0) {
      return Text(text, key: const Key('about-vyslapni'), style: style);
    }
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, index)),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: InkWell(
              key: const Key('about-vyslapni-link'),
              onTap: () => openExternalLink(vyslapniUrl),
              child: Text(
                marker,
                style: (style ?? const TextStyle()).copyWith(
                  decoration: TextDecoration.underline,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          TextSpan(text: text.substring(index + marker.length)),
        ],
      ),
      key: const Key('about-vyslapni'),
    );
  }
}

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key, this.onBack});

  /// Set when opened from a running game, to return to that same game.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.howToPlayTitle),
        leading: BackButton(onPressed: onBack ?? () => context.go('/')),
      ),
      body: const SafeArea(bottom: false, child: HowToCarousel()),
      bottomNavigationBar: const SiteFooter(),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InfoScaffold(
      title: l10n.aboutTitle,
      children: [
        const Center(
          child: Image(
            image: AssetImage('assets/logo/locardo_logo.png'),
            width: 180,
            semanticLabel: 'Locardo',
            filterQuality: FilterQuality.high,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.aboutOrigin,
          key: const Key('about-origin'),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.aboutAuthor,
          key: const Key('about-author'),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.aboutGraphics,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            key: const Key('about-credits-link'),
            onPressed: () => context.go('/credits'),
            child: Text(l10n.licensesTitle),
          ),
        ),
        const SizedBox(height: 20),
        _VyslapniParagraph(text: l10n.aboutVyslapni),
      ],
    );
  }
}
