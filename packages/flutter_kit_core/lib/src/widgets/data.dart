import 'package:flutter/widgets.dart';

import '../foundation/glyphs.dart';
import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';
import 'button.dart';
import 'input.dart';
import 'navigation.dart';
import 'popover.dart';
import 'selection.dart';

// ------------------------------------------------------------------- table

/// A column of a [KitTable].
@immutable
class KitTableColumn {
  /// Creates a column. Give it a fixed [width], or a [flex] share of the
  /// remaining width.
  const KitTableColumn({
    required this.label,
    this.flex = 1,
    this.width,
    this.numeric = false,
    this.header,
  });

  /// The header text.
  final String label;

  /// Share of the width left over after fixed-width columns.
  final int flex;

  /// A fixed width, or null to use [flex].
  final double? width;

  /// Whether the column holds numbers, which align to the end.
  final bool numeric;

  /// A custom header widget, replacing [label].
  final Widget? header;
}

/// A body row of a [KitTable].
@immutable
class KitTableRow {
  /// Creates a row of [cells], one per column.
  const KitTableRow({
    required this.cells,
    this.selected = false,
    this.onPressed,
  });

  /// The cells, one per column. Strings are easiest as [KitText].
  final List<Widget> cells;

  /// Whether the row is selected.
  final bool selected;

  /// Called when the row is pressed. Null makes the row inert.
  final VoidCallback? onPressed;
}

/// A table with a header row and fixed-height body rows.
class KitTable extends StatelessWidget {
  /// Creates a table.
  const KitTable({
    super.key,
    required this.columns,
    required this.rows,
    this.emptyText = 'No results.',
  });

  /// The columns.
  final List<KitTableColumn> columns;

  /// The body rows.
  final List<KitTableRow> rows;

  /// Text shown when there are no rows.
  final String emptyText;

