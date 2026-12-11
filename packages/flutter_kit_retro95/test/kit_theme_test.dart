import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_retro95/flutter_kit_retro95.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Retro95', Retro95Kit.classic());
  expectSkinCoversEveryPart('Retro95 high contrast', Retro95Kit.highContrast());

  test('maps the Retro95 palette onto the shared tokens', () {
    final KitThemeData theme = Retro95Kit.classic();
    final Retro95ThemeData palette = Retro95ThemeData.classic();
    expect(theme.colors.background, palette.face);
    expect(theme.colors.primary, palette.selection);
    expect(theme.motion, KitMotion.none);
    expect(theme.skin, Retro95Skin(palette));
    expect(Retro95Kit.classic(), Retro95Kit.classic());
    expect(Retro95Kit.highContrast().brightness, Brightness.dark);
  });
}
