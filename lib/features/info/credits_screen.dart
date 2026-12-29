import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../data/card_attribution.dart';
import '../../domain/game_card.dart';
import '../../l10n/app_localizations.dart';
import '../../services/analytics_service.dart';
import '../../shared/widgets/site_footer.dart';
import '../game/open_link.dart';

const nanoBananaUrl = 'https://gemini.google/overview/image-generation/';
const noticesFileName = 'NOTICES.txt';

class CreditsScreen extends ConsumerStatefulWidget {
  const CreditsScreen({super.key});

  @override
  ConsumerState<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends ConsumerState<CreditsScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cards = ref.watch(cardAttributionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.licensesTitle),
        leading: BackButton(onPressed: () => context.go('/about')),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: _CreditsBody(
                cards: cards,
                gameCards: ref.watch(gameDataProvider).cards,
                search: _search,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _FooterActionLink(
                        key: const Key('credits-notices-link'),
                        label: l10n.creditsNoticesLink,
                        isExternalLink: true,
                        onTap: () => openExternalLink(noticesFileName),
                      ),
                      _FooterActionLink(
                        key: const Key('credits-cookie-settings-link'),
                        label: l10n.creditsCookieSettingsLink,
                        isExternalLink: false,
                        onTap: () =>
                            ref.read(analyticsProvider.notifier).openSettings(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const SiteFooter(),
    );
  }
}

class _CreditsBody extends StatelessWidget {
  const _CreditsBody({
    required this.cards,
    required this.gameCards,
    required this.search,
  });

  final List<CardAttribution> cards;
  final List<GameCard> gameCards;
  final TextEditingController search;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final titles = {
      for (final card in gameCards) card.id: card.localizedName(language),
    };
    final query = search.text.trim().toLowerCase();
    final visible = query.isEmpty
        ? cards
        : cards.where((card) {
            final haystack = [
              '${card.id}',
              '#${card.id}',
              card.title,
              titles[card.id] ?? '',
              card.author ?? '',
              card.license,
            ].join(' ').toLowerCase();
            return haystack.contains(query);
          }).toList();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.licenseMap,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.licenseCoordinates,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.creditsIllustrationsTitle,
                key: const Key('credits-illustrations-title'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              _IntroParagraph(text: l10n.creditsIntro),
              const SizedBox(height: 16),
              TextField(
                key: const Key('credits-search'),
                controller: search,
                decoration: InputDecoration(
                  hintText: l10n.creditsSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: BrandColors.neutral,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: BrandColors.beige),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(l10n.creditsSearchEmpty),
                )
              else
                for (final card in visible)
                  _CreditTile(card: card, title: titles[card.id] ?? card.title),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroParagraph extends StatelessWidget {
  const _IntroParagraph({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    const marker = 'Nano Banana 3';
    final index = text.indexOf(marker);
    final style = Theme.of(context).textTheme.bodyLarge;
    if (index < 0) {
      return Text(text, key: const Key('credits-intro'), style: style);
    }
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, index)),
          _linkSpan(marker, nanoBananaUrl, fontSize: 16),
          TextSpan(text: text.substring(index + marker.length)),
        ],
      ),
      key: const Key('credits-intro'),
    );
  }
}

class _CreditTile extends StatelessWidget {
  const _CreditTile({required this.card, required this.title});

  final CardAttribution card;

  /// Card name in the current UI language.
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: Key('card-credit-${card.id}'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: BrandColors.neutral,
        border: Border.all(color: BrandColors.beige),
        borderRadius: BorderRadius.circular(10),
      ),
      child: _AttributionText(card: card, title: title, l10n: l10n),
    );
  }
}

class _AttributionText extends StatelessWidget {
  const _AttributionText({
    required this.card,
    required this.title,
    required this.l10n,
  });

  final CardAttribution card;
  final String title;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final style = onest(fontSize: 14, height: 1.35);
    if (card.isOwn) {
      return Text(
        '#${card.id} · $title — '
        '${l10n.creditsOwnPhoto.replaceFirst(defaultOwnAuthor, card.ownAuthor)}',
        style: style,
      );
    }

    final author = card.authorUnconfirmed || (card.author ?? '').trim().isEmpty
        ? l10n.creditsAuthorCommons
        : card.author!;
    final source = card.sourceLabel(
      commons: l10n.creditsSourceCommons,
      wikipedia: l10n.cardWiki,
    );
    final children = <InlineSpan>[
      TextSpan(text: '#${card.id} · $title — ${l10n.creditsPhotoLabel} '),
      TextSpan(text: '$author, '),
      _linkSpan(source, card.sourceUrl!),
      const TextSpan(text: ', '),
    ];

    if (card.isCc0) {
      children.addAll([
        TextSpan(text: '${l10n.creditsPublicDomain} / '),
        _linkSpan('CC0', card.licenseUrl!),
        const TextSpan(text: '.'),
      ]);
    } else if (card.isPublicDomain) {
      children.add(TextSpan(text: '${l10n.creditsPublicDomain}.'));
    } else if (card.isShareAlike) {
      children.addAll([
        TextSpan(text: '${l10n.creditsLicenseLabel} '),
        _linkSpan(card.license, card.licenseUrl!),
        TextSpan(text: '. ${l10n.creditsAdaptedShareAlike} '),
        _linkSpan(card.license, card.licenseUrl!),
        const TextSpan(text: '.'),
      ]);
    } else {
      children.addAll([
        TextSpan(text: '${l10n.creditsLicenseLabel} '),
        _linkSpan(card.license, card.licenseUrl!),
        TextSpan(text: '. ${l10n.creditsAdapted}'),
      ]);
    }

    return Text.rich(TextSpan(style: style, children: children));
  }
}

class _FooterActionLink extends StatelessWidget {
  const _FooterActionLink({
    super.key,
    required this.label,
    required this.isExternalLink,
    required this.onTap,
  });

  final String label;
  final bool isExternalLink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final quiet = onest(
      fontSize: 13,
      weight: FontWeight.w500,
      color: BrandColors.bark,
    );
    return Semantics(
      link: isExternalLink,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Text(
          label,
          style: quiet.copyWith(
            decoration: TextDecoration.underline,
            decorationColor: BrandColors.bark,
          ),
        ),
      ),
    );
  }
}

InlineSpan _linkSpan(String label, String url, {double fontSize = 14}) {
  return WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: InkWell(
      onTap: () => openExternalLink(url),
      child: Text(
        label,
        style: onest(
          fontSize: fontSize,
          weight: FontWeight.w600,
          height: 1.35,
        ).copyWith(
          decoration: TextDecoration.underline,
          decorationColor: BrandColors.forest,
        ),
      ),
    ),
  );
}
