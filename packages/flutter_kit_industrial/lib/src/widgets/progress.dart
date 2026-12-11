import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// An LED bar-graph progress indicator.
///
/// With a [value] between 0 and 1 it lights that fraction of segments.
/// With a null value it is indeterminate and runs a chaser, which becomes
/// a steady half-lit pattern when reduced motion is requested.
class SegmentedProgressBar extends StatefulWidget {
  /// Creates a progress bar.
  const SegmentedProgressBar({
    super.key,
    this.value,
    this.segments = 20,
    this.height = 16,
    this.color,
    this.label,
    this.warningFrom,
    this.alarmFrom,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// Progress from 0 to 1, or null for indeterminate.
  final double? value;

  /// Number of LED segments.
  final int segments;

  /// Bar height.
  final double height;

  /// Lit segment color; defaults to the accent color.
  final Color? color;

  /// Caption and accessible label.
  final String? label;

  /// Fraction from which lit segments use the warning color (a load meter).
  final double? warningFrom;

  /// Fraction from which lit segments use the alarm color.
  final double? alarmFrom;

  @override
  State<SegmentedProgressBar> createState() => _SegmentedProgressBarState();
}

class _SegmentedProgressBarState extends State<SegmentedProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _chase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SegmentedProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool run =
        widget.value == null &&
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (run && !_chase.isAnimating) {
      _chase.repeat();
    } else if (!run && _chase.isAnimating) {
      _chase.stop();
    }
  }

  @override
  void dispose() {
    _chase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final double? v = widget.value;
    return Semantics(
      label: widget.label ?? 'Progress',
      value: v == null ? 'in progress' : '${(v * 100).round()}%',
      readOnly: true,
      child: ExcludeSemantics(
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
                    if (v != null)
                      Text(
                        '${(v * 100).round()}%',
                        style: t.valueStyle.copyWith(fontSize: 12),
                      ),
                  ],
                ),
              ),
            DecoratedBox(
              decoration: bevelDecoration(t, raised: false, color: t.screen),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: AnimatedBuilder(
                  animation: _chase,
                  builder: (BuildContext context, _) => CustomPaint(
                    size: Size(double.infinity, widget.height),
                    painter: _BarPainter(
                      t,
                      segments: widget.segments,
                      value: v,
                      chase: _chase.value,
                      color: widget.color ?? t.accent,
                      warningFrom: widget.warningFrom,
                      alarmFrom: widget.alarmFrom,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(
    this.t, {
    required this.segments,
    required this.value,
    required this.chase,
    required this.color,
    required this.warningFrom,
    required this.alarmFrom,
  });

  final IndustrialThemeData t;
  final int segments;
  final double? value;
  final double chase;
  final Color color;
  final double? warningFrom;
  final double? alarmFrom;

  @override
  void paint(Canvas canvas, Size size) {
    const double gap = 2;
    final double w = (size.width - gap * (segments - 1)) / segments;
    final int head = (chase * (segments + 4)).floor() - 2;
    for (int i = 0; i < segments; i++) {
      final double f = (i + 0.5) / segments;
      final bool lit = value != null
          ? f <= value!
          : (i - head).abs() <= 2 || (chase == 0 && i.isEven);
      Color c = color;
      if (alarmFrom != null && f >= alarmFrom!) {
        c = t.alarm;
      } else if (warningFrom != null && f >= warningFrom!) {
        c = t.warning;
      }
      final Rect r = Rect.fromLTWH(i * (w + gap), 0, w, size.height);
      canvas.drawRect(r, Paint()..color = lit ? c : c.withValues(alpha: 0.1));
      if (lit) {
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.top, r.width, r.height * 0.35),
          Paint()..color = const Color(0x33FFFFFF),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.value != value ||
      old.chase != chase ||
      old.color != color ||
      old.t != t ||
      old.segments != segments;
}
