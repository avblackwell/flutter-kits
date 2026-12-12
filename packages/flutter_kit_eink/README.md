# flutter_kit_eink

An **e-ink / paper** UI kit for Flutter: near-black ink on warm paper, no
animation, serif type and hairline rules. It is built on
`package:flutter/widgets.dart` only, with no Material or Cupertino dependency.

> Built against **Flutter 3.50.3 / Dart 3.14.3** (stable, December 2026). In this
> release `package:flutter/material.dart` and `cupertino.dart` are deprecated in
> favour of the separate `material_ui` and `cupertino_ui` packages, so the kit
> stays on the widgets layer and works alongside either.

## Design rules

| Rule | How the kit follows it |
| --- | --- |
| High contrast | Four colour tokens: `ink`, `paper`, `faintInk` (kept at 4.5:1 or better on paper) and `wash`. A test checks the contrast ratios. |
| No animation | Every state change lands in one frame. Pressed and selected controls **invert** instead of rippling. Dialogs and routes use zero-length transitions, the pager jumps a whole page at a time, and the indeterminate progress bar is a still hatch. Tests check that nothing leaves a ticker running. |
| Serif type | Ships **Literata** (SIL OFL 1.1) as a variable font, with a Georgia / Noto Serif / Times fallback. Any face can be swapped in through `EinkTypography.serif(fontFamily: ..., package: ...)`. |
| Hairline rules | Outlines, dividers and field underlines use `hairlineWidth`; emphasis uses `ruleWidth`. Shadows are hard and unblurred, like paper laid on paper. |
| No colour-only meaning | Errors use a ✕ glyph and italic type. Notice tones differ by rule weight and inversion. |

## Use it as a kit theme

The e-ink look is also a theme for the shared widgets in
[`flutter_kit_core`](../flutter_kit_core). Switching kits is then only a theme
change; sizes and spacing come from the shared metrics and never move.

```dart
KitApp(theme: EinkKit.day(), home: const MyHome());  // or EinkKit.night()
```

`EinkKit.fromPalette` builds a theme from any `EinkThemeData`. The `Eink*`
widgets below stay available as optional, e-ink-only extras.

## Install

The package is not on pub.dev. Add it by path or from git:

```yaml
dependencies:
  flutter_kit_eink:
    path: ../flutter_kit_eink
```

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';

void main() => runApp(
  EinkApp(
    title: 'Reader',
    theme: EinkThemeData.day(),
    home: EinkPage(
      masthead: const EinkMasthead(title: 'Library'),
      body: Center(
        child: EinkButton.filled(label: 'Open book', onPressed: () {}),
      ),
    ),
  ),
);
```

`EinkApp` is optional. It is a `WidgetsApp` with an `EinkTheme`, instant page
routes and `EinkScrollBehavior`. In an existing app, put an `EinkTheme` above the
widgets instead:

```dart
EinkTheme(data: EinkThemeData.night(), child: child)
```

## Theming

All visuals come from `EinkThemeData`. Nothing is hard-coded in the widgets.

```dart
final theme = EinkThemeData.day().copyWith(
  paper: const Color(0xFFFFFFFF),   // pure white panel
  hairlineWidth: 0.5,               // finer rules on high-density screens
  typography: EinkTypography.serif().scale(1.15), // reader's preferred size
);
```

`EinkThemeData` has value equality, `copyWith`, `lerp` and diagnostics. `EinkTheme`
is an `InheritedTheme`, so overlays such as menus and dialogs carry the theme
with them.

## Widgets

| Area | Widgets |
| --- | --- |
| Buttons | `EinkButton` (`.filled`, outlined, `.text`), `EinkIconButton` |
| Toggles | `EinkCheckbox` (with tristate), `EinkRadio` (inside Flutter's `RadioGroup`), `EinkSwitch` |
| Input | `EinkTextField`, `EinkSelect`, `EinkSlider` |
| Progress | `EinkProgressBar` (determinate and still indeterminate), `EinkPageIndicator` |
| Navigation | `EinkTabBar`, `EinkTabs`, `EinkMenuAnchor`, `EinkMenuItem`, `EinkMenuDivider`, `EinkPager` |
| Dialogs | `EinkDialog`, `showEinkDialog`, `showEinkConfirm` |
| Lists and scrolling | `EinkListTile`, `EinkScrollbar`, `EinkScrollBehavior` |
| Page and surfaces | `EinkApp`, `EinkPage`, `EinkMasthead`, `EinkPanel`, `EinkDivider` (hairline, heavy, double), `EinkSectionHeader` |
| Extras | `EinkChip`, `EinkBadge`, `EinkNotice`, `EinkDropCapParagraph`, `EinkGlyph` (16 original glyphs drawn in code) |
| Building blocks | `EinkPressable` (hover, focus, press and keyboard activation without visuals), `EinkFocusFrame`, `EinkLabeled` |

## Accessibility

- Every control has semantics: button, checked or mixed, toggled, slider value
  with increase and decrease actions, selected tab, menu item, and dialog route
  naming. Icon buttons require a `semanticLabel`.
- Full keyboard support: Tab and Shift+Tab, Enter and Space to activate, arrows
  in radio groups, tab bars, sliders (plus Home, End, Page Up and Page Down),
  menus and the pager, and Escape to close menus.
- A solid, offset focus frame shows keyboard focus without moving the layout.
- Touch targets are at least 48 by 48. The tests check Flutter's Android, iOS,
  labelled-tap-target and text-contrast guidelines.

## Gallery

```sh
cd example
flutter run -d chrome   # or macos, windows, linux, android, ios
```

The gallery has four tabs (Controls, Inputs, Navigation and Reading) and a
day/night toggle in the masthead.

## Development

```sh
flutter analyze          # strict analyzer settings plus extra lints
flutter test             # package tests
cd example && flutter test
```

## Licence

MIT for the code. The Literata fonts in `fonts/` are under the SIL Open Font
License 1.1 (`fonts/OFL.txt`). The glyphs were drawn for this kit.
