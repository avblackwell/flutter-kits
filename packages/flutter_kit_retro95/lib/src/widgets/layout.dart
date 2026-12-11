import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../foundation/bevel.dart';
import '../theme/retro95_theme.dart';

/// An etched frame with a caption, used to group related controls.
class Retro95GroupBox extends StatelessWidget {
  /// Creates a group box.
  const Retro95GroupBox({
    super.key,
    required this.label,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(10, 14, 10, 10),
  });

  /// The caption drawn over the top edge.
  final String label;

  /// The grouped content.
  final Widget child;

  /// Space between the frame and [child].
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    return Semantics(
      container: true,
      label: label,
      explicitChildNodes: true,
      child: Stack(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Retro95Bevel(
              style: Retro95BevelStyle.etched,
              padding: padding,
              child: child,
            ),
          ),
          Positioned(
            left: 8,
            top: 0,
            child: ExcludeSemantics(
              child: ColoredBox(
                color: theme.face,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Retro95Label(child: Text(label)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A two-tone etched separator line.
class Retro95Divider extends StatelessWidget {
  /// Creates a horizontal separator.
  const Retro95Divider({super.key, this.axis = Axis.horizontal, this.margin});

  /// Direction of the line.
  final Axis axis;

  /// Space around the line. Defaults to 4px on the cross axis.
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final bool h = axis == Axis.horizontal;
    Widget line(Color c) => SizedBox(
      width: h ? null : 1,
      height: h ? 1 : null,
      child: ColoredBox(color: c),
    );
    final List<Widget> lines = <Widget>[
      line(theme.shadow),
      line(theme.highlight),
    ];
    return Padding(
      padding:
          margin ??
          (h
              ? const EdgeInsets.symmetric(vertical: 4)
              : const EdgeInsets.symmetric(horizontal: 4)),
      child: h
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: lines,
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: lines,
            ),
    );
  }
}

/// One pane of a [Retro95StatusBar].
class Retro95StatusField extends StatelessWidget {
  /// Creates a status pane. Set [flex] to share the remaining width, or leave
  /// it null and give [width].
  const Retro95StatusField({
    super.key,
    required this.child,
    this.flex,
    this.width,
  });

  /// The pane content, usually a [Text].
  final Widget child;

  /// Flex factor within the bar. Null means fixed [width] or intrinsic size.
  final int? flex;

  /// Fixed width when [flex] is null.
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Retro95Bevel(
      style: Retro95BevelStyle.sunkenThin,
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      child: Retro95Label(
        child: DefaultTextStyle.merge(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: child,
        ),
      ),
    );
  }
}

/// A row of sunken [Retro95StatusField] panes at the bottom of a window.
class Retro95StatusBar extends StatelessWidget {
  /// Creates a status bar.
  const Retro95StatusBar({super.key, required this.fields});

  /// The panes, left to right.
  final List<Retro95StatusField> fields;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      role: SemanticsRole.status,
      container: true,
      child: Row(
        children: <Widget>[
          for (int i = 0; i < fields.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 2),
            if (fields[i].flex != null)
              Expanded(flex: fields[i].flex!, child: fields[i])
            else if (fields[i].width != null)
              SizedBox(width: fields[i].width, child: fields[i])
            else
              fields[i],
          ],
        ],
      ),
    );
  }
}

/// A segmented "blocks" progress bar.
class Retro95ProgressBar extends StatelessWidget {
  /// Creates a progress bar for [value] in the range 0..1.
  const Retro95ProgressBar({
    super.key,
    required this.value,
    this.height = 20,
    this.semanticLabel,
    this.showPercentage = false,
  }) : assert(value >= 0 && value <= 1);

  /// Fraction complete, 0..1.
  final double value;

  /// Overall height.
  final double height;

  /// Accessible name, e.g. "Copying files".
  final String? semanticLabel;

  /// Draw a centred percentage instead of blocks (continuous fill).
  final bool showPercentage;

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final int percent = (value * 100).round();
    return Semantics(
      role: SemanticsRole.progressBar,
      label: semanticLabel,
      value: '$percent',
      minValue: '0',
      maxValue: '100',
      child: SizedBox(
        height: height,
        child: Retro95Bevel(
          style: Retro95BevelStyle.sunkenThin,
          padding: const EdgeInsets.all(1),
          child: CustomPaint(
            painter: _ProgressPainter(
              value: value,
              color: theme.selection,
              textColor: theme.text,
              invertedTextColor: theme.selectionText,
              textStyle: theme.textStyle,
              continuous: showPercentage,
              label: '$percent%',
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter({
    required this.value,
    required this.color,
    required this.textColor,
    required this.invertedTextColor,
    required this.textStyle,
    required this.continuous,
    required this.label,
  });

  final double value;
  final Color color;
  final Color textColor;
  final Color invertedTextColor;
  final TextStyle textStyle;
  final bool continuous;
  final String label;

  static const double _block = 8;
  static const double _gap = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = color
      ..isAntiAlias = false;
    final double filled = (size.width * value).floorToDouble();
    if (!continuous) {
      for (double x = 0; x + _block <= filled + _gap; x += _block + _gap) {
        final double w = (x + _block > size.width) ? size.width - x : _block;
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), p);
      }
      return;
    }
    canvas.drawRect(Rect.fromLTWH(0, 0, filled, size.height), p);
    TextPainter painterFor(Color c) => TextPainter(
      text: TextSpan(
        text: label,
        style: textStyle.copyWith(color: c),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final TextPainter dark = painterFor(textColor);
    final Offset at = Offset(
      (size.width - dark.width) / 2,
      (size.height - dark.height) / 2,
    );
    dark.paint(canvas, at);
    dark.dispose();
    // Re-draw the text inverted where it overlaps the fill.
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, filled, size.height));
    final TextPainter light = painterFor(invertedTextColor);
    light.paint(canvas, at);
    light.dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      old.value != value ||
      old.color != color ||
      old.continuous != continuous ||
      old.textStyle != textStyle;
}
