import 'package:flutter/widgets.dart';
import 'package:flutter_kit_clay/flutter_kit_clay.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Clay', ClayKit.light());
  expectSkinCoversEveryPart('Clay dark', ClayKit.dark());
  expectSkinCoversEveryPart(
    'Clay from seed',
    ClayKit.fromSeed(const Color(0xFF6FB7E9)),
  );

  test('maps the clay theme onto the shared tokens', () {
    final KitThemeData theme = ClayKit.light();
    final ClayThemeData clay = ClayThemeData.light();
    expect(theme.colors.primary, clay.primary);
    expect(theme.colors.primaryForeground, clay.onPrimary);
    expect(theme.colors.foreground, clay.onSurface);
    expect(theme.colors.ring, clay.focusRing);
    expect(theme.brightness, Brightness.light);
    expect(ClayKit.dark().brightness, Brightness.dark);
    expect(ClayKit.light(), ClayKit.light());
    expect(
      ClayKit.fromSeed(
        const Color(0xFF6FB7E9),
        brightness: Brightness.dark,
      ).brightness,
      Brightness.dark,
    );
  });

  testWidgets('shared widgets are painted with clay', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      KitApp(
        theme: ClayKit.light(),
        home: Column(
          children: <Widget>[
            const KitCard(title: 'Card'),
            KitButton(onPressed: () {}, label: 'Button'),
          ],
        ),
      ),
    );
    await tester.pump();
    for (final Type type in <Type>[KitCard, KitButton]) {
      final Iterable<Container> boxes = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(type),
          matching: find.byType(Container),
        ),
      );
      expect(
        boxes.any((Container c) => c.decoration is ClayDecoration),
        isTrue,
        reason: '$type should be painted with ClayDecoration',
      );
    }
  });

  testWidgets('buttons sink into the clay when pressed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      KitApp(
        theme: ClayKit.light(),
        home: Center(
          child: KitButton(onPressed: () {}, label: 'Press'),
        ),
      ),
    );
    double depth() => tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(KitButton),
            matching: find.byType(Container),
          ),
        )
        .map((Container c) => c.decoration)
        .whereType<ClayDecoration>()
        .single
        .depth;
    expect(depth(), greaterThan(0));
    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.byType(KitButton)),
    );
    await tester.pumpAndSettle();
    expect(depth(), lessThan(0));
    await gesture.up();
    await tester.pumpAndSettle();
  });
}
