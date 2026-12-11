# flutter_kit_glass

A frosted-glass UI kit for Flutter: translucent panels, blurred backdrops and
thin light borders, in light and dark.

![Controls in light glass](doc/screenshots/controls_light.png)

| Dark glass | Menus and dialogs |
| --- | --- |
| ![Dark glass](doc/screenshots/surfaces_dark.png) | ![Dialog](doc/screenshots/dialog_light.png) |

## Why it is built the way it is

* **Widgets layer only.** As of Flutter 3.50 the in-SDK Material and
  Cupertino libraries are deprecated in favor of the standalone
  `material_ui` and `cupertino_ui` packages. This kit imports only
  `package:flutter/widgets.dart` (plus `foundation`, `services` and
  `semantics`), so it carries no design-system dependency and works next to
  either package or neither.
* **Framework primitives underneath.** Radios use `RawRadio` and
  `RadioGroup`, menus use `RawMenuAnchor`, tooltips use `RawTooltip`, text
  fields use `EditableText` with `TextSelectionGestureDetectorBuilder`,
  scrollbars use `RawScrollbar`, dialogs use `RawDialogRoute`. Focus,
  keyboard handling and semantics come from the framework, not from
  re-implementations.
* **Cheap blur.** Surfaces use `BackdropFilter.grouped` with a bounded blur,
  so a `BackdropGroup` above a screen shares one backdrop capture. A surface
  nested inside another surface only tints instead of blurring twice.
* **Themed, not hard-coded.** Every color, radius, blur strength, duration
  and text style comes from `GlassThemeData`.
* **Accessible by default.** Every control has semantics (button, checked,
  toggled, slider with increase and decrease, tab, menu, dialog), keyboard
  activation and a visible focus ring. With the platform's high-contrast
  setting the theme switches to near-opaque glass, and with reduce-motion
  animations and the background drift stop.
* **Original visuals.** All icons and the backdrop are drawn in code. No
  fonts, bitmaps or icons from any other design system are bundled.

## Requirements

Flutter 3.50 or newer (Dart 3.14). Checked against Flutter 3.50.3 stable.

## Install

The package is not on pub.dev. Add it as a path or git dependency:

```yaml
dependencies:
  flutter_kit_glass:
    path: ../flutter_kit_glass
```

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glass/flutter_kit_glass.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassThemeData.light();
    return WidgetsApp(
      color: theme.accentColor,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
      // Put the theme above the Navigator so dialogs and menus inherit it.
      builder: (context, navigator) => GlassTheme(
        data: theme,
        child: ScrollConfiguration(
          behavior: const GlassScrollBehavior(),
          child: navigator!,
        ),
      ),
      home: GlassBackground(
        child: Center(
          child: GlassCard(
            title: 'Hello, glass',
            child: GlassButton(
              variant: GlassButtonVariant.tinted,
              onPressed: () {},
              child: const Text('Continue'),
            ),
          ),
        ),
      ),
    );
  }
}
```

Using `MaterialApp` from `material_ui` instead also works: put the
`GlassTheme` in its `builder`.

## Theming

```dart
final GlassThemeData theme = GlassThemeData.dark(
  accentColor: const Color(0xFF7C4DFF),
).copyWith(
  blurSigma: 24,
  radiusLarge: 32,
  textTheme: const GlassTextTheme().apply(fontFamily: 'YourFont'),
);
```

Use `AnimatedGlassTheme` to animate between themes, for example when
switching between light and dark.

## Widgets

| Group | Widgets |
| --- | --- |
| Theme | `GlassThemeData`, `GlassTextTheme`, `GlassTheme`, `AnimatedGlassTheme` |
| Foundation | `GlassSurface`, `GlassElevation`, `GlassBackground`, `GlassIcon`, `GlassIcons`, `GlassInteractionBuilder`, `GlassFocusRing` |
| Buttons | `GlassButton` (glass, tinted, plain, destructive), `GlassIconButton` |
| Inputs | `GlassTextField`, `GlassCheckbox` (incl. tristate), `GlassRadio` (with `RadioGroup`), `GlassSwitch`, `GlassSlider`, `GlassSelect` |
| Progress | `GlassProgressBar`, `GlassProgressRing` (determinate and indeterminate) |
| Navigation | `GlassTabBar`, `GlassNavigationBar` |
| Overlays | `GlassMenu`, `GlassMenuItem`, `GlassMenuDivider`, `showGlassDialog`, `GlassDialog`, `GlassTooltip`, `showGlassToast`, `GlassScrim` |
| Layout | `GlassCard`, `GlassWindow`, `GlassListTile`, `GlassAvatar`, `GlassBadge`, `GlassChip`, `GlassDivider` |
| Scrolling | `GlassScrollbar`, `GlassScrollBehavior` |

Build your own controls with `GlassSurface` for the look and
`GlassInteractionBuilder` for hover, press, focus and keyboard activation.

## Gallery

`example/` is a gallery app that shows every widget, with a light and dark
toggle and an accent picker.

```sh
cd example
flutter run -d chrome   # or macos, windows, linux, an emulator…
```

## Development

```sh
flutter analyze
flutter test
```

## Notes

* Backdrop blur is one of the more expensive effects in Flutter. Keep the
  number of overlapping glass layers modest, wrap screens in a
  `BackdropGroup`, and test on your lowest-end target device.
* `LICENSE` is a placeholder. Choose a license before publishing.
