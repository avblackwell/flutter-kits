import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/mono_icons.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_common.dart';
import 'mono_scrollbar.dart';

/// Renders [child] with ink and paper swapped and an ink background: the
/// kit's highlight for selected rows and menu items. Any [MonoIcon] or text
/// inside inverts automatically.
class MonoInverted extends StatelessWidget {
  /// Creates an inverted region.
  const MonoInverted({super.key, required this.inverted, required this.child});

  /// Whether to invert.
  final bool inverted;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!inverted) {
      return child;
    }
    final MonoThemeData theme = MonoTheme.of(context);
    return ColoredBox(
      color: theme.ink,
      child: MonoTheme(
        data: theme.copyWith(ink: theme.paper, paper: theme.ink),
        child: child,
      ),
    );
  }
}

/// A single row for lists: optional bitmap icon, a label, and inverted
/// colors when [selected].
class MonoListTile extends StatelessWidget {
  /// Creates a list row.
  const MonoListTile({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
    this.selected = false,
    this.onTap,
    this.onDoubleTap,
    this.height = 20,
  });

  /// Main label.
  final Widget title;

  /// Optional icon at the start.
  final MonoBitmap? icon;

  /// Optional widget at the end, such as a size or date.
  final Widget? trailing;

  /// Whether the row is highlighted.
  final bool selected;

  /// Called on tap.
  final VoidCallback? onTap;

  /// Called on double tap (open).
  final VoidCallback? onDoubleTap;

  /// Row height.
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      selected: selected,
      button: onTap != null,
      child: MonoClickDetector(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        child: SizedBox(
          height: height,
          child: MonoInverted(
            inverted: selected,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    // Shrink chunky (2x) icons so they still fit the row.
                    MonoIcon(
                      icon!,
                      scale: math.max(
                        1,
                        math
                            .min(
                              MonoTheme.of(context).pixel,
                              (height - 2) / icon!.height,
                            )
                            .floorToDouble(),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: DefaultTextStyle.merge(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      child: title,
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A framed, scrollable, single-selection list with a [MonoScrollbar].
///
/// The list is one focus stop. Up / Down / Home / End move the selection
/// and keep it in view; Enter or a double click calls [onActivate].
class MonoListBox<T> extends StatefulWidget {
  /// Creates a list box.
  const MonoListBox({
    super.key,
    required this.items,
    required this.labelOf,
    this.iconOf,
    this.selected,
    this.onSelected,
    this.onActivate,
    this.height = 160,
    this.rowHeight = 20,
    this.semanticLabel,
    this.focusNode,
  });

  /// The rows.
  final List<T> items;

  /// Text for each row.
  final String Function(T item) labelOf;

  /// Optional icon for each row.
  final MonoBitmap? Function(T item)? iconOf;

  /// The selected item, if any.
  final T? selected;

  /// Called when the selection changes.
  final ValueChanged<T>? onSelected;

  /// Called on Enter or double click.
  final ValueChanged<T>? onActivate;

  /// Total height including frame.
  final double height;

  /// Height of each row.
  final double rowHeight;

  /// Label read by screen readers.
  final String? semanticLabel;

  /// Optional focus node.
  final FocusNode? focusNode;

  @override
  State<MonoListBox<T>> createState() => _MonoListBoxState<T>();
}

class _MoveIntent extends Intent {
  const _MoveIntent(this.delta);
  final int delta;
}

class _MonoListBoxState<T> extends State<MonoListBox<T>> {
  final ScrollController _scroll = ScrollController();
  bool _focused = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  int get _index =>
      widget.selected == null ? -1 : widget.items.indexOf(widget.selected as T);

  void _move(int delta) {
    if (widget.items.isEmpty) {
      return;
    }
    final int next =
        (_index < 0
                ? (delta > 0 ? 0 : widget.items.length - 1)
                : _index + delta)
            .clamp(0, widget.items.length - 1);
    widget.onSelected?.call(widget.items[next]);
    _reveal(next);
  }

  void _reveal(int index) {
    if (!_scroll.hasClients) {
      return;
    }
    final ScrollPosition p = _scroll.position;
    final double top = index * widget.rowHeight;
    final double bottom = top + widget.rowHeight;
    if (top < p.pixels) {
      _scroll.jumpTo(top);
    } else if (bottom > p.pixels + p.viewportDimension) {
      _scroll.jumpTo(
        (bottom - p.viewportDimension).clamp(0, p.maxScrollExtent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        focusNode: widget.focusNode,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowDown): _MoveIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowUp): _MoveIntent(-1),
          SingleActivator(LogicalKeyboardKey.home): _MoveIntent(-1 << 30),
          SingleActivator(LogicalKeyboardKey.end): _MoveIntent(1 << 30),
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          _MoveIntent: CallbackAction<_MoveIntent>(
            onInvoke: (_MoveIntent i) => _move(i.delta),
          ),
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _index >= 0
                ? widget.onActivate?.call(widget.items[_index])
                : null,
          ),
        },
        child: SizedBox(
          height: widget.height,
          child: MonoFrame(
            borderWidth: _focused ? 2 : 1,
            child: MonoScrollbar(
              controller: _scroll,
              step: widget.rowHeight,
              child: ListView.builder(
                controller: _scroll,
                itemExtent: widget.rowHeight,
                itemCount: widget.items.length,
                itemBuilder: (BuildContext context, int i) {
                  final T item = widget.items[i];
                  return MonoListTile(
                    title: Text(widget.labelOf(item)),
                    icon: widget.iconOf?.call(item),
                    height: widget.rowHeight,
                    selected: i == _index,
                    onTap: widget.onSelected == null
                        ? null
                        : () {
                            widget.onSelected!(item);
                            (widget.focusNode ?? Focus.maybeOf(context))
                                ?.requestFocus();
                          },
                    onDoubleTap: widget.onActivate == null
                        ? null
                        : () => widget.onActivate!(item),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
