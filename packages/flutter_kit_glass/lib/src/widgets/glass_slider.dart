import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glass_interaction.dart';
import '../foundation/glass_surface.dart';
import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// A horizontal glass slider for picking a value between [min] and [max].
///
/// Supports dragging, tapping the track, and the arrow, Home and End keys.
/// Screen readers can adjust it with their increase and decrease gestures.
class GlassSlider extends StatefulWidget {
  /// Creates a glass slider.
  const GlassSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatter,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// The current value.
  final double value;

  /// Called continuously while the value changes. Disabled when null.
  final ValueChanged<double>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// If set, the slider snaps to this many equal steps.
  final int? divisions;

  /// Called when the user starts changing the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the user stops changing the value.
  final ValueChanged<double>? onChangeEnd;

  /// What the slider controls, for assistive technology.
  final String? semanticLabel;

  /// Formats the value for assistive technology. Defaults to a percentage.
  final String Function(double value)? semanticFormatter;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether the slider focuses itself when first shown.
  final bool autofocus;

  @override
  State<GlassSlider> createState() => _GlassSliderState();
}

class _GlassSliderState extends State<GlassSlider> {
  static const double _thumb = 26;
  bool _focused = false;
  bool _hovered = false;
  bool _dragging = false;

  bool get _enabled => widget.onChanged != null;

  double get _fraction =>
      (widget.value - widget.min) / (widget.max - widget.min);

  double get _step => widget.divisions != null ? 1 / widget.divisions! : 0.05;

  double _snap(double fraction) {
    final double clamped = fraction.clamp(0.0, 1.0);
    final int? divisions = widget.divisions;
    if (divisions == null) {
      return clamped;
    }
    return (clamped * divisions).round() / divisions;
  }

  double _toValue(double fraction) =>
      widget.min + (widget.max - widget.min) * _snap(fraction);

  void _emit(double fraction) {
    final double next = _toValue(fraction);
    if (next != widget.value) {
      widget.onChanged!(next);
    }
  }

  double _fractionFor(Offset local, double width) {
    final double usable = width - _thumb;
    double f = (local.dx - _thumb / 2) / usable;
    if (Directionality.of(context) == TextDirection.rtl) {
      f = 1 - f;
    }
    return f;
  }

  void _nudge(double delta) {
    widget.onChangeStart?.call(widget.value);
    _emit(_fraction + delta);
    widget.onChangeEnd?.call(_toValue(_fraction + delta));
  }

  String _format(double fraction) {
    final double value = _toValue(fraction);
    return widget.semanticFormatter?.call(value) ??
        '${(_snap(fraction) * 100).round()}%';
  }

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double increaseSign = rtl ? -1 : 1;

