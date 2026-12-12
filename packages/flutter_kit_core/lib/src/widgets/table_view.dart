import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glyphs.dart';
import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/row_list.dart';
import '../foundation/scrollbar.dart';
import '../foundation/selection.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';
import 'input.dart';

/// How a [KitTableView] can be sorted from its column headers.
enum KitSortMode {
  /// Headers do not sort.
  none,

  /// Clicking a header sorts by that column; clicking again reverses it.
  single,

  /// Like [single], and Shift+click adds a column as a further sort key.
  multi,
}

/// One sort key of a [KitTableView]: a column and a direction.
@immutable
class KitColumnSort {
  /// Sorts by the column with [columnId].
  const KitColumnSort(this.columnId, {this.ascending = true});

  /// The column's [KitTableViewColumn.id].
  final String columnId;

  /// Whether the column sorts from low to high.
  final bool ascending;

  @override
  bool operator ==(Object other) =>
      other is KitColumnSort &&
      other.columnId == columnId &&
      other.ascending == ascending;

  @override
  int get hashCode => Object.hash(columnId, ascending);

  @override
  String toString() =>
      'KitColumnSort($columnId, ${ascending ? 'ascending' : 'descending'})';
}

/// A column of a [KitTableView] over rows of type [T].
@immutable
class KitTableViewColumn<T> {
  /// Creates a column. Give it [text] for plain text cells, or [cell] for
  /// anything else.
  const KitTableViewColumn({
    required this.id,
    required this.label,
    this.width = 160,
    this.minWidth,
    this.maxWidth = double.infinity,
    this.text,
    this.cell,
    this.sortBy,
    this.numeric = false,
    this.resizable = true,
    this.editable = false,
  }) : assert(text != null || cell != null, 'Give the column text or cell.'),
       assert(!editable || text != null, 'An editable column needs text.');

  /// A stable id, used for sorting and resizing callbacks.
  final String id;

  /// The header text.
  final String label;

  /// The starting width in logical pixels.
  final double width;

  /// The narrowest the column can be dragged to. Defaults to
  /// [KitMetrics.columnMinWidth].
  final double? minWidth;

  /// The widest the column can be dragged to.
  final double maxWidth;

  /// The cell's text. Also used to fit the column's width when its divider
  /// is double-clicked, and as the starting value when editing.
  final String Function(T row)? text;

  /// Builds the cell instead of [text].
  final Widget Function(BuildContext context, T row)? cell;

  /// Makes the column sortable by this key.
  final Comparable<Object?> Function(T row)? sortBy;

  /// Whether the column holds numbers, which align to the end.
  final bool numeric;

  /// Whether the column's width can be dragged.
  final bool resizable;

  /// Whether cells can be edited in place (see [KitTableView.onCellEdited]).
  final bool editable;
}

/// A desktop data grid: a sticky header over virtualised rows, with columns
/// you can resize and sort and rows you select with the mouse and keyboard.
///
/// Only the rows on screen are built, so it handles large data sets. Rows
/// are [KitMetrics.listItemHeight] tall. Give it a bounded size.
///
/// * Selection and keyboard work as in `KitListView`: Shift and Ctrl/Cmd
///   with clicks and arrow keys, Home, End, Page Up and Down, Ctrl/Cmd+A,
///   and typing to jump to a row by [rowLabel].
/// * Click a header to sort (see [sortMode]). Drag the divider between
///   headers to resize a column; double-click it to fit the column to its
///   text.
/// * Double-click an [KitTableViewColumn.editable] cell, or press F2 on a
///   row, to edit in place. Enter or leaving the cell saves, Escape cancels
///   and Tab saves and moves to the next editable cell in the row.
/// * Double-click elsewhere on a row, or press Enter, to call [onActivate].
///
/// When the columns are narrower than the table, the last column stretches
/// to fill it; when they are wider, the table scrolls sideways.
class KitTableView<T> extends StatefulWidget {
  /// Creates a table view.
  const KitTableView({
    super.key,
    required this.columns,
    required this.rows,
    this.rowLabel,
    this.selectionMode = KitSelectionMode.multi,
    this.controller,
    this.onSelectionChanged,
    this.onActivate,
    this.isDisabled,
    this.sortMode = KitSortMode.single,
    this.initialSort = const <KitColumnSort>[],
    this.onSortChanged,
    this.onColumnResized,
    this.onCellEdited,
    this.semanticLabel,
    this.emptyText = 'No rows.',
    this.focusNode,
    this.autofocus = false,
    this.scrollbarArrows = false,
  });

