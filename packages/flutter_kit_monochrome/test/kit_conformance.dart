import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_test/flutter_test.dart';

/// Paints every part in every state under [theme] and checks that painting
/// never changes the size of the box it is given.
void expectSkinCoversEveryPart(String name, KitThemeData theme) {
  const List<Set<WidgetState>> stateSets = <Set<WidgetState>>[
    <WidgetState>{},
    <WidgetState>{WidgetState.hovered},
    <WidgetState>{WidgetState.pressed},
    <WidgetState>{WidgetState.focused},
    <WidgetState>{WidgetState.selected},
    <WidgetState>{WidgetState.disabled},
    <WidgetState>{WidgetState.error},
    <WidgetState>{WidgetState.selected, WidgetState.disabled},
  ];
  testWidgets('$name paints every part in every state without layout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      KitApp(
        theme: theme,
        home: Wrap(
          children: <Widget>[
            for (final KitPart part in KitPart.values)
              for (final Set<WidgetState> states in stateSets)
                SizedBox(
                  width: 37,
                  height: 23,
                  child: KitSurface(
                    part: part,
                    states: states,
                    child: const SizedBox.shrink(),
                  ),
                ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    final Finder surfaces = find.byType(KitSurface);
    // The page background plus one surface per part and state.
    expect(
      surfaces.evaluate().length,
      1 + KitPart.values.length * stateSets.length,
    );
    for (int i = 1; i < surfaces.evaluate().length; i++) {
      expect(tester.getSize(surfaces.at(i)), const Size(37, 23));
    }
  });
}
