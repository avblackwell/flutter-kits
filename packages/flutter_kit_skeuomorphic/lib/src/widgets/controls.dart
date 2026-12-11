import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/textures.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'pressable.dart';

/// Formats a value for screen readers.
typedef SkeuoValueFormatter = String Function(double value);

class _StepIntent extends Intent {
  const _StepIntent(this.steps);

  final int steps;
}

/// Shared value logic for [SkeuoSlider] and [SkeuoDial].
mixin _ValueControl<W extends StatefulWidget> on State<W> {
  double get min;
  double get max;
  double get value;
  int? get divisions;
  ValueChanged<double>? get onChanged;
  ValueChanged<double>? get onChangeStart;
  ValueChanged<double>? get onChangeEnd;
  SkeuoValueFormatter? get formatter;

  bool focused = false;
  bool hovered = false;
  bool dragging = false;

  bool get enabled => onChanged != null && max > min;

  double get fraction =>
      max > min ? ((value - min) / (max - min)).clamp(0.0, 1.0) : 0;

  double get stepFraction {
    final int? d = divisions;
    return d != null && d > 0 ? 1 / d : 0.05;
  }

  double snap(double f) {
    final int? d = divisions;
    final double c = f.clamp(0.0, 1.0);
    return d != null && d > 0 ? (c * d).round() / d : c;
  }

  double toValue(double f) => min + snap(f) * (max - min);

  void setFraction(double f) {
    final double v = toValue(f);
    if (v != value) {
      onChanged?.call(v);
    }
  }

  void step(int steps) {
    if (!enabled) {
      return;
    }
    final double v = toValue(fraction + steps * stepFraction);
    onChangeStart?.call(value);
    if (v != value) {
      onChanged?.call(v);
    }
    onChangeEnd?.call(v);
  }

  void startDrag() {
    setState(() => dragging = true);
    onChangeStart?.call(value);
  }

  void endDrag() {
    setState(() => dragging = false);
    onChangeEnd?.call(value);
  }

  String describe(double v) =>
      formatter?.call(v) ?? '${(((v - min) / (max - min)) * 100).round()}%';

  void handleScroll(PointerSignalEvent event) {
    if (event is PointerScrollEvent && enabled) {
      GestureBinding.instance.pointerSignalResolver.register(event, (
        PointerSignalEvent e,
      ) {
        final double dy = (e as PointerScrollEvent).scrollDelta.dy;
        if (dy != 0) {
          step(dy < 0 ? 1 : -1);
        }
      });
    }
  }

  Widget wrapInteractive({
    required String? semanticLabel,
    required FocusNode? focusNode,
    required bool autofocus,
    required Widget child,
  }) {
    final double up = toValue(fraction + stepFraction);
    final double down = toValue(fraction - stepFraction);
    return Semantics(
      container: true,
      slider: true,
      enabled: enabled,
      label: semanticLabel,
      value: describe(value),
      increasedValue: describe(up),
      decreasedValue: describe(down),
      onIncrease: enabled ? () => step(1) : null,
      onDecrease: enabled ? () => step(-1) : null,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: focusNode,
        autofocus: autofocus,
        mouseCursor: enabled
            ? (dragging ? SystemMouseCursors.grabbing : SystemMouseCursors.grab)
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (bool v) => setState(() => focused = v),
        onShowHoverHighlight: (bool v) => setState(() => hovered = v),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(-1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(-1),
          SingleActivator(LogicalKeyboardKey.pageUp): _StepIntent(5),
          SingleActivator(LogicalKeyboardKey.pageDown): _StepIntent(-5),
          SingleActivator(LogicalKeyboardKey.home): _StepIntent(-1000000),
          SingleActivator(LogicalKeyboardKey.end): _StepIntent(1000000),
        },
        actions: <Type, Action<Intent>>{
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (_StepIntent intent) {
              step(intent.steps);
              return null;
            },
          ),
        },
        child: Listener(onPointerSignal: handleScroll, child: child),
      ),
    );
  }
}

/// A mixing-desk style fader: a metal cap that slides along a recessed groove.
class SkeuoSlider extends StatefulWidget {
  /// Creates a slider.
  const SkeuoSlider({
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
  }) : assert(min <= max),
       assert(divisions == null || divisions > 0);

