import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundation/pixel_decoration.dart';
import '../foundation/pixel_icon.dart';
import '../foundation/pixel_interaction.dart';
import '../theme/pixel_theme.dart';

/// Paints a sunken bar track with a blocky fill.
class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.theme,
    required this.fraction,
    required this.color,
    this.ghostFraction = 0,
    this.ghostColor,
    this.segmented = true,
    this.marquee,
  });

  final PixelThemeData theme;
  final double fraction;
  final Color color;
  final double ghostFraction;
  final Color? ghostColor;
  final bool segmented;

  /// For indeterminate bars: the animation phase from 0 to 1.
  final double? marquee;

  @override
  void paint(Canvas canvas, Size size) {
    final double p = theme.pixelSize;
    PixelDecoration.fromTheme(theme, bevel: PixelBevel.sunken)
        .createBoxPainter()
        .paint(canvas, Offset.zero, ImageConfiguration(size: size));
    final Rect inner = (Offset.zero & size).deflate(p * 2);
    if (inner.isEmpty) {
      return;
    }
    final Paint paint = Paint()..isAntiAlias = false;

    if (marquee != null) {
      // Three blocks that sweep across and wrap around.
      final double block = p * 4;
      final double span = inner.width + block * 3;
      final double start = inner.left - block * 3 + marquee! * span;
      paint.color = color;
      canvas.save();
      canvas.clipRect(inner);
      for (int i = 0; i < 3; i++) {
        final double x = _snap(start + i * (block + p), p);
        canvas.drawRect(
          Rect.fromLTWH(x, inner.top, block, inner.height),
          paint,
        );
      }
      canvas.restore();
      return;
    }

    void fillTo(double f, Color c) {
      final double right = inner.left + _snap(inner.width * f.clamp(0, 1), p);
      paint.color = c;
      if (!segmented) {
        canvas.drawRect(
          Rect.fromLTRB(inner.left, inner.top, right, inner.bottom),
          paint,
        );
        return;
      }
      for (double x = inner.left; x < right; x += p * 3) {
        final double w = math.min(p * 2, right - x);
        canvas.drawRect(Rect.fromLTWH(x, inner.top, w, inner.height), paint);
      }
    }

    if (ghostColor != null && ghostFraction > fraction) {
      fillTo(ghostFraction, ghostColor!);
    }
    fillTo(fraction, color);
    // A one-pixel shine along the top of the fill.
    final double right =
        inner.left + _snap(inner.width * fraction.clamp(0, 1), p);
    if (right > inner.left && inner.height > p * 2) {
      paint.color = const Color(0x55FFFFFF);
      if (segmented) {
        for (double x = inner.left; x < right; x += p * 3) {
          canvas.drawRect(
            Rect.fromLTWH(x, inner.top, math.min(p * 2, right - x), p),
            paint,
          );
        }
      } else {
        canvas.drawRect(
          Rect.fromLTRB(inner.left, inner.top, right, inner.top + p),
          paint,
        );
      }
    }
  }

  static double _snap(double v, double p) => (v / p).floorToDouble() * p;

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.fraction != fraction ||
      old.ghostFraction != ghostFraction ||
      old.color != color ||
      old.ghostColor != ghostColor ||
      old.marquee != marquee ||
      old.segmented != segmented ||
      old.theme != theme;
}

