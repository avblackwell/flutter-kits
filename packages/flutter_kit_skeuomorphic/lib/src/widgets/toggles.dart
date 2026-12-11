import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../painting/textures.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'pressable.dart';

/// Lays out an optional [label] after a control, making both tappable.
Widget _withLabel({
  required SkeuoThemeData theme,
  required Widget control,
  required Widget? label,
  required bool enabled,
}) {
  if (label == null) {
    return control;
  }
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      control,
      const SizedBox(width: 10),
      Flexible(
        child: DefaultTextStyle.merge(
          style: theme.bodyStyle,
          child: Opacity(opacity: enabled ? 1 : 0.5, child: label),
        ),
      ),
    ],
  );
}

/// A recessed box that is ticked with an inked check mark.
class SkeuoCheckbox extends StatelessWidget {
  /// Creates a checkbox.
  const SkeuoCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.size = 24,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// Whether the box is ticked.
  final bool value;

  /// Called with the new value. When null the checkbox is disabled.
  final ValueChanged<bool>? onChanged;

  /// Optional label shown after the box; tapping it toggles the box too.
  final Widget? label;

  /// Size of the box.
  final double size;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Label for screen readers when [label] is not a text widget.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final ValueChanged<bool>? changed = onChanged;
    return Semantics(
      container: true,
      checked: value,
      enabled: changed != null,
      label: semanticLabel,
      child: SkeuoPressable(
        onPressed: changed == null ? null : () => changed(!value),
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (BuildContext context, Set<WidgetState> states, Widget? _) {
          final Widget box = SkeuoFocusRing(
            visible: states.contains(WidgetState.focused),
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: value ? 1 : 0),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double t, Widget? _) =>
                  CustomPaint(
                    size: Size.square(size),
                    painter: _CheckboxPainter(
                      theme: theme,
                      progress: t,
                      pressed: states.contains(WidgetState.pressed),
                      enabled: changed != null,
                    ),
                  ),
            ),
          );
          return _withLabel(
            theme: theme,
            control: box,
            label: label,
            enabled: changed != null,
          );
        },
      ),
    );
  }
}

class _CheckboxPainter extends CustomPainter {
  const _CheckboxPainter({
    required this.theme,
    required this.progress,
    required this.pressed,
    required this.enabled,
  });

  final SkeuoThemeData theme;
  final double progress;
  final bool pressed;
  final bool enabled;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final RRect outer = RRect.fromRectAndRadius(rect, const Radius.circular(4));
    final RRect well = outer.deflate(2.5);
    canvas
      ..drawRRect(
        outer,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[theme.brassDark, theme.brassLight],
          ).createShader(rect),
      )
      ..drawRRect(
        well,
        Paint()
          ..color = enabled
              ? theme.paper
              : Color.lerp(theme.paper, theme.paperShade, 0.6)!,
      );
    paintInnerShadow(
      canvas,
      well,
      color: theme.shadow.withValues(alpha: pressed ? 0.75 : 0.5),
      blurRadius: pressed ? 4 : 2.5,
    );
    if (progress <= 0) {
      return;
    }
    final double s = size.shortestSide;
    final Path check = Path()
      ..moveTo(s * 0.22, s * 0.52)
      ..lineTo(s * 0.43, s * 0.74)
      ..lineTo(s * 0.86, s * 0.18);
    final Path partial = Path();
    for (final ui.PathMetric m in check.computeMetrics()) {
      partial.addPath(m.extractPath(0, m.length * progress), Offset.zero);
    }
    canvas.drawPath(
      partial,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = s * 0.14
        ..color = enabled ? theme.ink : theme.inkMuted,
    );
  }

  @override
  bool shouldRepaint(_CheckboxPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.progress != progress ||
      oldDelegate.pressed != pressed ||
      oldDelegate.enabled != enabled;
}

