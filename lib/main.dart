import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers.dart';
import 'core/theme/brand_typography.dart';
import 'data/card_attribution.dart';
import 'data/card_parser.dart';
import 'data/card_translation_parser.dart';
import 'data/game_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerOnestLicense();

  final GameData data;
  final List<CardAttribution> attributions;
  try {
    data = await loadGameData(rootBundle);
    attributions = parseCardAttributions(
      await rootBundle.loadString(cardAttributionsAsset),
    );
  } on CardDataException catch (e) {
    runApp(_DataErrorApp(e.errors));
    return;
  } on CardAttributionException catch (e) {
    runApp(_DataErrorApp([e.message]));
    return;
  } on CardTranslationException catch (e) {
    runApp(_DataErrorApp(e.errors));
    return;
  }
  final preferences = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: preferenceKeys,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        gameDataProvider.overrideWithValue(data),
        cardAttributionsProvider.overrideWithValue(attributions),
        preferencesProvider.overrideWithValue(preferences),
      ],
      child: const LocardoApp(),
    ),
  );
}

/// Shown instead of the game when the card data fails validation, so broken
/// data is never played. Text is intentionally not localized: localization
/// is not loaded at this point and the screen is meant for developers.
class _DataErrorApp extends StatelessWidget {
  const _DataErrorApp(this.errors);

  final List<String> errors;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('Locardo – invalid card data')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [for (final e in errors) Text(e)],
      ),
    ),
  );
}
