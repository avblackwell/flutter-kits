/// A keyboard-first terminal / CRT UI kit for Flutter.
///
/// Wrap your app in a [TerminalTheme] and, optionally, a [CrtScreen], then use
/// the `Terminal*` widgets. The kit depends only on `package:flutter/widgets.dart`
/// so it works under `WidgetsApp`, `MaterialApp` or `CupertinoApp`.
library;

import 'src/effects/crt_screen.dart';
import 'src/theme/terminal_theme.dart';

export 'src/effects/crt_screen.dart';
export 'src/foundation/terminal_control.dart';
export 'src/kit/terminal_kit.dart';
export 'src/painting/terminal_painters.dart';
export 'src/theme/terminal_theme.dart';
export 'src/widgets/terminal_box.dart';
export 'src/widgets/terminal_button.dart';
export 'src/widgets/terminal_dialog.dart';
export 'src/widgets/terminal_display.dart';
export 'src/widgets/terminal_menus.dart';
export 'src/widgets/terminal_meters.dart';
export 'src/widgets/terminal_tabs.dart';
export 'src/widgets/terminal_text_field.dart';
export 'src/widgets/terminal_toggles.dart';
