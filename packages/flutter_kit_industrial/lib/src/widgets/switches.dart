import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../foundation/pressable.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// A two-position rocker switch marked I (on) and O (off), with an optional
/// pilot stripe that lights when on.
class RockerSwitch extends StatelessWidget {
  /// Creates a rocker switch.
  const RockerSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.litColor,
    this.width = 44,
    this.height = 68,
    this.onLegend = 'I',
    this.offLegend = 'O',
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Caption and accessible label, for example "Main power".
  final String? label;

  /// Pilot stripe color when on; defaults to the theme's running color.
  /// Pass a transparent color for a non-illuminated rocker.
  final Color? litColor;

  /// Bezel width.
  final double width;

  /// Bezel height.
  final double height;

  /// Legend on the on half.
  final String onLegend;

  /// Legend on the off half.
  final String offLegend;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return Semantics(
      container: true,
      toggled: value,
      enabled: onChanged != null,
      label: label,
      child: Pressable(
        onActivate: onChanged == null ? null : () => onChanged!(!value),
        builder: (BuildContext context, Set<WidgetState> states) => Opacity(
          opacity: states.contains(WidgetState.disabled) ? 0.45 : 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              FocusRing(
                focused: states.contains(WidgetState.focused),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: value ? 1 : 0),
                  duration: const Duration(milliseconds: 90),
                  builder: (BuildContext context, double v, _) => CustomPaint(
                    size: Size(width, height),
                    painter: _RockerPainter(
                      t,
                      position: v,
                      lit: litColor ?? t.running,
                      onLegend: onLegend,
                      offLegend: offLegend,
                    ),
                  ),
                ),
              ),
              if (label != null) ...<Widget>[
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: Text(label!.toUpperCase(), style: t.labelStyle),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RockerPainter extends CustomPainter {
  _RockerPainter(
    this.t, {
    required this.position,
    required this.lit,
    required this.onLegend,
    required this.offLegend,
  });

  final IndustrialThemeData t;
  final double position; // 0 = off (bottom pressed), 1 = on (top pressed)
  final Color lit;
  final String onLegend;
  final String offLegend;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect bezel = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(t.radius + 2),
    );
    canvas.drawRRect(bezel, Paint()..color = t.edgeDark);
    final Rect inner = (Offset.zero & size).deflate(4);
    final double mid = inner.top + inner.height / 2;
    final Rect top = Rect.fromLTRB(inner.left, inner.top, inner.right, mid);
    final Rect bottom = Rect.fromLTRB(
      inner.left,
      mid,
      inner.right,
      inner.bottom,
    );
    final Color face = t.brightness == Brightness.dark
        ? const Color(0xFF2B2D30)
        : const Color(0xFF34373A);
    // The pressed half is darker; the raised half catches light.
    void half(Rect r, bool pressed, bool isTop) {
      final Color hi = Color.lerp(
        face,
        const Color(0xFFFFFFFF),
        pressed ? 0.02 : 0.22,
      )!;
      final Color lo = Color.lerp(
        face,
        const Color(0xFF000000),
        pressed ? 0.45 : 0.15,
      )!;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          r,
          topLeft: isTop ? const Radius.circular(3) : Radius.zero,
          topRight: isTop ? const Radius.circular(3) : Radius.zero,
          bottomLeft: isTop ? Radius.zero : const Radius.circular(3),
          bottomRight: isTop ? Radius.zero : const Radius.circular(3),
        ),
        Paint()
          ..shader = LinearGradient(
            begin: isTop ? Alignment.bottomCenter : Alignment.topCenter,
            end: isTop ? Alignment.topCenter : Alignment.bottomCenter,
            colors: <Color>[hi, lo],
          ).createShader(r),
      );
    }

    final bool onPressed = position >= 0.5;
    half(top, onPressed, true);
    half(bottom, !onPressed, false);
    canvas.drawLine(
      Offset(inner.left, mid),
      Offset(inner.right, mid),
      Paint()
        ..color = const Color(0xFF000000).withValues(alpha: 0.6)
        ..strokeWidth = 1.5,
    );
    // Pilot stripe along the on half.
    if (lit.a > 0) {
      final Rect stripe = Rect.fromLTWH(
        inner.left + 4,
        top.top + 4,
        inner.width - 8,
        3,
      );
      final Color c = Color.lerp(t.lampOff, lit, position)!;
      if (position > 0.5) {
        canvas.drawRect(
          stripe.inflate(2),
          Paint()
            ..color = lit.withValues(alpha: 0.4 * position)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
      }
      canvas.drawRect(stripe, Paint()..color = c);
    }
    void legend(String s, Rect r) {
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: s,
          style: t.titleStyle.copyWith(
            color: const Color(0xFFE8E8E4),
            fontSize: r.height * 0.38,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, r.center - Offset(tp.width / 2, tp.height / 2 - 2));
      tp.dispose();
    }

    legend(onLegend, top);
    legend(offLegend, bottom);
  }

  @override
  bool shouldRepaint(_RockerPainter old) =>
      old.position != position || old.t != t || old.lit != lit;
}

