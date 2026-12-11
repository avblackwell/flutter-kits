import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/cyber_focus.dart';
import '../painting/chamfer_border.dart';
import '../theme/cyber_theme.dart';

/// A segmented HUD slider.
///
/// Supports drag, tap, arrow keys (Home and End jump to the ends) and the
/// screen reader increase and decrease actions. Disabled when [onChanged] is
/// null. Respects right-to-left layouts.
class CyberSlider extends StatefulWidget {
  /// Creates a slider.
  const CyberSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.valueLabel,
    this.tone = CyberTone.primary,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// Current value, between [min] and [max].
  final double value;

  /// Called while the value changes. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Called when a drag or key press finishes.
  final ValueChanged<double>? onChangeEnd;

  /// Lowest value.
  final double min;

  /// Highest value.
  final double max;

  /// Number of discrete steps. Null means continuous.
  final int? divisions;

  /// Semantic label, for example "Volume".
  final String? label;

  /// Formats the value for display and screen readers. Defaults to a
  /// percentage of the range.
  final String Function(double value)? valueLabel;

  /// Color role of the filled track.
  final CyberTone tone;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<CyberSlider> createState() => _CyberSliderState();
}

class _IncrementIntent extends Intent {
  const _IncrementIntent(this.steps);
  final int steps;
}

class _JumpIntent extends Intent {
  const _JumpIntent({required this.toMax});
  final bool toMax;
}

class _CyberSliderState extends State<CyberSlider> {
  bool _hovered = false;
  bool _focused = false;
  bool _dragging = false;

  bool get _enabled => widget.onChanged != null;

  double get _span => widget.max - widget.min;

  double get _step =>
      widget.divisions == null ? _span / 20 : _span / widget.divisions!;

  double _snap(double v) {
    final double clamped = v.clamp(widget.min, widget.max);
    if (widget.divisions == null) {
      return clamped;
    }
    final double steps = ((clamped - widget.min) / _step).roundToDouble();
    return (widget.min + steps * _step).clamp(widget.min, widget.max);
  }

  String _format(double v) =>
      widget.valueLabel?.call(v) ??
      '${((v - widget.min) / _span * 100).round()}%';

  void _emit(double v, {bool end = false}) {
    final double next = _snap(v);
    if (next != widget.value) {
      widget.onChanged?.call(next);
    }
    if (end) {
      widget.onChangeEnd?.call(next);
    }
  }

