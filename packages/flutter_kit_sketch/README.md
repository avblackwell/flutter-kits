# flutter_kit_sketch

A hand-drawn sketch UI kit for Flutter: wobbly pencil outlines, hatched and
scribbled fills, highlighter marks and paper or chalkboard tones. Everything
is drawn in code, so there are no image assets, and each outline is seeded so
it looks hand-made but does not jitter between frames. Good for prototypes,
wireframes, games and playful apps.

![Controls on paper](doc/screenshots/paper_controls.png)

| Chalkboard theme | Menus and dialogs |
| --- | --- |
| ![Chalkboard](doc/screenshots/chalkboard_controls.png) | ![Menu](doc/screenshots/menu_open.png) ![Dialog](doc/screenshots/dialog_open.png) |

## Use it as a theme for the shared widgets

The workspace's `flutter_kit_core` package holds one set of widgets (buttons,
inputs, menus, dialogs, tables, calendars and the rest of a shadcn-style
catalog) whose sizes and spacing never change between kits. This package
paints them in the sketch style, so switching to or from the sketch look is
only a theme change:

```dart
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_sketch/flutter_kit_sketch.dart';

KitApp(theme: SketchKit.paper(), home: const MyHome());
// or SketchKit.chalkboard(), or SketchKit.fromSketch(myThemeData)
```

The `Sketch*` widgets below still work on their own. Ones the shared catalog
has no equivalent for (sticky notes, arrows, highlights, image placeholders,
the hand-drawn icons) are optional extras that sit alongside the shared
widgets.

## Requirements

* Flutter 3.50 or later (Dart 3.14). Built and tested on Flutter 3.50.3.
* Depends only on `package:flutter/widgets.dart`. It does **not** import
  Material or Cupertino (Material now lives in the separate `material_ui`
  package), so it works in a plain `WidgetsApp` or alongside any design
  system.

## Install

The kit is self-contained, so add it as a path or git dependency:

```yaml
dependencies:
  flutter_kit_sketch:
    path: ../flutter_kit_sketch
```

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_sketch/flutter_kit_sketch.dart';

void main() => runApp(
  WidgetsApp(
    color: const Color(0xFF3466C2),
    pageRouteBuilder: <T>(settings, builder) =>
        PageRouteBuilder<T>(settings: settings, pageBuilder: (c, _, _) => builder(c)),
    builder: (context, child) => SketchScope(
      data: const SketchThemeData.paper(),
      child: child!,
    ),
    home: Center(
      child: SketchButton(onPressed: () {}, child: const Text('Hello')),
    ),
  ),
);
```

Run the gallery to see every widget:

```sh
cd example
flutter run -d chrome   # or macos, windows, linux, an emulator...
```

## Theming

All colours, stroke width, roughness, hatch spacing, corner radius, fonts and
animation timing live in an immutable `SketchThemeData`, provided by
`SketchScope` (theme + default text and icon styles) or `SketchTheme`, and
read with `SketchTheme.of(context)`. It has `copyWith`, `lerp`, value
equality and diagnostics, and `AnimatedSketchTheme` cross-fades between
themes.

```dart
SketchScope(
  data: const SketchThemeData.chalkboard().copyWith(
    roughness: 1.8,        // 0 draws clean geometry
    accentColor: const Color(0xFFFFB86B),
    fontFamily: 'MyHandwriting',
  ),
  child: ...,
)
```

Two presets ship: `SketchThemeData.paper()` (graphite on off-white) and
`SketchThemeData.chalkboard()` (chalk on slate).

### Fonts

The kit bundles no fonts. Text uses the platform default unless you set
`fontFamily`. For the full hand-drawn look, add a handwriting font whose
licence allows it (for example one under the SIL Open Font License) to your
app's `pubspec.yaml` and pass its family name to the theme. The gallery
takes an optional `fontFamily` for the same purpose.

## Widgets

| Area | Widgets |
| --- | --- |
| Actions | `SketchButton` (primary, outlined, text, danger), `SketchIconButton` |
| Input | `SketchTextField` (box or underline, label, hint, helper, error, prefix/suffix, obscured, multi-line), `SketchCheckbox` (incl. tristate), `SketchRadio` (with Flutter's `RadioGroup`), `SketchSwitch`, `SketchSlider` (continuous or divisions), `SketchDropdown` |
| Feedback | `SketchProgressBar` (determinate and indeterminate), `SketchSpinner`, `SketchTooltip`, `SketchBadge` |
| Navigation | `SketchTabBar`, `SketchTabs`, `SketchMenuAnchor` + `SketchMenuItem`, `SketchToolbar` |
| Containers | `SketchBox`, `SketchCard`, `SketchDialog` + `showSketchDialog`, `SketchWindow`, `SketchListTile`, `SketchScrollbar`, `SketchDivider` |
| Prototyping extras | `SketchStickyNote`, `SketchArrow`, `SketchHighlight`, `SketchImagePlaceholder`, `SketchAvatar`, `SketchChip`, `SketchIcon` (18 drawn icons) |

### Drawing your own sketchy things

* `SketchDecoration` is a real `Decoration`, so it works with `DecoratedBox`,
  `Container` and `AnimatedContainer`, and lerps. Shapes: rectangle,
  rounded rectangle, ellipse, underline, none. Fills: none, hatch,
  crossHatch, scribble, solid. Optional hatched drop shadow.
* `Sketcher` generates wobbly paths (lines, polylines, rectangles,
  roughened arbitrary paths, hatching, check marks, crosses, arrows) from a
  seed. `SketchPainter` is a `CustomPainter` base class that hands you one.
* `SketchInteractive` gives you hover, focus, press and keyboard activation
  for custom controls, and `SketchFocusRing` draws the scribbled focus ring.

## Accessibility

* Every control exposes proper semantics: buttons, checked and mixed state,
  toggled state, radio groups, slider value with increase/decrease actions,
  text field labels and live-region errors, tab bar/tab/tab panel roles,
  menu and menu item roles, dialog route naming.
* Keyboard support: Tab focus with a visible scribbled focus ring,
  Enter/Space activation, arrow keys for sliders and radio groups, Escape
  closes menus, arrow traversal inside menus.
* Interactive widgets meet the 48×48 tap-target guideline; this is checked
  in the tests with `androidTapTargetGuideline` and
  `labeledTapTargetGuideline`.
* RTL layouts are handled for sliders, progress bars and directional
  padding.

## Project layout

```
lib/
  flutter_kit_sketch.dart      public exports
  src/theme/                   SketchThemeData, SketchTheme, SketchScope, AnimatedSketchTheme
  src/painting/                Sketcher (wobble geometry), SketchDecoration
  src/widgets/                 one file per widget family
test/                          unit and widget tests
example/                       gallery app (WidgetsApp, no Material)
doc/screenshots/               rendered gallery screenshots
```

## Development

```sh
flutter analyze            # strict-casts, strict-inference, strict-raw-types, public_member_api_docs
flutter test               # package tests
cd example && flutter test # gallery smoke + accessibility guideline tests
```

## Licence

No licence file is included yet. Add one before publishing or sharing the
package.
