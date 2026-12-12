# flutter_kit_skeuomorphic

A skeuomorphic UI kit for Flutter: stitched leather panels, ruled paper, brushed
steel and brass, bat-handle toggle switches, knurled dials, mixing-desk faders,
glass progress tubes and needle gauges. Every texture is painted in code with
`CustomPainter`, so the kit ships no images, icon fonts or font files.

| Saddle preset | Ebony preset |
| --- | --- |
| ![Saddle](doc/gallery_saddle.png) | ![Ebony](doc/gallery_ebony.png) |

Built and tested with **Flutter 3.50.3 / Dart 3.14.3** (stable, December 2026).

## Why only `package:flutter/widgets.dart`

Since Flutter 3.47 `package:flutter/material.dart` is deprecated in favour of the
separate `material_ui` package. This kit imports only `widgets.dart`,
`painting`, `services`, `gestures` and `semantics`, so it works under a plain
`WidgetsApp`, a `material_ui` `MaterialApp`, a `CupertinoApp` or anything else,
and adds no dependencies. Theming therefore uses the kit's own `SkeuoTheme`
(an `InheritedTheme`) instead of Material's `ThemeExtension`.

## Install

The package is not on pub.dev. Add it by path (or by git once it is in a repo):

```yaml
dependencies:
  flutter_kit_skeuomorphic:
    path: ../flutter_kit_skeuomorphic
```

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_skeuomorphic/flutter_kit_skeuomorphic.dart';

void main() => runApp(
  WidgetsApp(
    color: const Color(0xFF9A5B32),
    pageRouteBuilder: <T>(RouteSettings s, WidgetBuilder b) =>
        PageRouteBuilder<T>(settings: s, pageBuilder: (c, _, _) => b(c)),
    // Put the theme above the Navigator so dialogs and menus inherit it.
    builder: (context, child) =>
        SkeuoTheme(data: const SkeuoThemeData.saddle(), child: child!),
    home: SkeuoDesk(
      child: Center(
        child: SkeuoLeather(
          child: SkeuoButton(
            variant: SkeuoButtonVariant.brass,
            onPressed: () {},
            child: const Text('PRESS ME'),
          ),
        ),
      ),
    ),
  ),
);
```

## Widgets

| Group | Widgets |
| --- | --- |
| Theme | `SkeuoTheme`, `SkeuoThemeData` (`.saddle()`, `.ebony()`, `copyWith`, `lerp`), `AnimatedSkeuoTheme` |
| Surfaces | `SkeuoDesk` (wood backdrop), `SkeuoLeather` (stitched panel), `SkeuoPaper` (blank or ruled), `SkeuoMetalPlate` (steel or brass, with screws), `SkeuoScrew`, `SkeuoEngravedText`, `SkeuoIcon` (12 code-drawn glyphs) |
| Buttons | `SkeuoButton` (leather, metal, brass variants) |
| Text input | `SkeuoTextField` (recessed paper slot, label, placeholder, password, multiline) |
| Choices | `SkeuoCheckbox`, `SkeuoRadio` (uses Flutter's `RadioGroup`/`RawRadio`), `SkeuoToggleSwitch` (bat-handle lever), `SkeuoLamp` (indicator) |
| Values | `SkeuoSlider` (fader with tick marks and detents), `SkeuoDial` (rotary knob: drag, mouse wheel, keys) |
| Progress | `SkeuoProgressBar` (glass tube, determinate or indeterminate), `SkeuoGauge` (needle gauge with redline) |
| Navigation | `SkeuoTabBar` + `SkeuoTabPanel` (folder tabs) |
| Menus | `SkeuoMenuAnchor`, `SkeuoMenuPanel`, `SkeuoMenuItem`, `SkeuoMenuDivider`, `SkeuoDropdown<T>` (built on `RawMenuAnchor`) |
| Dialogs | `SkeuoDialog`, `showSkeuoDialog` (captures inherited themes) |
| Lists | `SkeuoListTile` (ledger row with highlighter selection), `SkeuoScrollbar` (groove with brass thumb) |
| Building blocks | `SkeuoPressable` (focus/hover/press/Enter/Space), `SkeuoFocusRing`, `LeatherPainter`, `PaperPainter`, `BrushedMetalPainter`, `paintInnerShadow`, `paintStitches`, `raisedShadows` |

## Use it as a theme for the shared widgets

The kit is also a theme for the shared widgets in `flutter_kit_core`. Give
`KitApp` one of its themes and every `Kit*` widget paints as stitched leather,
brass and steel, at exactly the size and position it has under any other kit:

```dart
KitApp(theme: SkeuoKit.saddle(), home: const MyHome()); // or SkeuoKit.ebony()
```

`SkeuoKit.fromPalette` builds a theme from any `SkeuoThemeData`, so a palette
made with `copyWith` carries over. The `Skeuo*` widgets above stay available
as optional extras (dials, gauges, lamps, the bat-handle switch); they are
outside the swap guarantee.

## Theming

All colors, radii, stitch metrics, grain density and text styles live in
`SkeuoThemeData`. Nothing in the widgets is hard-coded.

```dart
final SkeuoThemeData oxblood = const SkeuoThemeData.saddle().copyWith(
  leather: const Color(0xFF6B1E24),
  leatherShade: const Color(0xFF3A0E12),
  stitch: const Color(0xFFE9D9A6),
  grainDensity: 1.4,
);
```

Wrap with `AnimatedSkeuoTheme` to cross-fade between themes.

## Accessibility and input

* Every control has semantics: buttons, checked/toggled state, radio groups,
  sliders and dials with `increase`/`decrease` actions and readable values,
  `tab`/`tabBar`/`menu`/`menuItem` roles, dialog route naming, selected rows.
* Full keyboard support: Tab focus with a visible focus ring, Enter/Space to
  activate, arrow/Page/Home/End keys on sliders and dials, Escape closes menus.
* Mouse hover states and cursors; mouse wheel turns dials.

## Development

```sh
flutter pub get
flutter analyze          # strict analyzer + flutter_lints and extra rules
flutter test             # 25 widget tests (package)
cd example && flutter test && flutter run -d chrome
```

On the web, open the gallery with `?theme=ebony` to start in the dark preset.

## Known limits

* `SkeuoTextField` is built on `EditableText`: typing, tap and drag selection
  and keyboard selection work, but it draws no mobile selection handles or
  copy/paste toolbar unless you pass a `contextMenuBuilder`.
* `SkeuoTabBar` lays tabs out in one row and does not scroll; keep tab
  captions short or use fewer tabs on narrow screens.
* Texture grain is procedural and seeded, so it is stable but identical on
  every panel of the same size; change `textureSeed` per subtree for variety.
* The gallery's Android/iOS/desktop launcher icons are Flutter's project
  template defaults; the web icons are the kit's own.

## License

MIT, see [LICENSE](LICENSE).
