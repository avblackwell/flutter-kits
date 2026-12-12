# flutter_kit_brutalist

A neo-brutalist UI kit for Flutter: thick ink outlines, hard offset shadows
with no blur, square corners and loud flat colors. Controls lift on hover and
slam down onto their own shadow when pressed.

![Gallery, light theme](doc/screenshots/gallery_light.png)

| Dark theme | Menu | Dialog |
| --- | --- | --- |
| ![](doc/screenshots/gallery_dark.png) | ![](doc/screenshots/menu.png) | ![](doc/screenshots/dialog.png) |

## Use it as a theme for the shared widgets

`BrutalistKit` paints the shared `Kit*` widgets from `flutter_kit_core`.
Swapping it for any other kit changes only the paint; sizes and spacing
stay put.

```dart
KitApp(theme: BrutalistKit.light(), home: const MyHome());
// Also: BrutalistKit.dark(), BrutalistKit.light(radius: 8),
// or BrutalistKit.fromBrutalist(myBrutalistThemeData).
```

Under the shared widgets, hover pushes a control's hard shadow further out
and a press flattens it, without moving the box. The `Brutal*` widgets below
remain available as kit-only extras.

## Highlights

- **No Material or Cupertino dependency.** Everything is built on
  `package:flutter/widgets.dart`. As of Flutter 3.50 the bundled
  `material.dart` and `cupertino.dart` libraries are deprecated in favor of
  the standalone `material_ui` / `cupertino_ui` packages, so a custom design
  system is best kept on the widgets layer. You can still use the kit inside
  a `MaterialApp` from `material_ui` if you want.
- **Themed, not hard-coded.** Every color, size, border width, shadow offset
  and duration comes from `BrutalistThemeData`, provided by `BrutalistTheme`
  (an `InheritedTheme`, so it follows routes, dialogs and overlays).
  `AnimatedBrutalistTheme` animates between themes. Light and dark palettes
  are included, and a `radius` token gives a softer variant.
- **Accessible.** Proper semantics on every control (buttons, checked,
  toggled, mixed, selected, slider increase and decrease, tab, menu, dialog
  and progress roles), keyboard support (Tab focus, Enter and Space to
  activate, arrow keys in sliders, radio groups and menus, Escape to close),
  a visible focus ring, 48 px touch targets and reduced-motion support.
- **No assets.** Icons are painted in code, and the kit uses the platform
  font unless you pass `fontFamily`.

## Widgets

| Area | Widgets |
| --- | --- |
| Theme | `BrutalistTheme`, `AnimatedBrutalistTheme`, `BrutalistThemeData`, `BrutalistColors`, `BrutalistTextStyles`, `BrutalTone` |
| Building blocks | `BrutalBox`, `BrutalDepth`, `BrutalPressable`, `BrutalFocusRing`, `BrutalIcon`, `BrutalIcons` |
| Buttons | `BrutalButton` (6 tones, 3 sizes, leading and trailing icons), `BrutalIconButton` |
| Inputs | `BrutalTextField` (label, hint, helper, error, prefix icon, suffix, password, multiline, counter), `BrutalCheckbox` (tristate), `BrutalRadio` (with `RadioGroup`), `BrutalSwitch`, `BrutalSlider` (continuous or stepped), `BrutalDropdown` |
| Feedback | `BrutalProgressBar` (determinate or striped indeterminate), `BrutalSpinner`, `BrutalAlert`, `BrutalTooltip` |
| Navigation | `BrutalTabBar`, `BrutalTabPanel`, `BrutalMenuAnchor`, `BrutalMenuItem`, `BrutalMenuDivider`, `BrutalTopBar` |
| Containers | `BrutalCard`, `BrutalWindow`, `BrutalDialog` with `showBrutalDialog`, `BrutalListTile`, `BrutalScrollbar`, `BrutalDivider` |
| Decoration | `BrutalChip`, `BrutalBadge`, `BrutalMarquee` |

## Getting started

Requires Flutter 3.50 or later (Dart 3.14). Add the package by path or git:

```yaml
dependencies:
  flutter_kit_brutalist:
    path: ../flutter_kit_brutalist
```

Wrap your app in a theme, then use the widgets anywhere below it:

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';

void main() => runApp(
  BrutalistTheme(
    data: BrutalistThemeData.light(),
    child: WidgetsApp(
      color: const Color(0xFFFFD23F),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: const Home(),
    ),
  ),
);

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: BrutalButton(
        leading: BrutalIcons.bolt,
        onPressed: () => showBrutalDialog<void>(
          context: context,
          builder: (context) => const BrutalDialog(
            title: 'Hello',
            content: Text('Loud and clear.'),
          ),
        ),
        child: const Text('Press me'),
      ),
    );
  }
}
```

### Customizing

```dart
final theme = BrutalistThemeData.light(fontFamily: 'Space Grotesk').copyWith(
  borderWidth: 4,
  shadowOffset: const Offset(8, 8),
  colors: const BrutalistColors.light().copyWith(primary: Color(0xFFB8FF3D)),
);
```

Read the theme in your own widgets with `BrutalistTheme.of(context)`, and
build new controls from `BrutalPressable` (interaction states) plus
`BrutalBox` (outline, shadow and press animation).

## Gallery app

`example/` is a gallery showing every widget, with light and dark and square
and soft-corner toggles in the top bar.

```sh
cd example
flutter run -d chrome   # or macos, windows, linux, android, ios
```

## Development

```sh
flutter analyze          # strict analysis, flutter_lints plus extras
flutter test             # 44 widget tests for the package
cd example && flutter test
```
