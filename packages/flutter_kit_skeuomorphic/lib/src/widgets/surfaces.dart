import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/textures.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';

/// A piece of stitched leather that other controls sit on.
class SkeuoLeather extends StatelessWidget {
  /// Creates a leather panel.
  const SkeuoLeather({
    super.key,
    this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius,
    this.color,
    this.stitched = true,
    this.elevation = 1,
  });

  /// Content on the leather.
  final Widget? child;

  /// Space between the edge and [child].
  final EdgeInsetsGeometry padding;

  /// Corner radii; defaults to the theme radius.
  final BorderRadius? borderRadius;

  /// Overrides the theme leather color.
  final Color? color;

  /// Whether to draw a stitched seam.
  final bool stitched;

  /// Strength of the drop shadow; 0 for none.
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final BorderRadius radius =
        borderRadius ?? BorderRadius.circular(theme.radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: elevation > 0
            ? raisedShadows(theme, elevation: elevation)
            : null,
      ),
      child: CustomPaint(
        painter: LeatherPainter(
          theme: theme,
          borderRadius: radius,
          color: color,
          stitched: stitched,
        ),
        isComplex: true,
        child: Padding(
          padding: padding,
          child: DefaultTextStyle.merge(
            style: theme.labelStyle.copyWith(color: theme.engraving),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

/// A sheet of paper, optionally ruled like a notebook page.
class SkeuoPaper extends StatelessWidget {
  /// Creates a paper sheet.
  const SkeuoPaper({
    super.key,
    this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = const BorderRadius.all(Radius.circular(3)),
    this.ruleSpacing,
    this.ruleOffset = 0,
    this.marginLine,
    this.elevation = 0.6,
  });

  /// Content written on the paper.
  final Widget? child;

  /// Space between the edge and [child].
  final EdgeInsetsGeometry padding;

  /// Corner radii.
  final BorderRadius borderRadius;

  /// Distance between ruled lines; null for blank paper.
  final double? ruleSpacing;

  /// Offset of the first ruled line from the top.
  final double ruleOffset;

  /// X position of a red margin line; null for none.
  final double? marginLine;

  /// Strength of the drop shadow; 0 for none.
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: elevation > 0
            ? raisedShadows(theme, elevation: elevation)
            : null,
      ),
      child: CustomPaint(
        painter: PaperPainter(
          theme: theme,
          borderRadius: borderRadius,
          ruleSpacing: ruleSpacing,
          ruleOffset: ruleOffset,
          marginLine: marginLine,
        ),
        isComplex: true,
        child: Padding(
          padding: padding,
          child: DefaultTextStyle.merge(
            style: theme.bodyStyle.copyWith(color: theme.ink),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

/// A brushed metal plate, optionally held down by screws in each corner.
class SkeuoMetalPlate extends StatelessWidget {
  /// Creates a metal plate.
  const SkeuoMetalPlate({
    super.key,
    this.child,
    this.padding = const EdgeInsets.fromLTRB(26, 18, 26, 18),
    this.borderRadius,
    this.screws = true,
    this.brass = false,
  });

  /// Content on the plate.
  final Widget? child;

  /// Space between the edge and [child].
  final EdgeInsetsGeometry padding;

  /// Corner radii; defaults to half the theme radius.
  final BorderRadius? borderRadius;

  /// Whether to show a screw in each corner.
  final bool screws;

  /// Use brass instead of steel.
  final bool brass;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final BorderRadius radius =
        borderRadius ?? BorderRadius.circular(theme.radius / 2);
    const double screwSize = 9;
    const double screwInset = 6;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: raisedShadows(theme, elevation: 0.8),
      ),
      child: CustomPaint(
        painter: BrushedMetalPainter(
          theme: theme,
          borderRadius: radius,
          brass: brass,
        ),
        child: Stack(
          children: <Widget>[
            Padding(
              padding: padding,
              child: DefaultTextStyle.merge(
                style: theme.labelStyle.copyWith(color: theme.ink),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
            if (screws) ...<Widget>[
              for (final Alignment a in const <Alignment>[
                Alignment.topLeft,
                Alignment.topRight,
                Alignment.bottomLeft,
                Alignment.bottomRight,
              ])
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(screwInset),
                    child: Align(
                      alignment: a,
                      child: SkeuoScrew(
                        size: screwSize,
                        angle: a.x * 0.7 + a.y * 0.3,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A decorative slotted screw head.
class SkeuoScrew extends StatelessWidget {
  /// Creates a screw head.
  const SkeuoScrew({super.key, this.size = 10, this.angle = 0.6});

  /// Diameter.
  final double size;

  /// Rotation of the slot, in radians.
  final double angle;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _ScrewPainter(SkeuoTheme.of(context), angle),
      ),
    );
  }
}

class _ScrewPainter extends CustomPainter {
  const _ScrewPainter(this.theme, this.angle);

  final SkeuoThemeData theme;
  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Rect rect = Rect.fromCircle(center: c, radius: r);
    canvas
      ..drawCircle(
        c.translate(0, 0.6),
        r,
        Paint()..color = theme.shadow.withValues(alpha: 0.5),
      )
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[theme.metalLight, theme.metalDark],
          ).createShader(rect),
      );
    final Offset d = Offset.fromDirection(angle, r * 0.75);
    canvas
      ..drawLine(
        c - d,
        c + d,
        Paint()
          ..color = theme.shadow.withValues(alpha: 0.7)
          ..strokeWidth = math.max(1, r * 0.3),
      )
      ..drawLine(
        c - d + const Offset(0, 0.6),
        c + d + const Offset(0, 0.6),
        Paint()
          ..color = theme.sheen.withValues(alpha: 0.4)
          ..strokeWidth = 0.5,
      );
  }

  @override
  bool shouldRepaint(_ScrewPainter oldDelegate) =>
      oldDelegate.theme != theme || oldDelegate.angle != angle;
}

/// An indicator lamp in a metal bezel.
class SkeuoLamp extends StatelessWidget {
  /// Creates a lamp.
  const SkeuoLamp({
    super.key,
    required this.on,
    this.size = 16,
    this.color,
    this.semanticLabel,
  });

  /// Whether the lamp is lit.
  final bool on;

  /// Diameter including the bezel.
  final double size;

  /// Overrides the lit color.
  final Color? color;

  /// Read by screen readers together with the on or off state.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final Color lit = color ?? theme.lampOn;
    final Color unlit = color == null
        ? theme.lampOff
        : Color.lerp(lit, theme.shadow, 0.7)!;
    return Semantics(
      label: semanticLabel,
      value: semanticLabel == null ? null : (on ? 'on' : 'off'),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: on ? 1 : 0),
        duration: const Duration(milliseconds: 180),
        builder: (BuildContext context, double t, Widget? _) => CustomPaint(
          size: Size.square(size),
          painter: _LampPainter(theme, Color.lerp(unlit, lit, t)!, t),
        ),
      ),
    );
  }
}

class _LampPainter extends CustomPainter {
  const _LampPainter(this.theme, this.color, this.glow);

  final SkeuoThemeData theme;
  final Color color;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Rect bezel = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[theme.metalDark, theme.metalLight],
        ).createShader(bezel),
    );
    if (glow > 0) {
      canvas.drawCircle(
        c,
        r * 1.2,
        Paint()
          ..color = color.withValues(alpha: 0.45 * glow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.5),
      );
    }
    final double lr = r * 0.72;
    final Rect lens = Rect.fromCircle(center: c, radius: lr);
    canvas
      ..drawCircle(
        c,
        lr,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.4),
            colors: <Color>[
              Color.lerp(color, theme.sheen, 0.35 + 0.3 * glow)!,
              color,
              Color.lerp(color, theme.shadow, 0.45)!,
            ],
            stops: const <double>[0, 0.5, 1],
          ).createShader(lens),
      )
      ..drawOval(
        Rect.fromCenter(
          center: c.translate(-lr * 0.25, -lr * 0.4),
          width: lr * 0.9,
          height: lr * 0.5,
        ),
        Paint()..color = theme.sheen.withValues(alpha: 0.45),
      );
  }

  @override
  bool shouldRepaint(_LampPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.color != color ||
      oldDelegate.glow != glow;
}

/// How [SkeuoEngravedText] is pressed into its surface.
enum SkeuoEngraveStyle {
  /// Pressed into the surface (light edge below, dark edge above).
  debossed,

  /// Raised from the surface (dark edge below, light edge above).
  embossed,
}

/// Text stamped into leather or engraved into metal.
class SkeuoEngravedText extends StatelessWidget {
  /// Creates engraved text.
  const SkeuoEngravedText(
    this.data, {
    super.key,
    this.style,
    this.engraveStyle = SkeuoEngraveStyle.debossed,
    this.textAlign,
  });

  /// The text.
  final String data;

  /// Merged on top of the ambient [DefaultTextStyle].
  final TextStyle? style;

  /// Whether the text is pressed in or raised.
  final SkeuoEngraveStyle engraveStyle;

  /// Horizontal alignment.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    final bool debossed = engraveStyle == SkeuoEngraveStyle.debossed;
    return Text(
      data,
      textAlign: textAlign,
      style: (style ?? const TextStyle()).copyWith(
        shadows: <Shadow>[
          Shadow(
            color: theme.sheen.withValues(alpha: 0.35),
            offset: Offset(0, debossed ? 1 : -1),
          ),
          Shadow(
            color: theme.shadow.withValues(alpha: 0.7),
            offset: Offset(0, debossed ? -1 : 1),
            blurRadius: 1,
          ),
        ],
      ),
    );
  }
}

/// A desk-top backdrop with a subtle wood grain, for whole screens.
class SkeuoDesk extends StatelessWidget {
  /// Creates a desk backdrop.
  const SkeuoDesk({super.key, this.child});

