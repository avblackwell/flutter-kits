import 'package:flutter/widgets.dart';

import '../painting/mono_painting.dart';
import '../painting/mono_pattern.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';

/// A framed horizontal progress bar.
///
/// With a [value] between 0 and 1 it fills from the left with [fillPattern].
/// With a null value it shows moving diagonal stripes (a "barber pole").
/// The stripes hold still when the platform asks to reduce motion.
class MonoProgressBar extends StatefulWidget {
  /// Creates a progress bar.
  const MonoProgressBar({
    super.key,
    this.value,
    this.height = 12,
    this.fillPattern = MonoPattern.gray75,
    this.semanticLabel,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// Fraction complete, or null when the duration is unknown.
  final double? value;

  /// Height of the bar.
  final double height;

  /// Pattern for the completed portion.
  final MonoPattern fillPattern;

  /// Label read by screen readers.
  final String? semanticLabel;

  @override
  State<MonoProgressBar> createState() => _MonoProgressBarState();
}

class _MonoProgressBarState extends State<MonoProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(MonoProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bool animate =
        widget.value == null &&
        !reduceMotion &&
        TickerMode.valuesOf(context).enabled;
    if (animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final double? value = widget.value;
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _ProgressPainter(
              theme: theme,
              value: value,
              fillPattern: widget.fillPattern,
              phase: _controller,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter({
    required this.theme,
    required this.value,
    required this.fillPattern,
    required this.phase,
  }) : super(repaint: phase);

  final MonoThemeData theme;
  final double? value;
  final MonoPattern fillPattern;
  final Animation<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final double px = theme.pixel;
    final double s = theme.stroke;
    MonoPainting.fill(canvas, r, theme.paper);
    final Rect inner = r.deflate(s);
    if (value == null) {
      final double shift = (phase.value * 8).floorToDouble() * px;
      MonoPainting.fillPattern(
        canvas,
        inner,
        MonoPattern.diagonal,
        ink: theme.ink,
        paper: theme.paper,
        pixel: px,
        origin: Offset(shift, 0),
      );
    } else {
      final double w = ((inner.width * value!) / px).roundToDouble() * px;
      final Rect done = Rect.fromLTWH(inner.left, inner.top, w, inner.height);
      MonoPainting.fillPattern(
        canvas,
        done,
        fillPattern,
        ink: theme.ink,
        paper: theme.paper,
        pixel: px,
      );
      if (w > 0 && w < inner.width) {
        MonoPainting.fill(
          canvas,
          Rect.fromLTWH(done.right - px, inner.top, px, inner.height),
          theme.ink,
        );
      }
    }
    MonoPainting.frame(canvas, r, theme.ink, s);
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      old.theme != theme ||
      old.value != value ||
      old.fillPattern != fillPattern ||
      old.phase != phase;
}

/// A small spinning "busy" indicator: a dithered disc with a rotating
/// wedge, stepped in eighths to keep the one-bit feel.
class MonoBusyIndicator extends StatefulWidget {
  /// Creates a busy indicator.
  const MonoBusyIndicator({
    super.key,
    this.size = 16,
    this.semanticLabel = 'Busy',
  });

  /// Diameter in logical pixels.
  final double size;

  /// Label read by screen readers.
  final String semanticLabel;

  @override
  State<MonoBusyIndicator> createState() => _MonoBusyIndicatorState();
}

class _MonoBusyIndicatorState extends State<MonoBusyIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _controller.stop();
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
    final MonoThemeData theme = MonoTheme.of(context);
    return Semantics(
      label: widget.semanticLabel,
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _BusyPainter(theme, _controller),
      ),
    );
  }
}

class _BusyPainter extends CustomPainter {
  _BusyPainter(this.theme, this.phase) : super(repaint: phase);

  final MonoThemeData theme;
  final Animation<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final Paint ink = Paint()
      ..color = theme.ink
      ..isAntiAlias = false;
    MonoPainting.circle(canvas, r, theme.paper);
    canvas.save();
    canvas.clipPath(Path()..addOval(r));
    MonoPainting.fillPattern(
      canvas,
      r,
      MonoPattern.gray50,
      ink: theme.ink,
      paper: theme.paper,
      pixel: theme.pixel,
    );
    canvas.restore();
    final double step = (phase.value * 8).floorToDouble();
    const double eighth = 3.141592653589793 / 4;
    canvas.drawArc(r, step * eighth, eighth * 2, true, ink);
    MonoPainting.circle(canvas, r, theme.ink, strokeWidth: theme.stroke);
  }

  @override
  bool shouldRepaint(_BusyPainter old) =>
      old.theme != theme || old.phase != phase;
}
