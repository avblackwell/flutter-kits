# flutter_kit_core

The shared widget library behind the kits in this workspace. App code uses
the `Kit*` widgets everywhere and picks a look with a theme:

```dart
KitApp(theme: Retro95Kit.classic(), home: const MyHome());
// one line later...
KitApp(theme: GlassKit.light(), home: const MyHome());
```

The theme can change at runtime; the app rebuilds in place and keeps its
state.

| Retro95 | Glass | Glass dark | Plain |
| --- | --- | --- | --- |
| ![](doc/screenshots/retro95.jpg) | ![](doc/screenshots/glass.jpg) | ![](doc/screenshots/glass_dark.jpg) | ![](doc/screenshots/plain.jpg) |

## How it works

* **Widgets own behavior and layout.** Every size, padding and gap comes
  from `KitMetrics`, which is defined once here and cannot be changed by a
  kit. The only layout knob is a global `KitDensity` (compact, standard,
  comfortable) passed to `KitApp`.
* **Kits own paint.** A kit is a `KitThemeData`: a semantic palette
  (`KitColors`), fonts and weights (`KitTypography`), timing (`KitMotion`)
  and a `KitSkin` that paints each `KitPart` (a primary button, a checkbox,
  a dialog's title strip, ...) for a set of `WidgetState`s.
* **Skins cannot move anything.** `KitSurface` lays a widget out first and
  then stretches the skin's painting over the finished box with
  `Positioned.fill`. Borders, blur, bevels, shadows and glows can spill
  outside the box, but they never change its size.
* **Every kit covers every widget.** A skin is one exhaustive `switch` over
  `KitPart` with no `default`, so a new part is a compile error in every kit
  until it is painted.
* **Fixed line heights.** Text uses the line height from `KitMetrics`, not
  the font's own, so a kit's font does not change how tall anything is.

The one place kits can still differ slightly is the *width* of text: a
different font or weight makes a label a few pixels wider or narrower, so a
button that hugs its label can be too. Heights, paddings and gaps never
change. Give a widget a fixed width when that matters.

The gallery's tests (`example/test/layout_parity_test.dart`) pump the same
page under every kit at every density and check that every shared widget
lands on exactly the same rectangle.

## Widgets in this first slice

Button, icon button, toggle, badge, card, alert, label (with helper and
error text), input, text area, select, checkbox (with tristate), radio
group, switch, slider, progress, separator, tabs, tooltip, dialog, avatar,
skeleton, plus `KitText` and `KitIcon` for text and glyphs.

## Writing a kit

Copy `lib/src/plain/plain_skin.dart`: implement `paint`, `foreground`,
`focus`, `shape` and `barrier`, then expose a `KitThemeData` factory.
Kit-specific extras (a taskbar, health bars, gauges) stay in the kit's own
package as optional add-ons; they are outside the swap guarantee.
