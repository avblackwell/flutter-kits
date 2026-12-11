# flutter_kit_terminal

A keyboard-first **terminal / CRT** UI kit for Flutter: glowing phosphor text,
scanlines, box-drawing borders and inverse-video focus, in green, amber or white.

All visuals are drawn in code (no image assets, no bundled fonts) and the kit
depends only on `package:flutter/widgets.dart`, so it works under `WidgetsApp`,
`MaterialApp` or `CupertinoApp` and does not pull in Material.

Built and tested with **Flutter 3.50.3 / Dart 3.14.3** (stable, December 2026).

## Widgets

| Area | Widgets |
| --- | --- |
| Theme | `TerminalTheme`, `TerminalThemeData` (`.phosphor(green / amber / white)`), `AnimatedTerminalTheme` |
| Surface | `CrtScreen` (scanlines, vignette, flicker and refresh band) |
| Frames | `TerminalBox`, `TerminalWindow`, `TerminalDivider` (single, double, heavy, rounded) |
| Buttons | `TerminalButton` (`[ OK ]`, primary `< OK >`, danger) |
| Input | `TerminalTextField` (prompt, block cursor, hint, error, password) |
| Toggles | `TerminalCheckbox` (incl. tristate), `TerminalRadio` (inside `RadioGroup`), `TerminalSwitch` |
| Meters | `TerminalSlider`, `TerminalProgressBar` (determinate and indeterminate), `TerminalSpinner` |
| Navigation | `TerminalTabBar`, `TerminalTabs`, `TerminalMenuBar`, `TerminalMenuAnchor`, `TerminalDropdown` |
| Dialogs | `TerminalDialog`, `showTerminalDialog` |
| Lists & data | `TerminalListTile`, `TerminalScrollbar`, `TerminalTable`, `TerminalStatusBar` |
| Flavour | `TerminalTypewriter`, `TerminalCursor` |
| Building blocks | `TerminalControl`, `TerminalInk`, `TerminalBorderPainter`, `TerminalCellBarPainter` |

## Usage

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_terminal/flutter_kit_terminal.dart';

void main() => runApp(
  WidgetsApp(
    color: const Color(0xFF41FF7A),
    pageRouteBuilder: <T>(RouteSettings s, WidgetBuilder b) =>
        PageRouteBuilder<T>(settings: s, pageBuilder: (c, _, _) => b(c)),
    // Wrap the navigator so dialogs also get the theme and the CRT effect.
    builder: (context, child) => TerminalTheme(
      data: TerminalThemeData.phosphor(TerminalPhosphor.amber),
      child: CrtScreen(child: child!),
    ),
    home: Center(
      child: TerminalWindow(
        title: 'Hello',
        child: TerminalButton(label: 'Run', autofocus: true, onPressed: () {}),
      ),
    ),
  ),
);
```

Customise anything through the theme rather than per widget:

```dart
TerminalThemeData.phosphor(TerminalPhosphor.green).copyWith(
  borderStyle: TerminalBorderStyle.double,
  scanlineOpacity: 0,          // no scanlines
  flicker: false,
  textStyle: TerminalThemeData.defaultTextStyle.copyWith(fontFamily: 'My Mono'),
);
```

## Keyboard

Everything is reachable with the keyboard and focus is always visible
(inverse video).

| Keys | Action |
| --- | --- |
| Tab / Shift+Tab | Move focus |
| Enter / Space | Activate buttons, checkboxes, switches, list rows, menus |
| Arrows | Radios (move and select), sliders, switches (left = off, right = on), tabs, menu bar, menu items |
| Page Up / Page Down, Home / End | Slider by a tenth, slider to the ends |
| 1–9 | Select a tab while the tab bar has focus |
| Esc | Close menus and dialogs |

`TerminalStatusBar` only displays key hints; bind the keys themselves with
`CallbackShortcuts` (see the example app).

## Accessibility

* Every control exposes semantics (button, checked / mixed, toggled, slider
  with increase/decrease, selected, tab / tab bar / tab panel and table / row /
  cell roles, live regions for status text and indeterminate progress).
* `CrtScreen` flicker, the progress sweep, the spinner, the blinking cursor,
  the typewriter and the dialog animation all stop when the platform asks to
  reduce motion (`MediaQuery.disableAnimations`).
* The built-in palettes pass WCAG AA contrast, and the example's tests run
  Flutter's `textContrastGuideline` and `labeledTapTargetGuideline` on every
  gallery page with the CRT effects on. Stronger scanline, glow or vignette
  settings than the defaults can push text below AA.
* Controls are text-sized, so they are smaller than the 48x48 touch-target
  guideline. That suits keyboard and mouse use; for touch-first apps, add
  padding around controls.

## Fonts

The default text style asks for the platform `monospace` family with
fallbacks (Cascadia Mono, Consolas, Menlo, SF Mono, DejaVu Sans Mono,
Liberation Mono, Courier New). That works on desktop and mobile. **On the web
Flutter cannot use system fonts**, so bundle a monospace font in your app and
set it through `textStyle`, as the example app does with DejaVu Sans Mono.

Box borders, bars, cursors and scrollbars are painted, not drawn with
box-drawing glyphs, so they line up with any font.

## Example gallery

`example/` is a gallery app that shows every widget, with live switching of
phosphor colour, border style, scanlines and flicker (View and Borders menus,
or F2). On the web, `?section=N` opens a section directly.

```sh
cd example
flutter run -d chrome   # or macos / windows / linux / an emulator
```

## Development

```sh
flutter analyze            # strict analysis options, no issues
flutter test               # package widget tests
cd example && flutter test # gallery smoke + accessibility guideline tests
```
