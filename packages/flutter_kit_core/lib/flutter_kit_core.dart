/// The shared widget library behind every Flutter UI kit in this workspace.
///
/// App code uses the `Kit*` widgets everywhere and picks a look by passing a
/// [KitThemeData] to [KitApp]. Each kit package (`flutter_kit_retro95`,
/// `flutter_kit_glass`, ...) only ships a theme, so switching kits is a
/// one-line change that never moves anything on screen: sizes and spacing
/// come from [KitMetrics], which kits cannot change.
/// @docImport 'src/foundation/metrics.dart';
/// @docImport 'src/theme/kit_theme.dart';
/// @docImport 'src/widgets/app.dart';
library;

export 'src/foundation/anchored.dart';
export 'src/foundation/commands.dart';
export 'src/foundation/glyphs.dart';
export 'src/foundation/interaction.dart';
export 'src/foundation/metrics.dart';
export 'src/foundation/scrollbar.dart';
export 'src/foundation/selection.dart';
export 'src/foundation/surface.dart';
export 'src/plain/plain_skin.dart';
export 'src/theme/kit_part.dart';
export 'src/theme/kit_skin.dart';
export 'src/theme/kit_theme.dart';
export 'src/theme/kit_tokens.dart';
export 'src/widgets/app.dart';
export 'src/widgets/button.dart';
export 'src/widgets/collections.dart';
export 'src/widgets/command.dart';
export 'src/widgets/data.dart';
export 'src/widgets/desktop_controls.dart';
export 'src/widgets/display.dart';
export 'src/widgets/form_layout.dart';
export 'src/widgets/input.dart';
export 'src/widgets/inputs.dart';
export 'src/widgets/menu.dart';
export 'src/widgets/navigation.dart';
export 'src/widgets/overlays.dart';
export 'src/widgets/panels.dart';
export 'src/widgets/popover.dart';
export 'src/widgets/selection.dart';
export 'src/widgets/table_view.dart';
export 'src/widgets/tabs.dart';
