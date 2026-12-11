import 'package:flutter/widgets.dart';

import '../theme/retro95_theme.dart';

/// The bevel treatments used across the kit.
enum Retro95BevelStyle {
  /// Two-pixel raised edge used by push buttons and scrollbar parts.
  raised,

  /// Two-pixel raised edge used by windows, menus and dialogs.
  window,

  /// Two-pixel pressed-in edge for a button that is held down.
  pressed,

  /// Two-pixel sunken edge used by text fields, list boxes and check boxes.
  field,

  /// One-pixel sunken edge used by status bar panes and progress bars.
  sunkenThin,

  /// One-pixel raised edge used by menu bar items and toolbar buttons.
  raisedThin,

  /// Etched groove used by group boxes and separators.
  etched,
}

/// The four edge colors a bevel is drawn with.
@immutable
class Retro95BevelColors {
  /// Creates a set of bevel colors.
  const Retro95BevelColors({
    required this.highlight,
    required this.light,
    required this.shadow,
    required this.darkShadow,
  });

  /// Reads the bevel colors from a theme.
  factory Retro95BevelColors.fromTheme(Retro95ThemeData theme) =>
      Retro95BevelColors(
        highlight: theme.highlight,
        light: theme.light,
        shadow: theme.shadow,
        darkShadow: theme.darkShadow,
      );

  /// Brightest edge.
  final Color highlight;

  /// Soft light edge.
  final Color light;

  /// Mid shadow edge.
  final Color shadow;

  /// Darkest shadow edge.
  final Color darkShadow;

  /// Linearly interpolates between two sets of bevel colors.
  static Retro95BevelColors lerp(
    Retro95BevelColors a,
    Retro95BevelColors b,
    double t,
  ) => Retro95BevelColors(
    highlight: Color.lerp(a.highlight, b.highlight, t)!,
    light: Color.lerp(a.light, b.light, t)!,
    shadow: Color.lerp(a.shadow, b.shadow, t)!,
    darkShadow: Color.lerp(a.darkShadow, b.darkShadow, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is Retro95BevelColors &&
      other.highlight == highlight &&
      other.light == light &&
      other.shadow == shadow &&
      other.darkShadow == darkShadow;

  @override
  int get hashCode => Object.hash(highlight, light, shadow, darkShadow);
}

/// A pixel-exact beveled [OutlinedBorder].
///
/// Because it is a real [ShapeBorder] it works anywhere the framework accepts
/// a shape: [ShapeDecoration], `MenuStyle.shape`, `ButtonStyle.shape`, etc.
class Retro95BevelBorder extends OutlinedBorder {
  /// Creates a bevel border.
  const Retro95BevelBorder({required this.style, required this.colors});

  /// Which bevel to draw.
  final Retro95BevelStyle style;

  /// The colors to draw it with.
  final Retro95BevelColors colors;

  /// The number of logical pixels the bevel occupies on each side.
  static double widthOf(Retro95BevelStyle style) => switch (style) {
    Retro95BevelStyle.sunkenThin || Retro95BevelStyle.raisedThin => 1,
    _ => 2,
  };

  /// Returns the (topLeft, bottomRight) color pairs from outer ring inwards.
  List<(Color, Color)> get _rings {
    final Retro95BevelColors k = colors;
    return switch (style) {
      Retro95BevelStyle.raised => <(Color, Color)>[
        (k.highlight, k.darkShadow),
        (k.light, k.shadow),
      ],
      Retro95BevelStyle.window => <(Color, Color)>[
        (k.light, k.darkShadow),
        (k.highlight, k.shadow),
      ],
      Retro95BevelStyle.pressed => <(Color, Color)>[
        (k.darkShadow, k.highlight),
        (k.shadow, k.light),
      ],
      Retro95BevelStyle.field => <(Color, Color)>[
        (k.shadow, k.highlight),
        (k.darkShadow, k.light),
      ],
      Retro95BevelStyle.sunkenThin => <(Color, Color)>[(k.shadow, k.highlight)],
      Retro95BevelStyle.raisedThin => <(Color, Color)>[(k.highlight, k.shadow)],
      Retro95BevelStyle.etched => <(Color, Color)>[
        (k.shadow, k.highlight),
        (k.highlight, k.shadow),
      ],
    };
  }

  @override
  BorderSide get side => BorderSide.none;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(widthOf(style));

  @override
  OutlinedBorder copyWith({BorderSide? side}) => this;

  @override
  ShapeBorder scale(double t) => this;

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is Retro95BevelBorder) {
      return Retro95BevelBorder(
        style: t < 0.5 ? a.style : style,
        colors: Retro95BevelColors.lerp(a.colors, colors, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(dimensions.resolve(textDirection).deflateRect(rect));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect);

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) {
    canvas.drawRect(rect, paint);
  }

  @override
  bool get preferPaintInterior => true;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final Paint paint = Paint()..isAntiAlias = false;
    Rect r = rect;
    for (final (Color topLeft, Color bottomRight) in _rings) {
      paint.color = bottomRight;
      canvas
        ..drawRect(Rect.fromLTWH(r.left, r.bottom - 1, r.width, 1), paint)
        ..drawRect(Rect.fromLTWH(r.right - 1, r.top, 1, r.height), paint);
      paint.color = topLeft;
      canvas
        ..drawRect(Rect.fromLTWH(r.left, r.top, r.width - 1, 1), paint)
        ..drawRect(Rect.fromLTWH(r.left, r.top, 1, r.height - 1), paint);
      r = r.deflate(1);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Retro95BevelBorder &&
      other.style == style &&
      other.colors == colors;

  @override
  int get hashCode => Object.hash(style, colors);
}

/// A box with a beveled edge and a background color.
///
/// This is the building block for most of the kit. It reads its colors from
/// the ambient [Retro95Theme].
class Retro95Bevel extends StatelessWidget {
  /// Creates a beveled box.
  const Retro95Bevel({
    super.key,
    this.style = Retro95BevelStyle.raised,
    this.color,
    this.padding = EdgeInsets.zero,
    this.child,
  });

  /// The bevel to draw.
  final Retro95BevelStyle style;

  /// Fill color. Defaults to the theme's face color.
  final Color? color;

  /// Space between the bevel and [child] (in addition to the bevel width).
  final EdgeInsetsGeometry padding;

  /// The content.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final Retro95BevelBorder border = Retro95BevelBorder(
      style: style,
      colors: Retro95BevelColors.fromTheme(theme),
    );
    return DecoratedBox(
      decoration: ShapeDecoration(color: color ?? theme.face, shape: border),
      child: Padding(padding: border.dimensions.add(padding), child: child),
    );
  }
}

/// Paints the classic one-pixel dotted focus rectangle around [child].
class Retro95FocusRing extends StatelessWidget {
  /// Creates a focus ring. When [visible] is false only [child] is shown.
  const Retro95FocusRing({
    super.key,
    required this.visible,
    this.color,
    this.inset = EdgeInsets.zero,
    required this.child,
  });

