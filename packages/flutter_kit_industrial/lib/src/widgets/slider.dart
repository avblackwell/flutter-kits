import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// A linear fader with a ribbed cap, an engraved scale and a value readout.
///
/// Supports drag, tap-to-jump, arrow keys (Page Up/Down for large steps,
/// Home/End for limits) and screen-reader increase / decrease.
class IndustrialSlider extends StatefulWidget {
  /// Creates a slider.
  const IndustrialSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 100,
    this.divisions,
    this.label,
    this.unit,
    this.fractionDigits = 0,
    this.majorTicks = 5,
    this.focusNode,
  }) : assert(min < max),
       assert(value >= min && value <= max);

  /// Current value.
  final double value;

  /// Called continuously while the value changes. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Called when the user finishes a drag or key step.
  final ValueChanged<double>? onChangeEnd;

  /// Lower bound.
  final double min;

  /// Upper bound.
  final double max;

  /// Number of discrete steps, or null for continuous.
  final int? divisions;

  /// Caption and accessible label.
  final String? label;

  /// Engineering unit shown after the value, for example "%".
  final String? unit;

  /// Decimals in the readout.
  final int fractionDigits;

  /// Number of labelled scale intervals.
  final int majorTicks;

  /// Optional focus node.
  final FocusNode? focusNode;

  @override
  State<IndustrialSlider> createState() => _IndustrialSliderState();
}

class _IndustrialSliderState extends State<IndustrialSlider> {
  static const double _capWidth = 18;
  bool _focused = false;
  bool _hovered = false;

  bool get _enabled => widget.onChanged != null;
  double get _range => widget.max - widget.min;
  double get _step =>
      widget.divisions != null ? _range / widget.divisions! : _range / 100;

  double _snap(double v) {
    final double clamped = v.clamp(widget.min, widget.max);
    final int? d = widget.divisions;
    if (d == null) return clamped;
    final double s = _range / d;
    return widget.min + ((clamped - widget.min) / s).round() * s;
  }

  void _set(double v, {bool end = false}) {
    final double next = _snap(v);
    if (next != widget.value) widget.onChanged?.call(next);
    if (end) widget.onChangeEnd?.call(next);
  }

  void _fromDx(double dx, double width, {bool end = false}) {
    final double usable = width - _capWidth;
    final double f = ((dx - _capWidth / 2) / usable).clamp(0.0, 1.0);
    _set(widget.min + f * _range, end: end);
  }

