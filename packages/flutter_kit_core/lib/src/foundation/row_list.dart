import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/kit_part.dart';
import 'metrics.dart';
import 'scrollbar.dart';
import 'selection.dart';
import 'surface.dart';

/// Builds the content of one row for its [states].
typedef KitRowBuilder<T> =
    Widget Function(
      BuildContext context,
      T item,
      int index,
      Set<WidgetState> states,
    );

/// Handles a key before the row list does. Return true when handled.
/// [moveTo] moves the keyboard (and a plain selection) to an item.
typedef KitRowKeyHandler<T> =
    bool Function(KeyEvent event, T? lead, void Function(T item) moveTo);

/// Whether the platform's "add to selection" modifier is held: Cmd on Apple
/// platforms, Ctrl elsewhere.
bool kitCommandModifierPressed() {
  final HardwareKeyboard keyboard = HardwareKeyboard.instance;
  return switch (defaultTargetPlatform) {
    TargetPlatform.macOS || TargetPlatform.iOS => keyboard.isMetaPressed,
    _ => keyboard.isControlPressed,
  };
}

/// The engine behind the list view, tree view and table view: virtualised
/// fixed-height rows with desktop selection, keyboard navigation and
/// type-to-select.
///
/// Not exported: use KitListView, KitTreeView or KitTableView.
class KitRowList<T> extends StatefulWidget {
  /// Creates a row list.
  const KitRowList({
    super.key,
    required this.items,
    required this.rowBuilder,
    this.selectionMode = KitSelectionMode.single,
    this.controller,
    this.onSelectionChanged,
    this.onActivate,
    this.isDisabled,
    this.labelOf,
    this.onKey,
    this.scrollController,
    this.showScrollbar = true,
    this.scrollbarArrows = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.emptyText,
    this.padding = EdgeInsets.zero,
  });

  /// The items, in display order.
  final List<T> items;

  /// Builds the content of a row. The row's surface is painted around it.
  final KitRowBuilder<T> rowBuilder;

  /// How many items can be selected.
  final KitSelectionMode selectionMode;

  /// The selection. One is created if null.
  final KitSelectionController<T>? controller;

  /// Called with the selection after the user changes it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Called when an item is double-clicked or Enter is pressed on it.
  final ValueChanged<T>? onActivate;

  /// Whether an item cannot be selected or activated.
  final bool Function(T item)? isDisabled;

  /// The item's text, for type-to-select and screen readers.
  final String Function(T item)? labelOf;

  /// Handles keys before the default handling.
  final KitRowKeyHandler<T>? onKey;

  /// The vertical scroll controller. One is created if null.
  final ScrollController? scrollController;

  /// Whether to show a vertical [KitScrollbar] beside the rows.
  final bool showScrollbar;

  /// Whether the scrollbar has arrow buttons (see [KitScrollbar.showArrows]).
  final bool scrollbarArrows;

  /// The focus node. One is created if null.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// A label for screen readers.
  final String? semanticLabel;

  /// Text shown when there are no items.
  final String? emptyText;

  /// Padding around the rows, inside the scrolling region.
  final EdgeInsets padding;

  @override
  State<KitRowList<T>> createState() => _KitRowListState<T>();
}

class _KitRowListState<T> extends State<KitRowList<T>> {
  KitSelectionController<T>? _ownedSelection;
  ScrollController? _ownedScroll;
  FocusNode? _ownedFocus;
  int? _hovered;
  String _typed = '';
  Timer? _typedReset;

  KitSelectionController<T> get _selection =>
      widget.controller ?? (_ownedSelection ??= KitSelectionController<T>());
  ScrollController get _scroll =>
      widget.scrollController ?? (_ownedScroll ??= ScrollController());
  FocusNode get _focus =>
      widget.focusNode ?? (_ownedFocus ??= FocusNode(debugLabel: 'KitRowList'));

  @override
  void initState() {
    super.initState();
    _selection.addListener(_changed);
    _focus.addListener(_changed);
    FocusManager.instance.addHighlightModeListener(_highlightChanged);
  }

