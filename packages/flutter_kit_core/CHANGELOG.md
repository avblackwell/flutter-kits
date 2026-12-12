## Unreleased

* Desktop controls and forms, the second and third Chicago phases:
  * `KitSpinner`: steps through a fixed list with its arrows or the arrow,
    Page, Home and End keys; holding an arrow repeats; can wrap.
  * `KitNumberField`: a number input with up and down arrows; commits on
    Enter or blur, clamps to `min`/`max`, rounds to `decimals` and puts
    the last value back when the text is not a number.
  * `KitToolbar`, `KitToolbarButton` (with `selected` for toggles),
    `KitToolbarSeparator` and `KitToolbarLabels` (none, beside, below).
  * `KitMenuButton`: a button that opens a menu, or a split button when it
    has its own `onPressed`.
  * `KitStatusBar` and `KitStatusField`.
  * `KitBusyIndicator`: a spinning ring of dots that stands still when
    motion is off.
  * `KitFormLayout`, `KitFormRow`, `KitFieldMessage` and
    `KitFormTextRow`: aligned label columns with errors, warnings and help.
  * Classic scrollbars: `KitScrollbar.showArrows`,
    `KitScrollArea.showArrows` and `scrollbarArrows` on the list, tree and
    table views.
  * Command binding: `KitButton`, `KitIconButton`, `KitToolbarButton` and
    `KitMenuItem` take an `intent`; `KitMenuItem` takes a
    `shortcutActivator`; `kitShortcutLabel` writes a shortcut for the
    platform. `KitButton.onPressed` and `KitIconButton.onPressed` are now
    optional.
  * `KitInput.attachment`: a widget flush against the trailing edge.
* `KitPart` grows to 62 parts: `spinnerButton`, `scrollbarButton`,
  `toolbar`, `toolbarButton`, `statusBar` and `statusField`.
* `KitMetrics` gains `spinnerButtonWidth`, `toolbarButtonHeight`,
  `toolbarTallButtonHeight`, `toolbarPadding`, `statusBarHeight`,
  `formLabelWidth`, `busyIndicatorSize` and `classicScrollbarThickness`.
* `KitScrollbar` now rebuilds once its scrollable has been laid out, so it
  shows the right thumb from the second frame.

* Desktop data views, inspired by the Chicago widget set:
  * `KitTableView`: a virtualised data grid with a sticky header, columns
    you resize by dragging (double-click to fit), single or multi-column
    sort, desktop row selection and in-place cell editing (F2, Enter,
    Escape, Tab).
  * `KitListView`: a virtualised list box with the same selection model
    and type-to-select.
  * `KitTreeView`: an outline that expands and collapses with the arrow
    keys.
  * `KitSelectionController`, shared by all three: Shift ranges, Ctrl/Cmd
    toggles (Cmd on Apple platforms), an anchor and a keyboard lead.
  * `KitScrollbar`, the kit-painted scrollbar, now usable with any
    scrollable.
* `KitPart` grows to 56 parts: `tableColumnHeader` and `listItem`.
* `KitMetrics` gains `listItemHeight`, `columnHeaderHeight`, `treeIndent`,
  `columnResizeHandleWidth` and `columnMinWidth`.
* `KitInput` takes a `size`, so a small field fits a dense row.

* The full catalog: menus (dropdown, context, menubar, submenus), command
  and combobox, popover and hover card, sheet, drawer, alert dialog, toasts,
  accordion and collapsible, breadcrumb, pagination, navigation menu,
  sidebar, table and data table, calendar and date picker, carousel,
  one-time code input, toggle group, form field, resizable panels, scroll
  area, kbd and link.
* `KitPart` grows from 34 to 54 parts; `KitMetrics` gains the sizes the new
  widgets use.
* Layout-parity tests now also open each overlay under every kit.

## 0.1.0

* First version: layout tokens (`KitMetrics`, global density), the
  `KitThemeData` / `KitSkin` contract, a neutral default skin, and the first
  slice of shared widgets.
