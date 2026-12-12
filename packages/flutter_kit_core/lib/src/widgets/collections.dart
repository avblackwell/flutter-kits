import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glyphs.dart';
import '../foundation/metrics.dart';
import '../foundation/row_list.dart';
import '../foundation/scrollbar.dart';
import '../foundation/selection.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';

Widget _rowText(String text) => Align(
  alignment: AlignmentDirectional.centerStart,
  child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
);

// --------------------------------------------------------------- list view

/// A desktop list box: fixed-height rows you select with the mouse and
/// keyboard.
///
/// Only the rows on screen are built, so it handles long lists. Rows are
/// [KitMetrics.listItemHeight] tall. Give it a bounded height.
///
/// * Click selects; with [KitSelectionMode.multi], Shift+click selects a
///   range and Ctrl+click (Cmd+click on Apple platforms) adds or removes
///   one item.
/// * Arrow keys, Home, End, Page Up and Page Down move, with Shift to extend
///   a range and Ctrl/Cmd to move without selecting. Space selects,
///   Ctrl/Cmd+Space toggles and Ctrl/Cmd+A selects everything.
/// * Typing jumps to the next item whose [label] starts with what was typed.
/// * Double-click or Enter calls [onActivate].
class KitListView<T> extends StatelessWidget {
  /// Creates a list view.
  const KitListView({
    super.key,
    required this.items,
    required this.label,
    this.itemBuilder,
    this.selectionMode = KitSelectionMode.single,
    this.controller,
    this.onSelectionChanged,
    this.onActivate,
    this.isDisabled,
    this.semanticLabel,
    this.emptyText = 'No items.',
    this.focusNode,
    this.autofocus = false,
    this.scrollbarArrows = false,
  });

  /// The items, in display order.
  final List<T> items;

  /// The item's text: shown when there is no [itemBuilder], and used for
  /// type-to-select and screen readers.
  final String Function(T item) label;

  /// Builds a row's content instead of its [label]. The content is one
  /// [KitMetrics.listItemHeight] row tall.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// How many items can be selected.
  final KitSelectionMode selectionMode;

  /// The selection. One is created if null.
  final KitSelectionController<T>? controller;

  /// Called with the selection after the user changes it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Called when an item is double-clicked or Enter is pressed on it.
  final ValueChanged<T>? onActivate;

  /// Whether an item is shown dimmed and cannot be selected.
  final bool Function(T item)? isDisabled;

  /// A label for screen readers.
  final String? semanticLabel;

  /// Text shown when there are no items.
  final String emptyText;