  /// The columns.
  final List<KitTableViewColumn<T>> columns;

  /// The rows, before sorting.
  final List<T> rows;

  /// The row's text for type-to-select and screen readers. Defaults to the
  /// first column's text.
  final String Function(T row)? rowLabel;

  /// How many rows can be selected.
  final KitSelectionMode selectionMode;

  /// The selection. One is created if null.
  final KitSelectionController<T>? controller;

  /// Called with the selection after the user changes it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Called when a row is double-clicked or Enter is pressed on it.
  final ValueChanged<T>? onActivate;

  /// Whether a row is shown dimmed and cannot be selected or edited.
  final bool Function(T row)? isDisabled;

  /// How the headers sort the rows.
  final KitSortMode sortMode;

  /// The sort keys at first, most significant first.
  final List<KitColumnSort> initialSort;

  /// Called with the sort keys after the user changes them.
  final ValueChanged<List<KitColumnSort>>? onSortChanged;

  /// Called with a column's id and new width after the user resizes it.
  final void Function(String columnId, double width)? onColumnResized;

  /// Called when an edit is saved, with the row, the column's id and the
  /// new text. The table does not change [rows] itself: update your data
  /// and rebuild.
  final void Function(T row, String columnId, String value)? onCellEdited;

  /// A label for screen readers.
  final String? semanticLabel;

  /// Text shown when there are no rows.
  final String emptyText;

  /// The focus node. One is created if null.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Whether the scrollbar has arrow buttons at its ends, as classic
  /// desktop scrollbars do (see [KitScrollbar.showArrows]).
  final bool scrollbarArrows;

  @override
  State<KitTableView<T>> createState() => _KitTableViewState<T>();
}

class _KitTableViewState<T> extends State<KitTableView<T>> {
  final ScrollController _vertical = ScrollController();
  final ScrollController _horizontal = ScrollController();
  final Map<String, double> _widths = <String, double>{};
  late List<KitColumnSort> _sort = List<KitColumnSort>.of(widget.initialSort);
  FocusNode? _ownedFocus;

  List<T>? _sortedFor;
  List<KitColumnSort>? _sortedBy;
  List<T> _sorted = <T>[];

