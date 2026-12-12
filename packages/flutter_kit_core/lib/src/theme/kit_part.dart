/// @docImport '../foundation/metrics.dart';
/// @docImport 'kit_skin.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Every surface a kit has to paint.
///
/// Shared widgets lay themselves out with [KitMetrics] and then ask the
/// active [KitSkin] to paint each of their parts. A skin implements one
/// exhaustive `switch` over this enum, so when a new widget adds a part,
/// every kit fails to compile until it says how to paint it. That is how
/// "every kit covers every widget" is enforced.
enum KitPart {
  /// The app or page background behind everything.
  page,

  /// A card or panel.
  card,

  /// The main call-to-action button.
  buttonPrimary,

  /// A lower-emphasis filled button.
  buttonSecondary,

  /// A button with a visible outline and no fill.
  buttonOutline,

  /// A button with no chrome until it is hovered.
  buttonGhost,

  /// A button for a dangerous action.
  buttonDestructive,

  /// A two-state toggle button. `selected` is in the states when on.
  toggle,

  /// A primary badge.
  badgePrimary,

  /// A secondary badge.
  badgeSecondary,

  /// An outlined badge.
  badgeOutline,

  /// A destructive badge.
  badgeDestructive,

  /// A neutral alert box.
  alert,

  /// An alert box for an error.
  alertDestructive,

  /// A single or multi-line text field.
  input,

  /// A checkbox square. `selected` is in the states when checked.
  checkbox,

  /// A radio circle. `selected` is in the states when chosen.
  radio,

  /// The track of a switch. `selected` is in the states when on.
  switchTrack,

  /// The thumb of a switch.
  switchThumb,

  /// The full track of a slider.
  sliderTrack,

  /// The filled part of a slider track, up to the thumb.
  sliderRange,

  /// The draggable thumb of a slider.
  sliderThumb,

  /// The empty track of a progress bar.
  progressTrack,

  /// The filled part of a progress bar.
  progressIndicator,

  /// A horizontal or vertical divider line.
  separator,

  /// The strip that holds a row of tabs.
  tabList,

  /// One tab. `selected` is in the states for the active tab.
  tab,

  /// A tooltip bubble.
  tooltip,

  /// A floating panel, such as a select's list of options.
  popover,

  /// One row in a menu or select list. `hovered` marks the highlighted row
  /// (by pointer or keyboard); `error` marks a destructive item.
  menuItem,

  /// The body of a dialog.
  dialog,

  /// The title strip at the top of a dialog.
  dialogHeader,

  /// The background of an avatar.
  avatar,

  /// A loading placeholder block.
  skeleton,

  /// An inline text link, such as a breadcrumb or a link-style button.
  /// Paints nothing in most kits; its foreground is the link color.
  link,

  /// The bar at the top of a window or app that holds menus.
  menubar,

  /// One menu title in a [menubar]. `selected` is in the states while its
  /// menu is open.
  menubarItem,

  /// A panel that slides in from an edge of the screen (sheet or drawer).
  sheet,

  /// The grab handle at the top of a bottom drawer.
  sheetHandle,

  /// A transient notification. `error` is in the states for a destructive
  /// toast.
  toast,

  /// The header row of an accordion item. `selected` is in the states while
  /// the item is expanded.
  accordionTrigger,

  /// The panel behind a sidebar.
  sidebar,

  /// One entry in a sidebar or other navigation list. `selected` is in the
  /// states for the current page.
  navItem,

  /// The frame around a table, list view, tree view or table view.
  table,

  /// The header row of a table.
  tableHeader,

  /// One body row of a table. `selected` is in the states for a selected
  /// row.
  tableRow,

  /// A header cell of a desktop table view column. `hovered` and `pressed`
  /// are in the states when the column can be sorted, `selected` while the
  /// table is sorted by it.
  tableColumnHeader,

  /// One row in a list view, a tree view or a desktop table view.
  /// `selected` is in the states for a selected row, `focused` for the row
  /// the keyboard is on while the view has focus, `disabled` for a row that
  /// cannot be selected.
  listItem,

  /// One of the up and down buttons of a spinner or number field.
  /// `hovered` and `pressed` as usual, `disabled` at the end of the range.
  spinnerButton,

  /// An arrow button at either end of a classic scrollbar.
  scrollbarButton,

  /// The bar behind a row of toolbar buttons.
  toolbar,

  /// A toolbar button. `selected` is in the states while a toggle button is
  /// on.
  toolbarButton,

  /// The bar along the bottom of a window that holds status fields.
  statusBar,

  /// One field of a status bar.
  statusField,

  /// One day in a calendar. `selected` is in the states for a chosen day,
  /// `disabled` for days outside the month or the allowed range.
  calendarDay,

  /// Today's date in a calendar. Takes the same states as [calendarDay].
  calendarToday,

  /// The band behind the days between the two ends of a selected range.
  calendarRange,

  /// One dot in a carousel's page indicator. `selected` is in the states for
  /// the current page.
  carouselIndicator,

  /// The draggable divider between resizable panels.
  resizeHandle,

  /// The track of a scrollbar.
  scrollbarTrack,

  /// The thumb of a scrollbar.
  scrollbarThumb,

  /// A keyboard key, as in a shortcut hint.
  kbd,
}

/// What a skin is asked to paint: a [part] in a set of [states].
@immutable
class KitSurfaceSpec with Diagnosticable {
  /// Creates a paint request.
  const KitSurfaceSpec(
    this.part, {
    this.states = const <WidgetState>{},
    this.animation = 0,
  });

  /// The part to paint.
  final KitPart part;

  /// The interaction states: hovered, pressed, focused, disabled, selected,
  /// error.
  final Set<WidgetState> states;

  /// A 0..1 animation value for parts that animate on their own, such as the
  /// pulse of a [KitPart.skeleton]. Zero for everything else.
  final double animation;

  /// Whether [state] is active.
  bool has(WidgetState state) => states.contains(state);

  @override
  bool operator ==(Object other) =>
      other is KitSurfaceSpec &&
      other.part == part &&
      setEquals(other.states, states) &&
      other.animation == animation;

  @override
  int get hashCode =>
      Object.hash(part, Object.hashAllUnordered(states), animation);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<KitPart>('part', part))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DoubleProperty('animation', animation, defaultValue: 0));
  }
}
