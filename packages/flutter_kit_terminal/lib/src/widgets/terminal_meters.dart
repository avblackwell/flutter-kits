import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/terminal_painters.dart';
import '../theme/terminal_theme.dart';

/// Formats a slider value for display.
typedef TerminalValueFormatter = String Function(double value);

/// A text-mode slider: `Volume [██████······] 50`.
///
/// Keyboard: Left/Down and Right/Up step by one division, Page Up/Down step by
/// a tenth of the range, Home/End jump to the ends. Pointer: tap or drag on the
/// bar.
class TerminalSlider extends StatefulWidget {
  /// Creates a slider.
  const TerminalSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.cells = 20,
    this.formatter,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0),
       assert(cells > 1);

  /// Current value.
  final double value;

  /// Called with a new value. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Optional label shown before the bar.
  final String? label;

  /// Minimum value.
  final double min;

  /// Maximum value.
  final double max;

  /// Number of discrete steps. If null, the slider steps by one cell.
  final int? divisions;

  /// Number of character cells the bar spans.
  final int cells;

  /// Formats the value shown after the bar. Defaults to a percentage of the
  /// range.
  final TerminalValueFormatter? formatter;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<TerminalSlider> createState() => _TerminalSliderState();
}

class _StepIntent extends Intent {
  const _StepIntent(this.steps);
  final double steps;
}

class _JumpIntent extends Intent {
  const _JumpIntent({required this.toMax});
  final bool toMax;
}

class _TerminalSliderState extends State<TerminalSlider> {
  bool _focused = false;
  bool _hovered = false;

  static const Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(-1),
        SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(-1),
        SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(1),
        SingleActivator(LogicalKeyboardKey.pageDown): _StepIntent(-10),
        SingleActivator(LogicalKeyboardKey.pageUp): _StepIntent(10),
        SingleActivator(LogicalKeyboardKey.home): _JumpIntent(toMax: false),
        SingleActivator(LogicalKeyboardKey.end): _JumpIntent(toMax: true),
      };

  bool get _enabled => widget.onChanged != null;
  double get _range => widget.max - widget.min;
  double get _step => _range / (widget.divisions ?? widget.cells);

  double _snap(double v) {
    final double clamped = v.clamp(widget.min, widget.max);
    if (widget.divisions == null) return clamped;
    final double steps = ((clamped - widget.min) / _step).roundToDouble();
    return (widget.min + steps * _step).clamp(widget.min, widget.max);
  }

  void _set(double v) {
    final double next = _snap(v);
    if (_enabled && next != widget.value) widget.onChanged!(next);
  }

  void _stepBy(double steps) {
    // Page steps move a tenth of the range rather than ten divisions.
    final double delta = steps.abs() >= 10
        ? _range / 10 * steps.sign
        : _step * steps;
    _set(widget.value + delta);
  }

  void _setFromLocal(Offset local, double width) {
    if (width <= 0) return;
    final double t = (local.dx / width).clamp(0.0, 1.0);
    _set(widget.min + t * _range);
  }

  String _format(double v) =>
      widget.formatter?.call(v) ??
      '${((v - widget.min) / _range * 100).round().toString().padLeft(3)}%';

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final double fraction = (widget.value - widget.min) / _range;
    final double filled = fraction * widget.cells;
    final bool active = _enabled && (_focused || _hovered);
    final Color color = _enabled ? theme.foreground : theme.dim;
    final double barWidth = widget.cells * theme.cellWidth;
    final int thumb = math.max(0, filled.ceil() - 1);

    final Widget bar = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _enabled
          ? (TapDownDetails d) => _setFromLocal(d.localPosition, barWidth)
          : null,
      onHorizontalDragUpdate: _enabled
          ? (DragUpdateDetails d) => _setFromLocal(d.localPosition, barWidth)
          : null,
      child: SizedBox(
        width: barWidth,
        height: theme.lineHeight,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: theme.lineHeight * 0.2),
          child: CustomPaint(
            painter: TerminalCellBarPainter(
              cells: widget.cells,
              filled: filled,
              color: color,
              emptyColor: theme.dim,
              highlightCell: active ? thumb : null,
              highlightColor: theme.accent,
              glowRadius: theme.glowRadius,
              glowOpacity: theme.glowOpacity,
            ),
          ),
        ),
      ),
    );

    final TextStyle style = theme.styleFor(color);
    final TextStyle bracketStyle = active
        ? theme.styleFor(theme.accent)
        : style;

    return Semantics(
      slider: true,
      enabled: _enabled,
      label: widget.label,
      value: _format(widget.value).trim(),
      increasedValue: _format(_snap(widget.value + _step)).trim(),
      decreasedValue: _format(_snap(widget.value - _step)).trim(),
      onIncrease: _enabled ? () => _stepBy(1) : null,
      onDecrease: _enabled ? () => _stepBy(-1) : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        shortcuts: _shortcuts,
        mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        onFocusChange: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (_StepIntent i) => _stepBy(i.steps),
          ),
          _JumpIntent: CallbackAction<_JumpIntent>(
            onInvoke: (_JumpIntent i) =>
                _set(i.toMax ? widget.max : widget.min),
          ),
        },
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (widget.label != null)
                Text(
                  '${active ? '>' : ' '}${widget.label} ',
                  style: bracketStyle,
                ),
              Text('[', style: bracketStyle),
              bar,
              Text(']', style: bracketStyle),
              Text(' ${_format(widget.value)}', style: style),
            ],
          ),
        ),
      ),
    );
  }
}