  /// Current value, between [min] and [max].
  final double value;

  /// Called while the value changes. When null the slider is disabled.
  final ValueChanged<double>? onChanged;

  /// Smallest value.
  final double min;

  /// Largest value.
  final double max;

  /// Number of discrete steps; null for continuous. Also draws tick marks.
  final int? divisions;

  /// Called when a drag or key step begins.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag or key step ends.
  final ValueChanged<double>? onChangeEnd;

  /// Read by screen readers, for example "Volume".
  final String? semanticLabel;

  /// Formats the value for screen readers; defaults to a percentage.
  final SkeuoValueFormatter? semanticFormatter;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  @override
  State<SkeuoSlider> createState() => _SkeuoSliderState();
}

class _SkeuoSliderState extends State<SkeuoSlider>
    with _ValueControl<SkeuoSlider> {
  static const double _capWidth = 22;
  static const double _height = 46;

  @override
  double get min => widget.min;
  @override
  double get max => widget.max;
  @override
  double get value => widget.value;
  @override
  int? get divisions => widget.divisions;
  @override
  ValueChanged<double>? get onChanged => widget.onChanged;
  @override
  ValueChanged<double>? get onChangeStart => widget.onChangeStart;
  @override
  ValueChanged<double>? get onChangeEnd => widget.onChangeEnd;
  @override
  SkeuoValueFormatter? get formatter => widget.semanticFormatter;

  double _fractionAt(double dx, double width) =>
      (dx - _capWidth / 2) / math.max(1, width - _capWidth);

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    return wrapInteractive(
      semanticLabel: widget.semanticLabel,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : 240;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: enabled
                ? (TapDownDetails d) {
                    onChangeStart?.call(value);
                    setFraction(_fractionAt(d.localPosition.dx, width));
                  }
                : null,
            onTapUp: enabled ? (_) => onChangeEnd?.call(value) : null,
            onHorizontalDragStart: enabled ? (_) => startDrag() : null,
            onHorizontalDragUpdate: enabled
                ? (DragUpdateDetails d) =>
                      setFraction(_fractionAt(d.localPosition.dx, width))
                : null,
            onHorizontalDragEnd: enabled ? (_) => endDrag() : null,
            child: SkeuoFocusRing(
              visible: focused,
              borderRadius: BorderRadius.circular(8),
              child: Opacity(
                opacity: enabled ? 1 : 0.55,
                child: CustomPaint(
                  size: Size(width, _height),
                  painter: _FaderPainter(
                    theme: theme,
                    fraction: fraction,
                    divisions: widget.divisions,
                    lifted: dragging || hovered,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FaderPainter extends CustomPainter {
  const _FaderPainter({
    required this.theme,
    required this.fraction,
    required this.divisions,
    required this.lifted,
  });

  final SkeuoThemeData theme;
  final double fraction;
  final int? divisions;
  final bool lifted;

  @override
  void paint(Canvas canvas, Size size) {
    const double cap = _SkeuoSliderState._capWidth;
    const double left = cap / 2;
    final double right = size.width - cap / 2;
    final double cy = size.height / 2 - 4;

    // Tick marks.
    final int ticks = divisions ?? 10;
    final Paint tick = Paint()
      ..color = theme.engraving.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (int i = 0; i <= ticks; i++) {
      final double x = left + (right - left) * i / ticks;
      final bool major = i == 0 || i == ticks || i * 2 == ticks;
      canvas.drawLine(
        Offset(x, size.height - (major ? 9 : 6)),
        Offset(x, size.height - 2),
        tick,
      );
    }

    // Groove.
    final RRect groove = RRect.fromLTRBR(
      left - 4,
      cy - 4,
      right + 4,
      cy + 4,
      const Radius.circular(4),
    );
    canvas.drawRRect(groove, Paint()..color = theme.shadow);
    paintInnerShadow(
      canvas,
      groove,
      color: theme.sheen.withValues(alpha: 0.18),
      blurRadius: 1,
      offset: const Offset(0, -1),
    );
    // Filled part of the groove glows faintly.
    final double x = left + (right - left) * fraction;
    canvas.drawRRect(
      RRect.fromLTRBR(
        left - 2,
        cy - 1.5,
        x,
        cy + 1.5,
        const Radius.circular(2),
      ),
      Paint()..color = theme.lampOn.withValues(alpha: 0.55),
    );

    // Fader cap.
    final Rect capRect = Rect.fromCenter(
      center: Offset(x, cy),
      width: cap,
      height: 32,
    );
    final RRect capRRect = RRect.fromRectAndRadius(
      capRect,
      const Radius.circular(3),
    );
    canvas.drawRRect(
      capRRect.shift(Offset(0, lifted ? 4 : 2.5)),
      Paint()
        ..color = theme.shadow.withValues(alpha: 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, lifted ? 4 : 2),
    );
    canvas
      ..save()
      ..translate(capRect.left, capRect.top);
    BrushedMetalPainter(
      theme: theme,
      borderRadius: BorderRadius.circular(3),
    ).paint(canvas, capRect.size);
    canvas.restore();
    // Ridges and center line.
    final Paint ridge = Paint()..strokeWidth = 1;
    for (int i = -2; i <= 2; i++) {
      if (i == 0) {
        continue;
      }
      final double y = cy + i * 5;
      canvas
        ..drawLine(
          Offset(capRect.left + 3, y),
          Offset(capRect.right - 3, y),
          ridge..color = theme.shadow.withValues(alpha: 0.35),
        )
        ..drawLine(
          Offset(capRect.left + 3, y + 1),
          Offset(capRect.right - 3, y + 1),
          ridge..color = theme.sheen.withValues(alpha: 0.5),
        );
    }
    canvas.drawLine(
      Offset(capRect.left + 2, cy),
      Offset(capRect.right - 2, cy),
      Paint()
        ..color = theme.ink
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_FaderPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.fraction != fraction ||
      oldDelegate.divisions != divisions ||
      oldDelegate.lifted != lifted;
}

/// A knurled rotary knob with a 270° sweep, like an amplifier's volume knob.
///
/// Turn it by dragging around its center, with the mouse wheel, or with the
/// arrow keys.
class SkeuoDial extends StatefulWidget {
  /// Creates a dial.
  const SkeuoDial({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.size = 96,
    this.label,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatter,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min <= max),
       assert(divisions == null || divisions > 0);

  /// Current value, between [min] and [max].
  final double value;

  /// Called while the value changes. When null the dial is disabled.
  final ValueChanged<double>? onChanged;

  /// Smallest value.
  final double min;

  /// Largest value.
  final double max;

  /// Number of detents; null for a smooth dial. Also sets the tick count.
  final int? divisions;

  /// Overall size including the tick ring.
  final double size;

  /// Optional caption under the dial; also used as the semantic label if
  /// [semanticLabel] is null.
  final String? label;

  /// Called when a drag or key step begins.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag or key step ends.
  final ValueChanged<double>? onChangeEnd;

  /// Read by screen readers.
  final String? semanticLabel;

  /// Formats the value for screen readers; defaults to a percentage.
  final SkeuoValueFormatter? semanticFormatter;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  @override
  State<SkeuoDial> createState() => _SkeuoDialState();
}

class _SkeuoDialState extends State<SkeuoDial> with _ValueControl<SkeuoDial> {
  static const double _start = math.pi * 0.75; // 7:30 o'clock.
  static const double _sweep = math.pi * 1.5;

  @override
  double get min => widget.min;
  @override
  double get max => widget.max;
  @override
  double get value => widget.value;
  @override
  int? get divisions => widget.divisions;
  @override
  ValueChanged<double>? get onChanged => widget.onChanged;
  @override
  ValueChanged<double>? get onChangeStart => widget.onChangeStart;
  @override
  ValueChanged<double>? get onChangeEnd => widget.onChangeEnd;
  @override
  SkeuoValueFormatter? get formatter => widget.semanticFormatter;

  void _dragTo(Offset local) {
    final Offset center = Offset(widget.size / 2, widget.size / 2);
    final Offset d = local - center;
    if (d.distance < 4) {
      return;
    }
    double a = math.atan2(d.dy, d.dx) - _start;
    while (a < 0) {
      a += math.pi * 2;
    }
    double f = a / _sweep;
    if (f > 1) {
      // In the dead zone at the bottom: snap to whichever end is closer.
      f = f < 1 + (2 * math.pi - _sweep) / _sweep / 2 ? 1 : 0;
    }
    setFraction(f);
  }

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final Widget dial = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onPanStart: enabled
          ? (DragStartDetails d) {
              startDrag();
              _dragTo(d.localPosition);
            }
          : null,
      onPanUpdate: enabled
          ? (DragUpdateDetails d) => _dragTo(d.localPosition)
          : null,
      onPanEnd: enabled ? (_) => endDrag() : null,
      child: SkeuoFocusRing(
        visible: focused,
        shape: BoxShape.circle,
        gap: -2,
        child: Opacity(
          opacity: enabled ? 1 : 0.55,
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: _DialPainter(
              theme: theme,
              fraction: fraction,
              ticks: widget.divisions ?? 10,
              start: _start,
              sweep: _sweep,
            ),
          ),
        ),
      ),
    );
    return wrapInteractive(
      semanticLabel: widget.semanticLabel ?? widget.label,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      child: widget.label == null
          ? dial
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                dial,
                const SizedBox(height: 4),
                ExcludeSemantics(
                  child: Text(
                    widget.label!.toUpperCase(),
                    style: theme.labelStyle.copyWith(
                      color: theme.engraving,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.theme,
    required this.fraction,
    required this.ticks,
    required this.start,
    required this.sweep,
  });

  final SkeuoThemeData theme;
  final double fraction;
  final int ticks;
  final double start;
  final double sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;

    // Tick ring printed on the panel.
    final Paint tick = Paint()
      ..strokeCap = StrokeCap.round
      ..color = theme.engraving;
    for (int i = 0; i <= ticks; i++) {
      final double a = start + sweep * i / ticks;
      final bool lit = i / ticks <= fraction + 1e-9;
      tick
        ..strokeWidth = lit ? 2.2 : 1.4
        ..color = lit
            ? theme.engraving
            : theme.engraving.withValues(alpha: 0.4);
      canvas.drawLine(
        c + Offset.fromDirection(a, r * 0.86),
        c + Offset.fromDirection(a, r * 0.98),
        tick,
      );
    }

    final double kr = r * 0.74;
    // Drop shadow.
    canvas
      ..drawCircle(
        c.translate(0, kr * 0.12),
        kr,
        Paint()
          ..color = theme.shadow.withValues(alpha: 0.6)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, kr * 0.12),
      )
      // Knurled skirt.
      ..drawCircle(c, kr, Paint()..color = theme.metalDark);
    final Paint knurl = Paint()..strokeWidth = 1.2;
    const int ridges = 48;
    final double turn = start + sweep * fraction;
    for (int i = 0; i < ridges; i++) {
      final double a = turn + i * 2 * math.pi / ridges;
      final double light = (math.cos(a + math.pi / 4) + 1) / 2;
      knurl.color = Color.lerp(theme.shadow, theme.metalLight, light * 0.8)!;
      canvas.drawLine(
        c + Offset.fromDirection(a, kr * 0.82),
        c + Offset.fromDirection(a, kr),
        knurl,
      );
    }
    // Cap with a spun-metal sheen.
    final double cr = kr * 0.8;
    final Rect capRect = Rect.fromCircle(center: c, radius: cr);
    canvas
      ..drawCircle(
        c,
        cr,
        Paint()
          ..shader = SweepGradient(
            colors: <Color>[
              theme.metalLight,
              theme.metalDark,
              theme.metalLight,
              theme.metalDark,
              theme.metalLight,
            ],
          ).createShader(capRect),
      )
      ..drawCircle(
        c,
        cr,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.4),
            colors: <Color>[
              theme.sheen.withValues(alpha: 0.5),
              theme.sheen.withValues(alpha: 0),
            ],
          ).createShader(capRect),
      )
      ..drawCircle(
        c,
        cr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = theme.shadow.withValues(alpha: 0.4),
      );
    // Pointer.
    canvas.drawLine(
      c + Offset.fromDirection(turn, cr * 0.35),
      c + Offset.fromDirection(turn, cr * 0.9),
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(2.5, r * 0.06)
        ..color = theme.liquid,
    );
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.fraction != fraction ||
      oldDelegate.ticks != ticks;
}
