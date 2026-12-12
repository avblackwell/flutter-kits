/// An e-ink / paper styled UI kit: high contrast, no animation, serif type
/// and hairline rules.
///
/// Built on `package:flutter/widgets.dart` only, so it has no Material or
/// Cupertino dependency. Wrap your app in [EinkApp], or put an [EinkTheme]
/// above the widgets, then use the `Eink*` widgets.
/// @docImport 'src/theme/eink_theme.dart';
/// @docImport 'src/widgets/eink_app.dart';
library;

export 'src/foundation/eink_focus_frame.dart';
export 'src/foundation/eink_glyph.dart';
export 'src/foundation/eink_pressable.dart';
export 'src/kit/eink_kit.dart';
export 'src/theme/eink_theme.dart';
export 'src/theme/eink_theme_data.dart';
export 'src/theme/eink_typography.dart' hide einkLerpDouble;
export 'src/widgets/eink_app.dart';
export 'src/widgets/eink_button.dart';
export 'src/widgets/eink_checkbox.dart';
export 'src/widgets/eink_dialog.dart';
export 'src/widgets/eink_labeled.dart';
export 'src/widgets/eink_list_tile.dart';
export 'src/widgets/eink_menu.dart';
export 'src/widgets/eink_page.dart';
export 'src/widgets/eink_progress.dart';
export 'src/widgets/eink_radio.dart';
export 'src/widgets/eink_scrollbar.dart';
export 'src/widgets/eink_slider.dart';
export 'src/widgets/eink_surfaces.dart';
export 'src/widgets/eink_switch.dart';
export 'src/widgets/eink_tabs.dart';
export 'src/widgets/eink_text_field.dart';
