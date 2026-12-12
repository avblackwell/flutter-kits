/// An industrial control panel UI kit for Flutter.
///
/// For the shared `Kit*` widgets from `flutter_kit_core`, pass
/// [IndustrialKit.dark] or [IndustrialKit.light] to `KitApp`; switching kits
/// is then only a theme change.
///
/// The HMI add-ons (gauges, trends, lamps, alarm widgets and the rest) are
/// optional extras: wrap a subtree in an [IndustrialThemeScope] to use them. Everything is drawn in code and depends only on
/// `package:flutter/widgets.dart`.
/// @docImport 'src/kit/industrial_kit.dart';
/// @docImport 'src/theme/industrial_theme.dart';
library;

export 'src/foundation/alarm.dart';
export 'src/foundation/painting.dart' show BevelBorder;
export 'src/foundation/process_limits.dart';
export 'src/kit/industrial_kit.dart';
export 'src/theme/industrial_theme.dart';
export 'src/theme/industrial_theme_data.dart';
export 'src/widgets/alarms.dart';
export 'src/widgets/buttons.dart';
export 'src/widgets/gauges.dart';
export 'src/widgets/lamps.dart';
export 'src/widgets/list_tile.dart';
export 'src/widgets/menu.dart';
export 'src/widgets/panel.dart';
export 'src/widgets/progress.dart';
export 'src/widgets/readouts.dart';
export 'src/widgets/scrollbar.dart';
export 'src/widgets/selection_controls.dart';
export 'src/widgets/slider.dart';
export 'src/widgets/switches.dart';
export 'src/widgets/tabs.dart';
export 'src/widgets/text_field.dart';
export 'src/widgets/trend.dart';
export 'src/widgets/window.dart';