/// A text-mode progress bar: `[████████······]  57%`.
///
/// When [value] is null the bar is indeterminate and a short block sweeps back
/// and forth (a static pattern when the platform requests reduced motion).
class TerminalProgressBar extends StatefulWidget {
  /// Creates a progress bar.
  const TerminalProgressBar({
    super.key,
    required this.value,
    this.label,
    this.cells = 24,
    this.showPercentage = true,
  }) : assert(value == null || (value >= 0 && value <= 1)),
       assert(cells > 3);

  /// Progress from 0 to 1, or null for indeterminate.
  final double? value;

  /// Optional label shown before the bar and read by screen readers.
  final String? label;

  /// Number of character cells the bar spans.
  final int cells;

  /// Whether to show the percentage after the bar.
  final bool showPercentage;

  @override
  State<TerminalProgressBar> createState() => _TerminalProgressBarState();
}

class _TerminalProgressBarState extends State<TerminalProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(TerminalProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bool run = widget.value == null && !reduce;
    if (run && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!run && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final double? value = widget.value;
    final String percent = value == null
        ? ' ...'
        : '${(value * 100).round().toString().padLeft(3)}%';
    final TextStyle style = theme.baseTextStyle;

    Widget bar(double filled, {double offset = 0}) => SizedBox(
      width: widget.cells * theme.cellWidth,
      height: theme.lineHeight,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: theme.lineHeight * 0.2),
        child: CustomPaint(
          painter: _OffsetCellBarPainter(
            offset: offset,
            base: TerminalCellBarPainter(
              cells: widget.cells,
              filled: filled,
              color: theme.foreground,
              emptyColor: theme.dim,
              glowRadius: theme.glowRadius,
              glowOpacity: theme.glowOpacity,
            ),
          ),
        ),
      ),
    );

    final Widget meter = value != null
        ? bar(value * widget.cells)
        : AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? _) {
              const int block = 4;
              final double start =
                  Curves.easeInOut.transform(_controller.value) *
                  (widget.cells - block);
              return bar(block.toDouble(), offset: start);
            },
          );

    return Semantics(
      label: widget.label ?? 'Progress',
      value: value == null ? null : '${(value * 100).round()}%',
      liveRegion: value == null,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (widget.label != null) Text('${widget.label} ', style: style),
            Text('[', style: style),
            meter,
            Text(']', style: style),
            if (widget.showPercentage) Text(' $percent', style: style),
          ],
        ),
      ),
    );
  }
}

/// Draws a [TerminalCellBarPainter] whose filled run starts at [offset] cells.
class _OffsetCellBarPainter extends CustomPainter {
  const _OffsetCellBarPainter({required this.base, required this.offset});

  final TerminalCellBarPainter base;
  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    if (offset == 0) {
      base.paint(canvas, size);
      return;
    }
    // Empty track first, then the moving block shifted by [offset] cells.
    TerminalCellBarPainter(
      cells: base.cells,
      filled: 0,
      color: base.color,
      emptyColor: base.emptyColor,
    ).paint(canvas, size);
    final double cellW = size.width / base.cells;
    canvas
      ..save()
      ..translate(offset * cellW, 0);
    final Paint solid = Paint()..color = base.color;
    final double gap = math.max(1, cellW * 0.12);
    for (int i = 0; i < base.filled.ceil(); i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * cellW + gap / 2, 0, cellW - gap, size.height),
        solid,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OffsetCellBarPainter oldDelegate) =>
      oldDelegate.offset != offset || base.shouldRepaint(oldDelegate.base);
}

/// An ASCII activity spinner that cycles `| / - \`.
///
/// Shows a static `*` when the platform requests reduced motion.
class TerminalSpinner extends StatefulWidget {
  /// Creates a spinner.
  const TerminalSpinner({
    super.key,
    this.label,
    this.semanticLabel = 'Loading',
  });

  /// Optional text shown after the spinner.
  final String? label;

  /// Label announced by screen readers.
  final String semanticLabel;

  @override
  State<TerminalSpinner> createState() => _TerminalSpinnerState();
}

class _TerminalSpinnerState extends State<TerminalSpinner> {
  static const List<String> _frames = <String>['|', '/', '-', r'\'];
  Timer? _timer;
  int _frame = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(
        const Duration(milliseconds: 120),
        (_) => setState(() => _frame = (_frame + 1) % _frames.length),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final String glyph = _timer == null ? '*' : _frames[_frame];
    return Semantics(
      label: widget.semanticLabel,
      child: ExcludeSemantics(
        child: Text(
          widget.label == null ? glyph : '$glyph ${widget.label}',
          style: theme.baseTextStyle,
        ),
      ),
    );
  }
}
