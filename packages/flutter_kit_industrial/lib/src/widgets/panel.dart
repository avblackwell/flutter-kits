import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// A metal panel plate with bevelled edges and optional corner screws.
class IndustrialPanel extends StatelessWidget {
  /// Creates a panel.
  const IndustrialPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.screws = true,
    this.raised = true,
    this.color,
  });

  /// Panel contents.
  final Widget child;

  /// Space between the edge and [child].
  final EdgeInsetsGeometry padding;

  /// Whether to draw screws in the corners.
  final bool screws;

  /// Raised plate (true) or recessed well (false).
  final bool raised;

  /// Overrides the plate color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return DecoratedBox(
      decoration: bevelDecoration(
        t,
        raised: raised,
        color: color ?? (raised ? t.panel : t.panelSunken),
      ),
      child: CustomPaint(
        foregroundPainter: screws ? _ScrewsPainter(t) : null,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _ScrewsPainter extends CustomPainter {
  _ScrewsPainter(this.t);
  final IndustrialThemeData t;

  @override
  void paint(Canvas canvas, Size size) {
    const double inset = 8;
    const double r = 3.2;
    for (final (int i, Offset o) in <Offset>[
      const Offset(inset, inset),
      Offset(size.width - inset, inset),
      Offset(inset, size.height - inset),
      Offset(size.width - inset, size.height - inset),
    ].indexed) {
      paintScrew(canvas, o, r, t, angle: 0.4 + i * 0.9);
    }
  }

  @override
  bool shouldRepaint(_ScrewsPainter old) => old.t != t;
}

/// A titled group on a panel, like an engraved legend above a set of
/// controls. Exposed to assistive technology as a header plus content.
class PanelSection extends StatelessWidget {
  /// Creates a section.
  const PanelSection({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  /// Section title, shown in upper case.
  final String title;

  /// Optional widget aligned to the right of the title.
  final Widget? trailing;

  /// Section contents.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(title.toUpperCase(), style: t.titleStyle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: t.edgeDark),
                    bottom: BorderSide(
                      color: t.edgeLight.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 10),
              trailing!,
            ],
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

/// An engraved legend plate, used to label a control or a group of them.
class Nameplate extends StatelessWidget {
  /// Creates a nameplate.
  const Nameplate(this.text, {super.key, this.color});

  /// Legend text, shown in upper case.
  final String text;

  /// Plate color. Defaults to a dark plate on light themes and vice versa.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final Color plate = color ?? t.hazardDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: plate,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: t.edgeDark),
      ),
      child: Text(
        text.toUpperCase(),
        textAlign: TextAlign.center,
        style: t.labelStyle.copyWith(color: t.onColor(plate)),
      ),
    );
  }
}

/// A strip of diagonal hazard markings, for example around a safety control
/// or along the edge of a critical alarm. Decorative; excluded from semantics.
class HazardStripe extends StatelessWidget {
  /// Creates a hazard stripe.
  const HazardStripe({
    super.key,
    this.height = 12,
    this.width,
    this.stripe = 8,
  });

  /// Strip height.
  final double height;

  /// Strip width; expands to fill when null.
  final double? width;

  /// Width of each stripe.
  final double stripe;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: width ?? double.infinity,
        child: CustomPaint(painter: _HazardPainter(t, stripe)),
      ),
    );
  }
}

class _HazardPainter extends CustomPainter {
  _HazardPainter(this.t, this.stripe);
  final IndustrialThemeData t;
  final double stripe;

  @override
  void paint(Canvas canvas, Size size) =>
      paintHazardStripes(canvas, Offset.zero & size, t, stripe: stripe);

  @override
  bool shouldRepaint(_HazardPainter old) => old.t != t || old.stripe != stripe;
}
