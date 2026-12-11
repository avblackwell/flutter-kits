import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../foundation/process_limits.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// One line on a [TrendChart].
@immutable
class TrendSeries {
  /// Creates a series.
  const TrendSeries({
    required this.label,
    required this.values,
    this.color,
    this.dashed = false,
  });

  /// Series name, used in the legend and semantics.
  final String label;

  /// Evenly spaced samples, oldest first. Null or non-finite entries are
  /// gaps (bad quality) and break the line.
  final List<double?> values;

  /// Line color. The first series defaults to screen ink, later ones to the
  /// accent color.
  final Color? color;

  /// Draw dashed, for example for a setpoint.
  final bool dashed;
}

/// A strip-chart style trend: a dark screen with a grid, dashed limit lines,
/// one or more series and the latest value tag at the right edge.
///
/// The y range is fixed by [min] and [max] so the operator's eye can learn
/// where "normal" sits; samples outside the range are clipped.
class TrendChart extends StatelessWidget {
  /// Creates a trend chart.
  const TrendChart({
    super.key,
    required this.series,
    required this.min,
    required this.max,
    this.limits = ProcessLimits.none,
    this.label,
    this.unit,
    this.fractionDigits = 1,
    this.horizontalDivisions = 4,
    this.verticalDivisions = 6,
    this.height = 180,
    this.compact = false,
    this.timeLabel,
  }) : assert(min < max);

  /// The series to plot; the first is the primary process value.
  final List<TrendSeries> series;

  /// Y-axis minimum.
  final double min;

  /// Y-axis maximum.
  final double max;

  /// Limit lines to draw.
  final ProcessLimits limits;

  /// Chart caption and accessible label.
  final String? label;

  /// Engineering unit.
  final String? unit;

  /// Decimals for axis and latest-value labels.
  final int fractionDigits;

  /// Grid rows.
  final int horizontalDivisions;

  /// Grid columns.
  final int verticalDivisions;

  /// Chart height.
  final double height;

  /// A sparkline variant with no axes, legend or caption.
  final bool compact;

  /// Text under the time axis, for example "Last 10 min".
  final String? timeLabel;

