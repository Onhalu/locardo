import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/card_attribution.dart';
import '../data/game_data.dart';
import '../services/analytics_service.dart';
import 'game_config.dart';

/// Overridden in `main()` once assets are loaded.
final gameDataProvider = Provider<GameData>(
  (ref) => throw UnimplementedError('gameDataProvider must be overridden'),
);

/// Overridden in `main()`.
final preferencesProvider = Provider<SharedPreferencesWithCache>(
  (ref) => throw UnimplementedError('preferencesProvider must be overridden'),
);

/// Overridden in `main()` once attribution data is loaded.
final cardAttributionsProvider = Provider<List<CardAttribution>>(
  (ref) =>
      throw UnimplementedError('cardAttributionsProvider must be overridden'),
);

/// `?preview=3` forces a three-card pyramid from the first round so the
/// layout can be reviewed without playing up to score 10. Scoring is unchanged.
GameConfig gameConfigFromUri(Uri uri) {
  if (uri.queryParameters['preview'] == '3') {
    return const GameConfig(threeCardsFromScore: 0, threeCardShare: 1);
  }
  return const GameConfig();
}

final gameConfigProvider = Provider<GameConfig>(
  (ref) => gameConfigFromUri(Uri.base),
);

const bestStreakKey = 'best_streak';
const localeKey = 'locale';
const preferenceKeys = {bestStreakKey, localeKey};

const supportedLanguageCodes = ['cs', 'de', 'en'];

/// Public link used in shared results.
const gameUrl = 'https://locardo.limitlessdreams.cz';

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final saved = ref.watch(preferencesProvider).getString(localeKey);
    return Locale(supportedLanguageCodes.contains(saved) ? saved! : 'cs');
  }

  Future<void> select(String languageCode) async {
    final previous = state.languageCode;
    state = Locale(languageCode);
    await ref.read(preferencesProvider).setString(localeKey, languageCode);
    ref
        .read(analyticsProvider.notifier)
        .trackLanguageChange(from: previous, to: languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class BestStreakController extends Notifier<int> {
  @override
  int build() => ref.watch(preferencesProvider).getInt(bestStreakKey) ?? 0;

  /// Returns true when [score] is a new personal best.
  Future<bool> submit(int score) async {
    if (score <= state) return false;
    state = score;
    await ref.read(preferencesProvider).setInt(bestStreakKey, score);
    return true;
  }
}

final bestStreakProvider = NotifierProvider<BestStreakController, int>(
  BestStreakController.new,
);
