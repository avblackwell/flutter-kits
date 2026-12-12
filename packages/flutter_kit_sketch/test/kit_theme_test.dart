import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_sketch/flutter_kit_sketch.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Sketch', SketchKit.paper());
  expectSkinCoversEveryPart('Sketch chalkboard', SketchKit.chalkboard());

  test('maps the sketch palette onto the shared tokens', () {
    final KitThemeData theme = SketchKit.paper();
    const SketchThemeData paper = SketchThemeData.paper();
    expect(theme.colors.background, paper.paperColor);
    expect(theme.colors.foreground, paper.inkColor);
    expect(theme.colors.primary, paper.highlightColor);
    expect(theme.colors.primaryForeground, paper.onHighlightColor);
    expect(theme.skin, const SketchSkin(paper));
    expect(theme.brightness, Brightness.light);
    expect(SketchKit.paper(), SketchKit.paper());
    expect(SketchKit.chalkboard().brightness, Brightness.dark);
    expect(SketchKit.chalkboard().name, 'Sketch chalkboard');
  });

  test('every part has a readable foreground in every state', () {
    for (final KitThemeData theme in <KitThemeData>[
      SketchKit.paper(),
      SketchKit.chalkboard(),
    ]) {
      for (final KitPart part in KitPart.values) {
        for (final WidgetState state in <WidgetState>[
          WidgetState.hovered,
          WidgetState.pressed,
          WidgetState.selected,
          WidgetState.disabled,
          WidgetState.error,
        ]) {
          final Color c = theme.skin.foreground(
            theme,
            KitSurfaceSpec(part, states: <WidgetState>{state}),
          );
          expect(c.a, greaterThan(0.5), reason: '$part $state');
        }
      }
    }
  });
}
