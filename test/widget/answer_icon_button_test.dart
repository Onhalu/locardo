import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:locardo/core/theme/brand_colors.dart';
import 'package:locardo/shared/widgets/answer_icon_button.dart';

void main() {
  testWidgets('round answers are 56+, labelled, and lock after one tap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              AnswerIconButton(
                key: const Key('answer-yes'),
                kind: AnswerKind.yes,
                semanticsLabel: 'Správně',
                onPressed: () => taps++,
              ),
              const SizedBox(width: 32),
              AnswerIconButton(
                key: const Key('answer-no'),
                kind: AnswerKind.no,
                semanticsLabel: 'Špatně',
                onPressed: () => taps++,
              ),
            ],
          ),
        ),
      ),
    );

    final yes = tester.getSize(find.byKey(const Key('answer-yes-face')));
    final no = tester.getSize(find.byKey(const Key('answer-no-face')));
    expect(yes.width, greaterThanOrEqualTo(56));
    expect(yes.height, greaterThanOrEqualTo(56));
    expect(yes.width, closeTo(yes.height, 0.1));
    expect(no.width, greaterThanOrEqualTo(56));
    expect(find.bySemanticsLabel('Správně'), findsOneWidget);
    expect(find.bySemanticsLabel('Špatně'), findsOneWidget);
    expect(find.text('Správně'), findsNothing);
    expect(find.text('Špatně'), findsNothing);

    final gap =
        tester.getRect(find.byKey(const Key('answer-no-face'))).left -
        tester.getRect(find.byKey(const Key('answer-yes-face'))).right;
    expect(gap, greaterThanOrEqualTo(24));

    expect(
      find.byWidgetPredicate(
        (widget) => widget is Material && widget.color == BrandColors.answerYes,
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Material && widget.color == BrandColors.error,
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);

    await tester.tap(find.byKey(const Key('answer-yes')));
    await tester.tap(find.byKey(const Key('answer-yes')));
    await tester.pump();
    expect(taps, 1);
  });
}
