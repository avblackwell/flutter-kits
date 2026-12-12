/// @docImport '../widgets/app.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// How tightly the shared widgets are packed.
///
/// Density is a global, app-wide setting. It is deliberately not part of a
/// kit's theme: every kit lays out with the same [KitMetrics], so switching
/// kits never moves anything on screen.
enum KitDensity {
  /// Smaller controls and gaps, for dense desktop tools.
  compact,

  /// The default.
  standard,

  /// Larger controls and gaps, for touch-first or relaxed layouts.
  comfortable,
}

/// A step on the shared type scale.
enum KitTextSize {
  /// Captions, badges and helper text.
  xs,

  /// Body text, labels and controls.
  sm,

  /// Emphasized body text.
  md,

  /// Section and card titles.
  lg,

  /// Page and dialog titles.
  xl,
}

/// The size of a control, such as a button.
enum KitControlSize {
  /// A small control.
  sm,

  /// The default control size.
  md,

  /// A large control.
  lg,
}

/// The layout footprint shared by every kit: sizes, paddings, gaps and the
/// type scale.
///
/// These values are defined once, here, and are not themeable per kit. A kit
/// only decides what is painted inside this footprint (fills, borders,
/// corners, shadows, fonts and motion). That is what makes swapping one kit
/// for another a pure theme change that never reflows a screen.
///
/// Everything sits on a 4 px grid. [density] shifts control heights and
/// gaps by one grid step; the type scale does not change with density.
@immutable
class KitMetrics with Diagnosticable {
  /// Creates the metrics for a [density].
  const KitMetrics({this.density = KitDensity.standard});

  /// The metrics used when no [KitMetricsScope] is present.
  static const KitMetrics standard = KitMetrics();

  /// The density these metrics were built for.
  final KitDensity density;

  int get _step => switch (density) {
    KitDensity.compact => -1,
    KitDensity.standard => 0,
    KitDensity.comfortable => 1,
  };

  /// The grid unit everything else is a multiple of.
  static const double grid = 4;

  // ---------------------------------------------------------------- spacing

  /// Extra small gap (4 px at standard density).
  double get spaceXs => 4;

  /// Small gap, such as between an icon and its label.
  double get spaceSm => 8 + _step * 2;

  /// Medium gap, such as between fields in a form.
  double get spaceMd => 12 + _step * 4;

  /// Large gap, such as card padding.
  double get spaceLg => 16 + _step * 4;

  /// Extra large gap, such as between sections.
  double get spaceXl => 24 + _step * 4;

  /// Twice extra large, such as page margins.
  double get space2xl => 32 + _step * 8;

  // --------------------------------------------------------------- controls

  /// Height of a control of [size] (buttons, inputs, select triggers, tabs).
  double controlHeight(KitControlSize size) =>
      switch (size) {
        KitControlSize.sm => 32,
        KitControlSize.md => 40,
        KitControlSize.lg => 48,
      } +
      _step * 4;

  /// Horizontal padding inside a control of [size].
  double controlPaddingX(KitControlSize size) => switch (size) {
    KitControlSize.sm => 12 + _step * 2,
    KitControlSize.md => 16 + _step * 2,
    KitControlSize.lg => 24 + _step * 4,
  };

  /// Icon size inside a control of [size].
  double iconSize(KitControlSize size) => switch (size) {
    KitControlSize.sm => 16,
    KitControlSize.md => 16,
    KitControlSize.lg => 20,
  };

  /// The smallest box a pointer target occupies, even when the visible
  /// control (a checkbox, a radio, a switch) is smaller.
  double get minTapTarget => density == KitDensity.compact ? 40 : 48;

  /// Side of a checkbox square and diameter of a radio circle.
  double get indicatorSize => 18;

  /// Size of a switch track.
  Size get switchTrackSize => const Size(44, 24);

  /// Diameter of a switch thumb.
  double get switchThumbSize => 18;

  /// Thickness of a slider track.
  double get sliderTrackHeight => 6;

  /// Diameter of a slider thumb.
  double get sliderThumbSize => 20;

  /// Height of a progress bar.
  double get progressHeight => 8;

  /// Thickness of a separator line.
  double get separatorThickness => 1;

  /// Height of a badge.
  double get badgeHeight => 22;

  /// Horizontal padding inside a badge.
  double get badgePaddingX => 8;

  /// Diameter of an avatar of [size].
  double avatarSize(KitControlSize size) => switch (size) {
    KitControlSize.sm => 32,
    KitControlSize.md => 40,
    KitControlSize.lg => 56,
  };

  /// Height of one row in a menu or select list.
  double get menuItemHeight => controlHeight(KitControlSize.sm);

  /// Padding around the items of a menu or select list.
  double get menuPadding => spaceXs;

  /// Padding inside a tooltip.
  EdgeInsets get tooltipPadding =>
      EdgeInsets.symmetric(horizontal: spaceSm + 2, vertical: 6);

  /// Padding inside cards, alerts and dialogs.
  double get panelPadding => spaceLg + 8;

  /// Height of a dialog's title bar.
  double get dialogHeaderHeight => controlHeight(KitControlSize.lg);

  /// Width of a dialog.
  double get dialogWidth => 440;

  /// Padding inside the list that holds tabs.
  double get tabListPadding => 4;

  /// Width of the popover panel when the caller gives none.
  double get popoverWidth => 288;

