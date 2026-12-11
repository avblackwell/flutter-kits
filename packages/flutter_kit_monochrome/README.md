# flutter_kit_monochrome

A one-bit desktop UI kit for Flutter: two colors, dithered "grays", pinstriped
title bars, drop shadows, and crisp stair-stepped outlines. Every pixel is drawn
in code; there are no image, font or icon assets.

![Desktop](doc/screenshots/desktop.png)

| Menus | Alerts | Inverted, 2x pixels |
| --- | --- | --- |
| ![Menu](doc/screenshots/menu.png) | ![Alert](doc/screenshots/alert.png) | ![Inverted](doc/screenshots/inverted-2x.png) |

## Highlights

* **Widgets layer only.** Built on `package:flutter/widgets.dart` with no Material
  or Cupertino dependency. (As of Flutter 3.47, `package:flutter/material.dart` is
  deprecated in favour of the separate `material_ui` package; this kit needs neither.)
* **Two-color theme.** `MonoThemeData` holds `ink` and `paper`; every gray,
  disabled state and shadow is derived from them with dither patterns, so
  swapping them re-skins everything (white-on-black, green phosphor, amber...).
* **Chunky mode.** Set `pixel: 2` and outlines, patterns and icons double up.
* **Accessible.** Semantics roles and flags on every control (button, checked /
  mixed, toggled, slider with increase/decrease, tab / tab bar / tab panel,
  dialog / alert dialog, expanded menus), dotted focus rings, and full keyboard
  support. Animations stop when the platform asks to reduce motion.
* **Tested.** 32 widget tests across the package and the gallery.

## Requirements

Flutter 3.50 or newer (Dart 3.14). Uses `RadioGroup`/`RawRadio`,
`RawMenuAnchor` and `SemanticsRole`, which are recent framework APIs.

## Install

The package is not on pub.dev (`publish_to: none`). Depend on it by path or git:

```yaml
dependencies:
  flutter_kit_monochrome:
    path: ../flutter_kit_monochrome
```

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_monochrome/flutter_kit_monochrome.dart';

void main() => runApp(
      MonoApp(
        title: 'Hello',
        home: Center(
          child: MonoWindow(
            title: 'Hello',
            width: 260,
            padding: const EdgeInsets.all(12),
            onClose: () {},
            child: MonoButton.text('OK', isDefault: true, onPressed: () {}),
          ),
        ),
      ),
    );
```

Already using `WidgetsApp`, `MaterialApp` or `CupertinoApp`? Skip `MonoApp`
and put a `MonoTheme` above your navigator (or anywhere: dialogs opened with
`showMonoDialog` capture the caller's theme).

## Theming

```dart
const MonoThemeData(
  ink: Color(0xFF33FF66),          // green phosphor
  paper: Color(0xFF001A08),
  pixel: 2,                        // chunky pixels
  desktopPattern: MonoPattern.brick,
  textStyle: TextStyle(fontFamily: 'YourPixelFont', fontSize: 12),
);
```

Read it with `MonoTheme.of(context)`. `AnimatedMonoTheme` and
`MonoThemeDataTween` animate between themes. `MonoThemeData` implements
`copyWith`, `lerp`, `==`/`hashCode` and diagnostics.

The kit ships no font, so text uses the platform default. For a fully pixel
look, bundle a pixel font you have rights to and set it in `textStyle` /
`titleTextStyle`.

## Widgets

| Widget | Notes |
| --- | --- |
| `MonoApp` | `WidgetsApp` shell with theme, paper background, instant transitions |
| `MonoButton` / `MonoButton.text` | Rounded push button; `isDefault` adds the heavy ring; inverts when pressed |
| `MonoTextField` | Built on `EditableText`; placeholder, password, multi-line, mouse selection |
| `MonoCheckbox` | Optional label, `tristate` (mixed) support |
| `MonoRadio<T>` | Use under the framework's `RadioGroup<T>` (arrow-key navigation included) |
| `MonoSwitch` | Square knob in a dithered track |
| `MonoSlider` | Pointer thumb, tick marks for `divisions`, arrows/Home/End |
| `MonoProgressBar` | Determinate fill or animated barber-pole when `value` is null |
| `MonoBusyIndicator` | Stepped spinning disc |
| `MonoTabBar`, `MonoTabView` | Folder tabs joined to their panel; arrow keys switch |
| `MonoMenuBar`, `MonoMenu`, `MonoMenuItem`, `MonoMenuDivider` | Pull-down menus with check marks, icons, shortcut hints, disabled items |
| `MonoMenuAnchor` | Open a menu from anything (context menus, toolbar buttons) |
| `MonoPopUpButton<T>` | Drop-down chooser |
| `MonoWindow` | Pinstripe title bar with close and zoom boxes, inactive state |
| `MonoDesktop`, `MonoDesktopWindow`, `MonoDesktopIcon` | Draggable, stackable windows on a patterned desktop |
| `MonoDialog`, `showMonoDialog` | Double-outlined modal |
| `MonoAlert`, `showMonoAlert` | Icon + message + buttons; returns the chosen value; Escape cancels |
| `MonoListBox<T>`, `MonoListTile` | Single-select list with keyboard navigation and double-click to open |
| `MonoScrollbar` | Arrows, dithered track, square thumb; works with any `ScrollController` |
| `MonoGroupBox`, `MonoDivider`, `MonoFrame`, `MonoInverted` | Layout and surface helpers |
| `MonoPatternBox`, `MonoPattern`, `MonoPatternPainter` | Eight-by-eight one-bit fills |
| `MonoIcon`, `MonoIcons`, `MonoBitmap` | Original bitmap icon set; define your own from strings |
| `MonoFocusRing`, `MonoDisabledMask`, `MonoClickDetector` | Building blocks for custom controls |

## Keyboard

Tab / Shift+Tab move focus (shown as a dotted ring). Space or Enter presses
buttons, check boxes and switches. Arrow keys move sliders, radios, tabs, lists
and menu items. Home / End jump in sliders and lists. Escape closes menus and
dismissible dialogs.

## Run the gallery

```sh
cd example
flutter run -d chrome     # or macos / windows / linux
```

## Tests and lints

```sh
flutter analyze           # strict casts/inference/raw types + extra lints
flutter test              # package tests
(cd example && flutter test)
```

## Design notes

* Drawing uses non-antialiased filled rectangles so lines land on whole pixels.
  Dither patterns are rasterised once into 8x8 images and tiled with an
  `ImageShader`, so large patterned areas cost one draw call.
* Patterns come from a 4x4 ordered-dither matrix and simple geometric rules;
  icons were drawn for this kit. No third-party artwork, fonts or trademarks are
  included.
* `selectionColor` (text selection highlight) is translucent ink: the one
  deliberate non-one-bit value, because an opaque highlight would hide the glyphs.
