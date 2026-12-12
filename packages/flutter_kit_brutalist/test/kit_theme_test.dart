import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Brutalist', BrutalistKit.light());
  expectSkinCoversEveryPart('Brutalist dark', BrutalistKit.dark());
  expectSkinCoversEveryPart('Brutalist rounded', BrutalistKit.light(radius: 8));

  test('maps the brutalist palette onto the shared tokens', () {
    final KitThemeData theme = BrutalistKit.light();
    final BrutalistThemeData brutal = BrutalistThemeData.light();
    expect(theme.colors.background, brutal.colors.paper);
    expect(theme.colors.primary, brutal.colors.primary);
    expect(theme.colors.border, brutal.colors.ink);
    expect(theme.skin, BrutalistSkin(brutal));
    expect(BrutalistKit.light(), BrutalistKit.light());
    expect(BrutalistKit.light().brightness, Brightness.light);
    expect(BrutalistKit.dark().brightness, Brightness.dark);
    expect(BrutalistKit.dark().name, 'Brutalist dark');
  });

  testWidgets('hover lifts the shadow without moving the box', (
    WidgetTester tester,
  ) async {
    Future<Rect> pumpButton(Set<WidgetState> states) async {
      await tester.pumpWidget(
        KitApp(
          theme: BrutalistKit.light(),
          home: Center(
            child: SizedBox(
              width: 120,
              height: 40,
              child: KitSurface(
                part: KitPart.buttonPrimary,
                states: states,
                child: const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getRect(find.byType(KitSurface).last);
    }

    final Rect rest = await pumpButton(<WidgetState>{});
    final Rect hovered = await pumpButton(<WidgetState>{WidgetState.hovered});
    final Rect pressed = await pumpButton(<WidgetState>{WidgetState.pressed});
    expect(hovered, rest);
    expect(pressed, rest);
  });
}