  /// Whether the dotted ring is drawn.
  final bool visible;

  /// Ring color. Defaults to the theme's text color.
  final Color? color;

  /// How far inside the child's bounds the ring is drawn.
  final EdgeInsets inset;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: visible
          ? _DottedRectPainter(
              color: color ?? Retro95Theme.of(context).text,
              inset: inset,
            )
          : null,
      child: child,
    );
  }
}

class _DottedRectPainter extends CustomPainter {
  _DottedRectPainter({required this.color, required this.inset});

  final Color color;
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = inset.deflateRect(Offset.zero & size);
    if (r.isEmpty) {
      return;
    }
    final Paint p = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (double x = r.left; x < r.right; x += 2) {
      canvas
        ..drawRect(Rect.fromLTWH(x, r.top, 1, 1), p)
        ..drawRect(Rect.fromLTWH(x, r.bottom - 1, 1, 1), p);
    }
    for (double y = r.top; y < r.bottom; y += 2) {
      canvas
        ..drawRect(Rect.fromLTWH(r.left, y, 1, 1), p)
        ..drawRect(Rect.fromLTWH(r.right - 1, y, 1, 1), p);
    }
  }

  @override
  bool shouldRepaint(_DottedRectPainter old) =>
      old.color != color || old.inset != inset;
}

/// Applies the kit's text style, and the embossed look when [enabled] is false.
class Retro95Label extends StatelessWidget {
  /// Wraps [child] in the Retro95 text style.
  const Retro95Label({
    super.key,
    this.enabled = true,
    this.color,
    this.bold = false,
    required this.child,
  });

  /// When false, text is drawn grey with a white emboss.
  final bool enabled;

  /// Override text color (ignored when disabled).
  final Color? color;

  /// Whether to use a bold weight.
  final bool bold;

  /// The content, typically a [Text].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final Color fg = enabled ? (color ?? theme.text) : theme.disabledText;
    TextStyle style = theme.textStyle.copyWith(
      color: fg,
      fontWeight: bold ? FontWeight.bold : null,
    );
    if (!enabled) {
      style = style.copyWith(
        shadows: <Shadow>[
          Shadow(color: theme.highlight, offset: const Offset(1, 1)),
        ],
      );
    }
    return IconTheme.merge(
      data: IconThemeData(color: fg, size: 16),
      child: DefaultTextStyle(style: style, child: child),
    );
  }
}