    return Semantics(
      slider: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      value: _format(_fraction),
      increasedValue: _format(_fraction + _step),
      decreasedValue: _format(_fraction - _step),
      onIncrease: _enabled ? () => _nudge(_step) : null,
      onDecrease: _enabled ? () => _nudge(-_step) : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        shortcuts: <ShortcutActivator, Intent>{
          const SingleActivator(LogicalKeyboardKey.arrowRight): _AdjustIntent(
            _step * increaseSign,
          ),
          const SingleActivator(LogicalKeyboardKey.arrowUp): _AdjustIntent(
            _step,
          ),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): _AdjustIntent(
            -_step * increaseSign,
          ),
          const SingleActivator(LogicalKeyboardKey.arrowDown): _AdjustIntent(
            -_step,
          ),
          const SingleActivator(LogicalKeyboardKey.home): const _AdjustIntent(
            -1,
          ),
          const SingleActivator(LogicalKeyboardKey.end): const _AdjustIntent(1),
        },
        actions: <Type, Action<Intent>>{
          _AdjustIntent: CallbackAction<_AdjustIntent>(
            onInvoke: (_AdjustIntent intent) => _nudge(intent.delta),
          ),
        },
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 240;
            final Set<WidgetState> states = <WidgetState>{
              if (!_enabled) WidgetState.disabled,
              if (_focused) WidgetState.focused,
              if (_hovered) WidgetState.hovered,
              if (_dragging) WidgetState.dragged,
            };
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: _enabled
                  ? (TapUpDetails d) {
                      widget.onChangeStart?.call(widget.value);
                      final double f = _fractionFor(d.localPosition, width);
                      _emit(f);
                      widget.onChangeEnd?.call(_toValue(f));
                    }
                  : null,
              onHorizontalDragStart: _enabled
                  ? (DragStartDetails d) {
                      setState(() => _dragging = true);
                      widget.onChangeStart?.call(widget.value);
                      _emit(_fractionFor(d.localPosition, width));
                    }
                  : null,
              onHorizontalDragUpdate: _enabled
                  ? (DragUpdateDetails d) =>
                        _emit(_fractionFor(d.localPosition, width))
                  : null,
              onHorizontalDragEnd: _enabled
                  ? (DragEndDetails d) {
                      setState(() => _dragging = false);
                      widget.onChangeEnd?.call(widget.value);
                    }
                  : null,
              child: Opacity(
                opacity: glassOpacityFor(states),
                child: SizedBox(
                  width: width,
                  height: 44,
                  child: _SliderVisual(
                    fraction: _fraction,
                    states: states,
                    theme: theme,
                    thumb: _thumb,
                    divisions: widget.divisions,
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

class _AdjustIntent extends Intent {
  const _AdjustIntent(this.delta);

  final double delta;
}

class _SliderVisual extends StatelessWidget {
  const _SliderVisual({
    required this.fraction,
    required this.states,
    required this.theme,
    required this.thumb,
    required this.divisions,
  });

  final double fraction;
  final Set<WidgetState> states;
  final GlassThemeData theme;
  final double thumb;
  final int? divisions;

  @override
  Widget build(BuildContext context) {
    final bool active =
        states.contains(WidgetState.dragged) ||
        states.contains(WidgetState.hovered);
    return Stack(
      alignment: AlignmentDirectional.centerStart,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(horizontal: thumb / 2 - 4),
          child: SizedBox(
            height: 8,
            child: GlassSurface(
              borderRadius: BorderRadius.circular(4),
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: fraction.clamp(0.0, 1.0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: LinearGradient(
                      colors: <Color>[
                        theme.accentColor.withValues(alpha: 0.55),
                        theme.accentColor,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional(fraction * 2 - 1, 0),
          child: GlassFocusRing(
            visible: states.contains(WidgetState.focused),
            borderRadius: BorderRadius.circular(thumb / 2),
            child: AnimatedScale(
              scale: active ? 1.12 : 1,
              duration: GlassTheme.motionOf(context),
              child: SizedBox.square(
                dimension: thumb,
                child: GlassSurface(
                  borderRadius: BorderRadius.circular(thumb / 2),
                  elevation: GlassElevation.raised,
                  tint: const Color(0xF2FFFFFF),
                  child: Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: theme.accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A horizontal glass progress bar.
///
/// Pass a [value] between 0 and 1 for determinate progress, or leave it null
/// for an indeterminate shimmer. The shimmer holds still when the platform
/// asks to reduce motion.
class GlassProgressBar extends StatelessWidget {
  /// Creates a glass progress bar.
  const GlassProgressBar({
    super.key,
    this.value,
    this.height = 8,
    this.semanticLabel,
  });

  /// Progress from 0 to 1, or null for indeterminate.
  final double? value;

  /// The bar's thickness.
  final double height;

  /// What is in progress, for assistive technology.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final BorderRadius radius = BorderRadius.circular(height / 2);
    final Widget fill = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          colors: <Color>[
            theme.accentColor.withValues(alpha: 0.55),
            theme.accentColor,
          ],
        ),
      ),
    );
    return Semantics(
      label: semanticLabel,
      value: value == null ? null : '${(value!.clamp(0, 1) * 100).round()}%',
      child: SizedBox(
        height: height,
        child: GlassSurface(
          borderRadius: radius,
          child: value != null
              ? TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: value!.clamp(0.0, 1.0)),
                  duration: GlassTheme.motionOf(context),
                  builder: (BuildContext context, double v, Widget? child) =>
                      FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: v,
                        child: child,
                      ),
                  child: fill,
                )
              : _Indeterminate(
                  builder: (double t) => Align(
                    alignment: AlignmentDirectional(t * 2.8 - 1.4, 0),
                    child: FractionallySizedBox(widthFactor: 0.35, child: fill),
                  ),
                ),
        ),
      ),
    );
  }
}

/// A circular glass progress ring.
///
/// Pass a [value] between 0 and 1 for determinate progress, or leave it null
/// for a spinning arc.
class GlassProgressRing extends StatelessWidget {
  /// Creates a glass progress ring.
  const GlassProgressRing({
    super.key,
    this.value,
    this.size = 40,
    this.strokeWidth = 5,
    this.semanticLabel,
    this.child,
  });

  /// Progress from 0 to 1, or null for indeterminate.
  final double? value;

  /// The ring's diameter.
  final double size;

  /// The ring's thickness.
  final double strokeWidth;

  /// What is in progress, for assistive technology.
  final String? semanticLabel;

  /// An optional widget in the middle of the ring, such as a percentage.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    Widget ring(double start, double sweep) => CustomPaint(
      painter: _RingPainter(
        start: start,
        sweep: sweep,
        strokeWidth: strokeWidth,
        track: theme.surfaceColor,
        border: theme.borderColor,
        color: theme.accentColor,
      ),
      child: Center(child: child),
    );
    return Semantics(
      label: semanticLabel,
      value: value == null ? null : '${(value!.clamp(0, 1) * 100).round()}%',
      child: SizedBox.square(
        dimension: size,
        child: value != null
            ? TweenAnimationBuilder<double>(
                tween: Tween<double>(end: value!.clamp(0.0, 1.0)),
                duration: GlassTheme.motionOf(context),
                builder: (BuildContext context, double v, _) => ring(0, v),
              )
            : _Indeterminate(builder: (double t) => ring(t, 0.28)),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.start,
    required this.sweep,
    required this.strokeWidth,
    required this.track,
    required this.border,
    required this.color,
  });

  final double start;
  final double sweep;
  final double strokeWidth;
  final Color track;
  final Color border;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const double tau = 6.283185307179586;
    final Rect rect = (Offset.zero & size).deflate(strokeWidth / 2);
    canvas.drawArc(
      rect,
      0,
      tau,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = track,
    );
    canvas.drawArc(
      rect.inflate(strokeWidth / 2),
      0,
      tau,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = border,
    );
    if (sweep > 0) {
      canvas.drawArc(
        rect,
        -tau / 4 + start * tau,
        sweep * tau,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.start != start ||
      oldDelegate.sweep != sweep ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.track != track ||
      oldDelegate.border != border ||
      oldDelegate.color != color;
}

/// Drives an endlessly repeating 0→1 value for indeterminate indicators,
/// holding at 0.5 when the platform asks to reduce motion.
class _Indeterminate extends StatefulWidget {
  const _Indeterminate({required this.builder});

  final Widget Function(double t) builder;

  @override
  State<_Indeterminate> createState() => _IndeterminateState();
}

class _IndeterminateState extends State<_Indeterminate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller
        ..stop()
        ..value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) => widget.builder(_controller.value),
    );
  }
}