  Widget _cells(KitMetrics metrics, List<Widget> cells) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < columns.length; i++)
          _cell(
            metrics,
            columns[i],
            i < cells.length ? cells[i] : const SizedBox(),
          ),
      ],
    );
  }

  Widget _cell(KitMetrics metrics, KitTableColumn column, Widget child) {
    final Widget content = Padding(
      padding: EdgeInsets.symmetric(horizontal: metrics.tableCellPaddingX),
      child: Align(
        alignment: column.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    );
    return column.width != null
        ? SizedBox(width: column.width, child: content)
        : Expanded(flex: column.flex, child: content);
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return KitSurface(
      part: KitPart.table,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          KitSurface(
            part: KitPart.tableHeader,
            weight: KitFontWeight.medium,
            child: SizedBox(
              height: metrics.tableHeaderHeight,
              child: _cells(metrics, <Widget>[
                for (final KitTableColumn c in columns)
                  c.header ??
                      Semantics(
                        header: true,
                        child: Text(
                          c.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
              ]),
            ),
          ),
          if (rows.isEmpty)
            SizedBox(
              height: metrics.tableRowHeight * 2,
              child: Center(child: KitText(emptyText, muted: true)),
            ),
          for (final KitTableRow row in rows)
            Semantics(
              selected: row.selected,
              button: row.onPressed != null,
              child: KitPressable(
                onPressed: row.onPressed,
                canRequestFocus: row.onPressed != null,
                selected: row.selected,
                builder: (BuildContext context, Set<WidgetState> states) =>
                    KitSurface(
                      part: KitPart.tableRow,
                      // An inert row is not disabled, just not clickable.
                      states: states.difference(<WidgetState>{
                        WidgetState.disabled,
                      }),
                      child: SizedBox(
                        height: metrics.tableRowHeight,
                        child: _cells(metrics, row.cells),
                      ),
                    ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A column of a [KitDataTable] over rows of type [T].
@immutable
class KitDataColumn<T> {
  /// Creates a data column.
  const KitDataColumn({
    required this.label,
    required this.cell,
    this.sortBy,
    this.flex = 1,
    this.width,
    this.numeric = false,
  });

  /// The header text.
  final String label;

  /// Builds the cell for a row.
  final Widget Function(T row) cell;

  /// Makes the column sortable by this key.
  final Comparable<Object?> Function(T row)? sortBy;

  /// Share of the remaining width.
  final int flex;

  /// A fixed width, or null to use [flex].
  final double? width;

  /// Whether the column holds numbers, which align to the end.
  final bool numeric;
}

/// A [KitTable] over a list of [T] with sorting, filtering, row selection
/// and pages.
class KitDataTable<T> extends StatefulWidget {
  /// Creates a data table.
  const KitDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.filter,
    this.filterPlaceholder = 'Filter…',
    this.selectable = false,
    this.onSelectionChanged,
    this.pageSize = 10,
    this.emptyText = 'No results.',
  });

  /// The columns.
  final List<KitDataColumn<T>> columns;

  /// All rows, before filtering, sorting and paging.
  final List<T> rows;

  /// Shows a filter field; returns whether a row matches the query.
  final bool Function(T row, String query)? filter;

  /// Hint in the filter field.
  final String filterPlaceholder;

  /// Whether rows have selection checkboxes.
  final bool selectable;

  /// Called with the selected rows after each change.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Rows per page.
  final int pageSize;

  /// Text shown when no rows match.
  final String emptyText;

  @override
  State<KitDataTable<T>> createState() => _KitDataTableState<T>();
}

class _KitDataTableState<T> extends State<KitDataTable<T>> {
  final TextEditingController _query = TextEditingController();
  final Set<T> _selected = <T>{};
  int? _sortColumn;
  bool _ascending = true;
  int _page = 1;
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    _query.addListener(() {
      if (_query.text != _lastQuery) {
        _lastQuery = _query.text;
        setState(() => _page = 1);
      }
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<T> get _filtered {
    final List<T> rows = widget.filter == null || _query.text.isEmpty
        ? List<T>.of(widget.rows)
        : widget.rows.where((T r) => widget.filter!(r, _query.text)).toList();
    final int? sort = _sortColumn;
    if (sort != null) {
      final Comparable<Object?> Function(T) key = widget.columns[sort].sortBy!;
      rows.sort((T a, T b) {
        final int c = key(a).compareTo(key(b));
        return _ascending ? c : -c;
      });
    }
    return rows;
  }

  void _setSelected(Set<T> next) {
    setState(() {
      _selected
        ..clear()
        ..addAll(next);
    });
    widget.onSelectionChanged?.call(Set<T>.unmodifiable(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final List<T> rows = _filtered;
    final int pageCount = (rows.length / widget.pageSize).ceil().clamp(
      1,
      1 << 30,
    );
    final int page = _page.clamp(1, pageCount);
    final List<T> visible = rows
        .skip((page - 1) * widget.pageSize)
        .take(widget.pageSize)
        .toList();
    final bool allSelected =
        visible.isNotEmpty && visible.every(_selected.contains);
    final bool someSelected = visible.any(_selected.contains);
    final double checkWidth =
        metrics.minTapTarget + 2 * metrics.tableCellPaddingX;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spaceMd,
      children: <Widget>[
        if (widget.filter != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 280,
              child: KitInput(
                controller: _query,
                placeholder: widget.filterPlaceholder,
                semanticLabel: widget.filterPlaceholder,
                leading: const KitIcon(KitGlyph.search),
              ),
            ),
          ),
        KitTable(
          emptyText: widget.emptyText,
          columns: <KitTableColumn>[
            if (widget.selectable)
              KitTableColumn(
                label: 'Select',
                width: checkWidth,
                header: KitCheckbox(
                  value: allSelected ? true : (someSelected ? null : false),
                  tristate: true,
                  semanticLabel: 'Select all on this page',
                  onChanged: (_) => _setSelected(
                    allSelected
                        ? _selected.difference(visible.toSet())
                        : <T>{..._selected, ...visible},
                  ),
                ),
              ),
            for (int i = 0; i < widget.columns.length; i++)
              KitTableColumn(
                label: widget.columns[i].label,
                flex: widget.columns[i].flex,
                width: widget.columns[i].width,
                numeric: widget.columns[i].numeric,
                header: widget.columns[i].sortBy == null
                    ? null
                    : _SortHeader(
                        label: widget.columns[i].label,
                        active: _sortColumn == i,
                        ascending: _ascending,
                        onPressed: () => setState(() {
                          _page = 1;
                          if (_sortColumn == i) {
                            _ascending = !_ascending;
                          } else {
                            _sortColumn = i;
                            _ascending = true;
                          }
                        }),
                      ),
              ),
          ],
          rows: <KitTableRow>[
            for (final T row in visible)
              KitTableRow(
                selected: _selected.contains(row),
                cells: <Widget>[
                  if (widget.selectable)
                    KitCheckbox(
                      value: _selected.contains(row),
                      semanticLabel: 'Select row',
                      onChanged: (bool? v) => _setSelected(
                        v ?? false
                            ? <T>{..._selected, row}
                            : (Set<T>.of(_selected)..remove(row)),
                      ),
                    ),
                  for (final KitDataColumn<T> c in widget.columns) c.cell(row),
                ],
              ),
          ],
        ),
        Row(
          spacing: metrics.spaceMd,
          children: <Widget>[
            Expanded(
              child: KitText(
                widget.selectable
                    ? '${_selected.length} of ${widget.rows.length} selected'
                    : '${rows.length} rows',
                muted: true,
              ),
            ),
            if (pageCount > 1)
              KitPagination(
                page: page,
                pageCount: pageCount,
                semanticLabel: 'Table pages',
                onChanged: (int p) => setState(() => _page = p),
              ),
          ],
        ),
      ],
    );
  }
}

class _SortHeader extends StatelessWidget {
  const _SortHeader({
    required this.label,
    required this.active,
    required this.ascending,
    required this.onPressed,
  });

  final String label;
  final bool active;
  final bool ascending;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      hint: active
          ? (ascending ? 'Sorted ascending' : 'Sorted descending')
          : 'Sort',
      child: KitButton(
        onPressed: onPressed,
        label: label,
        size: KitControlSize.sm,
        variant: KitButtonVariant.ghost,
        trailing: KitIcon(
          active
              ? (ascending ? KitGlyph.chevronUp : KitGlyph.chevronDown)
              : KitGlyph.sort,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- calendar

/// An inclusive range of days.
@immutable
class KitDateRange {
  /// Creates a range from [start] to [end].
  const KitDateRange({required this.start, this.end});

  /// The first day.
  final DateTime start;

  /// The last day, or null while only the start has been picked.
  final DateTime? end;

  @override
  bool operator ==(Object other) =>
      other is KitDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

bool _sameDay(DateTime? a, DateTime? b) =>
    a != null &&
    b != null &&
    a.year == b.year &&
    a.month == b.month &&
    a.day == b.day;

/// English month names, used unless a calendar is given its own.
const List<String> kitMonthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// A month grid for picking a day, or a range of days.
///
/// The grid always shows six weeks, so it is the same height for every
/// month: 7 × [KitMetrics.calendarDaySize] wide.
class KitCalendar extends StatefulWidget {
  /// Creates a calendar for picking one day.
  const KitCalendar({
    super.key,
    required this.selected,
    required this.onSelected,
    this.initialMonth,
    this.firstDate,
    this.lastDate,
    this.firstDayOfWeek = DateTime.sunday,
    this.today,
    this.monthNames = kitMonthNames,
    this.weekdayLabels = const <String>[
      'Su',
      'Mo',
      'Tu',
      'We',
      'Th',
      'Fr',
      'Sa',
    ],
  }) : range = null,
       onRangeChanged = null;

  /// Creates a calendar for picking a range of days.
  const KitCalendar.range({
    super.key,
    required this.range,
    required this.onRangeChanged,
    this.initialMonth,
    this.firstDate,
    this.lastDate,
    this.firstDayOfWeek = DateTime.sunday,
    this.today,
    this.monthNames = kitMonthNames,
    this.weekdayLabels = const <String>[
      'Su',
      'Mo',
      'Tu',
      'We',
      'Th',
      'Fr',
      'Sa',
    ],
  }) : selected = null,
       onSelected = null;

  /// The chosen day, in single mode.
  final DateTime? selected;

  /// Called with the chosen day, in single mode.
  final ValueChanged<DateTime>? onSelected;

  /// The chosen range, in range mode.
  final KitDateRange? range;

  /// Called as the range is picked: first with only a start, then with both
  /// ends.
  final ValueChanged<KitDateRange>? onRangeChanged;

  /// The month shown first. Defaults to the selection, or today.
  final DateTime? initialMonth;

  /// The earliest day that can be picked.
  final DateTime? firstDate;

  /// The latest day that can be picked.
  final DateTime? lastDate;

  /// The first day of the week, using [DateTime.monday] ... [DateTime.sunday].
  final int firstDayOfWeek;

  /// Today's date, highlighted in the grid. Defaults to the clock.
  final DateTime? today;

  /// The twelve month names.
  final List<String> monthNames;

  /// Seven weekday labels, starting with Sunday.
  final List<String> weekdayLabels;

  @override
  State<KitCalendar> createState() => _KitCalendarState();
}

class _KitCalendarState extends State<KitCalendar> {
  late DateTime _month = () {
    final DateTime base =
        widget.initialMonth ??
        widget.selected ??
        widget.range?.start ??
        widget.today ??
        DateTime.now();
    return DateTime(base.year, base.month);
  }();

  bool _allowed(DateTime d) =>
      (widget.firstDate == null || !d.isBefore(_day(widget.firstDate!))) &&
      (widget.lastDate == null || !d.isAfter(_day(widget.lastDate!)));

  void _pick(DateTime d) {
    if (widget.onSelected != null) {
      widget.onSelected!(d);
      return;
    }
    final KitDateRange? r = widget.range;
    if (r == null || r.end != null) {
      widget.onRangeChanged!(KitDateRange(start: d));
    } else if (d.isBefore(r.start)) {
      widget.onRangeChanged!(KitDateRange(start: d, end: r.start));
    } else {
      widget.onRangeChanged!(KitDateRange(start: r.start, end: d));
    }
  }

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double cell = metrics.calendarDaySize;
    final DateTime today = _day(widget.today ?? DateTime.now());
    final int lead = (_month.weekday - widget.firstDayOfWeek) % 7;
    final DateTime gridStart = DateTime(_month.year, _month.month, 1 - lead);
    final KitDateRange? range = widget.range;
    final DateTime? rangeEnd = range?.end;

    Widget dayCell(DateTime d) {
      final bool inMonth = d.month == _month.month;
      final bool enabled = inMonth && _allowed(d);
      final bool isStart = _sameDay(d, range?.start);
      final bool isEnd = _sameDay(d, rangeEnd);
      final bool selected = _sameDay(d, widget.selected) || isStart || isEnd;
      final bool between =
          range != null &&
          rangeEnd != null &&
          !d.isBefore(range.start) &&
          !d.isAfter(rangeEnd);
      final bool isToday = _sameDay(d, today);
      return SizedBox.square(
        dimension: cell,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (between && inMonth)
              const KitSurface(part: KitPart.calendarRange),
            Semantics(
              button: true,
              selected: selected,
              label:
                  '${widget.monthNames[d.month - 1]} ${d.day}, ${d.year}'
                  '${isToday ? ', today' : ''}',
              excludeSemantics: true,
              child: KitPressable(
                onPressed: enabled ? () => _pick(d) : null,
                selected: selected,
                canRequestFocus: enabled,
                builder: (BuildContext context, Set<WidgetState> states) =>
                    KitSurface(
                      part: isToday
                          ? KitPart.calendarToday
                          : KitPart.calendarDay,
                      states: states,
                      child: Center(child: Text('${d.day}')),
                    ),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: cell * 7,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.spaceSm,
        children: <Widget>[
          Row(
            children: <Widget>[
              KitIconButton(
                onPressed: () => _shift(-1),
                icon: KitIcon(
                  rtl ? KitGlyph.chevronRight : KitGlyph.chevronLeft,
                ),
                semanticLabel: 'Previous month',
                size: KitControlSize.sm,
                variant: KitButtonVariant.outline,
              ),
              Expanded(
                child: Center(
                  child: Semantics(
                    liveRegion: true,
                    child: KitText(
                      '${widget.monthNames[_month.month - 1]} ${_month.year}',
                      weight: KitFontWeight.medium,
                    ),
                  ),
                ),
              ),
              KitIconButton(
                onPressed: () => _shift(1),
                icon: KitIcon(
                  rtl ? KitGlyph.chevronLeft : KitGlyph.chevronRight,
                ),
                semanticLabel: 'Next month',
                size: KitControlSize.sm,
                variant: KitButtonVariant.outline,
              ),
            ],
          ),
          FocusTraversalGroup(
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    for (int i = 0; i < 7; i++)
                      SizedBox(
                        width: cell,
                        height: cell,
                        child: Center(
                          child: KitText(
                            widget.weekdayLabels[(widget.firstDayOfWeek + i) %
                                7],
                            size: KitTextSize.xs,
                            muted: true,
                          ),
                        ),
                      ),
                  ],
                ),
                for (int week = 0; week < 6; week++)
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < 7; i++)
                        dayCell(
                          DateTime(
                            gridStart.year,
                            gridStart.month,
                            gridStart.day + week * 7 + i,
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Formats a date like "Mar 5, 2026".
String kitFormatDate(DateTime d) =>
    '${kitMonthNames[d.month - 1].substring(0, 3)} ${d.day}, ${d.year}';

/// A select-style field that opens a [KitCalendar] to pick a day.
class KitDatePicker extends StatefulWidget {
  /// Creates a date picker.
  const KitDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Pick a date',
    this.firstDate,
    this.lastDate,
    this.format = kitFormatDate,
    this.semanticLabel,
  });

  /// The chosen day, or null.
  final DateTime? value;

  /// Called with the chosen day. Null disables the picker.
  final ValueChanged<DateTime>? onChanged;

  /// Text shown when no day is chosen.
  final String placeholder;

  /// The earliest day that can be picked.
  final DateTime? firstDate;

  /// The latest day that can be picked.
  final DateTime? lastDate;

  /// Turns the chosen day into text.
  final String Function(DateTime) format;

  /// What the picker sets, for screen readers.
  final String? semanticLabel;

  @override
  State<KitDatePicker> createState() => _KitDatePickerState();
}

class _KitDatePickerState extends State<KitDatePicker> {
  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitThemeData theme = KitTheme.of(context);
    return KitPopoverAnchor(
      contentBuilder: (BuildContext context, MenuController controller) =>
          KitCalendar(
            selected: widget.value,
            firstDate: widget.firstDate,
            lastDate: widget.lastDate,
            onSelected: (DateTime d) {
              controller.close();
              widget.onChanged?.call(d);
            },
          ),
      builder: (BuildContext context, MenuController controller) => Semantics(
        button: true,
        label: widget.semanticLabel,
        value: widget.value == null ? null : widget.format(widget.value!),
        expanded: controller.isOpen,
        child: KitPressable(
          onPressed: widget.onChanged == null
              ? null
              : () =>
                    controller.isOpen ? controller.close() : controller.open(),
          builder: (BuildContext context, Set<WidgetState> states) =>
              KitSurface(
                part: KitPart.input,
                states: states,
                child: SizedBox(
                  height: metrics.controlHeight(KitControlSize.md),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: metrics.spaceMd),
                    child: Row(
                      spacing: metrics.spaceSm,
                      children: <Widget>[
                        KitIcon(
                          KitGlyph.calendar,
                          size: metrics.iconSize(KitControlSize.md),
                          color: theme.colors.mutedForeground,
                        ),
                        Expanded(
                          child: KitText(
                            widget.value == null
                                ? widget.placeholder
                                : widget.format(widget.value!),
                            muted: widget.value == null,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- carousel

/// Slides that page horizontally, with previous and next buttons and a
/// page indicator underneath.
class KitCarousel extends StatefulWidget {
  /// Creates a carousel.
  const KitCarousel({
    super.key,
    required this.items,
    required this.height,
    this.initialPage = 0,
    this.onPageChanged,
  });

  /// The slides.
  final List<Widget> items;

  /// The height of the slide area.
  final double height;

  /// The slide shown first.
  final int initialPage;

  /// Called when the current slide changes.
  final ValueChanged<int>? onPageChanged;

  @override
  State<KitCarousel> createState() => _KitCarouselState();
}

class _KitCarouselState extends State<KitCarousel> {
  late final PageController _pages = PageController(
    initialPage: widget.initialPage,
  );
  late int _page = widget.initialPage;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) {
    final KitMotion motion = KitTheme.of(context).motion.resolve(context);
    if (motion.slow == Duration.zero) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(page, duration: motion.slow, curve: motion.curve);
    }
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double dot = metrics.carouselIndicatorSize;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spaceSm,
      children: <Widget>[
        SizedBox(
          height: widget.height,
          child: PageView(
            controller: _pages,
            onPageChanged: (int p) {
              setState(() => _page = p);
              widget.onPageChanged?.call(p);
            },
            children: widget.items,
          ),
        ),
        Row(
          children: <Widget>[
            KitIconButton(
              onPressed: _page > 0 ? () => _go(_page - 1) : null,
              icon: KitIcon(rtl ? KitGlyph.chevronRight : KitGlyph.chevronLeft),
              semanticLabel: 'Previous slide',
              size: KitControlSize.sm,
              variant: KitButtonVariant.outline,
            ),
            Expanded(
              child: Semantics(
                label: 'Slide ${_page + 1} of ${widget.items.length}',
                excludeSemantics: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: dot,
                  children: <Widget>[
                    for (int i = 0; i < widget.items.length; i++)
                      GestureDetector(
                        onTap: () => _go(i),
                        child: SizedBox.square(
                          dimension: dot,
                          child: KitSurface(
                            part: KitPart.carouselIndicator,
                            states: <WidgetState>{
                              if (i == _page) WidgetState.selected,
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            KitIconButton(
              onPressed: _page < widget.items.length - 1
                  ? () => _go(_page + 1)
                  : null,
              icon: KitIcon(rtl ? KitGlyph.chevronLeft : KitGlyph.chevronRight),
              semanticLabel: 'Next slide',
              size: KitControlSize.sm,
              variant: KitButtonVariant.outline,
            ),
          ],
        ),
      ],
    );
  }
}