/// One detent of a [SelectorSwitch].
@immutable
class SelectorPosition<T> {
  /// Creates a position.
  const SelectorPosition({required this.value, required this.label});

  /// The value selected at this position.
  final T value;

  /// Legend printed at this position, for example "Hand", "Off", "Auto".
  final String label;
}

/// A rotary selector switch with a bar knob and two to five detents, like a
/// Hand-Off-Auto selector.
///
/// Tap cycles to the next position; arrow keys step left and right; screen
/// readers can increase or decrease it like a slider.
class SelectorSwitch<T> extends StatelessWidget {
  /// Creates a selector switch.
  const SelectorSwitch({
    super.key,
    required this.positions,
    required this.value,
    required this.onChanged,
    this.label,
    this.size = 72,
    this.sweep = math.pi / 2,
  }) : assert(positions.length >= 2 && positions.length <= 5);

  /// Detents, left to right.
  final List<SelectorPosition<T>> positions;

  /// The selected value; must match one of [positions].
  final T value;

  /// Called with the newly selected value. Null disables the switch.
  final ValueChanged<T>? onChanged;

  /// Caption and accessible label.
  final String? label;

  /// Knob diameter.
  final double size;

  /// Total angle between the first and last detent, in radians.
  final double sweep;

  int get _index =>
      positions.indexWhere((SelectorPosition<T> p) => p.value == value);

  void _select(int i) {
    if (onChanged == null || i < 0 || i >= positions.length || i == _index) {
      return;
    }
    onChanged!(positions[i].value);
  }

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final int index = _index;
    assert(index >= 0, 'value is not one of positions');
    final bool enabled = onChanged != null;
    final double angleFor0 = -math.pi / 2 - sweep / 2;
    double angleOf(int i) =>
        angleFor0 +
        sweep * (positions.length == 1 ? 0 : i / (positions.length - 1));
    return Semantics(
      container: true,
      label: label,
      value: positions[index].label,
      increasedValue: index < positions.length - 1
          ? positions[index + 1].label
          : null,
      decreasedValue: index > 0 ? positions[index - 1].label : null,
      onIncrease: enabled && index < positions.length - 1
          ? () => _select(index + 1)
          : null,
      onDecrease: enabled && index > 0 ? () => _select(index - 1) : null,
      enabled: enabled,
      child: Pressable(
        onActivate: enabled
            ? () => _select((index + 1) % positions.length)
            : null,
        extraShortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(-1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(-1),
        },
        extraActions: <Type, Action<Intent>>{
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (_StepIntent i) {
              _select(index + i.delta);
              return null;
            },
          ),
        },
        builder: (BuildContext context, Set<WidgetState> states) {
          final double legendR = size * 0.5 + 16;
          final double box = (legendR + 22) * 2;
          return Opacity(
            opacity: enabled ? 1 : 0.45,
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    width: box,
                    height: legendR + size * 0.5 + 8,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        for (final (int i, SelectorPosition<T> p)
                            in positions.indexed)
                          Positioned(
                            left: box / 2 + math.cos(angleOf(i)) * legendR - 30,
                            top: legendR + math.sin(angleOf(i)) * legendR - 7,
                            width: 60,
                            child: Text(
                              p.label.toUpperCase(),
                              textAlign: TextAlign.center,
                              style: t.labelStyle.copyWith(
                                color: i == index ? t.ink : t.inkMuted,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        Positioned(
                          left: box / 2 - size / 2,
                          top: legendR - size / 2,
                          child: FocusRing(
                            focused: states.contains(WidgetState.focused),
                            shape: BoxShape.circle,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(end: angleOf(index)),
                              duration: const Duration(milliseconds: 120),
                              curve: Curves.easeOut,
                              builder: (BuildContext context, double a, _) =>
                                  CustomPaint(
                                    size: Size.square(size),
                                    painter: _KnobPainter(t, a),
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (label != null)
                    Text(label!.toUpperCase(), style: t.labelStyle),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StepIntent extends Intent {
  const _StepIntent(this.delta);
  final int delta;
}

class _KnobPainter extends CustomPainter {
  _KnobPainter(this.t, this.angle);
  final IndustrialThemeData t;
  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Rect rect = Rect.fromCircle(center: c, radius: r);
    canvas
      ..drawCircle(
        c + const Offset(0, 2),
        r,
        Paint()
          ..color = const Color(0x55000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[t.edgeLight, t.fastener, t.edgeDark],
          ).createShader(rect),
      )
      ..drawCircle(c, r * 0.86, Paint()..color = const Color(0xFF26282B));
    // Bar handle along the pointer direction.
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(angle + math.pi / 2);
    final RRect bar = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: r * 0.48, height: r * 1.8),
      Radius.circular(r * 0.2),
    );
    canvas
      ..drawRRect(
        bar,
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[
              Color(0xFF55585C),
              Color(0xFF3A3C3F),
              Color(0xFF1E2022),
            ],
          ).createShader(bar.outerRect),
      )
      ..drawLine(
        Offset(0, -r * 0.82),
        Offset(0, -r * 0.4),
        Paint()
          ..color = const Color(0xFFF2F2EE)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_KnobPainter old) => old.angle != angle || old.t != t;
}
