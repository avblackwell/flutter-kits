import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_cyberpunk/flutter_kit_cyberpunk.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Cyberpunk', CyberKit.neon());
  expectSkinCoversEveryPart('Cyberpunk acid', CyberKit.acid());

  test('maps the cyberpunk palette onto the shared tokens', () {
    final KitThemeData theme = CyberKit.neon();
    const CyberThemeData palette = CyberThemeData.neon;
    expect(theme.colors.background, palette.background);
    expect(theme.colors.primary, palette.primary);
    expect(theme.colors.destructive, palette.danger);
    expect(theme.colors.ring, palette.accent);
    expect(theme.brightness, Brightness.dark);
    expect(theme.skin, const CyberSkin(palette));
    expect(CyberKit.neon(), CyberKit.neon());
    expect(CyberKit.acid().name, 'Cyberpunk acid');
    expect(CyberKit.acid(), isNot(CyberKit.neon()));
  });

  test('the radio, slider thumb and carousel dot are diamonds', () {
    final KitThemeData theme = CyberKit.neon();
    for (final KitPart part in <KitPart>[
      KitPart.radio,
      KitPart.sliderThumb,
      KitPart.carouselIndicator,
    ]) {
      final ShapeBorder shape = theme.skin.shape(theme, part);
      expect(shape, isA<ChamferBorder>());
      expect((shape as ChamferBorder).corners, ChamferCorners.all);
    }
  });
}
