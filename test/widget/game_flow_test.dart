import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/app.dart';
import 'package:locardo/core/game_config.dart';
import 'package:locardo/core/providers.dart';
import 'package:locardo/data/card_attribution.dart';
import 'package:locardo/data/card_parser.dart';
import 'package:locardo/data/game_data.dart';
import 'package:locardo/data/map_parser.dart';
import 'package:locardo/features/game/flip_card.dart';
import 'package:locardo/features/map/cz_map.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

final _hiddenCode = RegExp(r'\b[ZV][1-4]\b');

Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(1280, 1100),
  GameConfig config = const GameConfig(),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final preferences = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: preferenceKeys,
    ),
  );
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
        gameConfigProvider.overrideWithValue(config),
      ],
      child: const LocardoApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('full round: hidden codes, reveal with map, game over', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.byKey(const Key('locardo-logo')), findsOneWidget);
    expect(find.text('Limitless Dreams'), findsOneWidget);
    await tester.tap(find.text('Hrát'));
    await tester.pumpAndSettle();

    var rounds = 0;
    var score = 0;
    while (true) {
      rounds++;
      expect(rounds, lessThan(60), reason: 'game never ended');

      // Before answering: no zone/elevation codes and no map anywhere.
      expect(find.textContaining(_hiddenCode), findsNothing);
      expect(find.byType(CzMap), findsNothing);

      await tester.tap(find.byKey(const Key('answer-yes')));
      await tester.pumpAndSettle();

      // After answering: card backs with codes and the map of all places.
      expect(find.textContaining(_hiddenCode), findsWidgets);
      expect(find.byType(CzMap), findsOneWidget);
      expect(find.text('Mapa posuzovaných míst'), findsOneWidget);

      if (find.text('Zobrazit výsledek').evaluate().isNotEmpty) {
        expect(find.text('Chyba – série končí'), findsOneWidget);
        await tester.tap(find.text('Zobrazit výsledek'));
        await tester.pumpAndSettle();
        break;
      }

      expect(find.text('Další'), findsOneWidget);
      if (find.text('Trefa! +1 bod').evaluate().isNotEmpty) {
        score++;
        expect(find.text('Série: $score'), findsOneWidget);
      }
      await tester.tap(find.text('Další'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Konec hry'), findsOneWidget);
    expect(find.text('Hrát znovu'), findsOneWidget);

    await tester.tap(find.text('Hrát znovu'));
    await tester.pumpAndSettle();
    expect(
      find.text('Navštiv tato místa osobně – přijmi první turistickou výzvu!'),
      findsOneWidget,
    );
    await tester.tap(find.text('Přeskočit a hrát znovu'));
    await tester.pumpAndSettle();
    expect(find.text('Série: 0'), findsOneWidget);
    expect(find.textContaining(_hiddenCode), findsNothing);
  });

  testWidgets('language can be switched to English and German', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byTooltip('English'));
    await tester.pumpAndSettle();
    expect(find.text('Play'), findsOneWidget);

    await tester.tap(find.byTooltip('Deutsch'));
    await tester.pumpAndSettle();
    expect(find.text('Spielen'), findsOneWidget);
  });

  testWidgets('three cards fit a narrow phone screen before and after reveal', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      size: const Size(360, 740),
      config: const GameConfig(threeCardsFromScore: 0, threeCardShare: 1),
    );

    await tester.tap(find.text('Hrát'));
    await tester.pumpAndSettle();
    expect(find.byType(FlipCard), findsNWidgets(3));

    await tester.tap(find.byKey(const Key('answer-no')));
    await tester.pumpAndSettle();
    expect(find.byType(CzMap), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
