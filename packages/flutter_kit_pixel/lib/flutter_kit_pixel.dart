/// An original pixel art / 8-bit game UI kit for Flutter.
///
/// For the shared catalog, pass [PixelKit.dusk] or [PixelKit.daybreak] to
/// `KitApp` from `flutter_kit_core`. The original `Pixel*` widgets (health
/// bars, typewriter dialogs and other game extras) remain available as
/// optional add-ons: wrap them in a [PixelTheme].
///
/// Wrap your app in a [PixelTheme] and use the `Pixel*` widgets. The kit is
/// built on `package:flutter/widgets.dart` and needs no Material ancestor.
/// @docImport 'src/kit/pixel_kit.dart';
/// @docImport 'src/theme/pixel_theme.dart';
library;

export 'src/foundation/pixel_decoration.dart';
export 'src/foundation/pixel_icon.dart';
export 'src/foundation/pixel_interaction.dart';
export 'src/kit/pixel_kit.dart';
export 'src/theme/pixel_theme.dart';
export 'src/widgets/pixel_button.dart';
export 'src/widgets/pixel_dialog.dart';
export 'src/widgets/pixel_extras.dart';
export 'src/widgets/pixel_list.dart';
export 'src/widgets/pixel_menu.dart';
export 'src/widgets/pixel_progress.dart';
export 'src/widgets/pixel_slider.dart';
export 'src/widgets/pixel_tabs.dart';
export 'src/widgets/pixel_text_field.dart';
export 'src/widgets/pixel_toggles.dart';