  void _fromLocal(
    Offset local,
    double width,
    TextDirection dir, {
    bool end = false,
  }) {
    double t = (local.dx / width).clamp(0, 1);
    if (dir == TextDirection.rtl) {
      t = 1 - t;
    }
    _emit(widget.min + t * _span, end: end);
  }

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    _IncrementIntent: CallbackAction<_IncrementIntent>(
      onInvoke: (_IncrementIntent i) {
        final bool rtl = Directionality.of(context) == TextDirection.rtl;
        _emit(widget.value + i.steps * _step * (rtl ? -1 : 1), end: true);
        return null;
      },
    ),
    _JumpIntent: CallbackAction<_JumpIntent>(
      onInvoke: (_JumpIntent i) {
        _emit(i.toMax ? widget.max : widget.min, end: true);
        return null;
      },
    ),
  };

  static const Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowRight): _IncrementIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowUp): _IncrementIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowLeft): _IncrementIntent(-1),
        SingleActivator(LogicalKeyboardKey.arrowDown): _IncrementIntent(-1),
        SingleActivator(LogicalKeyboardKey.home): _JumpIntent(toMax: false),
        SingleActivator(LogicalKeyboardKey.end): _JumpIntent(toMax: true),
      };

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final TextDirection dir = Directionality.of(context);
    final Color color = _enabled
        ? widget.tone.resolve(theme)
        : theme.onSurfaceMuted;
    final double t = (widget.value - widget.min) / _span;
    final bool hot = _hovered || _focused || _dragging;

    final double up = _snap(widget.value + _step);
    final double down = _snap(widget.value - _step);

    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      shortcuts: _shortcuts,
      actions: _actions,
      mouseCursor: _enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
      onShowFocusHighlight: (bool v) => setState(() => _focused = v),
      child: Semantics(
        slider: true,
        label: widget.label,
        value: _format(widget.value),
        increasedValue: _format(up),
        decreasedValue: _format(down),
        enabled: _enabled,
        onIncrease: _enabled ? () => _emit(up, end: true) : null,
        onDecrease: _enabled ? () => _emit(down, end: true) : null,
        excludeSemantics: true,
        child: CyberFocusBrackets(
          visible: _focused,
          color: theme.accent,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final double width = c.maxWidth.isFinite ? c.maxWidth : 240;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: _enabled
                    ? (TapUpDetails d) =>
                          _fromLocal(d.localPosition, width, dir, end: true)
                    : null,
                onHorizontalDragStart: _enabled
                    ? (DragStartDetails d) {
                        setState(() => _dragging = true);
                        _fromLocal(d.localPosition, width, dir);
                      }
                    : null,
                onHorizontalDragUpdate: _enabled
                    ? (DragUpdateDetails d) =>
                          _fromLocal(d.localPosition, width, dir)
                    : null,
                onHorizontalDragEnd: _enabled
                    ? (_) {
                        setState(() => _dragging = false);
                        widget.onChangeEnd?.call(widget.value);
                      }
                    : null,
                child: SizedBox(
                  width: width,
                  height: 48,
                  child: CustomPaint(
                    painter: _SliderPainter(
                      t: t,
                      color: color,
                      track: theme.gridLine,
                      muted: theme.onSurfaceMuted,
                      glow: hot ? theme.glowBlur : theme.glowBlur * 0.4,
                      glowOpacity: theme.glowOpacity,
                      divisions: widget.divisions,
                      rtl: dir == TextDirection.rtl,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SliderPainter extends CustomPainter {
  const _SliderPainter({
    required this.t,
    required this.color,
    required this.track,
    required this.muted,
    required this.glow,
    required this.glowOpacity,
    required this.divisions,
    required this.rtl,
  });

  final double t;
  final Color color;
  final Color track;
  final Color muted;
  final double glow;
  final double glowOpacity;
  final int? divisions;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    const double thumbW = 10;
    const double trackH = 6;
    final double usable = size.width - thumbW;
    final double cy = size.height / 2;
    final double pos = rtl ? 1 - t : t;
    final double thumbX = thumbW / 2 + usable * pos;

    // Base track.
    final Rect trackRect = Rect.fromLTWH(
      thumbW / 2,
      cy - trackH / 2,
      usable,
      trackH,
    );
    canvas.drawRect(trackRect, Paint()..color = muted.withValues(alpha: 0.18));

    // Segments of the filled portion.
    const double seg = 6;
    const double gap = 2;
    final Paint fill = Paint()..color = color;
    final double start = rtl ? thumbX : trackRect.left;
    final double end = rtl ? trackRect.right : thumbX;
    for (double x = start; x < end; x += seg + gap) {
      canvas.drawRect(
        Rect.fromLTRB(
          x,
          trackRect.top,
          (x + seg).clamp(x, end),
          trackRect.bottom,
        ),
        fill,
      );
    }

    // Division ticks.
    if (divisions != null && divisions! <= 40) {
      final Paint tick = Paint()
        ..color = muted.withValues(alpha: 0.6)
        ..strokeWidth = 1;
      for (int i = 0; i <= divisions!; i++) {
        final double x = thumbW / 2 + usable * i / divisions!;
        canvas.drawLine(Offset(x, cy + 8), Offset(x, cy + 12), tick);
      }
    }

    // Thumb.
    final Rect thumb = Rect.fromCenter(
      center: Offset(thumbX, cy),
      width: thumbW,
      height: 24,
    );
    final Path thumbPath = const ChamferBorder(
      cut: 4,
      corners: ChamferCorners.all,
    ).getOuterPath(thumb);
    if (glow > 0) {
      canvas.drawPath(
        thumbPath,
        Paint()
          ..color = color.withValues(alpha: glowOpacity)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, glow / 2),
      );
    }
    canvas.drawPath(thumbPath, fill);
  }

  @override
  bool shouldRepaint(_SliderPainter old) =>
      old.t != t ||
      old.color != color ||
      old.glow != glow ||
      old.divisions != divisions ||
      old.rtl != rtl ||
      old.track != track ||
      old.muted != muted ||
      old.glowOpacity != glowOpacity;
}