  /// Content placed on the desk.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    return CustomPaint(
      painter: _WoodPainter(theme),
      isComplex: true,
      child: child,
    );
  }
}

class _WoodPainter extends CustomPainter {
  const _WoodPainter(this.theme);

  final SkeuoThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = theme.desk);
    if (theme.grainDensity > 0) {
      final math.Random random = math.Random(theme.textureSeed + 5);
      final Paint grain = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      for (double y = 0; y < size.height; y += 5 + random.nextDouble() * 9) {
        final Path path = Path()..moveTo(0, y);
        final double amp = 2 + random.nextDouble() * 5;
        final double freq = 0.004 + random.nextDouble() * 0.006;
        final double phase = random.nextDouble() * math.pi * 2;
        for (double x = 0; x <= size.width; x += 12) {
          path.lineTo(x, y + math.sin(x * freq + phase) * amp);
        }
        grain.color = (random.nextBool() ? theme.sheen : theme.shadow)
            .withValues(alpha: 0.03 + random.nextDouble() * 0.04);
        canvas.drawPath(path, grain);
      }
    }
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 1.1,
          colors: <Color>[
            theme.shadow.withValues(alpha: 0),
            theme.shadow.withValues(alpha: 0.5),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_WoodPainter oldDelegate) => oldDelegate.theme != theme;
}
