/// A skeuomorphic Flutter UI kit: stitched leather, paper, brushed metal,
/// physical toggles, dials, faders and gauges, all painted in code.
///
/// Wrap your app (or any subtree) in a `SkeuoTheme` to choose the look:
///
/// ```dart
/// SkeuoTheme(
///   data: const SkeuoThemeData.saddle(),
///   child: SkeuoDesk(child: MyScreen()),
/// )
/// ```
///
/// To use the shared, swappable widgets from `flutter_kit_core` instead,
/// give `KitApp` the theme from `SkeuoKit.saddle()` or `SkeuoKit.ebony()`.
///
/// The kit depends only on `package:flutter/widgets.dart`.
library;

export 'src/kit/skeuo_kit.dart';
export 'src/painting/textures.dart';
export 'src/theme/skeuo_theme.dart';
export 'src/theme/skeuo_theme_data.dart';
export 'src/widgets/button.dart';
export 'src/widgets/controls.dart';
export 'src/widgets/dialog.dart';
export 'src/widgets/glyphs.dart';
export 'src/widgets/list_tile.dart';
export 'src/widgets/menus.dart';
export 'src/widgets/meters.dart';
export 'src/widgets/pressable.dart';
export 'src/widgets/scrollbar.dart';
export 'src/widgets/surfaces.dart';
export 'src/widgets/tabs.dart';
export 'src/widgets/text_field.dart';
export 'src/widgets/toggles.dart';