/// A round brass push-in selector. Place several inside a [RadioGroup].
///
/// ```dart
/// RadioGroup<Speed>(
///   groupValue: speed,
///   onChanged: (Speed? v) => setState(() => speed = v!),
///   child: const Column(children: <Widget>[
///     SkeuoRadio<Speed>(value: Speed.slow, label: Text('33 rpm')),
///     SkeuoRadio<Speed>(value: Speed.fast, label: Text('45 rpm')),
///   ]),
/// )
/// ```
class SkeuoRadio<T> extends StatefulWidget {
  /// Creates a radio button.
  const SkeuoRadio({
    super.key,
    required this.value,
    this.label,
    this.enabled = true,
    this.toggleable = false,
    this.size = 24,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// The value this button selects.
  final T value;

  /// Optional label shown after the button; tapping it selects too.
  final Widget? label;

  /// Whether the button can be selected.
  final bool enabled;

  /// Whether tapping the selected button clears the selection.
  final bool toggleable;

  /// Diameter of the button.
  final double size;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Label for screen readers when [label] is not a text widget.
  final String? semanticLabel;

  @override
  State<SkeuoRadio<T>> createState() => _SkeuoRadioState<T>();
}

class _SkeuoRadioState<T> extends State<SkeuoRadio<T>> {
  FocusNode? _internalFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ??
      (_internalFocusNode ??= FocusNode(debugLabel: 'SkeuoRadio'));

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final RadioGroupRegistry<T>? registry = RadioGroup.maybeOf<T>(context);
    final bool enabled = widget.enabled && registry != null;
    final Widget radio = RawRadio<T>(
      value: widget.value,
      mouseCursor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.disabled)
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
      ),
      toggleable: widget.toggleable,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      groupRegistry: registry,
      enabled: enabled,
      builder: (BuildContext context, ToggleableStateMixin state) {
        final Set<WidgetState> states = state.states;
        return SkeuoFocusRing(
          visible: states.contains(WidgetState.focused),
          shape: BoxShape.circle,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: (state.value ?? false) ? 1 : 0),
            duration: const Duration(milliseconds: 160),
            builder: (BuildContext context, double t, Widget? _) => CustomPaint(
              size: Size.square(widget.size),
              painter: _RadioPainter(
                theme: theme,
                selected: t,
                pressed: states.contains(WidgetState.pressed),
                enabled: enabled,
              ),
            ),
          ),
        );
      },
    );
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: _withLabel(
        theme: theme,
        control: radio,
        label: widget.label == null
            ? null
            : GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: enabled ? () => _select(registry) : null,
                child: MouseRegion(
                  cursor: enabled
                      ? SystemMouseCursors.click
                      : SystemMouseCursors.basic,
                  child: widget.label,
                ),
              ),
        enabled: enabled,
      ),
    );
  }

  void _select(RadioGroupRegistry<T> registry) {
    if (registry.groupValue == widget.value) {
      if (widget.toggleable) {
        registry.onChanged(null);
      }
    } else {
      registry.onChanged(widget.value);
    }
  }
}

class _RadioPainter extends CustomPainter {
  const _RadioPainter({
    required this.theme,
    required this.selected,
    required this.pressed,
    required this.enabled,
  });

