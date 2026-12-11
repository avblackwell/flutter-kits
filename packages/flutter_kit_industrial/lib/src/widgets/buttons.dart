import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../foundation/pressable.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';
import 'lamps.dart';

/// Visual emphasis of an [IndustrialButton].
enum IndustrialButtonVariant {
  /// Grey cap; ordinary commands.
  standard,

  /// Accent-colored cap; the main action in a group.
  primary,

  /// Green cap; start / run commands.
  start,

  /// Red cap; stop commands.
  stop,
}

/// A rectangular, bevelled push button that depresses when pressed.
class IndustrialButton extends StatelessWidget {
  /// Creates a button.
  const IndustrialButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.variant = IndustrialButtonVariant.standard,
    this.focusNode,
    this.autofocus = false,
    this.minWidth = 88,
  });

  /// Called when activated. Null disables the button.
  final VoidCallback? onPressed;

  /// Button legend; shown in upper case.
  final String label;

  /// Optional leading icon.
  final Widget? icon;

  /// Cap color variant.
  final IndustrialButtonVariant variant;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to focus on first build.
  final bool autofocus;

  /// Minimum width of the cap.
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final Color? cap = switch (variant) {
      IndustrialButtonVariant.standard => null,
      IndustrialButtonVariant.primary => t.accent,
      IndustrialButtonVariant.start => t.running,
      IndustrialButtonVariant.stop => t.alarm,
    };
    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      label: label,
      child: Pressable(
        onActivate: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool pressed = states.contains(WidgetState.pressed);
          final bool disabled = states.contains(WidgetState.disabled);
          final bool hovered = states.contains(WidgetState.hovered);
          Color face = cap ?? t.panelRaised;
          if (hovered) face = Color.lerp(face, t.edgeLight, 0.12)!;
          final Color ink = cap == null ? t.ink : t.onColor(face);
          return Opacity(
            opacity: disabled ? 0.45 : 1,
            child: FocusRing(
              focused: states.contains(WidgetState.focused),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 60),
                constraints: BoxConstraints(minWidth: minWidth, minHeight: 48),
                padding: EdgeInsets.fromLTRB(
                  16,
                  pressed ? 15 : 13,
                  16,
                  pressed ? 13 : 15,
                ),
                decoration: bevelDecoration(t, raised: !pressed, color: face),
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (icon != null) ...<Widget>[
                        IconTheme.merge(
                          data: IconThemeData(color: ink, size: 16),
                          child: icon!,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        label.toUpperCase(),
                        style: t.labelStyle.copyWith(color: ink, fontSize: 12),
                      ),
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

/// A round, optionally illuminated pilot push button with a colored cap,
/// like the start and stop buttons on a motor starter.
class PilotButton extends StatelessWidget {
  /// Creates a pilot button.
  const PilotButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.color,
    this.lit = false,
    this.size = 56,
    this.legend,
  });

  /// Called when activated. Null disables the button.
  final VoidCallback? onPressed;

  /// Accessible label and caption, for example "Start".
  final String label;

  /// Cap color. Defaults to the theme's running color.
  final Color? color;

  /// Whether the cap is illuminated (for example while running).
  final bool lit;

  /// Diameter including the guard ring.
  final double size;

  /// Short text drawn on the cap, for example "I" or "O".
  final String? legend;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final Color cap = color ?? t.running;
    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      label: label,
      value: lit ? 'lit' : null,
      child: Pressable(
        onActivate: onPressed,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool pressed = states.contains(WidgetState.pressed);
          return Opacity(
            opacity: states.contains(WidgetState.disabled) ? 0.45 : 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FocusRing(
                  focused: states.contains(WidgetState.focused),
                  shape: BoxShape.circle,
                  child: SizedBox.square(
                    dimension: size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: <Color>[
                                t.edgeLight,
                                t.fastener,
                                t.edgeDark,
                              ],
                            ),
                          ),
                        ),
                        AnimatedScale(
                          duration: const Duration(milliseconds: 60),
                          scale: pressed ? 0.9 : 1,
                          child: CustomPaint(
                            size: Size.square(size * 0.78),
                            painter: LampPainter(
                              theme: t,
                              color: cap,
                              on: lit,
                              bezel: false,
                            ),
                          ),
                        ),
                        if (legend != null)
                          ExcludeSemantics(
                            child: Text(
                              legend!,
                              style: t.titleStyle.copyWith(
                                color: t.onColor(lit ? cap : t.lampOff),
                                fontSize: size * 0.28,
                                shadows: const <Shadow>[
                                  Shadow(
                                    color: Color(0x99000000),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: Text(label.toUpperCase(), style: t.labelStyle),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A latching emergency-stop style mushroom button on a hazard collar.
///
/// Pressing it latches [engaged] to true via [onChanged]. Activating it again
/// while engaged requests a reset (the "twist to release" action).
class EmergencyStopButton extends StatelessWidget {
  /// Creates an emergency stop button.
  const EmergencyStopButton({
    super.key,
    required this.engaged,
    required this.onChanged,
    this.size = 112,
    this.label = 'Emergency stop',
  });

  /// Whether the button is latched in.
  final bool engaged;

  /// Called with the requested state. Null disables the button.
  final ValueChanged<bool>? onChanged;

  /// Outer diameter of the collar.
  final double size;

  /// Accessible label and caption.
  final String label;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return Semantics(
      container: true,
      button: true,
      toggled: engaged,
      enabled: onChanged != null,
      label: label,
      hint: engaged ? 'Activate to release' : 'Activate to stop',
      child: Pressable(
        onActivate: onChanged == null ? null : () => onChanged!(!engaged),
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool pressed = states.contains(WidgetState.pressed);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              FocusRing(
                focused: states.contains(WidgetState.focused),
                shape: BoxShape.circle,
                child: CustomPaint(
                  size: Size.square(size),
                  painter: _EStopPainter(t, depressed: engaged || pressed),
                ),
              ),
              const SizedBox(height: 6),
              ExcludeSemantics(
                child: Text(
                  engaged
                      ? '${label.toUpperCase()} · LATCHED'
                      : label.toUpperCase(),
                  style: t.labelStyle.copyWith(
                    color: engaged ? t.alarm : t.labelStyle.color,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EStopPainter extends CustomPainter {
  _EStopPainter(this.t, {required this.depressed});
  final IndustrialThemeData t;
  final bool depressed;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    // Yellow collar.
    canvas
      ..drawCircle(c, r, Paint()..color = t.hazardLight)
      ..drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = t.hazardDark,
      );
    // Collar tick marks.
    final Paint tick = Paint()
      ..color = t.hazardDark
      ..strokeWidth = 2;
    for (int i = 0; i < 24; i++) {
      final double a = i * math.pi / 12;
      final Offset d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * r * 0.9, c + d * r * 0.97, tick);
    }
    // Mushroom head: drop shadow, body and dome.
    final double head = r * (depressed ? 0.6 : 0.66);
    canvas.drawCircle(
      c + Offset(0, depressed ? 1 : 4),
      head,
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, depressed ? 2 : 5),
    );
    final Rect hr = Rect.fromCircle(center: c, radius: head);
    canvas.drawCircle(
      c,
      head,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          colors: <Color>[
            Color.lerp(t.alarm, const Color(0xFFFFFFFF), 0.45)!,
            t.alarm,
            Color.lerp(t.alarm, const Color(0xFF000000), 0.45)!,
          ],
          stops: const <double>[0, 0.5, 1],
        ).createShader(hr),
    );
    // Grip ring.
    canvas.drawCircle(
      c,
      head * 0.8,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0x40000000),
    );
  }

  @override
  bool shouldRepaint(_EStopPainter old) =>
      old.depressed != depressed || old.t != t;
}