  T? _editRow;
  String? _editColumn;
  final TextEditingController _editText = TextEditingController();
  // A new node per edit, so the old editor losing focus as it goes away
  // cannot end the next edit.
  FocusNode? _editFocus;

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownedFocus ??= FocusNode(debugLabel: 'KitTableView'));

  bool get _editing => _editColumn != null;

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    _ownedFocus?.dispose();
    _editText.dispose();
    _editFocus?.dispose();
    super.dispose();
  }

  KitTableViewColumn<T>? _column(String id) {
    for (final KitTableViewColumn<T> c in widget.columns) {
      if (c.id == id) {
        return c;
      }
    }
    return null;
  }

  double _minWidth(KitMetrics metrics, KitTableViewColumn<T> c) =>
      c.minWidth ?? metrics.columnMinWidth;

  double _width(KitMetrics metrics, KitTableViewColumn<T> c) =>
      (_widths[c.id] ?? c.width).clamp(_minWidth(metrics, c), c.maxWidth);

  bool _disabled(T row) => widget.isDisabled?.call(row) ?? false;

  // ---------------------------------------------------------------- sort

  List<T> _sortedRows() {
    if (identical(_sortedFor, widget.rows) && listEquals(_sortedBy, _sort)) {
      return _sorted;
    }
    final List<(Comparable<Object?> Function(T), bool)> keys =
        <(Comparable<Object?> Function(T), bool)>[
          if (widget.sortMode != KitSortMode.none)
            for (final KitColumnSort s in _sort)
              if (_column(s.columnId)?.sortBy case final by?) (by, s.ascending),
        ];
    final List<T> rows = widget.rows;
    if (keys.isEmpty) {
      _sorted = rows;
    } else {
      // Sort indices, breaking ties by position, so the sort is stable.
      final List<int> order = List<int>.generate(rows.length, (int i) => i);
      order.sort((int a, int b) {
        for (final (Comparable<Object?> Function(T), bool) k in keys) {
          final int c = k.$1(rows[a]).compareTo(k.$1(rows[b]));
          if (c != 0) {
            return k.$2 ? c : -c;
          }
        }
        return a - b;
      });
      _sorted = <T>[for (final int i in order) rows[i]];
    }
    _sortedFor = rows;
    _sortedBy = List<KitColumnSort>.of(_sort);
    return _sorted;
  }

  void _sortBy(KitTableViewColumn<T> column) {
    final bool add =
        widget.sortMode == KitSortMode.multi &&
        HardwareKeyboard.instance.isShiftPressed;
    final int at = _sort.indexWhere(
      (KitColumnSort s) => s.columnId == column.id,
    );
    setState(() {
      if (add) {
        if (at < 0) {
          _sort = <KitColumnSort>[..._sort, KitColumnSort(column.id)];
        } else {
          _sort = List<KitColumnSort>.of(_sort)
            ..[at] = KitColumnSort(column.id, ascending: !_sort[at].ascending);
        }
      } else {
        final bool ascending = at == 0 ? !_sort[0].ascending : true;
        _sort = <KitColumnSort>[KitColumnSort(column.id, ascending: ascending)];
      }
    });
    widget.onSortChanged?.call(List<KitColumnSort>.unmodifiable(_sort));
  }

  // -------------------------------------------------------------- resize

  void _resize(KitMetrics metrics, KitTableViewColumn<T> c, double delta) {
    setState(() {
      _widths[c.id] = (_width(metrics, c) + delta).clamp(
        _minWidth(metrics, c),
        c.maxWidth,
      );
    });
  }

  void _fit(KitMetrics metrics, KitTableViewColumn<T> c) {
    final KitThemeData theme = KitTheme.of(context);
    final TextDirection direction = Directionality.of(context);
    final TextScaler scaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    double measure(String text, KitFontWeight weight) {
      final TextPainter painter = TextPainter(
        text: TextSpan(
          text: text,
          style: theme.typography.style(
            metrics,
            KitTextSize.sm,
            weight: weight,
          ),
        ),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final double width = painter.width;
      painter.dispose();
      return width;
    }

    double widest =
        measure(c.label, KitFontWeight.medium) +
        (c.sortBy == null ? 0 : metrics.iconSize(KitControlSize.sm) + 24);
    final String Function(T)? text = c.text;
    if (text != null) {
      // Bounded, so a huge table does not stall the double-click.
      for (final T row in widget.rows.take(2000)) {
        widest = math.max(widest, measure(text(row), KitFontWeight.regular));
      }
    }
    final double width = (widest + 2 * metrics.tableCellPaddingX + 2).clamp(
      _minWidth(metrics, c),
      c.maxWidth,
    );
    setState(() => _widths[c.id] = width.ceilToDouble());
    widget.onColumnResized?.call(c.id, _widths[c.id]!);
  }

  // ---------------------------------------------------------------- edit

  void _startEdit(T row, String columnId) {
    final KitTableViewColumn<T>? c = _column(columnId);
    if (c == null ||
        !c.editable ||
        _disabled(row) ||
        widget.onCellEdited == null) {
      return;
    }
    final FocusNode? old = _editFocus;
    final FocusNode node = FocusNode(debugLabel: 'KitTableView editor');
    node.addListener(() {
      if (!node.hasFocus && identical(node, _editFocus) && _editing) {
        _commit(refocus: false);
      }
    });
    _editFocus = node;
    setState(() {
      _editRow = row;
      _editColumn = columnId;
      _editText.text = c.text!(row);
      _editText.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _editText.text.length,
      );
    });
    // Autofocus does nothing while the table holds focus, so move it to the
    // editor once it is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      old?.dispose();
      if (mounted && identical(node, _editFocus) && _editing) {
        node.requestFocus();
      }
    });
  }

  void _commit({bool refocus = true}) {
    if (!_editing) {
      return;
    }
    final T row = _editRow as T;
    final String column = _editColumn!;
    final String value = _editText.text;
    _endEdit(refocus: refocus);
    final KitTableViewColumn<T>? c = _column(column);
    if (c != null && c.text!(row) != value) {
      widget.onCellEdited?.call(row, column, value);
    }
  }

  void _endEdit({bool refocus = true}) {
    setState(() {
      _editRow = null;
      _editColumn = null;
    });
    if (refocus) {
      _focus.requestFocus();
    }
  }

  String? _nextEditable(String after) {
    final List<KitTableViewColumn<T>> editable = <KitTableViewColumn<T>>[
      for (final KitTableViewColumn<T> c in widget.columns)
        if (c.editable) c,
    ];
    final int at = editable.indexWhere(
      (KitTableViewColumn<T> c) => c.id == after,
    );
    return at >= 0 && at + 1 < editable.length ? editable[at + 1].id : null;
  }

  KeyEventResult _editorKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _endEdit();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.tab &&
        !HardwareKeyboard.instance.isShiftPressed) {
      final T row = _editRow as T;
      final String? next = _nextEditable(_editColumn!);
      _commit(refocus: next == null);
      if (next != null) {
        _startEdit(row, next);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  bool _onKey(KeyEvent event, T? lead, void Function(T) moveTo) {
    if (event.logicalKey == LogicalKeyboardKey.f2 && lead != null) {
      for (final KitTableViewColumn<T> c in widget.columns) {
        if (c.editable) {
          _startEdit(lead, c.id);
          return true;
        }
      }
    }
    return false;
  }

  // --------------------------------------------------------------- build

  Widget _header(KitMetrics metrics, List<double> widths) {
    final double handle = metrics.columnResizeHandleWidth;
    final List<Widget> handles = <Widget>[];
    double x = 0;
    for (int i = 0; i < widget.columns.length; i++) {
      x += widths[i];
      final KitTableViewColumn<T> c = widget.columns[i];
      if (c.resizable && i < widget.columns.length - 1) {
        final bool rtl = Directionality.of(context) == TextDirection.rtl;
        handles.add(
          PositionedDirectional(
            start: x - handle / 2,
            top: 0,
            bottom: 0,
            width: handle,
            child: MouseRegion(
              cursor: SystemMouseCursors.resizeColumn,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (DragUpdateDetails d) =>
                    _resize(metrics, c, rtl ? -d.delta.dx : d.delta.dx),
                onHorizontalDragEnd: (_) =>
                    widget.onColumnResized?.call(c.id, _width(metrics, c)),
                onDoubleTap: () => _fit(metrics, c),
              ),
            ),
          ),
        );
      }
    }
    return SizedBox(
      height: metrics.columnHeaderHeight,
      child: Stack(
        children: <Widget>[
          Row(
            children: <Widget>[
              for (int i = 0; i < widget.columns.length; i++)
                _headerCell(metrics, widget.columns[i], widths[i]),
            ],
          ),
          ...handles,
        ],
      ),
    );
  }

  Widget _headerCell(
    KitMetrics metrics,
    KitTableViewColumn<T> c,
    double width,
  ) {
    final int at = _sort.indexWhere((KitColumnSort s) => s.columnId == c.id);
    final bool sorted = at >= 0 && widget.sortMode != KitSortMode.none;
    final bool sortable =
        c.sortBy != null && widget.sortMode != KitSortMode.none;
    final bool ascending = sorted && _sort[at].ascending;
    return Semantics(
      header: true,
      hint: sorted
          ? (ascending ? 'Sorted ascending' : 'Sorted descending')
          : (sortable ? 'Sort' : null),
      child: SizedBox(
        width: width,
        child: KitPressable(
          onPressed: sortable ? () => _sortBy(c) : null,
          builder: (BuildContext context, Set<WidgetState> states) =>
              KitSurface(
                part: KitPart.tableColumnHeader,
                weight: KitFontWeight.medium,
                // A header that cannot sort is plain, not disabled.
                states: <WidgetState>{
                  ...states.difference(<WidgetState>{WidgetState.disabled}),
                  if (sorted) WidgetState.selected,
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: metrics.tableCellPaddingX,
                  ),
                  child: Row(
                    spacing: metrics.spaceXs,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          c.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: c.numeric
                              ? TextAlign.end
                              : TextAlign.start,
                        ),
                      ),
                      if (sorted)
                        KitIcon(
                          ascending ? KitGlyph.chevronUp : KitGlyph.chevronDown,
                          size: metrics.iconSize(KitControlSize.sm),
                        ),
                      if (sorted && _sort.length > 1)
                        KitText('${at + 1}', size: KitTextSize.xs),
                    ],
                  ),
                ),
              ),
        ),
      ),
    );
  }

  Widget _cell(
    BuildContext context,
    KitMetrics metrics,
    KitTableViewColumn<T> c,
    double width,
    T row,
  ) {
    if (_editing && _editColumn == c.id && _editRow == row) {
      return SizedBox(
        width: width,
        child: Focus(
          onKeyEvent: _editorKey,
          skipTraversal: true,
          child: KitInput(
            controller: _editText,
            focusNode: _editFocus,
            size: KitControlSize.sm,
            semanticLabel: c.label,
            onSubmitted: (_) => _commit(),
          ),
        ),
      );
    }
    Widget content = Padding(
      padding: EdgeInsets.symmetric(horizontal: metrics.tableCellPaddingX),
      child: Align(
        alignment: c.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child:
            c.cell?.call(context, row) ??
            Text(c.text!(row), maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
    if (c.editable && widget.onCellEdited != null && !_disabled(row)) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: () => _startEdit(row, c.id),
        child: content,
      );
    }
    return SizedBox(width: width, child: content);
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitThemeData theme = KitTheme.of(context);
    final List<T> rows = _sortedRows();
    final String Function(T)? firstText = widget.columns.isEmpty
        ? null
        : widget.columns.first.text;
    return KitSurface(
      part: KitPart.table,
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: theme.skin.shape(theme, KitPart.table),
          textDirection: Directionality.of(context),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double bar = widget.scrollbarArrows
                ? metrics.classicScrollbarThickness
                : metrics.scrollbarThickness;
            final double viewport = math.max(0, constraints.maxWidth - bar);
            final List<double> widths = <double>[
              for (final KitTableViewColumn<T> c in widget.columns)
                _width(metrics, c),
            ];
            final double total = widths.fold(0, (double a, double b) => a + b);
            if (widths.isNotEmpty && total < viewport) {
              widths[widths.length - 1] += viewport - total;
            }
            final double content = math.max(total, viewport);
            final bool overflows = total > viewport;
            final Widget body = KitRowList<T>(
              items: rows,
              selectionMode: widget.selectionMode,
              controller: widget.controller,
              onSelectionChanged: widget.onSelectionChanged,
              onActivate: widget.onActivate,
              isDisabled: widget.isDisabled,
              labelOf: widget.rowLabel ?? firstText,
              onKey: _onKey,
              scrollController: _vertical,
              showScrollbar: false,
              focusNode: _focus,
              autofocus: widget.autofocus,
              semanticLabel: widget.semanticLabel,
              emptyText: widget.emptyText,
              rowBuilder: (BuildContext context, T row, int index, _) => Row(
                children: <Widget>[
                  for (int i = 0; i < widget.columns.length; i++)
                    _cell(context, metrics, widget.columns[i], widths[i], row),
                ],
              ),
            );
            final Widget table = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(
                            context,
                          ).copyWith(scrollbars: false),
                          child: SingleChildScrollView(
                            controller: _horizontal,
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: content,
                              height:
                                  constraints.maxHeight - (overflows ? bar : 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  _header(metrics, widths),
                                  Expanded(child: body),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Column(
                        children: <Widget>[
                          SizedBox(
                            width: bar,
                            height: metrics.columnHeaderHeight,
                            child: const KitSurface(
                              part: KitPart.tableColumnHeader,
                            ),
                          ),
                          Expanded(
                            child: KitScrollbar(
                              controller: _vertical,
                              showArrows: widget.scrollbarArrows,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (overflows)
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: KitScrollbar(
                          controller: _horizontal,
                          axis: Axis.horizontal,
                          showArrows: widget.scrollbarArrows,
                        ),
                      ),
                      SizedBox.square(dimension: bar),
                    ],
                  ),
              ],
            );
            // Rebuild the scrollbars when the content's size changes.
            return NotificationListener<ScrollMetricsNotification>(
              onNotification: (_) {
                setState(() {});
                return false;
              },
              child: table,
            );
          },
        ),
      ),
    );
  }
}
