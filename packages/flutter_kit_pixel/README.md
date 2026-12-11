# flutter_kit_pixel

An original pixel art / 8-bit game UI kit for Flutter: chunky beveled frames,
segmented health bars, dialog boxes that type themselves out, blinking menu
cursors and a bundled bitmap-style font. Everything is drawn in code from
assets made for this package.

![Dusk palette](doc/screenshots/gallery_dusk.png)
![Daybreak palette](doc/screenshots/gallery_daybreak.png)

- Built only on `package:flutter/widgets.dart`. No Material or Cupertino
  dependency (as of Flutter 3.47, `package:flutter/material.dart` is
  deprecated in favor of the separate `material_ui` package, so this kit
  stays design-system neutral and works under a plain `WidgetsApp`).
- Requires Flutter 3.50 or newer and Dart 3.14 or newer. Tested on Flutter
  3.50.3 / Dart 3.14.3.

## Widgets

| Area | Widgets |
| --- | --- |
| Theming | `PixelTheme`, `PixelThemeData` (`.dusk()`, `.daybreak()`, `copyWith`, `lerp`), `AnimatedPixelTheme` |
| Frames | `PixelDecoration` (a `Decoration`), `PixelPanel`, `PixelBevel` |
| Buttons | `PixelButton` (primary, secondary, danger, neutral), `PixelIconButton` |
| Inputs | `PixelTextField` (on `EditableText`, block cursor, label, hint, password) |
| Toggles | `PixelCheckbox`, `PixelRadio<T>` (with the framework's `RadioGroup<T>`), `PixelSwitch` |
| Sliders | `PixelSlider` (drag, tap, arrow keys, divisions) |
| Bars | `PixelHealthBar` (color by fill, draining damage trail), `PixelProgressBar` (determinate or sweeping), `PixelHeartMeter` (half hearts) |
| Navigation | `PixelTabs`, `PixelTabBar` (folder tabs) |
| Menus | `PixelMenu` (blinking triangle cursor), `PixelMenuButton` (on `RawMenuAnchor`) |
| Dialogs | `PixelWindow`, `PixelDialogBox` (speaker tag, portrait, pages), `PixelTypewriterText`, `PixelAlertDialog`, `showPixelDialog`, `PixelPageRoute` |
| Lists | `PixelListTile`, `PixelDivider` |
| Scrolling | `PixelScrollbar`, `PixelScrollBehavior` |
| Extras | `PixelIcon` + 25 original `PixelIcons`, `PixelBadge`, `PixelCounter`, `PixelTooltip`, `PixelBlink` |
| Building blocks | `PixelTappable`, `PixelControlState`, `PixelFocusOutline`, `PixelSteppedCurve` |

## Getting started

The package is not on pub.dev. Add it by path or git:

```yaml
dependencies:
  flutter_kit_pixel:
    path: ../flutter_kit_pixel
```

Wrap your app in a `PixelTheme`:

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_pixel/flutter_kit_pixel.dart';

void main() => runApp(const MyGame());

class MyGame extends StatelessWidget {
  const MyGame({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = PixelThemeData.dusk(pixelSize: 3);
    return WidgetsApp(
      color: theme.primary,
      pageRouteBuilder: <T>(settings, builder) =>
          PixelPageRoute<T>(settings: settings, builder: builder),
      builder: (context, child) => PixelTheme(
        data: theme,
        child: ScrollConfiguration(
          behavior: const PixelScrollBehavior(),
          child: child!,
        ),
      ),
      home: ColoredBox(
        color: theme.background,
        child: Center(
          child: PixelDialogBox(
            speaker: 'Guide',
            pages: const ['Welcome, traveler!', 'Press Enter to continue.'],
            onFinished: () {},
          ),
        ),
      ),
    );
  }
}
```

It also works inside a `MaterialApp` from `material_ui`: put the
`PixelTheme` in `MaterialApp.builder`.

## Theming

Every size in the kit is a multiple of `PixelThemeData.pixelSize`, the size
of one "art pixel" in logical pixels. Change it to scale the whole kit
(`2`, `3` and `4` look crisp). Colors are semantic roles (`surface`,
`outline`, `highlight`, `shade`, `primary`, `danger` ...), so a new palette
is a `copyWith` away:

```dart
final theme = PixelThemeData.dusk().copyWith(
  primary: const Color(0xFF9B5DE5),
  onPrimary: const Color(0xFFFFFFFF),
  pixelSize: 4,
);
```

Use `AnimatedPixelTheme` to animate between themes.

## The font

`fonts/PixelKitMono.ttf` is an original 5x7 monospace font drawn for this
kit, generated from the glyph table in `tool/generate_font.py` (needs
`pip install fonttools`). It covers printable ASCII plus a few symbols
(`° × • … ▶ ▼ ♥ ★`). One font pixel is 1/8 em, so text is crisp at font
sizes that are multiples of 8 (16, 24, 32). Other characters fall back to the
platform font. Use it anywhere with:

```dart
const TextStyle(fontFamily: kPixelFontFamily, package: kPixelFontPackage);
```

## Accessibility

- Every control has semantics: buttons, checked/toggled state, slider
  value with increase/decrease actions, tab and menu roles, alert dialog
  role, and labels merged with their controls.
- Keyboard: Tab to focus (shown by a dashed pixel outline), Enter/Space to
  activate, arrow keys for sliders and radio groups, Escape to close menus
  and dialogs.
- With the platform's reduce-motion setting on, blinking, typewriter text,
  damage trails, loading sweeps and transitions are turned off.
- Typewriter text exposes the full sentence to screen readers immediately.
- Icons are decorative unless given a `semanticLabel`; icon-only buttons
  require one.

## Example gallery

```sh
cd example
flutter run -d chrome   # or macos, windows, linux, an emulator ...
```

The gallery shows every widget, with a palette switch and a 2x/3x/4x scale
picker.

## Development

```sh
flutter analyze          # package and example
flutter test             # 30 widget and unit tests
cd example && flutter test
```

Lints: `flutter_lints` plus strict casts/inference/raw types,
`public_member_api_docs` and a few style rules (see
`analysis_options.yaml`).
