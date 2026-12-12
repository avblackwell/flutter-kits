# Porting a kit to flutter_kit_core

A kit is a theme and nothing else. Behavior, layout, semantics and keyboard
handling all live in `flutter_kit_core`; the kit only paints. This guide is
what a kit package needs to do to cover the whole catalog.

## What to build

1. Depend on `flutter_kit_core` (path dependency, `resolution: workspace`).
2. Add `lib/src/kit/<name>_kit.dart` with:
   * a `<Name>Kit` class with static factories (for example `light()` and
     `dark()`) that return a `KitThemeData`;
   * a `<Name>Skin extends KitSkin` that implements `paint`, `foreground`,
     `focus`, `shape` and `barrier` (and optionally `glyphStrokeWidth` and
     `glyphStrokeCap`).
3. Export it from the package barrel.
4. Copy `test/kit_conformance.dart` from Retro95 or Glass and add a
   `kit_theme_test.dart` that runs it for each factory.
5. Add the kit's themes to `GalleryKit` in
   `packages/flutter_kit_core/example/lib/kits.dart`. The layout-parity tests
   pick them up from there.

Start by copying `lib/src/plain/plain_skin.dart`; `retro95_kit.dart` and
`glass_kit.dart` show a bevel style and a blur style.

## Rules

* **Never change layout.** `KitMetrics` is not yours to change, and paint is
  stretched over the finished box, so a border, bevel, shadow or glow never
  moves anything. If a part needs an inset look, draw it inside the box.
* **Exhaustive switches, no `default`.** Every `switch (spec.part)` lists all
  parts. A new part then fails to compile in every kit until it is painted.
* **Use the states.** `KitSurfaceSpec.states` carries `hovered`, `pressed`,
  `focused`, `disabled`, `selected` and `error` (see the notes on each part
  below for what they mean there). `foreground` must return a readable
  color for every state.
* **Motion.** Put timing in `KitMotion`. Use `KitMotion.none` for kits that
  should not animate; widgets then switch instantly.
* **Kit-only extras** (a taskbar, health bars, gauges) stay in the kit
  package as optional add-ons. They are outside the swap guarantee and must
  not be required by the shared widgets.
* Depend on `package:flutter/widgets.dart` only, not `material.dart`.

## Done when

* `flutter analyze` is clean for the workspace.
* The kit's own tests pass, including the conformance test.
* `flutter test` in `packages/flutter_kit_core/example` passes: it checks
  every shared widget, and every open overlay, lands on the same rectangle
  under every kit at every density.
* A screenshot of the gallery under the kit looks right (build with
  `flutter build web --no-web-resources-cdn` in the example).

## The parts (62)

| Part | What it is |
| --- | --- |
| `page` | The app or page background behind everything. |
| `card` | A card or panel. |
| `buttonPrimary` | The main call-to-action button. |
| `buttonSecondary` | A lower-emphasis filled button. |
| `buttonOutline` | A button with a visible outline and no fill. |
| `buttonGhost` | A button with no chrome until it is hovered. |
| `buttonDestructive` | A button for a dangerous action. |
| `toggle` | A two-state toggle button. `selected` is in the states when on. |
| `badgePrimary` | A primary badge. |
| `badgeSecondary` | A secondary badge. |
| `badgeOutline` | An outlined badge. |
| `badgeDestructive` | A destructive badge. |
| `alert` | A neutral alert box. |
| `alertDestructive` | An alert box for an error. |
| `input` | A single or multi-line text field. |
| `checkbox` | A checkbox square. `selected` is in the states when checked. |
| `radio` | A radio circle. `selected` is in the states when chosen. |
| `switchTrack` | The track of a switch. `selected` is in the states when on. |
| `switchThumb` | The thumb of a switch. |
| `sliderTrack` | The full track of a slider. |
| `sliderRange` | The filled part of a slider track, up to the thumb. |
| `sliderThumb` | The draggable thumb of a slider. |
| `progressTrack` | The empty track of a progress bar. |
| `progressIndicator` | The filled part of a progress bar. |
| `separator` | A horizontal or vertical divider line. |
| `tabList` | The strip that holds a row of tabs. |
| `tab` | One tab. `selected` is in the states for the active tab. |
| `tooltip` | A tooltip bubble. |
| `popover` | A floating panel, such as a select's list of options. |
| `menuItem` | One row in a menu or select list. `hovered` marks the highlighted row (by pointer or keyboard); `error` marks a destructive item. |
| `dialog` | The body of a dialog. |
| `dialogHeader` | The title strip at the top of a dialog. |
| `avatar` | The background of an avatar. |
| `skeleton` | A loading placeholder block. |
| `link` | An inline text link, such as a breadcrumb or a link-style button. Paints nothing in most kits; its foreground is the link color. |
| `menubar` | The bar at the top of a window or app that holds menus. |
| `menubarItem` | One menu title in a [menubar]. `selected` is in the states while its menu is open. |
| `sheet` | A panel that slides in from an edge of the screen (sheet or drawer). |
| `sheetHandle` | The grab handle at the top of a bottom drawer. |
| `toast` | A transient notification. `error` is in the states for a destructive toast. |
| `accordionTrigger` | The header row of an accordion item. `selected` is in the states while the item is expanded. |
| `sidebar` | The panel behind a sidebar. |
| `navItem` | One entry in a sidebar or other navigation list. `selected` is in the states for the current page. |
| `table` | The frame around a table. |
| `tableHeader` | The header row of a table. |
| `tableRow` | One body row of a table. `selected` is in the states for a selected row. |
| `tableColumnHeader` | A header cell of a desktop table view column. `hovered` and `pressed` when it can sort, `selected` while the table is sorted by it. |
| `spinnerButton` | One of the up and down buttons of a spinner or number field. `disabled` at the end of the range. |
| `scrollbarButton` | An arrow button at either end of a classic scrollbar. |
| `toolbar` | The bar behind a row of toolbar buttons. |
| `toolbarButton` | A toolbar button. `selected` while a toggle button is on. |
| `statusBar` | The bar along the bottom of a window that holds status fields. |
| `statusField` | One field of a status bar. |
| `listItem` | One row of a list view, tree view or table view. `selected` for selected rows, `focused` for the row the keyboard is on, `disabled` for rows that cannot be selected. Rows sit edge to edge, so draw the focus ring inside the box. |
| `calendarDay` | One day in a calendar. `selected` is in the states for a chosen day, `disabled` for days outside the month or the allowed range. |
| `calendarToday` | Today's date in a calendar. Takes the same states as [calendarDay]. |
| `calendarRange` | The band behind the days between the two ends of a selected range. |
| `carouselIndicator` | One dot in a carousel's page indicator. `selected` is in the states for the current page. |
| `resizeHandle` | The draggable divider between resizable panels. |
| `scrollbarTrack` | The track of a scrollbar. |
| `scrollbarThumb` | The thumb of a scrollbar. |
| `kbd` | A keyboard key, as in a shortcut hint. |