  final SkeuoThemeData theme;
  final double selected;
  final bool pressed;
  final bool enabled;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Rect outer = Rect.fromCircle(center: c, radius: r);
    canvas
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[theme.brassLight, theme.brassDark],
          ).createShader(outer),
      )
      ..drawCircle(c, r * 0.72, Paint()..color = theme.leatherShade);
    paintInnerShadow(
      canvas,
      RRect.fromRectAndRadius(
        Rect.fromCircle(center: c, radius: r * 0.72),
        Radius.circular(r),
      ),
      color: theme.shadow.withValues(alpha: 0.8),
      blurRadius: pressed ? 4 : 2,
    );
    if (selected > 0) {
      final double dr = r * 0.5 * selected;
      final Rect dome = Rect.fromCircle(center: c, radius: dr);
      final Color lit = enabled ? theme.lampOn : theme.inkMuted;
      canvas
        ..drawCircle(
          c,
          dr * 1.4,
          Paint()
            ..color = lit.withValues(alpha: 0.35 * selected)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, dr * 0.5),
        )
        ..drawCircle(
          c,
          dr,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-0.35, -0.4),
              colors: <Color>[
                Color.lerp(lit, theme.sheen, 0.6)!,
                lit,
                Color.lerp(lit, theme.shadow, 0.4)!,
              ],
              stops: const <double>[0, 0.55, 1],
            ).createShader(dome),
        );
    }
    if (!enabled) {
      canvas.drawCircle(
        c,
        r,
        Paint()..color = theme.paperShade.withValues(alpha: 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(_RadioPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.selected != selected ||
      oldDelegate.pressed != pressed ||
      oldDelegate.enabled != enabled;
}

/// A metal bat-handle toggle switch on a mounting plate, with engraved
/// ON and OFF marks.
class SkeuoToggleSwitch extends StatelessWidget {
  /// Creates a toggle switch.
  const SkeuoToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.onLabel = 'ON',
    this.offLabel = 'OFF',
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// Whether the lever is up (on).
  final bool value;

  /// Called with the new value. When null the switch is disabled.
  final ValueChanged<bool>? onChanged;

  /// Engraved above the lever.
  final String onLabel;

  /// Engraved below the lever.
  final String offLabel;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Label for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final ValueChanged<bool>? changed = onChanged;
    final TextStyle mark = theme.captionStyle.copyWith(
      fontSize: 9,
      fontWeight: FontWeight.w800,
      letterSpacing: 1,
      color: Color.lerp(theme.ink, theme.shadow, 0.3),
    );
    return Semantics(
      container: true,
      toggled: value,
      enabled: changed != null,
      label: semanticLabel,
      child: SkeuoPressable(
        onPressed: changed == null ? null : () => changed(!value),
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (BuildContext context, Set<WidgetState> states, Widget? _) {
          return SkeuoFocusRing(
            visible: states.contains(WidgetState.focused),
            borderRadius: BorderRadius.circular(8),
            child: Opacity(
              opacity: changed == null ? 0.55 : 1,
              child: SizedBox(
                width: 52,
                height: 92,
                child: CustomPaint(
                  painter: BrushedMetalPainter(
                    theme: theme,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    children: <Widget>[
                      const SizedBox(height: 4),
                      ExcludeSemantics(child: Text(onLabel, style: mark)),
                      Expanded(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: value ? 1 : 0),
                          duration: const Duration(milliseconds: 160),
                          curve: Curves.easeInOutBack,
                          builder:
                              (BuildContext context, double t, Widget? _) =>
                                  CustomPaint(
                                    size: Size.infinite,
                                    painter: _LeverPainter(theme, t),
                                  ),
                        ),
                      ),
                      ExcludeSemantics(child: Text(offLabel, style: mark)),
                      const SizedBox(height: 4),
                    ],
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

class _LeverPainter extends CustomPainter {
  const _LeverPainter(this.theme, this.t);

  final SkeuoThemeData theme;

  /// 0 is down (off), 1 is up (on).
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double nut = size.width * 0.26;

    // Hex nut.
    final Path hex = Path();
    for (int i = 0; i < 6; i++) {
      final Offset p = c + Offset.fromDirection(i * math.pi / 3, nut);
      i == 0 ? hex.moveTo(p.dx, p.dy) : hex.lineTo(p.dx, p.dy);
    }
    hex.close();
    final Rect nutRect = Rect.fromCircle(center: c, radius: nut);
    canvas
      ..drawPath(
        hex.shift(const Offset(0, 1.5)),
        Paint()..color = theme.shadow.withValues(alpha: 0.4),
      )
      ..drawPath(
        hex,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[theme.metalLight, theme.metalDark],
          ).createShader(nutRect),
      )
      ..drawCircle(c, nut * 0.55, Paint()..color = theme.metalDark);

    // Lever: foreshortened as it swings through the vertical.
    final double direction = t * 2 - 1; // -1 down, 1 up.
    final double length = size.height * 0.42;
    final Offset tip = c.translate(0, -length * direction);
    final double tipR = size.width * 0.15 * (1 + 0.25 * (1 - direction.abs()));
    final Offset shadowOffset = Offset(2, 3 + 2 * (1 - direction.abs()));

    void lever(Paint base, Paint ball, Offset shift) {
      final Offset a = c + shift;
      final Offset b = tip + shift;
      final Offset n =
          Offset(-(b.dy - a.dy), b.dx - a.dx) / math.max(1, (b - a).distance);
      final Path shaft = Path()
        ..moveTo((a + n * nut * 0.45).dx, (a + n * nut * 0.45).dy)
        ..lineTo((b + n * tipR * 0.55).dx, (b + n * tipR * 0.55).dy)
        ..lineTo((b - n * tipR * 0.55).dx, (b - n * tipR * 0.55).dy)
        ..lineTo((a - n * nut * 0.45).dx, (a - n * nut * 0.45).dy)
        ..close();
      canvas
        ..drawPath(shaft, base)
        ..drawCircle(b, tipR, ball);
    }

    final Paint shadow = Paint()
      ..color = theme.shadow.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    lever(shadow, shadow, shadowOffset);

    final Rect leverRect = Rect.fromPoints(c, tip).inflate(tipR * 2);
    final Paint steel = Paint()
      ..shader = LinearGradient(
        colors: <Color>[theme.metalDark, theme.metalLight, theme.metalDark],
        stops: const <double>[0, 0.45, 1],
      ).createShader(leverRect);
    final Paint ball = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.4),
        colors: <Color>[theme.sheen, theme.metalLight, theme.metalDark],
        stops: const <double>[0, 0.35, 1],
      ).createShader(Rect.fromCircle(center: tip, radius: tipR));
    lever(steel, ball, Offset.zero);
  }

  @override
  bool shouldRepaint(_LeverPainter oldDelegate) =>
      oldDelegate.theme != theme || oldDelegate.t != t;
}
