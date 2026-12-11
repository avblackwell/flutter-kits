import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../foundation/brutal_icon.dart';
import '../foundation/brutal_pressable.dart';
import '../theme/brutalist_theme.dart';
import '../theme/brutalist_theme_data.dart';

/// Signature for building the widget that opens a [BrutalMenuAnchor].
typedef BrutalMenuAnchorBuilder = Widget Function(
  BuildContext context,
  MenuController controller,
);

/// Shows a pop-up menu of [menuChildren] next to the widget from [builder].
///
/// Built on [RawMenuAnchor], so it closes on outside taps and Escape, and
/// the arrow keys move between items.
///
/// ```dart
/// BrutalMenuAnchor(
///   menuChildren: [
///     BrutalMenuItem(label: 'Rename', onPressed: rename),
///     const BrutalMenuDivider(),
///     BrutalMenuItem(label: 'Delete', onPressed: delete),
///   ],
///   builder: (context, controller) => BrutalIconButton(
///     icon: BrutalIcons.more,
///     semanticLabel: 'More actions',
///     onPressed: () => controller.isOpen ? controller.close() : controller.open(),
///   ),
/// )
/// ```
class BrutalMenuAnchor extends StatefulWidget {
  /// Creates a menu anchor.
  const BrutalMenuAnchor({
    super.key,
    required this.menuChildren,
    required this.builder,
    this.controller,
    this.minWidth = 200,
    this.matchAnchorWidth = false,
    this.semanticLabel,
  });

  /// The menu entries, usually [BrutalMenuItem]s and [BrutalMenuDivider]s.
  final List<Widget> menuChildren;

  /// Builds the anchor. Call [MenuController.open] from it.
  final BrutalMenuAnchorBuilder builder;

  /// An optional controller. One is created internally if null.
  final MenuController? controller;

  /// The menu's minimum width.
  final double minWidth;

  /// Whether the menu is at least as wide as the anchor, as for dropdowns.
  final bool matchAnchorWidth;

  /// A name for the menu, for screen readers.
  final String? semanticLabel;

  @override
  State<BrutalMenuAnchor> createState() => _BrutalMenuAnchorState();
}

class _BrutalMenuAnchorState extends State<BrutalMenuAnchor> {
  MenuController? _ownController;
  MenuController get _controller =>
      widget.controller ?? (_ownController ??= MenuController());

