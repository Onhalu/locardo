import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/features/map/cz_map.dart';

import '../support/pump_app.dart';

bool _rotated(Matrix4 matrix) => (matrix.storage[0] - 1).abs() > 0.05;

void main() {
  testWidgets('cards turn in order and no markers appear after the reveal', (
    tester,
  ) async {
    await pumpLocardo(
      tester,
      size: const Size(390, 740),
      config: threeCardConfig,
      openGame: true,
    );

    await tester.tap(find.byKey(const Key('answer-yes')));
    await tester.pump();
    // The first ticker frame only arms the animation; the next one advances it.
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 40));

    final first = tester.widget<Transform>(
      find.byKey(const Key('flip-transform-1')),
    );
    final second = tester.widget<Transform>(
      find.byKey(const Key('flip-transform-2')),
    );
    expect(_rotated(first.transform), isTrue);
    expect(_rotated(second.transform), isFalse);
    expect(find.bySemanticsLabel('v pořádku'), findsNothing);
    expect(find.bySemanticsLabel('porušení pravidla'), findsNothing);

    await tester.pump(const Duration(milliseconds: 700));
    final settled =
        find.bySemanticsLabel('v pořádku').evaluate().length +
        find.bySemanticsLabel('porušení pravidla').evaluate().length;
    expect(settled, 0);
    expect(find.byKey(const Key('transition-1-2')), findsNothing);
    expect(find.byKey(const Key('transition-2-3')), findsNothing);
    expect(find.byType(CzMap), findsOneWidget);
    for (var i = 1; i <= 3; i++) {
      expect(find.byKey(Key('order-badge-$i')), findsOneWidget);
    }
  });

  testWidgets('reduce motion fades without a 3D turn', (tester) async {
    await pumpLocardo(
      tester,
      size: const Size(800, 900),
      config: threeCardConfig,
      openGame: true,
      disableAnimations: true,
    );

    await tester.tap(find.byKey(const Key('answer-no')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.byKey(const Key('flip-transform-1')), findsNothing);
    expect(find.byKey(const Key('flip-transform-2')), findsNothing);
    expect(find.textContaining(RegExp(r'\bZ[1-4]\b')), findsWidgets);
  });
}
