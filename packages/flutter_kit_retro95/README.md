# flutter_kit_retro95

A 1990s desktop UI kit for Flutter: beveled buttons, windows with gradient
title bars, drop-down menus, tabs, scrollbars, progress bars and more. Every
pixel is drawn in code with original artwork, and the package depends only on
`package:flutter/widgets.dart` (no Material or Cupertino).

![Gallery](doc/gallery.png)

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_retro95/flutter_kit_retro95.dart';

void main() => runApp(
  Retro95App(
    title: 'Hello',
    home: Center(
      child: SizedBox(
        width: 260,
        child: Retro95Window(
          title: 'Hello',
          expandBody: false,
          onClose: () {},
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Retro95Button(onPressed: () {}, child: const Text('OK')),
          ),
        ),
      ),
    ),
  ),
);
```

Already have a `WidgetsApp` (or a Material app)? Put a `Retro95Theme` above
the kit's widgets instead of using `Retro95App`.

## Widgets

| Widget | Notes |
| --- | --- |
| `Retro95App` | `WidgetsApp` with the theme, text style and instant page transitions. |
| `Retro95Theme`, `AnimatedRetro95Theme`, `Retro95ThemeData` | `classic()` and `highContrast()` presets, `copyWith`, `lerp`. |
| `Retro95Button` | Default-button outline, pressed state, dotted focus ring, Space/Enter. |
| `Retro95Checkbox` | Optional tristate, label is part of the hit target. |
| `Retro95Radio<T>` | Built on `RawRadio`; place inside the framework's `RadioGroup<T>`. |
| `Retro95TextField` | Built on `EditableText` with standard selection gestures; placeholder, password, multi-line with scrollbar. |
| `Retro95Window` | Title bar (active/inactive), minimize/maximize/close/help, menu bar and status bar slots, drag callbacks. |
| `Retro95MenuBar`, `Retro95Menu`, `Retro95MenuItem`, `Retro95MenuDivider` | Built on `RawMenuAnchorGroup`; hover to switch menus, Escape to close, check marks, shortcut hints. |
| `Retro95TabView` | Property-sheet tabs; arrow keys switch tabs. |
| `Retro95ProgressBar` | Segmented blocks or continuous with percentage. |
| `Retro95Scrollbar` | Arrow buttons with press-and-hold repeat, dithered track, draggable thumb, page on track click. |
| `Retro95ListBox` | Single selection, keyboard navigation, scrolls selection into view. |
| `Retro95GroupBox`, `Retro95Divider` | Etched frames and separators. |
| `Retro95StatusBar`, `Retro95StatusField` | Sunken panes. |
| `Retro95Taskbar`, `Retro95TaskButton` | Launcher, task buttons and tray. |
| `showRetro95MessageBox`, `showRetro95Dialog`, `Retro95MessageBox` | Modal message boxes that return the chosen button. |
| `Retro95Icon` | Code-drawn info, warning, error, question, folder, document and computer icons. |
| `Retro95Bevel`, `Retro95BevelBorder` | The bevel primitive; the border is a real `OutlinedBorder`. |

## Theming

```dart
Retro95App(
  theme: Retro95ThemeData.classic(fontFamily: 'MyPixelFont').copyWith(
    desktop: const Color(0xFF3A6EA5),
    selection: const Color(0xFF800000),
  ),
  home: ...,
);
```

Changing the `theme` animates between palettes. The kit ships no font; it uses
the platform default unless you pass `fontFamily` (bundle any pixel font you
have the rights to).

## Accessibility

Every control sets semantics (button / checked / selected / tab / menu /
progress roles), works from the keyboard, and shows a dotted focus ring in
keyboard mode. Icon-only caption buttons have labels. Use the
`highContrast()` preset for a high-contrast scheme.

## Development

```sh
flutter test             # widget tests for the kit
cd example && flutter test && flutter run
```
