import 'dart:ui' show SemanticsRole;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../theme/sketch_theme.dart';
import 'interactive.dart';
import 'sketch_box.dart';
import 'sketch_icon.dart';

/// One entry in a [SketchMenuAnchor].
@immutable
class SketchMenuItem {
  /// Creates a menu entry. A null [onSelected] disables it.
  const SketchMenuItem({
    required this.label,
    required this.onSelected,
    this.icon,
    this.checked = false,
    this.destructive = false,
  });

  /// Text of the entry.
  final String label;

  /// Called when chosen. The menu closes first.
  final VoidCallback? onSelected;

  /// Optional leading icon.
  final SketchIcons? icon;

  /// Draws a tick beside the entry.
  final bool checked;

  /// Draws the entry in red pencil.
  final bool destructive;
}

/// Opens a hand-drawn popup menu below whatever [builder] returns.
///
/// Built on [RawMenuAnchor], so it gets outside-tap dismissal, Escape to
/// close and arrow-key traversal from the framework.
///
/// ```dart
/// SketchMenuAnchor(
///   items: [SketchMenuItem(label: 'Rename', onSelected: rename)],
///   builder: (context, controller) => SketchButton(
///     onPressed: () => controller.isOpen ? controller.close() : controller.open(),
///     child: const Text('Options'),
///   ),
/// )
/// ```
class SketchMenuAnchor extends StatefulWidget {
  /// Creates a menu anchor.
  const SketchMenuAnchor({
    super.key,
    required this.items,
    required this.builder,
    this.controller,
    this.minWidth = 180,
  });

  /// Menu entries. Use null for a divider.
  final List<SketchMenuItem?> items;

  /// Builds the widget that opens the menu.
  final Widget Function(BuildContext context, MenuController controller)
  builder;

  /// Optional external controller.
  final MenuController? controller;

  /// Minimum menu width.
  final double minWidth;

  @override
  State<SketchMenuAnchor> createState() => _SketchMenuAnchorState();
}

class _SketchMenuAnchorState extends State<SketchMenuAnchor> {
  MenuController? _internal;
  MenuController get _controller =>
      widget.controller ?? (_internal ??= MenuController());

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return RawMenuAnchor(
      controller: _controller,
      overlayBuilder: (BuildContext overlayContext, RawMenuOverlayInfo info) {
        return CustomSingleChildLayout(
          delegate: _MenuLayout(info.anchorRect),
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            onTapOutside: (_) => _controller.close(),
            child: SketchScope(
              data: theme,
              child: _MenuPanel(
                items: widget.items,
                minWidth: widget.minWidth,
                onClose: _controller.close,
              ),
            ),
          ),
        );
      },
      builder: (BuildContext context, MenuController controller, Widget? _) =>
          widget.builder(context, controller),
    );
  }
}

class _MenuLayout extends SingleChildLayoutDelegate {
  _MenuLayout(this.anchor);

  final Rect anchor;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest)
          .deflate(const EdgeInsets.all(8));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    double x = anchor.left;
    double y = anchor.bottom + 6;
    if (y + childSize.height > size.height - 8) {
      y = math.max(8, anchor.top - childSize.height - 6);
    }
    x = x.clamp(8, math.max(8, size.width - childSize.width - 8));
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) => oldDelegate.anchor != anchor;
}

class _MenuPanel extends StatelessWidget {
  const _MenuPanel({
    required this.items,
    required this.minWidth,
    required this.onClose,
  });

  final List<SketchMenuItem?> items;
  final double minWidth;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    bool first = true;
    return Semantics(
      role: SemanticsRole.menu,
      container: true,
      explicitChildNodes: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minWidth),
        child: IntrinsicWidth(
          child: SketchBox(
            backgroundColor: theme.surfaceColor,
            shadow: true,
            padding: const EdgeInsets.symmetric(vertical: 6),
            seed: 23,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final SketchMenuItem? item in items)
                  if (item == null)
                    const SketchDivider(thickness: 10, indent: 8)
                  else
                    _MenuEntry(
                      item: item,
                      onClose: onClose,
                      autofocus: () {
                        final bool f = first && item.onSelected != null;
                        if (f) {
                          first = false;
                        }
                        return f;
                      }(),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuEntry extends StatelessWidget {
  const _MenuEntry({
    required this.item,
    required this.onClose,
    required this.autofocus,
  });

  final SketchMenuItem item;
  final VoidCallback onClose;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return Semantics(
      role: SemanticsRole.menuItem,
      enabled: item.onSelected != null,
      button: true,
      child: SketchInteractive(
        autofocus: autofocus,
        onTap: item.onSelected == null
            ? null
            : () {
                onClose();
                item.onSelected!();
              },
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool disabled = states.contains(WidgetState.disabled);
          final bool active =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused);
          final Color ink = disabled
              ? theme.mutedInkColor
              : item.destructive
              ? theme.dangerColor
              : theme.inkColor;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: DecoratedBox(
              decoration: SketchDecoration.fromTheme(
                theme,
                shape: SketchShape.none,
                fill: active ? SketchFill.solid : SketchFill.none,
                fillColor: theme.highlightColor.withValues(alpha: 0.8),
                seed: item.label.hashCode,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 13,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: ink, size: 18),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 26,
                        child: item.checked
                            ? const SketchIcon(SketchIcons.check, size: 18)
                            : item.icon != null
                            ? SketchIcon(item.icon!, size: 18)
                            : null,
                      ),
                      Expanded(
                        child: Text(
                          item.label,
                          style: theme.textStyle.copyWith(
                            color: active && !item.destructive
                                ? theme.onHighlightColor
                                : ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A hand-drawn dropdown that shows the selected option and opens a menu of
/// the rest.
class SketchDropdown<T> extends StatelessWidget {
  /// Creates a dropdown.
  const SketchDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
    this.hint = 'Choose…',
    this.semanticLabel,
  });

  /// Selected option, or null for none.
  final T? value;

  /// All options.
  final List<T> options;

  /// Text shown for an option.
  final String Function(T option) labelOf;

  /// Called with the chosen option. Null disables the dropdown.
  final ValueChanged<T>? onChanged;

  /// Shown when [value] is null.
  final String hint;

  /// Describes the field for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return SketchMenuAnchor(
      items: <SketchMenuItem>[
        for (final T option in options)
          SketchMenuItem(
            label: labelOf(option),
            checked: option == value,
            onSelected: onChanged == null ? null : () => onChanged!(option),
          ),
      ],
      builder: (BuildContext context, MenuController controller) {
        return Semantics(
          label: semanticLabel,
          value: value == null ? null : labelOf(value as T),
          expanded: controller.isOpen,
          button: true,
          child: SketchInteractive(
            onTap: onChanged == null
                ? null
                : () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
            builder: (BuildContext context, Set<WidgetState> states) {
              final bool disabled = states.contains(WidgetState.disabled);
              final Color ink = disabled ? theme.mutedInkColor : theme.inkColor;
              return SketchFocusRing(
                visible: states.contains(WidgetState.focused),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: SketchBox(
                    color: ink,
                    strokeWidth: states.contains(WidgetState.hovered)
                        ? theme.strokeWidth + 0.7
                        : null,
                    padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                    seed: 61,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: ExcludeSemantics(
                            child: Text(
                              value == null ? hint : labelOf(value as T),
                              style: theme.textStyle.copyWith(
                                color: value == null
                                    ? theme.mutedInkColor
                                    : ink,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SketchIcon(
                          SketchIcons.chevronDown,
                          size: 18,
                          color: ink,
                        ),
                      ],
                    ),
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