  @override
  void didUpdateWidget(KitRowList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownedSelection)?.removeListener(_changed);
      _selection.addListener(_changed);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocus)?.removeListener(_changed);
      _focus.addListener(_changed);
    }
    if (!identical(oldWidget.items, widget.items)) {
      // Drop selected items that are gone, after this frame so listeners
      // elsewhere are not notified in the middle of a build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        final Set<T> present = widget.items.toSet();
        _selection.retainWhere(present.contains);
      });
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_highlightChanged);
    _selection.removeListener(_changed);
    _focus.removeListener(_changed);
    _typedReset?.cancel();
    _ownedSelection?.dispose();
    _ownedScroll?.dispose();
    _ownedFocus?.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) {
      setState(() {});
    }
  }

  void _highlightChanged(FocusHighlightMode mode) => _changed();

  bool _disabled(T item) => widget.isDisabled?.call(item) ?? false;

  void _notify() => widget.onSelectionChanged?.call(_selection.selected);

  // ----------------------------------------------------------- pointer

  void _pointerDown(PointerDownEvent event, T item) {
    _focus.requestFocus();
    if (_disabled(item)) {
      return;
    }
    final KitSelectionController<T> s = _selection;
    final Set<T> before = Set<T>.of(s.selected);
    if (event.buttons == kSecondaryMouseButton) {
      // A right-click acts on the selection, so select the row unless it is
      // already part of it.
      if (widget.selectionMode != KitSelectionMode.none &&
          !s.isSelected(item)) {
        s.select(item);
      } else {
        s.moveLead(item);
      }
    } else if (event.buttons == kPrimaryButton) {
      final bool shift = HardwareKeyboard.instance.isShiftPressed;
      final bool command = kitCommandModifierPressed();
      switch (widget.selectionMode) {
        case KitSelectionMode.none:
          s.moveLead(item);
        case KitSelectionMode.single:
          if (command && s.isSelected(item)) {
            s.clear();
            s.moveLead(item);
          } else {
            s.select(item);
          }
        case KitSelectionMode.multi:
          if (shift) {
            s.selectRange(widget.items, item, skip: _disabled);
          } else if (command) {
            s.toggle(item);
          } else {
            s.select(item);
          }
      }
    } else {
      return;
    }
    if (!setEquals(before, s.selected)) {
      _notify();
    }
  }

  // ---------------------------------------------------------- keyboard

  int? get _leadIndex {
    final T? lead = _selection.lead;
    if (lead == null) {
      return null;
    }
    final int i = widget.items.indexOf(lead);
    return i < 0 ? null : i;
  }

  /// The nearest enabled index from [start] going in [direction], or null.
  int? _enabledFrom(int start, int direction) {
    for (int i = start; i >= 0 && i < widget.items.length; i += direction) {
      if (!_disabled(widget.items[i])) {
        return i;
      }
    }
    return null;
  }

  int? _step(int delta) {
    final int n = widget.items.length;
    if (n == 0) {
      return null;
    }
    final int? lead = _leadIndex;
    final int direction = delta > 0 ? 1 : -1;
    if (lead == null) {
      return direction > 0 ? _enabledFrom(0, 1) : _enabledFrom(n - 1, -1);
    }
    final int target = (lead + delta).clamp(0, n - 1);
    return _enabledFrom(target, direction) ??
        _enabledFrom(target, -direction) ??
        lead;
  }

  int get _pageRows {
    final double extent = KitMetricsScope.of(context).listItemHeight;
    if (!_scroll.hasClients || !_scroll.position.hasViewportDimension) {
      return 10;
    }
    return (_scroll.position.viewportDimension / extent).floor().clamp(1, 1000);
  }

  void _moveTo(int index, {bool shift = false, bool command = false}) {
    final T item = widget.items[index];
    final KitSelectionController<T> s = _selection;
    final Set<T> before = Set<T>.of(s.selected);
    if (widget.selectionMode == KitSelectionMode.multi && shift) {
      s.selectRange(widget.items, item, skip: _disabled);
    } else if (widget.selectionMode == KitSelectionMode.none ||
        (widget.selectionMode == KitSelectionMode.multi && command)) {
      s.moveLead(item);
    } else {
      s.select(item);
    }
    if (!setEquals(before, s.selected)) {
      _notify();
    }
    _reveal(index);
  }

  void _moveToItem(T item) {
    final int i = widget.items.indexOf(item);
    if (i >= 0) {
      _moveTo(i);
    }
  }

  void _reveal(int index) {
    if (!_scroll.hasClients) {
      return;
    }
    final ScrollPosition p = _scroll.position;
    if (!p.hasViewportDimension || !p.hasContentDimensions) {
      return;
    }
    final double extent = KitMetricsScope.of(context).listItemHeight;
    final double top = widget.padding.top + index * extent;
    final double bottom = top + extent;
    double? to;
    if (top < p.pixels) {
      to = top - widget.padding.top;
    } else if (bottom > p.pixels + p.viewportDimension) {
      to = bottom + widget.padding.bottom - p.viewportDimension;
    }
    if (to != null) {
      _scroll.jumpTo(to.clamp(p.minScrollExtent, p.maxScrollExtent));
    }
  }

  void _typeToSelect(String character) {
    final String Function(T)? labelOf = widget.labelOf;
    if (labelOf == null || widget.items.isEmpty) {
      return;
    }
    // What was typed is forgotten after a second without typing.
    _typedReset?.cancel();
    _typedReset = Timer(const Duration(seconds: 1), () => _typed = '');
    _typed += character.toLowerCase();
    // Typing the same letter again cycles through the items starting with
    // it, as in desktop file lists.
    final bool repeat = _typed.split('').toSet().length == 1;
    final String prefix = repeat ? _typed[0] : _typed;
    final int n = widget.items.length;
    final int lead = _leadIndex ?? -1;
    final int start = repeat || lead < 0 ? lead + 1 : lead;
    for (int k = 0; k < n; k++) {
      final int i = (start + k) % n;
      final T item = widget.items[i];
      if (!_disabled(item) && labelOf(item).toLowerCase().startsWith(prefix)) {
        _moveTo(i);
        return;
      }
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    // Keys typed into something inside a row, such as a cell editor, are
    // not for the list.
    if (!node.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    if (widget.onKey?.call(event, _selection.lead, _moveToItem) ?? false) {
      return KeyEventResult.handled;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    final bool shift = HardwareKeyboard.instance.isShiftPressed;
    final bool command = kitCommandModifierPressed();
    final int n = widget.items.length;
    final int? target = switch (key) {
      LogicalKeyboardKey.arrowDown => _step(1),
      LogicalKeyboardKey.arrowUp => _step(-1),
      LogicalKeyboardKey.pageDown => _step(_pageRows),
      LogicalKeyboardKey.pageUp => _step(-_pageRows),
      LogicalKeyboardKey.home => n == 0 ? null : _enabledFrom(0, 1),
      LogicalKeyboardKey.end => n == 0 ? null : _enabledFrom(n - 1, -1),
      _ => null,
    };
    if (target != null) {
      _moveTo(target, shift: shift, command: command);
      return KeyEventResult.handled;
    }
    final T? lead = _selection.lead;
    final bool leadUsable = lead != null && !_disabled(lead);
    if (key == LogicalKeyboardKey.space && !shift) {
      if (leadUsable && widget.selectionMode != KitSelectionMode.none) {
        if (command && widget.selectionMode == KitSelectionMode.multi) {
          _selection.toggle(lead);
        } else {
          _selection.select(lead);
        }
        _notify();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      if (leadUsable && widget.onActivate != null) {
        widget.onActivate!(lead);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (command && key == LogicalKeyboardKey.keyA) {
      if (widget.selectionMode == KitSelectionMode.multi) {
        _selection.selectAll(widget.items.where((T i) => !_disabled(i)));
        _notify();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    final String? character = event.character;
    if (!command &&
        !HardwareKeyboard.instance.isAltPressed &&
        character != null &&
        character.length == 1 &&
        character.codeUnitAt(0) > 0x20 &&
        character.codeUnitAt(0) != 0x7F &&
        widget.labelOf != null) {
      _typeToSelect(character);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // ------------------------------------------------------------- build

  Widget _row(BuildContext context, int index) {
    final T item = widget.items[index];
    final bool disabled = _disabled(item);
    final bool selected = _selection.isSelected(item);
    final bool showFocus =
        _focus.hasFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional &&
        _selection.lead == item;
    final Set<WidgetState> states = <WidgetState>{
      if (disabled) WidgetState.disabled,
      if (selected) WidgetState.selected,
      if (!disabled && _hovered == index) WidgetState.hovered,
      if (showFocus) WidgetState.focused,
    };
    final ValueChanged<T>? activate = widget.onActivate;
    return Semantics(
      selected: selected,
      enabled: !disabled,
      label: widget.labelOf?.call(item),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = index),
        onExit: (_) {
          if (_hovered == index) {
            setState(() => _hovered = null);
          }
        },
        child: Listener(
          onPointerDown: (PointerDownEvent e) => _pointerDown(e, item),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onDoubleTap: activate == null || disabled
                ? null
                : () => activate(item),
            child: KitSurface(
              part: KitPart.listItem,
              states: states,
              child: widget.rowBuilder(context, item, index, states),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final Widget rows = widget.items.isEmpty && widget.emptyText != null
        ? Center(child: KitText(widget.emptyText!, muted: true))
        : NotificationListener<ScrollMetricsNotification>(
            onNotification: (_) {
              if (widget.showScrollbar) {
                setState(() {});
              }
              return false;
            },
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(scrollbars: false),
              child: ListView.builder(
                controller: _scroll,
                padding: widget.padding,
                itemExtent: metrics.listItemHeight,
                itemCount: widget.items.length,
                itemBuilder: _row,
              ),
            ),
          );
    return Semantics(
      label: widget.semanticLabel,
      container: true,
      child: Focus(
        focusNode: _focus,
        autofocus: widget.autofocus,
        onKeyEvent: _onKey,
        child: widget.showScrollbar
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(child: rows),
                  KitScrollbar(
                    controller: _scroll,
                    showArrows: widget.scrollbarArrows,
                  ),
                ],
              )
            : rows,
      ),
    );
  }
}
