# Flutter UI kits

A workspace of themed, reusable Flutter UI kits. Each kit is its own package
under `packages/`, with its own example gallery app, and all kits share one
lint configuration and the conventions below.

## Shared widgets, swappable kits

[`flutter_kit_core`](packages/flutter_kit_core) is one widget library
(`KitButton`, `KitInput`, `KitSelect`, `KitDialog`, ...) that every kit can
paint. Apps use those widgets and choose a kit with one theme argument,
`KitApp(theme: Retro95Kit.classic())` or `KitApp(theme: GlassKit.light())`,
and can switch at runtime. Sizes and spacing are defined once in the core
library, so a switch never changes a control's height, padding, gap or tap
area. Every kit ships a kit theme. Each kit's own `Retro95*`, `Glass*` (and
so on) widgets remain as optional, kit-specific extras.

**Text width is the one exception.** Each kit uses its own typeface, and
widgets that size to their label (buttons, badges, tabs, menu titles) are
as wide as that label is in the kit's font. A wide face such as Pixel's or
Monochrome's can therefore wrap a row of buttons onto a second line where a
narrow one does not, and move what follows. Heights, paddings and gaps stay
identical; give a widget a fixed width if it must line up across kits.

**Fonts.** On the web, family names such as `monospace` or `Consolas` do not
resolve, so kits that depend on a style-defining face bundle an
open-licensed one and use it by default:

| Kit | Bundled font | License |
| --- | --- | --- |
| Brutalist | Space Grotesk | SIL OFL |
| Clay | Nunito | SIL OFL |
| Cyberpunk | Chakra Petch, Share Tech Mono | SIL OFL |
| E-ink | Literata | SIL OFL |
| Industrial | Barlow Semi Condensed, Share Tech Mono | SIL OFL |
| Monochrome | ChicagoFLF | Public domain |
| Pixel | PixelKitMono | Original, drawn for this kit |
| Sketch | Architects Daughter | SIL OFL |
| Terminal | IBM Plex Mono | SIL OFL |

Glass, Glossy and Skeuomorphic use the platform sans, which suits them.
Retro95 has no bundled font: no freely licensed recreation of the 1990s
system face was found with a clear license, so pass one with
`Retro95Kit.classic(fontFamily: ...)` if you have one. Every kit takes a
`fontFamily` override.

**Contrast.** `packages/flutter_kit_core/example/test/contrast_test.dart`
paints every text-bearing part in every state for every kit and checks the
skin's text colour against what was painted: at least 3:1, and 1.8:1 for
disabled parts.

Run the gallery with `cd packages/flutter_kit_core/example && flutter run`.

| Kit | Style | Package |
| --- | --- | --- |
| Brutalist | Thick ink outlines, hard offset shadows, loud flat colors | [`flutter_kit_brutalist`](packages/flutter_kit_brutalist) |
| Clay | Soft, puffy pastel claymorphism | [`flutter_kit_clay`](packages/flutter_kit_clay) |
| Cyberpunk | Neon-on-black HUD, chamfered corners, glitch and scanlines | [`flutter_kit_cyberpunk`](packages/flutter_kit_cyberpunk) |
| E-ink | Paper look: high contrast, no animation, serif type | [`flutter_kit_eink`](packages/flutter_kit_eink) |
| Glass | Frosted translucent panels and blurred backdrops | [`flutter_kit_glass`](packages/flutter_kit_glass) |
| Glossy | 2000s candy-gel buttons, reflections, brushed metal | [`flutter_kit_glossy`](packages/flutter_kit_glossy) |
| Industrial | Control panel: gauges, lamps, rocker switches, alarms | [`flutter_kit_industrial`](packages/flutter_kit_industrial) |
| Monochrome | 1-bit desktop: dithering, pinstripe title bars | [`flutter_kit_monochrome`](packages/flutter_kit_monochrome) |
| Pixel | 8-bit game UI: pixel frames, health bars, dialog boxes | [`flutter_kit_pixel`](packages/flutter_kit_pixel) |
| Retro95 | 1990s beveled desktop: grey faces, navy title bars | [`flutter_kit_retro95`](packages/flutter_kit_retro95) |
| Sketch | Hand-drawn pencil outlines and hatching | [`flutter_kit_sketch`](packages/flutter_kit_sketch) |
| Skeuomorphic | Leather, paper, metal plates, physical dials | [`flutter_kit_skeuomorphic`](packages/flutter_kit_skeuomorphic) |
| Terminal | Keyboard-first CRT: phosphor text, box-drawing borders | [`flutter_kit_terminal`](packages/flutter_kit_terminal) |
| Terra | Calm desktop: warm panels, hairlines, top-lit gradients, blue selection | [`flutter_kit_terra`](packages/flutter_kit_terra) |

