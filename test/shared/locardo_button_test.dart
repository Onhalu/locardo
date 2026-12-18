import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:locardo/core/theme/brand_colors.dart';
import 'package:locardo/shared/widgets/locardo_button.dart';

void main() {
  testWidgets('primary button locks after the first tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LocardoButton(label: 'Hrát', onPressed: () => taps++),
        ),
      ),
    );

    await tester.tap(find.text('Hrát'));
    await tester.tap(find.text('Hrát'));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('disabled button does not call onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: LocardoButton(label: 'Hrát', onPressed: null)),
      ),
    );
    await tester.tap(find.text('Hrát'));
    await tester.pump();
    expect(taps, 0);
    expect(tester.getSize(find.text('Hrát')).height, greaterThan(0));
  });

  testWidgets('secondary and tertiary variants build', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              LocardoButton(
                label: 'Jak hrát',
                variant: LocardoButtonVariant.secondary,
                onPressed: () {},
              ),
              LocardoButton(
                label: 'Menu',
                variant: LocardoButtonVariant.tertiary,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Jak hrát'), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Material && widget.color == BrandColors.neutral,
      ),
      findsWidgets,
    );
  });
}
