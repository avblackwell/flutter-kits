import 'package:flutter/widgets.dart';

import '../foundation/flasher.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// A round pilot light with a metal bezel and a glowing lens.
///
/// Announces its [label] and state (on, off or flashing) to screen readers.
class IndicatorLamp extends StatelessWidget {
  /// Creates an indicator lamp.
  const IndicatorLamp({
    super.key,
    required this.on,
    this.color,
    this.flashing = false,
    this.size = 22,
    this.label,
    this.showLabel = true,
  });

  /// Whether the lamp is lit.
  final bool on;

  /// Lens color when lit. Defaults to the theme's running color.
  final Color? color;

  /// Whether a lit lamp flashes (for example an unacknowledged alarm).
  final bool flashing;

  /// Outer diameter including bezel.
  final double size;

  /// What the lamp indicates, for example "Pump running".
  final String? label;

  /// Whether to show [label] as text beside the lamp.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final Color lit = color ?? t.running;
    final Widget lamp = Flasher(
      active: on && flashing,
      halfPeriod: t.fastFlash,
      builder: (BuildContext context, bool phase) => CustomPaint(
        size: Size.square(size),
        painter: LampPainter(theme: t, color: lit, on: on && phase),
      ),
    );
    return Semantics(
      label: label,
      value: !on ? 'off' : (flashing ? 'flashing' : 'on'),
      container: true,
      child: ExcludeSemantics(
        child: label == null || !showLabel
            ? lamp
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  lamp,
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(label!.toUpperCase(), style: t.labelStyle),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Paints a lamp lens inside a bezel. Exposed so other controls (illuminated
/// buttons, annunciators) share the same look.
class LampPainter extends CustomPainter {
  /// Creates a lamp painter.
  const LampPainter({
    required this.theme,
    required this.color,
    required this.on,
    this.bezel = true,
  });

  /// The active theme.
  final IndustrialThemeData theme;

  /// Lens color when lit.
  final Color color;

  /// Whether the lens is lit.
  final bool on;

  /// Whether to draw the metal bezel ring.
  final bool bezel;

  @override
  void paint(Canvas canvas, Size size) {
    final IndustrialThemeData t = theme;
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final double lensR = bezel ? r * 0.72 : r;
    if (bezel) {
      final Rect outer = Rect.fromCircle(center: c, radius: r);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[t.edgeLight, t.fastener, t.edgeDark],
          ).createShader(outer),
      );
      canvas.drawCircle(c, lensR + r * 0.08, Paint()..color = t.edgeDark);
    }
    final Rect lens = Rect.fromCircle(center: c, radius: lensR);
    if (on) {
      canvas.drawCircle(
        c,
        lensR * 1.5,
        Paint()
          ..color = color.withValues(alpha: 0.35)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, lensR * 0.6),
      );
    }
    final Color base = on ? color : Color.lerp(t.lampOff, color, 0.18)!;
    canvas.drawCircle(
      c,
      lensR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.35),
          radius: 0.95,
          colors: on
              ? <Color>[
                  Color.lerp(color, const Color(0xFFFFFFFF), 0.7)!,
                  color,
                  Color.lerp(color, const Color(0xFF000000), 0.35)!,
                ]
              : <Color>[
                  Color.lerp(base, const Color(0xFFFFFFFF), 0.15)!,
                  base,
                  Color.lerp(base, const Color(0xFF000000), 0.45)!,
                ],
          stops: const <double>[0, 0.45, 1],
        ).createShader(lens),
    );
    // Specular highlight.
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(-lensR * 0.3, -lensR * 0.38),
        width: lensR * 0.7,
        height: lensR * 0.4,
      ),
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: on ? 0.55 : 0.18),
    );
  }

  @override
  bool shouldRepaint(LampPainter old) =>
      old.on != on ||
      old.color != color ||
      old.theme != theme ||
      old.bezel != bezel;
}

/// One tier of a [StackLight].
@immutable
class StackLightTier {
  /// Creates a tier.
  const StackLightTier({
    required this.color,
    required this.label,
    this.on = false,
    this.flashing = false,
  });

  /// Lens color.
  final Color color;

  /// What the tier means, for example "Fault".
  final String label;

  /// Whether the tier is lit.
  final bool on;

  /// Whether the lit tier flashes.
  final bool flashing;
}

/// A machine-status tower light: stacked colored tiers on a mounting base.
/// The first tier in [tiers] is drawn at the top.
class StackLight extends StatelessWidget {
  /// Creates a stack light.
  const StackLight({
    super.key,
    required this.tiers,
    this.width = 36,
    this.tierHeight = 30,
    this.label,
  });

  /// Tiers from top to bottom.
  final List<StackLightTier> tiers;

  /// Column width.
  final double width;

  /// Height of each tier.
  final double tierHeight;

  /// Optional label for the whole tower, for example the machine name.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return Semantics(
      container: true,
      label: label ?? 'Stack light',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: width * 0.8,
            height: 6,
            decoration: BoxDecoration(
              color: t.edgeDark,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ),
          for (final StackLightTier tier in tiers)
            Semantics(
              label: tier.label,
              value: !tier.on ? 'off' : (tier.flashing ? 'flashing' : 'on'),
              child: Flasher(
                active: tier.on && tier.flashing,
                halfPeriod: t.fastFlash,
                builder: (BuildContext context, bool phase) => CustomPaint(
                  size: Size(width, tierHeight),
                  painter: _TierPainter(t, tier.color, tier.on && phase),
                ),
              ),
            ),
          Container(width: width * 0.3, height: 22, color: t.fastener),
          Container(width: width * 1.2, height: 8, decoration: _base(t)),
        ],
      ),
    );
  }

  static BoxDecoration _base(IndustrialThemeData t) => BoxDecoration(
    color: t.panelRaised,
    border: Border.all(color: t.edgeDark),
    borderRadius: BorderRadius.circular(2),
  );
}

class _TierPainter extends CustomPainter {
  _TierPainter(this.t, this.color, this.on);
  final IndustrialThemeData t;
  final Color color;
  final bool on;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final Color base = on ? color : Color.lerp(t.lampOff, color, 0.22)!;
    if (on) {
      canvas.drawRect(
        r.inflate(4),
        Paint()
          ..color = color.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            Color.lerp(base, const Color(0xFF000000), 0.4)!,
            Color.lerp(base, const Color(0xFFFFFFFF), on ? 0.55 : 0.12)!,
            base,
            Color.lerp(base, const Color(0xFF000000), 0.5)!,
          ],
          stops: const <double>[0, 0.3, 0.6, 1],
        ).createShader(r),
    );
    // Fresnel ribs.
    final Paint rib = Paint()
      ..color = const Color(0xFF000000).withValues(alpha: 0.12)
      ..strokeWidth = 1;
    for (double x = 4; x < size.width; x += 5) {
      canvas.drawLine(Offset(x, 2), Offset(x, size.height - 2), rib);
    }
    canvas.drawLine(
      r.bottomLeft,
      r.bottomRight,
      Paint()
        ..color = t.edgeDark
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_TierPainter old) =>
      old.on != on || old.color != color || old.t != t;
}