## Getting started

Developed and tested on Flutter 3.50.3 / Dart 3.14.3. Most kits require Flutter 3.50+; each kit's pubspec states its minimum.

```sh
flutter pub get                     # resolves every kit at once (pub workspace)
flutter analyze                     # whole workspace
cd packages/flutter_kit_retro95 && flutter test
cd example && flutter run -d windows   # or chrome, macos, linux
```

## Layout

```
pubspec.yaml               workspace root (lists every package)
analysis_options.yaml      shared lints for all kits
packages/
  flutter_kit_retro95/     one folder per kit, same shape for every kit
    lib/flutter_kit_retro95.dart   public API (barrel file)
    lib/src/theme/         theme data + InheritedTheme
    lib/src/foundation/    low-level painters (bevels, glyphs, icons)
    lib/src/widgets/       one file per widget family
    test/                  widget tests
    example/               gallery app (all platforms)
```

## Conventions for every kit

These keep sibling kits consistent so an app can swap one for another.

1. **One package per kit**, named `flutter_kit_<style>`, added to the root
   `workspace:` list (with its example) and with `resolution: workspace` in
   its pubspec.
2. **Depend on `package:flutter/widgets.dart` only.** As of Flutter 3.47 the
   framework's built-in `material.dart` and `cupertino.dart` libraries are
   deprecated in favour of the separate `material_ui` / `cupertino_ui`
   packages. A kit with its own design language should not pull either in.
   Build on the framework's unstyled primitives instead (`RawRadio` +
   `RadioGroup`, `RawMenuAnchor`, `EditableText`, `FocusableActionDetector`).
3. **Theming through an `InheritedTheme`.** Each kit exposes
   `<Kit>ThemeData` (immutable, `copyWith`, `lerp`, `==`/`hashCode`,
   `Diagnosticable`), a `<Kit>Theme` widget with a static `of(context)`
   that falls back to a default, and an `Animated<Kit>Theme`. No colors or
   text styles are hard-coded in widgets. Fixed pixel metrics live in a
   `<Kit>Metrics` class.
4. **A `<Kit>App` wrapper** around `WidgetsApp` that installs the theme,
   default text style and selection colors.
5. **Prefix public classes** with a short kit prefix (`Retro95Button`,
   `CyberButton`, ...) so kits can be imported side by side.
6. **Controlled widgets.** Value + `onChanged`; a null callback disables the
   control.
7. **Accessibility is part of done:** `Semantics` roles and states for every
   control, keyboard activation (Space/Enter via `ActivateIntent`), visible
   focus indication, and labels on icon-only buttons. The example test runs
   `labeledTapTargetGuideline`.
8. **Original assets only.** Visuals are drawn in code; no copied icons,
   bitmaps or proprietary fonts.
9. **Every widget has a widget test**, and every kit has a gallery app.
   Lints come from the one root `analysis_options.yaml` (flutter_lints plus
   extra rules, some borrowed from very_good_analysis); example apps add a
   small file that includes it and relaxes API docs.
10. CI (`.github/workflows/ci.yaml`) checks formatting, analysis and tests.

## License

No license has been chosen for the repository yet. Some kits still carry a
placeholder `LICENSE` file from when they were standalone. Bundled fonts keep
their own licenses (SIL OFL / Apache / DejaVu) next to the font files.
