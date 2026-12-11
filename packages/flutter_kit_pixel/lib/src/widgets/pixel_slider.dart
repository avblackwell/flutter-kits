import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/pixel_decoration.dart';
import '../foundation/pixel_interaction.dart';
import '../theme/pixel_theme.dart';

class _StepIntent extends Intent {
  const _StepIntent(this.direction);

  final int direction;
}

/// A horizontal slider with a segmented, block-filled track.
///
/// Supports dragging, tapping the track, and arrow keys when focused.
/// Disabled when [onChanged] is null.
class PixelSlider extends StatefulWidget {
  /// Creates a slider.
  const PixelSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.semanticLabel,
    this.semanticFormatter,
    this.color,
    this.focusNode,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// The current value, between [min] and [max].
  final double value;

  /// Called with new values while the user changes the slider.
  final ValueChanged<double>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// Number of discrete steps. Continuous when null.
  final int? divisions;

  /// What the slider controls, for screen readers.
  final String? semanticLabel;

  /// Formats the value for screen readers. Defaults to a whole percentage.
  final String Function(double value)? semanticFormatter;

  /// Fill color of the active part. Defaults to [PixelThemeData.primary].
  final Color? color;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  State<PixelSlider> createState() => _PixelSliderState();
}

class _PixelSliderState extends State<PixelSlider> {
  bool _focused = false;
  bool _hovered = false;

  bool get _enabled => widget.onChanged != null;

  double get _range => widget.max - widget.min;

  double get _step =>
      widget.divisions != null ? _range / widget.divisions! : _range / 20;

  double _snap(double v) {
    final double clamped = v.clamp(widget.min, widget.max).toDouble();
    if (widget.divisions == null) {
      return clamped;
    }
    final double steps = ((clamped - widget.min) / _step).roundToDouble();
    return widget.min + steps * _step;
  }

  void _emit(double v) {
    final double next = _snap(v);
    if (next != widget.value) {
      widget.onChanged?.call(next);
    }
  }

  void _seek(Offset local, double width, double thumb) {
    final double usable = width - thumb;
    if (usable <= 0) {
      return;
    }
    final double t = ((local.dx - thumb / 2) / usable).clamp(0.0, 1.0);
    _emit(widget.min + t * _range);
  }

  String _format(double v) =>
      widget.semanticFormatter?.call(v) ??
      '${((v - widget.min) / _range * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final double p = theme.pixelSize;
    final double thumbW = p * 6;
    final double height = p * 12;
    final double t = (widget.value - widget.min) / _range;
    final double up = _snap(widget.value + _step);
    final double down = _snap(widget.value - _step);

    return Semantics(
      slider: true,
      label: widget.semanticLabel,
      enabled: _enabled,
      value: _format(widget.value),
      increasedValue: _format(up),
      decreasedValue: _format(down),
      onIncrease: _enabled ? () => _emit(up) : null,
      onDecrease: _enabled ? () => _emit(down) : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(-1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(-1),
        },
        actions: <Type, Action<Intent>>{
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (_StepIntent intent) =>
                _emit(widget.value + intent.direction * _step),
          ),
        },
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.hasBoundedWidth
                ? constraints.maxWidth
                : p * 80;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapDown: _enabled
                  ? (TapDownDetails d) => _seek(d.localPosition, width, thumbW)
                  : null,
              onHorizontalDragUpdate: _enabled
                  ? (DragUpdateDetails d) =>
                        _seek(d.localPosition, width, thumbW)
                  : null,
              child: PixelFocusOutline(
                visible: _focused,
                child: SizedBox(
                  width: width,
                  height: height,
                  child: CustomPaint(
                    painter: _SliderTrackPainter(
                      theme: theme,
                      fraction: t,
                      thumbWidth: thumbW,
                      fill: _enabled
                          ? (widget.color ?? theme.primary)
                          : theme.textMuted,
                    ),
                    child: Align(
                      alignment: Alignment(t * 2 - 1, 0),
                      child: Container(
                        width: thumbW,
                        height: height - p,
                        decoration: PixelDecoration.fromTheme(
                          theme,
                          color: !_enabled
                              ? theme.disabled
                              : _hovered
                              ? Color.lerp(
                                  theme.surface,
                                  const Color(0xFFFFFFFF),
                                  0.15,
                                )
                              : theme.surface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SliderTrackPainter extends CustomPainter {
  _SliderTrackPainter({
    required this.theme,
    required this.fraction,
    required this.thumbWidth,
    required this.fill,
  });

  final PixelThemeData theme;
  final double fraction;
  final double thumbWidth;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final double p = theme.pixelSize;
    final Rect track = Rect.fromLTWH(
      0,
      (size.height - p * 6) / 2,
      size.width,
      p * 6,
    );
    PixelDecoration.fromTheme(theme, bevel: PixelBevel.sunken)
        .createBoxPainter()
        .paint(canvas, track.topLeft, ImageConfiguration(size: track.size));

    final Paint paint = Paint()
      ..color = fill
      ..isAntiAlias = false;
    final Rect inner = track.deflate(p * 2);
    final double filledTo =
        thumbWidth / 2 + fraction * (size.width - thumbWidth);
    // Blocks of two art pixels with a one pixel gap.
    for (double x = inner.left; x + p * 2 <= inner.right; x += p * 3) {
      if (x + p * 2 > filledTo) {
        break;
      }
      canvas.drawRect(Rect.fromLTWH(x, inner.top, p * 2, inner.height), paint);
    }
  }

  @override
  bool shouldRepaint(_SliderTrackPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.fill != fill ||
      oldDelegate.theme != theme ||
      oldDelegate.thumbWidth != thumbWidth;
}
