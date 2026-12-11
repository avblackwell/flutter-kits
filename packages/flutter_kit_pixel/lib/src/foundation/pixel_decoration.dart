import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/pixel_theme.dart';

/// How a [PixelDecoration] shades its inner edge.
enum PixelBevel {
  /// Light top-left edge, dark bottom-right edge: the frame pops out.
  raised,

  /// Dark top-left edge, light bottom-right edge: the frame sinks in.
  sunken,

  /// No bevel, only the outline and fill.
  flat,
}

/// A chunky pixel frame: a one-art-pixel outline with notched corners, a
/// two-tone bevel, a solid fill and an optional hard drop shadow.
///
/// The drop shadow is painted one art pixel down and to the right of the box,
/// outside its bounds, like [BoxShadow] does.
@immutable
class PixelDecoration extends Decoration {
  /// Creates a pixel frame decoration.
  const PixelDecoration({
    required this.color,
    required this.outline,
    required this.pixelSize,
    this.highlight,
    this.shade,
    this.dropShadow,
    this.bevel = PixelBevel.raised,
    this.notched = true,
  });

  /// Builds a decoration from a [PixelThemeData].
  ///
  /// [color] defaults to [PixelThemeData.surface] for raised frames and to
  /// [PixelThemeData.surfaceSunken] otherwise.
  factory PixelDecoration.fromTheme(
    PixelThemeData theme, {
    PixelBevel bevel = PixelBevel.raised,
    Color? color,
    bool shadow = true,
    bool notched = true,
  }) {
    final Color fill =
        color ??
        (bevel == PixelBevel.raised ? theme.surface : theme.surfaceSunken);
    return PixelDecoration(
      color: fill,
      outline: theme.outline,
      pixelSize: theme.pixelSize,
      highlight: color == null
          ? theme.highlight
          : Color.lerp(fill, const Color(0xFFFFFFFF), 0.35),
      shade: color == null
          ? theme.shade
          : Color.lerp(fill, const Color(0xFF000000), 0.3),
      dropShadow: shadow && bevel == PixelBevel.raised
          ? theme.dropShadow
          : null,
      bevel: bevel,
      notched: notched,
    );
  }

  /// The fill color.
  final Color color;

  /// The outline color.
  final Color outline;

  /// Light bevel color. No light edge is drawn when null.
  final Color? highlight;

  /// Dark bevel color. No dark edge is drawn when null.
  final Color? shade;

  /// Drop shadow color. No shadow is drawn when null.
  final Color? dropShadow;

  /// Size of one art pixel in logical pixels.
  final double pixelSize;

  /// How the inner edge is shaded.
  final PixelBevel bevel;

  /// Whether the four corner pixels are cut away.
  final bool notched;

  @override
  EdgeInsetsGeometry get padding => EdgeInsets.all(pixelSize * 2);

  @override
  bool get isComplex => false;

  @override
  PixelDecoration? lerpFrom(Decoration? a, double t) {
    if (a is PixelDecoration) {
      return PixelDecoration.lerp(a, this, t);
    }
    return null;
  }

  @override
  PixelDecoration? lerpTo(Decoration? b, double t) {
    if (b is PixelDecoration) {
      return PixelDecoration.lerp(this, b, t);
    }
    return null;
  }

  /// Interpolates between two pixel decorations.
  static PixelDecoration lerp(PixelDecoration a, PixelDecoration b, double t) {
    return PixelDecoration(
      color: Color.lerp(a.color, b.color, t)!,
      outline: Color.lerp(a.outline, b.outline, t)!,
      pixelSize: a.pixelSize + (b.pixelSize - a.pixelSize) * t,
      highlight: Color.lerp(a.highlight, b.highlight, t),
      shade: Color.lerp(a.shade, b.shade, t),
      dropShadow: Color.lerp(a.dropShadow, b.dropShadow, t),
      bevel: t < 0.5 ? a.bevel : b.bevel,
      notched: t < 0.5 ? a.notched : b.notched,
    );
  }

