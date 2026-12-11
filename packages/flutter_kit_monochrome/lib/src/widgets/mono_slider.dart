import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/mono_painting.dart';
import '../painting/mono_pattern.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_common.dart';

/// A horizontal slider: a thin framed track with a pointer-shaped thumb and
/// optional tick marks for [divisions].
///
/// Supports dragging, tapping the track, and arrow / Home / End keys.
class MonoSlider extends StatefulWidget {
  /// Creates a slider.
  const MonoSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.semanticFormatter,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// Current value, between [min] and [max].
  final double value;

  /// Called while the user changes the value. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Lowest value.
  final double min;

  /// Highest value.
  final double max;

  /// Number of discrete steps. Null for a continuous slider.
  final int? divisions;

  /// Formats the value for screen readers. Defaults to a percentage.
  final String Function(double value)? semanticFormatter;

  /// Label read by screen readers.
  final String? semanticLabel;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<MonoSlider> createState() => _MonoSliderState();
}

class _IncrementIntent extends Intent {
  const _IncrementIntent(this.steps);
  final int steps;
}

class _MonoSliderState extends State<MonoSlider> {
  static const double _thumbWidth = 11;
  bool _focused = false;

  bool get _enabled => widget.onChanged != null;

  double get _t => (widget.value - widget.min) / (widget.max - widget.min);

  double _valueFor(double t) {
    double v = widget.min + t.clamp(0.0, 1.0) * (widget.max - widget.min);
    if (widget.divisions != null) {
      final double step = (widget.max - widget.min) / widget.divisions!;
      v = widget.min + ((v - widget.min) / step).round() * step;
    }
    return v.clamp(widget.min, widget.max);
  }

  double get _step => widget.divisions != null ? 1 / widget.divisions! : 0.05;

  void _nudge(int steps) {
    final double next = _valueFor(_t + steps * _step);
    if (next != widget.value) {
      widget.onChanged?.call(next);
    }
  }

  void _seek(Offset local, double width) {
    final double usable = width - _thumbWidth;
    widget.onChanged?.call(_valueFor((local.dx - _thumbWidth / 2) / usable));
  }

  String _format(double v) =>
      widget.semanticFormatter?.call(v) ??
      '${((v - widget.min) / (widget.max - widget.min) * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final double up = _valueFor(_t + _step);
    final double down = _valueFor(_t - _step);
    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      value: _format(widget.value),
      increasedValue: _format(up),
      decreasedValue: _format(down),
      onIncrease: _enabled ? () => _nudge(1) : null,
      onDecrease: _enabled ? () => _nudge(-1) : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowRight): _IncrementIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowUp): _IncrementIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _IncrementIntent(-1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _IncrementIntent(-1),
          SingleActivator(LogicalKeyboardKey.home): _IncrementIntent(-1 << 20),
          SingleActivator(LogicalKeyboardKey.end): _IncrementIntent(1 << 20),
        },
        actions: <Type, Action<Intent>>{
          _IncrementIntent: CallbackAction<_IncrementIntent>(
            onInvoke: (_IncrementIntent i) => _nudge(i.steps),
          ),
        },
        child: ExcludeSemantics(
          child: MonoFocusRing(
            focused: _focused,
            child: MonoDisabledMask(
              enabled: _enabled,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  final double width = c.hasBoundedWidth ? c.maxWidth : 160;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: _enabled
                        ? (TapDownDetails d) => _seek(d.localPosition, width)
                        : null,
                    onHorizontalDragUpdate: _enabled
                        ? (DragUpdateDetails d) => _seek(d.localPosition, width)
                        : null,
                    child: CustomPaint(
                      size: Size(width, 20),
                      painter: _SliderPainter(
                        theme: theme,
                        t: _t,
                        divisions: widget.divisions,
                        thumbWidth: _thumbWidth,
                      ),
                    ),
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

class _SliderPainter extends CustomPainter {
  const _SliderPainter({
    required this.theme,
    required this.t,
    required this.divisions,
    required this.thumbWidth,
  });

  final MonoThemeData theme;
  final double t;
  final int? divisions;
  final double thumbWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final double px = theme.pixel;
    final double half = thumbWidth / 2;
    final double trackTop = 5 * px;
    final Rect track = Rect.fromLTRB(
      half - 2,
      trackTop,
      size.width - half + 2,
      trackTop + 4 * px,
    );
    final double cx =
        ((half + t * (size.width - thumbWidth)) / px).roundToDouble() * px;

    // Track, with the filled portion dithered.
    MonoPainting.fill(canvas, track, theme.paper);
    MonoPainting.fillPattern(
      canvas,
      Rect.fromLTRB(track.left, track.top, cx, track.bottom),
      MonoPattern.gray50,
      ink: theme.ink,
      paper: theme.paper,
      pixel: px,
    );
    MonoPainting.frame(canvas, track, theme.ink, theme.stroke);

    // Tick marks below the track.
    if (divisions != null && divisions! <= 50) {
      for (int i = 0; i <= divisions!; i++) {
        final double x =
            ((half + i / divisions! * (size.width - thumbWidth)) / px)
                .floorToDouble() *
            px;
        MonoPainting.fill(
          canvas,
          Rect.fromLTWH(x, size.height - 3 * px, px, 3 * px),
          theme.ink,
        );
      }
    }

    // Thumb: a box with a pointed bottom, drawn as a polygon without AA.
    final double top = 1 * px;
    final double body = 9 * px;
    final Path thumb = Path()
      ..moveTo(cx - half, top)
      ..lineTo(cx + half, top)
      ..lineTo(cx + half, top + body)
      ..lineTo(cx, top + body + half)
      ..lineTo(cx - half, top + body)
      ..close();
    final Paint fill = Paint()
      ..color = theme.paper
      ..isAntiAlias = false;
    final Paint stroke = Paint()
      ..color = theme.ink
      ..isAntiAlias = false
      ..style = PaintingStyle.stroke
      ..strokeWidth = theme.stroke;
    canvas
      ..drawPath(thumb, fill)
      ..drawPath(thumb, stroke);
    MonoPainting.fill(
      canvas,
      Rect.fromLTWH(cx - px / 2, top + 2 * px, px, body - 3 * px),
      theme.ink,
    );
  }

  @override
  bool shouldRepaint(_SliderPainter old) =>
      old.theme != theme ||
      old.t != t ||
      old.divisions != divisions ||
      old.thumbWidth != thumbWidth;
}