  static const Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
        SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
      };

  @override
  Widget build(BuildContext context) {
    return RawMenuAnchor(
      controller: _controller,
      consumeOutsideTaps: true,
      builder: (BuildContext context, MenuController controller, Widget? _) =>
          widget.builder(context, controller),
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) {
        final theme = BrutalistTheme.of(context);
        return CustomSingleChildLayout(
          delegate: _MenuLayout(
            anchor: info.anchorRect,
            gap: theme.spacing,
            padding: MediaQuery.paddingOf(context) + const EdgeInsets.all(8),
          ),
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            onTapOutside: (PointerDownEvent event) => _controller.close(),
            child: Shortcuts(
              shortcuts: _shortcuts,
              child: Actions(
                actions: <Type, Action<Intent>>{
                  DismissIntent: CallbackAction<DismissIntent>(
                    onInvoke: (DismissIntent intent) {
                      _controller.close();
                      return null;
                    },
                  ),
                },
                child: FocusScope(
                  autofocus: true,
                  child: Semantics(
                    role: SemanticsRole.menu,
                    label: widget.semanticLabel,
                    explicitChildNodes: true,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: widget.matchAnchorWidth
                            ? math.max(widget.minWidth, info.anchorRect.width)
                            : widget.minWidth,
                      ),
                      child: IntrinsicWidth(
                        child: BrutalBox(
                          color: theme.colors.surface,
                          clip: Clip.antiAlias,
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: widget.menuChildren,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Places the menu below the anchor, or above it when there is more room
/// there, and keeps it inside the overlay.
class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout({
    required this.anchor,
    required this.gap,
    required this.padding,
  });

  final Rect anchor;
  final double gap;
  final EdgeInsets padding;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final double below = constraints.maxHeight - anchor.bottom - gap;
    final double above = anchor.top - gap;
    return BoxConstraints(
      maxWidth: constraints.maxWidth - padding.horizontal,
      maxHeight: math.max(math.max(below, above) - padding.vertical, 48),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final double below = size.height - anchor.bottom - gap - padding.bottom;
    double y = anchor.bottom + gap;
    if (childSize.height > below && anchor.top - gap - padding.top > below) {
      y = anchor.top - gap - childSize.height;
    }
    final double x = anchor.left.clamp(
      padding.left,
      math.max(padding.left, size.width - childSize.width - padding.right),
    );
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_MenuLayout old) =>
      old.anchor != anchor || old.gap != gap || old.padding != padding;
}

/// An entry in a [BrutalMenuAnchor].
class BrutalMenuItem extends StatelessWidget {
  /// Creates a menu item.
  const BrutalMenuItem({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.shortcutLabel,
    this.checked,
    this.tone = BrutalTone.primary,
    this.closeOnActivate = true,
  });

  /// The item text.
  final String label;

  /// Called when chosen. Null disables the item.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final BrutalIcons? leading;

  /// A keyboard hint shown at the end, such as "Ctrl+S". Display only.
  final String? shortcutLabel;

  /// When non-null, the item shows a check and reports a checked state.
  final bool? checked;

  /// The highlight color role.
  final BrutalTone tone;

  /// Whether choosing the item closes the menu.
  final bool closeOnActivate;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final bool enabled = onPressed != null;
    return Semantics(
      role: checked == null
          ? SemanticsRole.menuItem
          : SemanticsRole.menuItemCheckbox,
      checked: checked,
      enabled: enabled,
      button: true,
      container: true,
      child: BrutalPressable(
        onPressed: enabled
            ? () {
                if (closeOnActivate) {
                  MenuController.maybeOf(context)?.close();
                }
                onPressed!();
              }
            : null,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool hot =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.pressed);
          final Color fg = !enabled
              ? theme.colors.ink.withValues(alpha: 0.45)
              : hot
              ? theme.colors.onToneOf(tone)
              : theme.colors.ink;
          return Container(
            constraints: BoxConstraints(minHeight: theme.controlHeight),
            padding: EdgeInsets.symmetric(horizontal: theme.spacing * 1.5),
            color: hot ? theme.colors.tone(tone) : null,
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 22,
                  child: checked ?? false
                      ? BrutalIcon(BrutalIcons.check, size: 18, color: fg)
                      : leading == null
                      ? null
                      : BrutalIcon(leading!, size: 18, color: fg),
                ),
                SizedBox(width: theme.spacing),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textStyles.label.copyWith(color: fg),
                  ),
                ),
                if (shortcutLabel != null) ...<Widget>[
                  SizedBox(width: theme.spacing * 2),
                  ExcludeSemantics(
                    child: Text(
                      shortcutLabel!,
                      style: theme.textStyles.caption.copyWith(color: fg),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A thick rule between groups of menu items.
class BrutalMenuDivider extends StatelessWidget {
  /// Creates a menu divider.
  const BrutalMenuDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return Container(height: theme.borderWidth, color: theme.colors.ink);
  }
}

/// One option of a [BrutalDropdown].
@immutable
class BrutalDropdownItem<T> {
  /// Creates an option.
  const BrutalDropdownItem({required this.value, required this.label});

  /// The value reported when chosen.
  final T value;

  /// The text shown.
  final String label;
}

/// A select box: shows the current choice and opens a menu of the others.
class BrutalDropdown<T> extends StatelessWidget {
  /// Creates a dropdown.
  const BrutalDropdown({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.hintText = 'Select…',
    this.semanticLabel,
  });

  /// The options.
  final List<BrutalDropdownItem<T>> items;

  /// The current value, or null for none.
  final T? value;

  /// Called with the chosen value. Null disables the dropdown.
  final ValueChanged<T>? onChanged;

  /// Shown when [value] is null.
  final String hintText;

  /// What is being chosen, for screen readers, such as "Font size".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final bool enabled = onChanged != null;
    BrutalDropdownItem<T>? current;
    for (final BrutalDropdownItem<T> item in items) {
      if (item.value == value) {
        current = item;
      }
    }
    return BrutalMenuAnchor(
      matchAnchorWidth: true,
      minWidth: 0,
      semanticLabel: semanticLabel,
      menuChildren: <Widget>[
        for (final BrutalDropdownItem<T> item in items)
          BrutalMenuItem(
            label: item.label,
            checked: item.value == value,
            onPressed: enabled ? () => onChanged!(item.value) : null,
          ),
      ],
      builder: (BuildContext context, MenuController controller) {
        return Semantics(
          button: true,
          container: true,
          enabled: enabled,
          expanded: controller.isOpen,
          label: semanticLabel,
          value: current?.label,
          child: BrutalPressable(
            onPressed: enabled
                ? () =>
                      controller.isOpen ? controller.close() : controller.open()
                : null,
            builder: (BuildContext context, Set<WidgetState> states) {
              return BrutalFocusRing(
                visible: states.contains(WidgetState.focused),
                child: BrutalBox(
                  color: enabled ? theme.colors.surface : theme.colors.muted,
                  depth: controller.isOpen
                      ? BrutalDepth.pressed
                      : BrutalPressable.depthFor(states),
                  constraints: BoxConstraints(minHeight: theme.controlHeight),
                  padding: EdgeInsetsDirectional.only(
                    start: theme.spacing * 1.5,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: ExcludeSemantics(
                          child: Text(
                            current?.label ?? hintText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textStyles.body.copyWith(
                              color: current == null || !enabled
                                  ? theme.colors.ink.withValues(alpha: 0.5)
                                  : theme.colors.ink,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: theme.controlHeight - theme.borderWidth * 2,
                        height: theme.controlHeight - theme.borderWidth * 2,
                        decoration: BoxDecoration(
                          color: enabled
                              ? theme.colors.primary
                              : theme.colors.muted,
                          border: BorderDirectional(start: theme.border),
                        ),
                        child: Center(
                          child: AnimatedRotation(
                            turns: controller.isOpen ? 0.5 : 0,
                            duration: BrutalistTheme.motionOf(context) * 2,
                            child: BrutalIcon(
                              BrutalIcons.chevronDown,
                              color: theme.colors.onTone,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