  String _fmt(double v) =>
      '${v.toStringAsFixed(widget.fractionDigits)}${widget.unit == null ? '' : ' ${widget.unit}'}';

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final double f = (widget.value - widget.min) / _range;
    final double inc = (widget.value + _step).clamp(widget.min, widget.max);
    final double dec = (widget.value - _step).clamp(widget.min, widget.max);
    return Semantics(
      slider: true,
      label: widget.label,
      value: _fmt(widget.value),
      increasedValue: _fmt(_snap(inc)),
      decreasedValue: _fmt(_snap(dec)),
      onIncrease: _enabled ? () => _set(inc, end: true) : null,
      onDecrease: _enabled ? () => _set(dec, end: true) : null,
      enabled: _enabled,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        mouseCursor: _enabled
            ? SystemMouseCursors.resizeLeftRight
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowRight): _Nudge(1),
          SingleActivator(LogicalKeyboardKey.arrowUp): _Nudge(1),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _Nudge(-1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _Nudge(-1),
          SingleActivator(LogicalKeyboardKey.pageUp): _Nudge(10),
          SingleActivator(LogicalKeyboardKey.pageDown): _Nudge(-10),
          SingleActivator(LogicalKeyboardKey.home): _Nudge.toMin,
          SingleActivator(LogicalKeyboardKey.end): _Nudge.toMax,
        },
        actions: <Type, Action<Intent>>{
          _Nudge: CallbackAction<_Nudge>(
            onInvoke: (_Nudge n) {
              final double target = switch (n.steps) {
                _Nudge.minSentinel => widget.min,
                _Nudge.maxSentinel => widget.max,
                final int s => widget.value + s * _step,
              };
              _set(target, end: true);
              return null;
            },
          ),
        },
        child: ExcludeSemantics(
          child: Opacity(
            opacity: _enabled ? 1 : 0.45,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (widget.label != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            widget.label!.toUpperCase(),
                            style: t.labelStyle,
                          ),
                        ),
                        Text(
                          _fmt(widget.value),
                          style: t.valueStyle.copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    final double w = c.maxWidth;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: _enabled
                          ? (TapDownDetails d) => _fromDx(d.localPosition.dx, w)
                          : null,
                      onTapUp: _enabled
                          ? (TapUpDetails d) =>
                                _fromDx(d.localPosition.dx, w, end: true)
                          : null,
                      onHorizontalDragUpdate: _enabled
                          ? (DragUpdateDetails d) =>
                                _fromDx(d.localPosition.dx, w)
                          : null,
                      onHorizontalDragEnd: _enabled
                          ? (_) => widget.onChangeEnd?.call(widget.value)
                          : null,
                      child: FocusRing(
                        focused: _focused,
                        child: SizedBox(
                          height: 58,
                          child: CustomPaint(
                            painter: _FaderPainter(
                              t,
                              fraction: f,
                              capWidth: _capWidth,
                              majorTicks: widget.majorTicks,
                              min: widget.min,
                              max: widget.max,
                              hovered: _hovered,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Nudge extends Intent {
  const _Nudge(this.steps);
  static const int minSentinel = -1 << 30;
  static const int maxSentinel = 1 << 30;
  static const _Nudge toMin = _Nudge(minSentinel);
  static const _Nudge toMax = _Nudge(maxSentinel);
  final int steps;
}

class _FaderPainter extends CustomPainter {
  _FaderPainter(
    this.t, {
    required this.fraction,
    required this.capWidth,
    required this.majorTicks,
    required this.min,
    required this.max,
    required this.hovered,
  });

  final IndustrialThemeData t;
  final double fraction;
  final double capWidth;
  final int majorTicks;
  final double min;
  final double max;
  final bool hovered;

  @override
  void paint(Canvas canvas, Size size) {
    final double left = capWidth / 2;
    final double right = size.width - capWidth / 2;
    const double trackY = 16;
    // Slot.
    final RRect slot = RRect.fromLTRBR(
      left,
      trackY - 3,
      right,
      trackY + 3,
      const Radius.circular(3),
    );
    canvas
      ..drawRRect(slot, Paint()..color = t.edgeDark)
      ..drawRRect(
        slot.deflate(1),
        Paint()
          ..color = Color.lerp(t.panelSunken, const Color(0xFF000000), 0.4)!,
      );
    // Filled portion.
    final double x = left + (right - left) * fraction;
    canvas.drawRRect(
      RRect.fromLTRBR(
        left + 1,
        trackY - 1.5,
        x,
        trackY + 1.5,
        const Radius.circular(2),
      ),
      Paint()..color = t.accent,
    );
    // Scale.
    final Paint tick = Paint()
      ..color = t.inkMuted
      ..strokeWidth = 1;
    final int minor = majorTicks * 5;
    for (int i = 0; i <= minor; i++) {
      final double tx = left + (right - left) * i / minor;
      final bool major = i % 5 == 0;
      canvas.drawLine(Offset(tx, 32), Offset(tx, major ? 40 : 36), tick);
      if (major) {
        final double v = min + (max - min) * i / minor;
        final TextPainter tp = TextPainter(
          text: TextSpan(
            text: _trim(v),
            style: t.labelStyle.copyWith(fontSize: 9, letterSpacing: 0.4),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(tx - tp.width / 2, 43));
        tp.dispose();
      }
    }
    // Cap.
    final Rect cap = Rect.fromCenter(
      center: Offset(x, trackY),
      width: capWidth,
      height: 28,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        cap.shift(const Offset(0, 2)),
        const Radius.circular(3),
      ),
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    final Color face = hovered
        ? Color.lerp(t.panelRaised, t.edgeLight, 0.2)!
        : t.panelRaised;
    canvas.drawRRect(
      RRect.fromRectAndRadius(cap, const Radius.circular(3)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[t.edgeLight, face, t.edgeDark],
        ).createShader(cap),
    );
    final Paint rib = Paint()
      ..color = t.edgeDark
      ..strokeWidth = 1;
    for (int i = -2; i <= 2; i++) {
      canvas.drawLine(
        Offset(cap.left + 4, cap.center.dy + i * 4),
        Offset(cap.right - 4, cap.center.dy + i * 4),
        rib,
      );
    }
    canvas.drawLine(
      Offset(cap.left + 2, cap.center.dy),
      Offset(cap.right - 2, cap.center.dy),
      Paint()
        ..color = t.accent
        ..strokeWidth = 2,
    );
  }

  static String _trim(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  @override
  bool shouldRepaint(_FaderPainter old) =>
      old.fraction != fraction ||
      old.t != t ||
      old.hovered != hovered ||
      old.min != min ||
      old.max != max ||
      old.majorTicks != majorTicks;
}
