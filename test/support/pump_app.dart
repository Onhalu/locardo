import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/app.dart';
import 'package:locardo/core/game_config.dart';
import 'package:locardo/core/providers.dart';
import 'package:locardo/data/card_attribution.dart';
import 'package:locardo/data/card_parser.dart';
import 'package:locardo/data/game_data.dart';
import 'package:locardo/data/map_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const threeCardConfig = GameConfig(threeCardsFromScore: 0, threeCardShare: 1);

Future<void> pumpLocardo(
  WidgetTester tester, {
  Size size = const Size(1280, 1100),
  GameConfig? config,
  String? languageCode,
  double textScale = 1,
  bool openGame = false,
  bool disableAnimations = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  String? clipboardText;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          clipboardText = (call.arguments as Map)['text'] as String?;
          return null;
        case 'Clipboard.getData':
          return <String, dynamic>{'text': clipboardText};
        case 'Clipboard.hasStrings':
          return <String, dynamic>{
            'value': clipboardText != null && clipboardText!.isNotEmpty,
          };
        default:
          return null;
      }
    },
  );
  addTearDown(() {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });

  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  if (disableAnimations) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final preferences = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: preferenceKeys,
    ),
  );
  if (languageCode != null) {
    await preferences.setString(localeKey, languageCode);
  }
  final data = GameData(
    cards: parseCards(File('karetni_vyslap_karty.json').readAsStringSync())
        .cards,
    coordinates: parseCoordinates(File(coordinatesAsset).readAsStringSync()),
    regions: parseRegions(File(regionsAsset).readAsStringSync()),
    localImages: const {},
  );
  final attributions = parseCardAttributions(
    File(cardAttributionsAsset).readAsStringSync(),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        gameDataProvider.overrideWithValue(data),
        cardAttributionsProvider.overrideWithValue(attributions),
        preferencesProvider.overrideWithValue(preferences),
        gameConfigProvider.overrideWithValue(config ?? const GameConfig()),
      ],
      child: const LocardoApp(),
    ),
  );
  await tester.pumpAndSettle();

  if (openGame) {
    final play = switch (languageCode) {
      'de' => 'Spielen',
      'en' => 'Play',
      _ => 'Hrát',
    };
    await tester.tap(find.text(play));
    await tester.pumpAndSettle();
  }
}
