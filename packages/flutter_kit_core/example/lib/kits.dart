import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';
import 'package:flutter_kit_clay/flutter_kit_clay.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_cyberpunk/flutter_kit_cyberpunk.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';
import 'package:flutter_kit_glass/flutter_kit_glass.dart';
import 'package:flutter_kit_glossy/flutter_kit_glossy.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';
import 'package:flutter_kit_monochrome/flutter_kit_monochrome.dart';
import 'package:flutter_kit_pixel/flutter_kit_pixel.dart';
import 'package:flutter_kit_retro95/flutter_kit_retro95.dart';
import 'package:flutter_kit_sketch/flutter_kit_sketch.dart';
import 'package:flutter_kit_skeuomorphic/flutter_kit_skeuomorphic.dart';
import 'package:flutter_kit_terminal/flutter_kit_terminal.dart';
import 'package:flutter_kit_terra/flutter_kit_terra.dart';

/// The kits the gallery can switch between.
enum GalleryKit {
  /// The neutral reference kit.
  plain('Plain'),

  /// The neutral reference kit, dark.
  plainDark('Plain dark'),

  /// The 1990s desktop.
  retro95('Retro95'),

  /// The 1990s desktop, high contrast.
  retro95HighContrast('Retro95 high contrast'),

  /// Frosted glass.
  glass('Glass'),

  /// Frosted glass, dark.
  glassDark('Glass dark'),

  /// A green-phosphor terminal.
  terminal('Terminal'),

  /// An amber-phosphor terminal.
  terminalAmber('Terminal amber'),

  /// Candy gel and brushed metal.
  glossy('Glossy'),

  /// Candy gel and brushed metal, dark.
  glossyDark('Glossy dark'),

  /// Pixel art, dark.
  pixelDusk('Pixel dusk'),

  /// Pixel art, light.
  pixelDaybreak('Pixel daybreak'),

  /// Neo-brutalist ink outlines and hard shadows.
  brutalist('Brutalist'),

  /// Neo-brutalist, dark.
  brutalistDark('Brutalist dark'),

  /// Ink on paper.
  eink('E-ink'),

  /// Ink on paper, night.
  einkNight('E-ink night'),

  /// One-bit ink on paper.
  monochrome('Monochrome'),

  /// One-bit, white ink on black.
  monochromeDark('Monochrome dark'),

  /// Neon HUD.
  cyberpunk('Cyberpunk'),

  /// Neon HUD, acid palette.
  cyberpunkAcid('Cyberpunk acid'),

  /// Soft clay.
  clay('Clay'),

  /// Soft clay, dark.
  clayDark('Clay dark'),

  /// The dark industrial control room.
  industrial('Industrial'),

  /// The light industrial cabinet.
  industrialLight('Industrial light'),

  /// Hand-drawn pencil on paper.
  sketch('Sketch'),

  /// Hand-drawn chalk on a slate board.
  sketchChalkboard('Sketch chalkboard'),

  /// Stitched saddle leather and brass.
  skeuomorphic('Skeuomorphic'),

  /// Stitched ebony leather and chrome.
  skeuomorphicEbony('Skeuomorphic ebony'),

  /// The calm desktop: warm panels and blue selection.
  terra('Terra'),

  /// The calm desktop, charcoal.
  terraDark('Terra dark');

  const GalleryKit(this.label);

  /// The name shown in the switcher.
  final String label;

  /// The theme for this kit.
  KitThemeData get theme => switch (this) {
    GalleryKit.plain => PlainKit.light(),
    GalleryKit.plainDark => PlainKit.dark(),
    GalleryKit.retro95 => Retro95Kit.classic(),
    GalleryKit.retro95HighContrast => Retro95Kit.highContrast(),
    GalleryKit.glass => GlassKit.light(),
    GalleryKit.glassDark => GlassKit.dark(),
    GalleryKit.terminal => TerminalKit.green(),
    GalleryKit.terminalAmber => TerminalKit.amber(),
    GalleryKit.glossy => GlossyKit.light(),
    GalleryKit.glossyDark => GlossyKit.dark(),
    GalleryKit.pixelDusk => PixelKit.dusk(),
    GalleryKit.pixelDaybreak => PixelKit.daybreak(),
    GalleryKit.brutalist => BrutalistKit.light(),
    GalleryKit.brutalistDark => BrutalistKit.dark(),
    GalleryKit.eink => EinkKit.day(),
    GalleryKit.einkNight => EinkKit.night(),
    GalleryKit.monochrome => MonochromeKit.light(),
    GalleryKit.monochromeDark => MonochromeKit.dark(),
    GalleryKit.cyberpunk => CyberKit.neon(),
    GalleryKit.cyberpunkAcid => CyberKit.acid(),
    GalleryKit.clay => ClayKit.light(),
    GalleryKit.clayDark => ClayKit.dark(),
    GalleryKit.industrial => IndustrialKit.dark(),
    GalleryKit.industrialLight => IndustrialKit.light(),
    GalleryKit.sketch => SketchKit.paper(),
    GalleryKit.sketchChalkboard => SketchKit.chalkboard(),
    GalleryKit.skeuomorphic => SkeuoKit.saddle(),
    GalleryKit.skeuomorphicEbony => SkeuoKit.ebony(),
    GalleryKit.terra => TerraKit.light(),
    GalleryKit.terraDark => TerraKit.dark(),
  };
}
