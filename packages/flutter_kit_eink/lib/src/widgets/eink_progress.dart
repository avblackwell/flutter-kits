import 'package:flutter/widgets.dart';

import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';

/// A progress bar: a hairline box filled with solid ink.
///
/// With a null [value] it shows a static diagonal hatch rather than a moving
/// stripe: e-ink panels redraw too slowly for indeterminate motion, and a
/// still pattern avoids constant refreshes.
class EinkProgressBar extends StatelessWidget {
  /// Creates a progress bar for [value] in 0..1, or null for indeterminate.
  const EinkProgressBar({
    super.key,
    this.value,
    this.label,
    this.height = 10,
    this.showPercent = false,
  });

  /// Fraction complete, or null when unknown.
  final double? value;

  /// Accessible name, for example "Downloading book".
  final String? label;

  /// Bar height.
  final double height;

  /// Prints the percentage after the bar.
  final bool showPercent;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final double? v = value?.clamp(0.0, 1.0);
    final String? percent = v == null ? null : '${(v * 100).round()}%';
    final Widget bar = SizedBox(
      height: height,
      child: CustomPaint(
        painter: _BarPainter(
          value: v,
          ink: theme.ink,
          paper: theme.paper,
          hairline: theme.hairlineWidth,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
    return Semantics(
      container: true,
      label: label,
      value: percent ?? 'In progress',
      child: ExcludeSemantics(
        child: showPercent && percent != null
            ? Row(
                children: <Widget>[
                  Expanded(child: bar),
                  SizedBox(width: theme.unit),
                  SizedBox(
                    width: 40,
                    child: Text(
                      percent,
                      textAlign: TextAlign.end,
                      style: theme.typography.caption.copyWith(
                        color: theme.ink,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : bar,
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.value,
    required this.ink,
    required this.paper,
    required this.hairline,
    required this.rtl,
  });

  final double? value;
  final Color ink;
  final Color paper;
  final double hairline;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Offset.zero & size;
    canvas.drawRect(box, Paint()..color = paper);
    final fill = Paint()..color = ink;
    final double? v = value;
    if (v != null) {
      final double w = size.width * v;
      canvas.drawRect(
        rtl
            ? Rect.fromLTWH(size.width - w, 0, w, size.height)
            : Rect.fromLTWH(0, 0, w, size.height),
        fill,
      );
    } else {
      canvas
        ..save()
        ..clipRect(box);
      final hatch = Paint()
        ..color = ink
        ..strokeWidth = hairline;
      for (double x = -size.height; x < size.width + size.height; x += 6) {
        canvas.drawLine(
          Offset(x, size.height),
          Offset(x + size.height, 0),
          hatch,
        );
      }
      canvas.restore();
    }
    canvas.drawRect(
      box.deflate(hairline / 2),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = hairline,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.value != value ||
      old.ink != ink ||
      old.paper != paper ||
      old.rtl != rtl ||
      old.hairline != hairline;
}

/// A row of square page markers with a folio such as "4 / 12", for paged
/// content.
class EinkPageIndicator extends StatelessWidget {
  /// Shows page [current] (zero-based) of [count].
  const EinkPageIndicator({
    super.key,
    required this.current,
    required this.count,
    this.maxMarkers = 12,
  }) : assert(count > 0),
       assert(current >= 0 && current < count);

  /// Zero-based current page.
  final int current;

  /// Total pages.
  final int count;

  /// Above this many pages only the folio is shown.
  final int maxMarkers;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final String folio = '${current + 1} / $count';
    return Semantics(
      label: 'Page ${current + 1} of $count',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (count <= maxMarkers)
            for (var i = 0; i < count; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == current ? theme.ink : theme.paper,
                    border: Border.all(
                      color: theme.ink,
                      width: theme.hairlineWidth,
                    ),
                  ),
                ),
              ),
          SizedBox(width: theme.unit),
          Text(
            folio,
            style: theme.typography.caption.copyWith(color: theme.faintInk),
          ),
        ],
      ),
    );
  }
}