  String _summary() {
    if (series.isEmpty) return 'no data';
    final List<double> v = series.first.values
        .whereType<double>()
        .where((double x) => x.isFinite)
        .toList();
    if (v.isEmpty) return 'no data';
    final String u = unit == null ? '' : ' $unit';
    String f(double x) => x.toStringAsFixed(fractionDigits);
    return 'latest ${f(v.last)}$u, minimum ${f(v.reduce(math.min))}$u, '
        'maximum ${f(v.reduce(math.max))}$u';
  }

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final Widget chart = RepaintBoundary(
      child: CustomPaint(
        size: Size(double.infinity, height),
        painter: _TrendPainter(
          t,
          series: series,
          min: min,
          max: max,
          limits: limits,
          fractionDigits: fractionDigits,
          hDiv: horizontalDivisions,
          vDiv: verticalDivisions,
          compact: compact,
        ),
      ),
    );
    return Semantics(
      label: label ?? 'Trend',
      value: _summary(),
      readOnly: true,
      container: true,
      child: ExcludeSemantics(
        child: compact
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: t.screen,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: chart,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (label != null || series.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Wrap(
                        spacing: 14,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          if (label != null)
                            Text(
                              '${label!.toUpperCase()}${unit == null ? '' : '  ($unit)'}',
                              style: t.labelStyle,
                            ),
                          for (final (int i, TrendSeries s) in series.indexed)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                    vertical: 3,
                                  ),
                                  color: t.screen,
                                  child: Container(
                                    width: 14,
                                    height: 3,
                                    color: _colorFor(t, i, s),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  s.label,
                                  style: t.labelStyle.copyWith(
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  DecoratedBox(
                    decoration: bevelDecoration(
                      t,
                      raised: false,
                      color: t.screen,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: chart,
                    ),
                  ),
                  if (timeLabel != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        timeLabel!,
                        textAlign: TextAlign.end,
                        style: t.labelStyle,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

Color _colorFor(IndustrialThemeData t, int i, TrendSeries s) =>
    s.color ?? (i == 0 ? t.screenInk : t.accent);

class _TrendPainter extends CustomPainter {
  _TrendPainter(
    this.t, {
    required this.series,
    required this.min,
    required this.max,
    required this.limits,
    required this.fractionDigits,
    required this.hDiv,
    required this.vDiv,
    required this.compact,
  });

  final IndustrialThemeData t;
  final List<TrendSeries> series;
  final double min;
  final double max;
  final ProcessLimits limits;
  final int fractionDigits;
  final int hDiv;
  final int vDiv;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final double axisW = compact ? 0 : 44;
    final double tagW = compact ? 0 : 52;
    final Rect plot = Rect.fromLTRB(
      axisW,
      compact ? 2 : 8,
      size.width - tagW,
      size.height - (compact ? 2 : 8),
    );
    double y(double v) => plot.bottom - plot.height * ((v - min) / (max - min));
    final Color gridColor = t.screenInk.withValues(alpha: 0.12);
    final TextStyle axisStyle = t.labelStyle.copyWith(
      fontSize: 9,
      letterSpacing: 0,
      color: t.screenInk.withValues(alpha: 0.6),
    );

    if (!compact) {
      final Paint grid = Paint()
        ..color = gridColor
        ..strokeWidth = 1;
      for (int i = 0; i <= hDiv; i++) {
        final double v = min + (max - min) * i / hDiv;
        canvas.drawLine(
          Offset(plot.left, y(v)),
          Offset(plot.right, y(v)),
          grid,
        );
        final TextPainter tp = TextPainter(
          text: TextSpan(
            text: v.toStringAsFixed(fractionDigits),
            style: axisStyle,
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(axisW - tp.width - 6, y(v) - tp.height / 2));
        tp.dispose();
      }
      for (int i = 0; i <= vDiv; i++) {
        final double x = plot.left + plot.width * i / vDiv;
        canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), grid);
      }
    }

    void dashedH(double v, Color color) {
      if (v < min || v > max) return;
      final Paint p = Paint()
        ..color = color
        ..strokeWidth = 1.2;
      for (double x = plot.left; x < plot.right; x += 8) {
        canvas.drawLine(
          Offset(x, y(v)),
          Offset(math.min(x + 4, plot.right), y(v)),
          p,
        );
      }
    }

    if (limits.lowLow case final double v) dashedH(v, t.alarm);
    if (limits.low case final double v) dashedH(v, t.warning);
    if (limits.high case final double v) dashedH(v, t.warning);
    if (limits.highHigh case final double v) dashedH(v, t.alarm);

    canvas
      ..save()
      ..clipRect(plot.inflate(1));
    for (final (int si, TrendSeries s) in series.indexed) {
      final int n = s.values.length;
      if (n == 0) continue;
      final Color color = _colorFor(t, si, s);
      final Paint line = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = si == 0 ? 1.8 : 1.4
        ..strokeJoin = StrokeJoin.round;
      final double dx = n == 1 ? 0 : plot.width / (n - 1);
      Path path = Path();
      bool open = false;
      for (int i = 0; i < n; i++) {
        final double? v = s.values[i];
        if (v == null || !v.isFinite) {
          open = false;
          continue;
        }
        final Offset p = Offset(
          plot.left + dx * i,
          y(v.clamp(min - (max - min), max + (max - min))),
        );
        if (!open) {
          path.moveTo(p.dx, p.dy);
          open = true;
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      if (s.dashed) path = _dash(path, 6, 4);
      canvas.drawPath(path, line);
    }
    canvas.restore();

    // Latest-value tag for the primary series.
    if (series.isNotEmpty) {
      final List<double?> v = series.first.values;
      final int last = v.lastIndexWhere((double? x) => x != null && x.isFinite);
      if (last >= 0) {
        final double lv = v[last]!;
        final LimitState state = limits.evaluate(lv);
        final Color c = t.limitColor(state) ?? _colorFor(t, 0, series.first);
        final double dx = v.length == 1 ? 0 : plot.width / (v.length - 1);
        final Offset p = Offset(plot.left + dx * last, y(lv.clamp(min, max)));
        canvas.drawCircle(p, compact ? 2 : 3, Paint()..color = c);
        if (!compact) {
          final TextPainter tp = TextPainter(
            text: TextSpan(
              text: lv.toStringAsFixed(fractionDigits),
              style: t.valueStyle.copyWith(fontSize: 11, color: t.onColor(c)),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          final Rect tag = Rect.fromLTWH(
            plot.right + 4,
            (p.dy - tp.height / 2 - 2).clamp(0, size.height - tp.height - 4),
            tagW - 6,
            tp.height + 4,
          );
          canvas
            ..drawPath(
              Path()
                ..moveTo(plot.right, p.dy)
                ..lineTo(tag.left, tag.top)
                ..lineTo(tag.left, tag.bottom)
                ..close(),
              Paint()..color = c,
            )
            ..drawRect(tag, Paint()..color = c);
          tp.paint(canvas, Offset(tag.left + 3, tag.top + 2));
          tp.dispose();
        }
      }
    }
  }

  static Path _dash(Path source, double on, double off) {
    final Path out = Path();
    for (final PathMetric m in source.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        out.addPath(m.extractPath(d, math.min(d + on, m.length)), Offset.zero);
        d += on + off;
      }
    }
    return out;
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      !listEquals(old.series, series) ||
      old.t != t ||
      old.min != min ||
      old.max != max ||
      old.limits != limits ||
      old.compact != compact ||
      old.hDiv != hDiv ||
      old.vDiv != vDiv;
}