  /// Returns a copy with the given fields replaced.
  PixelDecoration copyWith({
    Color? color,
    Color? outline,
    Color? highlight,
    Color? shade,
    Color? dropShadow,
    double? pixelSize,
    PixelBevel? bevel,
    bool? notched,
    bool removeShadow = false,
  }) {
    return PixelDecoration(
      color: color ?? this.color,
      outline: outline ?? this.outline,
      highlight: highlight ?? this.highlight,
      shade: shade ?? this.shade,
      dropShadow: removeShadow ? null : (dropShadow ?? this.dropShadow),
      pixelSize: pixelSize ?? this.pixelSize,
      bevel: bevel ?? this.bevel,
      notched: notched ?? this.notched,
    );
  }

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _PixelDecorationPainter(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PixelDecoration &&
        other.color == color &&
        other.outline == outline &&
        other.highlight == highlight &&
        other.shade == shade &&
        other.dropShadow == dropShadow &&
        other.pixelSize == pixelSize &&
        other.bevel == bevel &&
        other.notched == notched;
  }

  @override
  int get hashCode => Object.hash(
    color,
    outline,
    highlight,
    shade,
    dropShadow,
    pixelSize,
    bevel,
    notched,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color))
      ..add(EnumProperty<PixelBevel>('bevel', bevel))
      ..add(DoubleProperty('pixelSize', pixelSize));
  }
}

/// Paints the cross-shaped silhouette of a notched rectangle.
void paintPixelRect(
  Canvas canvas,
  Rect rect,
  double p,
  Paint paint,
  bool notched,
) {
  if (!notched || rect.width < p * 3 || rect.height < p * 3) {
    canvas.drawRect(rect, paint);
    return;
  }
  canvas
    ..drawRect(
      Rect.fromLTRB(rect.left + p, rect.top, rect.right - p, rect.bottom),
      paint,
    )
    ..drawRect(
      Rect.fromLTRB(rect.left, rect.top + p, rect.right, rect.bottom - p),
      paint,
    );
}

class _PixelDecorationPainter extends BoxPainter {
  _PixelDecorationPainter(this.decoration);

  final PixelDecoration decoration;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final Size? size = configuration.size;
    if (size == null || size.isEmpty) {
      return;
    }
    final PixelDecoration d = decoration;
    final double p = d.pixelSize;
    final Rect rect = offset & size;
    final Paint paint = Paint()..isAntiAlias = false;

    if (d.dropShadow != null) {
      paintPixelRect(
        canvas,
        rect.shift(Offset(p, p)),
        p,
        paint..color = d.dropShadow!,
        d.notched,
      );
    }
    paintPixelRect(canvas, rect, p, paint..color = d.outline, d.notched);

    final Rect inner = rect.deflate(p);
    if (inner.isEmpty) {
      return;
    }
    canvas.drawRect(inner, paint..color = d.color);

    final (Color? topLeft, Color? bottomRight) = switch (d.bevel) {
      PixelBevel.raised => (d.highlight, d.shade),
      PixelBevel.sunken => (d.shade, d.highlight),
      PixelBevel.flat => (null, null),
    };
    if (bottomRight != null) {
      paint.color = bottomRight;
      canvas
        ..drawRect(
          Rect.fromLTWH(inner.left + p, inner.bottom - p, inner.width - p, p),
          paint,
        )
        ..drawRect(
          Rect.fromLTWH(inner.right - p, inner.top + p, p, inner.height - p),
          paint,
        );
    }
    if (topLeft != null) {
      paint.color = topLeft;
      canvas
        ..drawRect(
          Rect.fromLTWH(inner.left, inner.top, inner.width - p, p),
          paint,
        )
        ..drawRect(
          Rect.fromLTWH(inner.left, inner.top, p, inner.height - p),
          paint,
        );
    }
  }
}

/// A raised, sunken or flat pixel frame around [child].
///
/// The frame's look comes from the nearest [PixelTheme]. The frame reserves
/// two art pixels for its outline and bevel, plus [padding].
class PixelPanel extends StatelessWidget {
  /// Creates a pixel panel.
  const PixelPanel({
    super.key,
    this.bevel = PixelBevel.raised,
    this.color,
    this.shadow = true,
    this.padding,
    this.width,
    this.height,
    this.child,
  });

  /// How the frame's edge is shaded.
  final PixelBevel bevel;

  /// Fill color. Defaults to the theme's surface colors.
  final Color? color;

  /// Whether a raised panel casts a hard drop shadow.
  final bool shadow;

  /// Space between the frame and [child]. Defaults to two art pixels.
  final EdgeInsetsGeometry? padding;

  /// Optional fixed width.
  final double? width;

  /// Optional fixed height.
  final double? height;

  /// The content of the panel.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return Container(
      width: width,
      height: height,
      decoration: PixelDecoration.fromTheme(
        theme,
        bevel: bevel,
        color: color,
        shadow: shadow,
      ),
      padding: padding ?? EdgeInsets.all(theme.px(2)),
      child: child,
    );
  }
}
