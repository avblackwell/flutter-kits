import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_pixel/flutter_kit_pixel.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Pixel dusk', PixelKit.dusk());
  expectSkinCoversEveryPart('Pixel daybreak', PixelKit.daybreak());
  expectSkinCoversEveryPart(
    'Pixel dusk, 3 px art pixels',
    PixelKit.dusk(pixelSize: 3),
  );

  test('maps the pixel palette onto the shared tokens', () {
    final KitThemeData theme = PixelKit.dusk();
    final PixelThemeData palette = PixelThemeData.dusk(pixelSize: 2);
    expect(theme.colors.background, palette.background);
    expect(theme.colors.primary, palette.primary);
    expect(theme.colors.ring, palette.focus);
    expect(theme.skin, PixelSkin(palette));
    expect(theme.typography.fontFamily, PixelKit.fontFamily);
    expect(PixelKit.dusk(), PixelKit.dusk());
    expect(PixelKit.dusk().brightness, Brightness.dark);
    expect(PixelKit.daybreak().brightness, Brightness.light);
    expect(PixelKit.dusk().motion.curve, const PixelSteppedCurve(4));
  });
}
