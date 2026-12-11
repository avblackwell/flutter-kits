# flutter_kit_glossy

A glossy 2000s-style UI kit for Flutter: candy-gel buttons, specular
highlights, reflections, soft drop shadows and brushed metal panels. Every
surface, glyph and texture is drawn in code, so the kit ships no fonts,
bitmaps or icon sets.

![Light theme, ocean accent](doc/gallery_light.png)
![Dark theme, lime accent](doc/gallery_dark.png)

## Requirements

* Flutter 3.38 or newer (built and tested on Flutter 3.50.3, Dart 3.14.3).
* Depends only on `package:flutter/widgets.dart`. It does not import
  `package:flutter/material.dart` (deprecated since Flutter 3.47 in favour of
  `package:material_ui`), so it works in a plain `WidgetsApp` and sits happily
  next to `material_ui`, `cupertino` or any other design system.

## Install

The package is not on pub.dev. Add it as a path or git dependency:

```yaml
dependencies:
  flutter_kit_glossy:
    path: ../flutter_kit_glossy
```

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glossy/flutter_kit_glossy.dart';

void main() => runApp(
  GlossyTheme(
    data: GlossyThemeData.light(accent: GlossyAccent.ocean.color),
    child: WidgetsApp(
      color: GlossyAccent.ocean.color,
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: Center(
        child: GlossyButton(label: 'Hello', onPressed: () {}),
      ),
    ),
  ),
);
```

With `material_ui`, put `GlossyTheme` above or below `MaterialApp`; the kit
does not read Material's theme.

## Theming

All colors, radii, shadow sizes, gloss strength and animation timing come from
`GlossyThemeData`; no widget hard-codes them.

* `GlossyThemeData.light(accent: ...)` and `GlossyThemeData.dark(accent: ...)`
  derive a full theme from one accent color.
* `GlossyAccent` has six presets (ocean, lime, tangerine, grape, bubblegum,
  graphite). Each one keeps at least 4.5:1 contrast with white labels.
* `copyWith` and `GlossyThemeData.lerp` let you tweak tokens and animate
  between themes. `AnimatedGlossyTheme` does the animation for you.
* `GlossyTheme.of(context)` returns the nearest theme, or a default light
  theme.

## Widgets

| Family | Widgets |
| --- | --- |
| Buttons | `GlossyButton` (primary, secondary, custom color, leading glyph), `GlossyOrbButton` |
| Toggles | `GlossyCheckbox` (with tristate), `GlossyRadioGroup` + `GlossyRadio`, `GlossySwitch` |
| Range | `GlossySlider` (continuous or stepped), `GlossyProgressBar` (determinate or candy-stripe indeterminate), `GlossySpinner` |
| Text | `GlossyTextField` (label, placeholder, leading glyph, password, multi-line, disabled) |
| Navigation | `GlossySegmentedTabs`, `GlossyTabView` |
| Menus | `GlossyMenuAnchor`, `GlossyMenuItem`, `GlossyMenuDivider`, `GlossyDropdown` |
| Windows | `GlossyWindow`, `GlossyDialog`, `showGlossyDialog` |
| Lists | `GlossyListTile` (selected, striped), `GlossyScrollbar` |
| Surfaces | `GlossyMetalPanel`, `GlossyToolbar`, `GlossyWell`, `GlossyBadge`, `GlossyReflection` |
| Building blocks | `GelSurface` / `GelPainter`, `BrushedMetalPainter`, `GlossyGlyph` (14 vector glyphs), `GlossyPressable`, `GlossyFocusGlow` |

`GlossyPressable` is the shared interaction core: hover, focus and press
states as a `Set<WidgetState>`, Enter and Space activation, and tap and focus
semantics actions. Use it with `GelSurface` to make your own glossy controls.

## Accessibility

* Every control exposes a role, label and state to screen readers (button,
  checked, mixed, toggled, selected, slider value with increase and decrease
  actions, expanded for drop-downs).
* Full keyboard support: Tab focus with a visible glow, Enter and Space to
  activate, arrow keys and Home and End on sliders, arrow keys on segmented
  tabs and inside menus, Escape to close menus.
* Looping animations (progress stripes, spinner) stop when the platform asks
  for reduced motion, and dialogs open without animation.
* Decorative reflections and glyphs are hidden from screen readers.

## Example gallery

`example/` is a gallery app that shows every widget, with an accent picker
and a dark mode switch.

```sh
cd example
flutter run -d chrome          # or macos, windows, linux, android, ios
flutter run -d chrome --dart-define=GALLERY_DARK=true --dart-define=GALLERY_ACCENT=grape
```

## Development

```sh
flutter analyze        # strict analyzer settings plus extra lints
flutter test           # 33 widget and unit tests
cd example && flutter test
```

The screenshots in `doc/` were taken from a release web build of the gallery.

## License

MIT. See [LICENSE](LICENSE).
