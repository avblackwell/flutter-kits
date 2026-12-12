import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_terra/flutter_kit_terra.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Terra', TerraKit.light());
  expectSkinCoversEveryPart('Terra dark', TerraKit.dark());

  test('maps the Terra palette onto the shared tokens', () {
    final KitThemeData light = TerraKit.light();
    expect(light.colors.primary, TerraPalette.light.selection);
    expect(light.colors.background, TerraPalette.light.page);
    expect(light.brightness, Brightness.light);
    expect(light.skin, const TerraSkin(TerraPalette.light));
    expect(TerraKit.dark().brightness, Brightness.dark);
    expect(TerraKit.light(), TerraKit.light());
  });

  test('selected rows and the default button have readable text', () {
    for (final KitThemeData theme in <KitThemeData>[
      TerraKit.light(),
      TerraKit.dark(),
    ]) {
      for (final (KitPart part, Set<WidgetState> states)
          in <(KitPart, Set<WidgetState>)>[
            (KitPart.listItem, <WidgetState>{WidgetState.selected}),
            (KitPart.tableRow, <WidgetState>{WidgetState.selected}),
            (KitPart.buttonPrimary, <WidgetState>{}),
            (KitPart.menuItem, <WidgetState>{WidgetState.hovered}),
          ]) {
        final Color fg = theme.skin.foreground(
          theme,
          KitSurfaceSpec(part, states: states),
        );
        final Color bg = part == KitPart.buttonPrimary
            ? TerraPalette.light.accent
            : (theme.brightness == Brightness.light
                  ? TerraPalette.light.selection
                  : TerraPalette.dark.selection);
        final double l1 = fg.computeLuminance();
        final double l2 = bg.computeLuminance();
        final double ratio =
            (l1 > l2 ? l1 + 0.05 : l2 + 0.05) /
            (l1 > l2 ? l2 + 0.05 : l1 + 0.05);
        expect(ratio, greaterThanOrEqualTo(4.5), reason: '${theme.name} $part');
      }
    }
  });
}