  /// The focus node. One is created if null.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Whether the scrollbar has arrow buttons at its ends, as classic
  /// desktop scrollbars do (see [KitScrollbar.showArrows]).
  final bool scrollbarArrows;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return KitSurface(
      part: KitPart.table,
      child: KitRowList<T>(
        items: items,
        selectionMode: selectionMode,
        controller: controller,
        onSelectionChanged: onSelectionChanged,
        onActivate: onActivate,
        isDisabled: isDisabled,
        labelOf: label,
        semanticLabel: semanticLabel,
        emptyText: emptyText,
        focusNode: focusNode,
        autofocus: autofocus,
        scrollbarArrows: scrollbarArrows,
        padding: EdgeInsets.all(metrics.menuPadding),
        rowBuilder: (BuildContext context, T item, int index, _) => Padding(
          padding: EdgeInsets.symmetric(horizontal: metrics.spaceSm),
          child: itemBuilder?.call(context, item) ?? _rowText(label(item)),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(EnumProperty<KitSelectionMode>('selectionMode', selectionMode));
  }
}

// --------------------------------------------------------------- tree view

/// An outline of nested items that expand and collapse, with the same
/// selection and keyboard handling as [KitListView].
///
/// Children are asked for with [childrenOf] only when a node is expanded.
/// Right arrow expands a node or moves to its first child; Left arrow
/// collapses it or moves to its parent. Double-click or Enter calls
/// [onActivate], or toggles a node with children when [onActivate] is null.
/// Give it a bounded height.
class KitTreeView<T> extends StatefulWidget {
  /// Creates a tree view.
  const KitTreeView({
    super.key,
    required this.roots,
    required this.childrenOf,
    required this.label,
    this.hasChildren,
    this.itemBuilder,
    this.initiallyExpanded = const <Never>{},
    this.onExpansionChanged,
    this.selectionMode = KitSelectionMode.single,
    this.controller,
    this.onSelectionChanged,
    this.onActivate,
    this.isDisabled,
    this.semanticLabel,
    this.emptyText = 'No items.',
    this.focusNode,
    this.autofocus = false,
    this.scrollbarArrows = false,
  });

  /// The top-level nodes.
  final List<T> roots;

  /// The children of a node. Called only for expanded nodes.
  final List<T> Function(T node) childrenOf;

  /// Whether a node can be expanded. Defaults to whether [childrenOf]
  /// returns anything; pass this when children are costly to list.
  final bool Function(T node)? hasChildren;

  /// The node's text: shown when there is no [itemBuilder], and used for
  /// type-to-select and screen readers.
  final String Function(T node) label;

  /// Builds a node's content (after its indent and disclosure arrow)
  /// instead of its [label].
  final Widget Function(BuildContext context, T node)? itemBuilder;

  /// The nodes expanded at first.
  final Set<T> initiallyExpanded;

  /// Called when the user expands or collapses a node.
  final void Function(T node, bool expanded)? onExpansionChanged;

  /// How many nodes can be selected.
  final KitSelectionMode selectionMode;

  /// The selection. One is created if null.
  final KitSelectionController<T>? controller;

  /// Called with the selection after the user changes it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Called when a node is double-clicked or Enter is pressed on it.
  final ValueChanged<T>? onActivate;

  /// Whether a node is shown dimmed and cannot be selected.
  final bool Function(T node)? isDisabled;

  /// A label for screen readers.
  final String? semanticLabel;

  /// Text shown when there are no nodes.
  final String emptyText;

  /// The focus node. One is created if null.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Whether the scrollbar has arrow buttons at its ends, as classic
  /// desktop scrollbars do (see [KitScrollbar.showArrows]).
  final bool scrollbarArrows;

  @override
  State<KitTreeView<T>> createState() => _KitTreeViewState<T>();
}

class _KitTreeViewState<T> extends State<KitTreeView<T>> {
  late final Set<T> _expanded = Set<T>.of(widget.initiallyExpanded);
  final Map<T, T?> _parent = <T, T?>{};
  final Map<T, int> _depth = <T, int>{};
  List<T> _visible = <T>[];

  bool _expandable(T node) =>
      widget.hasChildren?.call(node) ?? widget.childrenOf(node).isNotEmpty;

  List<T> _flatten() {
    _parent.clear();
    _depth.clear();
    final List<T> out = <T>[];
    void walk(List<T> nodes, int depth, T? parent) {
      for (final T node in nodes) {
        out.add(node);
        _parent[node] = parent;
        _depth[node] = depth;
        if (_expanded.contains(node)) {
          walk(widget.childrenOf(node), depth + 1, node);
        }
      }
    }

    walk(widget.roots, 0, null);
    return out;
  }

  void _setExpanded(T node, bool expanded) {
    if (_expanded.contains(node) == expanded || !_expandable(node)) {
      return;
    }
    setState(() {
      if (expanded) {
        _expanded.add(node);
      } else {
        _expanded.remove(node);
      }
    });
    widget.onExpansionChanged?.call(node, expanded);
  }

  bool _onKey(KeyEvent event, T? lead, void Function(T) moveTo) {
    if (lead == null) {
      return false;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    final bool open =
        key ==
        (rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight);
    final bool close =
        key ==
        (rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft);
    if (open) {
      if (_expandable(lead) && !_expanded.contains(lead)) {
        _setExpanded(lead, true);
      } else if (_expanded.contains(lead)) {
        final List<T> children = widget.childrenOf(lead);
        if (children.isNotEmpty) {
          moveTo(children.first);
        }
      }
      return true;
    }
    if (close) {
      if (_expanded.contains(lead)) {
        _setExpanded(lead, false);
      } else if (_parent[lead] != null) {
        moveTo(_parent[lead] as T);
      }
      return true;
    }
    return false;
  }

  void _activate(T node) {
    if (widget.onActivate != null) {
      widget.onActivate!(node);
    } else {
      _setExpanded(node, !_expanded.contains(node));
    }
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    _visible = _flatten();
    final double glyph = metrics.iconSize(KitControlSize.sm);
    return KitSurface(
      part: KitPart.table,
      child: KitRowList<T>(
        items: _visible,
        selectionMode: widget.selectionMode,
        controller: widget.controller,
        onSelectionChanged: widget.onSelectionChanged,
        onActivate: _activate,
        isDisabled: widget.isDisabled,
        labelOf: widget.label,
        onKey: _onKey,
        semanticLabel: widget.semanticLabel,
        emptyText: widget.emptyText,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        scrollbarArrows: widget.scrollbarArrows,
        padding: EdgeInsets.all(metrics.menuPadding),
        rowBuilder: (BuildContext context, T node, int index, _) {
          final bool expandable = _expandable(node);
          final bool expanded = _expanded.contains(node);
          return Padding(
            padding: EdgeInsetsDirectional.only(
              start: metrics.spaceXs + (_depth[node] ?? 0) * metrics.treeIndent,
              end: metrics.spaceSm,
            ),
            child: Row(
              spacing: metrics.spaceXs,
              children: <Widget>[
                if (expandable)
                  Semantics(
                    button: true,
                    label: expanded ? 'Collapse' : 'Expand',
                    // Toggles on press, without waiting to see whether a
                    // double-click on the row follows.
                    child: Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (PointerDownEvent e) {
                        if (e.buttons == kPrimaryButton) {
                          _setExpanded(node, !expanded);
                        }
                      },
                      child: SizedBox.square(
                        dimension: glyph,
                        child: KitIcon(
                          expanded
                              ? KitGlyph.chevronDown
                              : (Directionality.of(context) == TextDirection.rtl
                                    ? KitGlyph.chevronLeft
                                    : KitGlyph.chevronRight),
                          size: glyph,
                        ),
                      ),
                    ),
                  )
                else
                  SizedBox.square(dimension: glyph),
                Expanded(
                  child:
                      widget.itemBuilder?.call(context, node) ??
                      _rowText(widget.label(node)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
