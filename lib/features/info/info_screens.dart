import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';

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
  );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(body, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 20),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      border: Border.all(color: BrandColors.beige),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: jakarta(
        fontSize: 16,
        color: BrandColors.bark,
      ).copyWith(fontStyle: FontStyle.italic),
    ),
  );
}

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InfoScaffold(
      title: l10n.howToPlayTitle,
      children: [
        _Placeholder(l10n.howToPlaceholder),
        Text(l10n.howToIntro, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 20),
        _Section(l10n.howToZoneTitle, l10n.howToZone),
        _Section(l10n.howToElevationTitle, l10n.howToElevation),
        _Section(l10n.howToScoringTitle, l10n.howToScoring),
        _Section(l10n.howToMapTitle, l10n.howToMap),
        _Section(
          l10n.howToExampleTitle,
          [
            l10n.howToExampleValid,
            l10n.howToExampleInvalid,
            l10n.howToExampleInvalid2,
          ].map((e) => '• $e').join('\n'),
        ),
      ],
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
        _Placeholder(l10n.aboutPlaceholder),
        Text(
          l10n.aboutAuthorship,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        _Section(
          l10n.licensesTitle,
          [
            l10n.licenseMap,
            l10n.licenseCoordinates,
            l10n.licenseCards,
          ].map((e) => '• $e').join('\n'),
        ),
        OutlinedButton(
          onPressed: () =>
              showLicensePage(context: context, applicationName: l10n.appTitle),
          child: Text(l10n.licenseSoftware),
        ),
      ],
    );
  }
}
