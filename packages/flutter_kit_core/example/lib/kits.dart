import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_glass/flutter_kit_glass.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';
import 'package:flutter_kit_retro95/flutter_kit_retro95.dart';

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

  /// The dark industrial control room.
  industrial('Industrial'),

  /// The light industrial cabinet.
  industrialLight('Industrial light');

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
    GalleryKit.industrial => IndustrialKit.dark(),
    GalleryKit.industrialLight => IndustrialKit.light(),
  };
}
