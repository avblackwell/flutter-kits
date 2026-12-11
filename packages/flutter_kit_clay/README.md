# flutter_kit_clay

Soft clay widgets for Flutter: puffy, pastel, embossed and debossed surfaces.

![Gallery, light](doc/screenshots/gallery_light.png)

| Dark | Phone (Mint palette) | Menu | Dialog |
| --- | --- | --- | --- |
| ![](doc/screenshots/gallery_dark.png) | ![](doc/screenshots/gallery_mint_mobile.png) | ![](doc/screenshots/menu_open.png) | ![](doc/screenshots/dialog_open.png) |

## Highlights

* **Widgets layer only.** Built on `package:flutter/widgets.dart`, with no
  Material or Cupertino import (`package:flutter/material.dart` is deprecated
  as of Flutter 3.47). Works in a plain `WidgetsApp`, or inside any other app.
* **One clay engine.** `ClayDecoration` paints raised (puffy) or pressed-in
  (debossed) clay from a single `depth` value between -1 and 1, and implements
  `lerp`, so pressing, toggling and theme changes animate for free.
* **Theme-driven.** Every color, radius, depth, blur, duration and tap-target
  size comes from `ClayThemeData`. Ships light, dark and `fromSeed` pastel
  themes; `AnimatedClayTheme` animates between them.
* **Accessible.** Real semantics (button, checked, toggled, slider with
  increase/decrease, text field, selected tab, route names), 48 px minimum tap
  targets, visible keyboard focus rings, Enter/Space activation, arrow keys
  for sliders, radios and menus, and reduced-motion support.
* **Original visuals.** Glyphs are drawn in code; no icon font or bitmaps.

## Widgets

| Area | Widgets |
| --- | --- |
| Foundation | `ClayDecoration`, `ClaySurface`, `ClayCard`, `ClayDivider`, `ClayPressable`, `ClayGlyph` |
| Buttons | `ClayButton` (neutral / primary / secondary / danger tones), `ClayIconButton`, `ClayChip` |
| Inputs | `ClayTextField`, `ClayCheckbox`, `ClayRadio` (with `RadioGroup`), `ClaySwitch`, `ClaySlider` |
| Feedback | `ClayProgressBar`, `ClayProgressRing` (both determinate or indeterminate) |
| Navigation | `ClayTabBar`, `ClayMenuAnchor` + `ClayMenuItem` (on `RawMenuAnchor`) |
| Overlays | `showClayDialog` + `ClayDialog` |
| Lists | `ClayListTile`, `ClayAvatar`, `ClayBadge`, `ClayScrollbar` |
| Theming | `ClayTheme`, `AnimatedClayTheme`, `ClayThemeData`, `ClayBackground` |

## Getting started

The package is not on pub.dev. Add it by path (or git) to your app:

```yaml
dependencies:
  flutter_kit_clay:
    path: ../flutter_kit_clay
```

Put the theme in your app's `builder` so every route, including dialogs,
sees it:

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_clay/flutter_kit_clay.dart';

void main() => runApp(
  WidgetsApp(
    color: const Color(0xFFF4A99B),
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
    builder: (context, child) => AnimatedClayTheme(
      data: ClayThemeData.fromSeed(const Color(0xFF8EC5F2)),
      child: ClayBackground(child: child!),
    ),
    home: Center(
      child: ClayButton(
        tone: ClayTone.primary,
        onPressed: () {},
        child: const Text('Press me'),
      ),
    ),
  ),
);
```

Using `MaterialApp` or `material_ui`? Wrap its `builder` the same way; the
clay widgets only need a `ClayTheme`, `Directionality`, `MediaQuery` and (for
menus, dialogs and text selection) an `Overlay` and `Navigator`.

### Customising

```dart
final theme = ClayThemeData.light().copyWith(
  primary: const Color(0xFF9ED9B6),
  depth: 8,          // how far raised clay stands off the page
  softness: 2,       // shadow blur, as a multiple of depth
  radiusMedium: 24,
  fontFamily: 'Nunito',
);
```

Build your own clay pieces with `ClaySurface(depth: …)` or
`DecoratedBox(decoration: ClayDecoration(…))`, and `ClayPressable` for
interaction states.

## Example gallery

`example/` is a widgets-only gallery showing every widget, light and dark
modes and four palettes. It ships with the web platform; add others with
`flutter create . --platforms=android,ios,macos,windows,linux` inside
`example/`.

```sh
cd example
flutter run -d chrome
```

## Development

```sh
flutter analyze            # strict lints, including public_member_api_docs
flutter test               # 36 widget and unit tests
cd example && flutter test # gallery layout and theme-switch tests
```

Tested with Flutter 3.50.3 (Dart 3.14.3) on Linux. Requires Flutter 3.50 or
later.

## Known limits

* `ClayTextField` shows no touch selection handles or copy/paste menu unless
  you pass `selectionControls` and `contextMenuBuilder`; mouse and keyboard
  selection work out of the box.
* `ClayScrollbar` uses `RawScrollbar`, so the thumb is a flat pastel pill in a
  tinted groove rather than fully shaded clay.
* Shadows use blur mask filters; very long lists of heavily raised clay may
  cost more GPU time than flat widgets. Lower `depth` on dense screens.
