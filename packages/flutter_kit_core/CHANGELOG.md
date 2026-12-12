## Unreleased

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