  /// Width of a menu panel's minimum.
  double get menuMinWidth => 192;

  /// Height of a menubar.
  double get menubarHeight => controlHeight(KitControlSize.md);

  /// Width of a sheet that slides in from the left or right.
  double get sheetWidth => 384;

  /// Size of the grab handle on a bottom drawer.
  Size get sheetHandleSize => const Size(64, 6);

  /// Width of a toast.
  double get toastWidth => 356;

  /// Height of an accordion item's header row.
  double get accordionTriggerHeight => controlHeight(KitControlSize.lg);

  /// Width of a sidebar.
  double get sidebarWidth => 256;

  /// Height of one entry in a sidebar or navigation list.
  double get navItemHeight => controlHeight(KitControlSize.sm);

  /// Height of a table's header row.
  double get tableHeaderHeight => controlHeight(KitControlSize.md);

  /// Height of a table body row.
  double get tableRowHeight => controlHeight(KitControlSize.lg);

  /// Horizontal padding inside a table cell.
  double get tableCellPaddingX => spaceMd;

  /// Height of one row in a list view, tree view or desktop table view.
  ///
  /// Denser than [tableRowHeight]: these views are made for mouse and
  /// keyboard, where many rows on screen matter more than large targets.
  double get listItemHeight => controlHeight(KitControlSize.sm);

  /// Height of the column header row of a desktop table view.
  double get columnHeaderHeight => controlHeight(KitControlSize.sm);

  /// Indent added for each level of a tree view.
  double get treeIndent => 16 + spaceXs;

  /// Width of the hit area for resizing a table view column, centred on the
  /// boundary between two headers.
  double get columnResizeHandleWidth => 8;

  /// The narrowest a table view column can be dragged to by default.
  double get columnMinWidth => 48;

  /// Width of the up and down buttons of a spinner or number field.
  double get spinnerButtonWidth => 20;

  /// Height of a toolbar button showing an icon, or an icon beside a label.
  double get toolbarButtonHeight => controlHeight(KitControlSize.sm);

  /// Height of a toolbar button showing its label below its icon.
  double get toolbarTallButtonHeight => controlHeight(KitControlSize.lg) + 8;

  /// Padding around the buttons of a toolbar.
  double get toolbarPadding => spaceXs;

  /// Height of a status bar.
  double get statusBarHeight => controlHeight(KitControlSize.sm) - 4;

  /// Width of the label column of a form layout when the caller gives none.
  double get formLabelWidth => 128;

  /// Side of a busy indicator of [size].
  double busyIndicatorSize(KitControlSize size) => switch (size) {
    KitControlSize.sm => 16,
    KitControlSize.md => 24,
    KitControlSize.lg => 32,
  };

  /// Side of one day cell in a calendar.
  double get calendarDaySize => controlHeight(KitControlSize.sm) + 4;

  /// Diameter of a carousel page dot.
  double get carouselIndicatorSize => 8;

  /// Height of a keyboard key hint.
  double get kbdHeight => 20;

  /// Horizontal padding inside a keyboard key hint.
  double get kbdPaddingX => 4;

  /// Thickness of the hit area of a resize handle between panels.
  double get resizeHandleThickness => 8;

  /// Thickness of a scrollbar.
  double get scrollbarThickness => 10;

  /// Thickness of a classic scrollbar, the kind with arrow buttons at its
  /// ends, so the arrows are large enough to hit.
  double get classicScrollbarThickness => 16;

  /// Minimum length of a scrollbar thumb.
  double get scrollbarMinThumb => 24;

  /// Side of one slot in a one-time-code input.
  double get otpSlotSize => controlHeight(KitControlSize.md);

  /// Gap between an anchor and the floating panel it opens.
  double get overlayGap => spaceXs;

  /// Space kept between a floating panel and the edge of the screen.
  double get overlayMargin => spaceSm;

  // ---------------------------------------------------------------- text

  /// Font size for a step on the type scale.
  double fontSize(KitTextSize size) => switch (size) {
    KitTextSize.xs => 12,
    KitTextSize.sm => 14,
    KitTextSize.md => 16,
    KitTextSize.lg => 18,
    KitTextSize.xl => 24,
  };

  /// Line height, in logical pixels, for a step on the type scale.
  ///
  /// Text uses a fixed line height rather than the font's own, so a kit's
  /// font never changes how tall a line of text is.
  double lineHeight(KitTextSize size) => switch (size) {
    KitTextSize.xs => 16,
    KitTextSize.sm => 20,
    KitTextSize.md => 24,
    KitTextSize.lg => 28,
    KitTextSize.xl => 32,
  };

  @override
  bool operator ==(Object other) =>
      other is KitMetrics && other.density == density;

  @override
  int get hashCode => density.hashCode;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<KitDensity>('density', density));
  }
}

/// Provides [KitMetrics] to a subtree. [KitApp] installs one for you.
class KitMetricsScope extends InheritedWidget {
  /// Provides [metrics] to [child].
  const KitMetricsScope({
    super.key,
    required this.metrics,
    required super.child,
  });

  /// The metrics for this subtree.
  final KitMetrics metrics;

  /// The closest metrics, or [KitMetrics.standard] if there are none.
  static KitMetrics of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KitMetricsScope>()?.metrics ??
      KitMetrics.standard;

  @override
  bool updateShouldNotify(KitMetricsScope oldWidget) =>
      metrics != oldWidget.metrics;
}