/// A blocky progress bar. Pass a null [value] for an indeterminate,
/// sweeping loading bar.
class PixelProgressBar extends StatefulWidget {
  /// Creates a progress bar.
  const PixelProgressBar({
    super.key,
    required this.value,
    this.color,
    this.segmented = true,
    this.height,
    this.semanticLabel,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// Progress from 0 to 1, or null when indeterminate.
  final double? value;

  /// Fill color. Defaults to [PixelThemeData.secondary].
  final Color? color;

  /// Whether the fill is drawn as separate blocks.
  final bool segmented;

  /// Height in logical pixels. Defaults to eight art pixels.
  final double? height;

  /// What is progressing, for screen readers.
  final String? semanticLabel;

  @override
  State<PixelProgressBar> createState() => _PixelProgressBarState();
}

class _PixelProgressBarState extends State<PixelProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _marquee = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PixelProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.value == null && !reduceMotion) {
      if (!_marquee.isAnimating) {
        _marquee.repeat();
      }
    } else {
      _marquee.stop();
    }
  }

  @override
  void dispose() {
    _marquee.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final double? value = widget.value;
    return Semantics(
      label: widget.semanticLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: SizedBox(
        height: widget.height ?? theme.px(8),
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _marquee,
          builder: (BuildContext context, Widget? child) {
            return CustomPaint(
              painter: _BarPainter(
                theme: theme,
                fraction: value ?? 0,
                color: widget.color ?? theme.secondary,
                segmented: widget.segmented,
                marquee: value == null
                    ? (const PixelSteppedCurve(24).transform(_marquee.value))
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A labeled health bar that changes color as it empties and leaves a
/// draining "damage trail" when it drops.
class PixelHealthBar extends StatefulWidget {
  /// Creates a health bar showing [value] out of [max].
  const PixelHealthBar({
    super.key,
    required this.value,
    required this.max,
    this.label = 'HP',
    this.showNumbers = true,
    this.color,
    this.trailDelay = const Duration(milliseconds: 350),
    this.trailDuration = const Duration(milliseconds: 500),
  }) : assert(max > 0),
       assert(value >= 0 && value <= max);

  /// Current amount.
  final double value;

  /// Maximum amount.
  final double max;

  /// Short label shown before the bar, such as "HP" or "MP".
  final String label;

  /// Whether to show "value/max" after the bar.
  final bool showNumbers;

  /// A fixed fill color. When null the bar uses success, warning or danger
  /// depending on how full it is.
  final Color? color;

  /// How long the damage trail waits before draining.
  final Duration trailDelay;

  /// How long the damage trail takes to drain.
  final Duration trailDuration;

  @override
  State<PixelHealthBar> createState() => _PixelHealthBarState();
}

class _PixelHealthBarState extends State<PixelHealthBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _trail = AnimationController(vsync: this);
  double _trailFrom = 0;
  double _trailTo = 0;

  double get _fraction => widget.value / widget.max;

  double _delayShare = 0;

  /// The trail's current position, as a fraction of [PixelHealthBar.max].
  double get _ghost {
    final double raw = _trail.value;
    final double drain = raw <= _delayShare
        ? 0
        : (raw - _delayShare) / (1 - _delayShare);
    return _trailFrom +
        (_trailTo - _trailFrom) *
            const PixelSteppedCurve(8).transform(drain.clamp(0, 1));
  }

  @override
  void initState() {
    super.initState();
    _trailFrom = _trailTo = _fraction;
    _trail.value = 1;
  }

  @override
  void didUpdateWidget(PixelHealthBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final double next = _fraction;
    final double oldFraction = oldWidget.value / oldWidget.max;
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (next < oldFraction && !reduceMotion) {
      _trailFrom = math.max(_ghost, oldFraction);
      _trailTo = next;
      final Duration total = widget.trailDelay + widget.trailDuration;
      _delayShare =
          widget.trailDelay.inMicroseconds / math.max(1, total.inMicroseconds);
      _trail
        ..duration = total
        ..value = 0;
      _trail.animateTo(1).ignore();
    } else {
      _trailFrom = _trailTo = next;
      _trail.value = 1;
    }
  }

  @override
  void dispose() {
    _trail.dispose();
    super.dispose();
  }

  Color _colorFor(PixelThemeData theme, double f) {
    if (widget.color != null) {
      return widget.color!;
    }
    if (f > 0.5) {
      return theme.success;
    }
    if (f > 0.25) {
      return theme.warning;
    }
    return theme.danger;
  }

  String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final double f = _fraction;
    return Semantics(
      label: widget.label,
      value: '${_num(widget.value)} of ${_num(widget.max)}',
      excludeSemantics: true,
      child: Row(
        children: <Widget>[
          Text(
            widget.label,
            style: theme.labelStyle.copyWith(color: theme.text),
          ),
          SizedBox(width: theme.px(2)),
          Expanded(
            child: SizedBox(
              height: theme.px(8),
              child: AnimatedBuilder(
                animation: _trail,
                builder: (BuildContext context, Widget? child) {
                  return CustomPaint(
                    painter: _BarPainter(
                      theme: theme,
                      fraction: f,
                      color: _colorFor(theme, f),
                      ghostFraction: _ghost,
                      ghostColor: theme.text,
                      segmented: false,
                    ),
                  );
                },
              ),
            ),
          ),
          if (widget.showNumbers) ...<Widget>[
            SizedBox(width: theme.px(2)),
            Text(
              '${_num(widget.value)}/${_num(widget.max)}',
              style: theme.labelStyle.copyWith(color: theme.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// A row of hearts showing health in half-heart steps.
class PixelHeartMeter extends StatelessWidget {
  /// Creates a heart meter showing [value] hearts out of [maxHearts].
  const PixelHeartMeter({
    super.key,
    required this.value,
    required this.maxHearts,
    this.color,
    this.semanticLabel = 'Health',
  }) : assert(maxHearts > 0),
       assert(value >= 0 && value <= maxHearts);

  /// Filled hearts, rounded to the nearest half.
  final double value;

  /// Total number of heart containers.
  final int maxHearts;

  /// Heart color. Defaults to [PixelThemeData.danger].
  final Color? color;

  /// Label for screen readers.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final Color c = color ?? theme.danger;
    final double halves = (value * 2).roundToDouble();
    return Semantics(
      label: semanticLabel,
      value: '${halves / 2} of $maxHearts hearts',
      excludeSemantics: true,
      child: Wrap(
        spacing: theme.px(1),
        runSpacing: theme.px(1),
        children: <Widget>[
          for (int i = 0; i < maxHearts; i++)
            _Heart(
              fill: (halves - i * 2).clamp(0, 2) / 2,
              color: c,
              empty: theme.textMuted,
            ),
        ],
      ),
    );
  }
}

class _Heart extends StatelessWidget {
  const _Heart({required this.fill, required this.color, required this.empty});

  final double fill;
  final Color color;
  final Color empty;

  @override
  Widget build(BuildContext context) {
    final Widget full = PixelIcon(PixelIcons.heart, color: color);
    if (fill >= 1) {
      return full;
    }
    return Stack(
      children: <Widget>[
        PixelIcon(PixelIcons.heartEmpty, color: empty),
        if (fill > 0)
          ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: fill,
              child: full,
            ),
          ),
      ],
    );
  }
}
