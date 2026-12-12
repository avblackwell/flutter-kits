# flutter_kit_cyberpunk

A Cyberpunk HUD UI kit for Flutter: neon on black, chamfered corners, corner
brackets, glitch text and scanline sweeps. Every visual is drawn in code; the
kit ships no fonts, icons or bitmaps.

![Controls](doc/screenshots/gallery_controls.png)

| Data | Overlays | Alternate palette |
| --- | --- | --- |
| ![Data](doc/screenshots/gallery_data.png) | ![Menu](doc/screenshots/gallery_menu.png) | ![Acid](doc/screenshots/gallery_acid.png) |

## Requirements

* Flutter 3.50 or newer (Dart 3.14). Built and tested on Flutter 3.50.3.
* Depends only on `package:flutter/widgets.dart`. It does **not** import
  `package:flutter/material.dart` (deprecated since Flutter 3.47 in favor of
  `package:material_ui`), so it works in a plain `WidgetsApp`, next to
  `material_ui`, or with any other design library.

## Install

The package is not on pub.dev. Add it as a path or git dependency:

```yaml
dependencies:
  flutter_kit_cyberpunk:
    path: ../flutter_kit_cyberpunk
```

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_cyberpunk/flutter_kit_cyberpunk.dart';

void main() => runApp(
      CyberTheme(
        data: CyberThemeData.neon,
        child: WidgetsApp(
          color: CyberThemeData.neon.primary,
          pageRouteBuilder: <T>(RouteSettings s, WidgetBuilder b) =>
              PageRouteBuilder<T>(settings: s, pageBuilder: (c, _, _) => b(c)),
          home: const CyberGridBackground(
            child: Center(
              child: CyberPanel(
                title: 'Status',
                child: CyberButton(label: 'Jack in', onPressed: null),
              ),
            ),
          ),
        ),
      ),
    );
```

Run the full gallery:

```sh
cd example
flutter run -d chrome   # or macos, windows, linux, an emulator
```

## Use as a flutter_kit_core theme

This kit is also a theme for the shared widgets in `flutter_kit_core`. Pass
it to `KitApp` and every shared `Kit*` widget paints as a neon HUD, with the
same sizes and spacing as every other kit:

```dart
KitApp(theme: CyberKit.neon(), home: const MyHome()); // or CyberKit.acid()
```

`CyberKit.fromCyber(CyberThemeData)` builds a theme from custom tokens. The
`Cyber*` widgets below (glitch text, scanlines, rings, readouts and the rest)
stay available as optional, kit-only extras.

![Gallery under the Cyberpunk theme](doc/screenshots/kit_gallery.png)

## Widgets

| Group | Widgets |
| --- | --- |
| Theme | `CyberTheme`, `CyberThemeData` (`neon`, `acid`), `CyberTone` |
| Controls | `CyberButton` (solid, outline, ghost), `CyberTextField`, `CyberCheckbox`, `CyberRadio` (inside a `RadioGroup`), `CyberSwitch`, `CyberSlider` |
| Navigation | `CyberTabBar`, `CyberMenu` + `CyberMenuItem`, `CyberListTile`, `CyberScrollbar` |
| Windows | `CyberPanel`, `CyberDialog`, `showCyberDialog` |
| Data | `CyberProgressBar` (determinate and indeterminate), `CyberRing`, `CyberReadout`, `CyberTag`, `CyberDivider` |
| Effects | `CyberGlitchText`, `CyberScanlines`, `CyberGridBackground` |
| Painting | `ChamferBorder` (an `OutlinedBorder`), `ChamferCorners`, `CyberGlyph`, `CyberFocusPainter`, `CyberFocusBrackets` |
| Building blocks | `CyberInteractive` (hover, focus, press, keyboard activation and semantics in one place), `CyberMotion` |

## Theming

All colors, geometry and motion come from `CyberThemeData`. Nothing in the
widgets is hard coded to a palette.

```dart
CyberTheme(
  data: CyberThemeData.neon.copyWith(
    primary: const Color(0xFF00FFC8),
    cutSize: 16,
    glowBlur: 0, // turn glow off
    fontFamily: 'YourLicensedMono',
  ),
  child: ...,
)
```

`CyberThemeData` implements value equality, `copyWith` and `lerp`, so it can be
animated. `CyberTheme` is an `InheritedTheme`, so overlays (menus, dialogs)
keep the theme.

**Fonts:** the kit ships no font files. Labels use `fontFamily` from the theme
(null by default) with a monospace fallback list. On the web, CanvasKit cannot
see system fonts, so text falls back to the default sans face until you bundle
a font in your app and set `fontFamily`. The example gallery shows how: it
bundles Space Mono (SIL Open Font License, license file next to the font) and
sets `fontFamily: 'SpaceMono'`.

## Accessibility

* Every control exposes the right semantics: button, checked, toggled, slider
  with increase and decrease actions, text field, tab bar and tab roles, menu
  and menu item roles, and a named, route-scoping dialog.
* Keyboard: Tab and Shift+Tab move focus, Enter and Space activate, arrow keys
  move between tabs, radios and menu items and change sliders, Home and End
  jump slider ends, Escape closes menus and dialogs.
* A high-contrast accent bracket focus ring is drawn around the focused control.
* Interactive controls keep a hit area of at least 48 x 48 logical pixels
  (checked with `androidTapTargetGuideline` in tests).
* **Reduced motion:** when the platform reports
  `MediaQuery.disableAnimations`, the glitch, scan sweep, indeterminate
  progress and ring stop, and transitions (including the dialog unfold) become
  instant. The gallery has a switch that simulates this setting.
* Decorative effects (scanlines, glitch ghosts, glyphs without labels) are
  excluded from the semantics tree.
* Layout mirrors in right-to-left locales (chamfers, slider direction,
  chevrons).

## Development

```sh
flutter analyze          # strict casts, inference and raw types, plus extra lints
flutter test             # 45 widget and unit tests
cd example && flutter test
```

## Design note

The look is an original take on the general "neon HUD" genre. It does not copy
the interface, fonts, icons or artwork of any game, film or company.
