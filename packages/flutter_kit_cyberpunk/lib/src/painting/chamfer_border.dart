import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

/// Which corners of a [ChamferBorder] are cut.
@immutable
class ChamferCorners {
  /// Picks each corner individually.
  const ChamferCorners({
    this.topLeft = false,
    this.topRight = false,
    this.bottomRight = false,
    this.bottomLeft = false,
  });

  /// Cuts all four corners.
  static const ChamferCorners all = ChamferCorners(
    topLeft: true,
    topRight: true,
    bottomRight: true,
    bottomLeft: true,
  );

  /// Cuts the top-left and bottom-right corners: the signature HUD shape.
  static const ChamferCorners diagonal = ChamferCorners(
    topLeft: true,
    bottomRight: true,
  );

  /// Cuts the top-right and bottom-left corners.
  static const ChamferCorners antiDiagonal = ChamferCorners(
    topRight: true,
    bottomLeft: true,
  );

  /// Cuts only the top-right corner.
  static const ChamferCorners topRightOnly = ChamferCorners(topRight: true);

  /// Cuts no corners.
  static const ChamferCorners none = ChamferCorners();

  /// Whether the top-left corner is cut.
  final bool topLeft;

  /// Whether the top-right corner is cut.
  final bool topRight;

  /// Whether the bottom-right corner is cut.
  final bool bottomRight;

  /// Whether the bottom-left corner is cut.
  final bool bottomLeft;

  /// Mirrors the corners horizontally, for right-to-left layouts.
  ChamferCorners get flipped => ChamferCorners(
    topLeft: topRight,
    topRight: topLeft,
    bottomRight: bottomLeft,
    bottomLeft: bottomRight,
  );

  @override
  bool operator ==(Object other) =>
      other is ChamferCorners &&
      other.topLeft == topLeft &&
      other.topRight == topRight &&
      other.bottomRight == bottomRight &&
      other.bottomLeft == bottomLeft;

  @override
  int get hashCode => Object.hash(topLeft, topRight, bottomRight, bottomLeft);
}

/// An [OutlinedBorder] with 45 degree cut corners.
///
/// Works anywhere a [ShapeBorder] is accepted, including [ShapeDecoration],
/// `Material.shape`, [ClipPath.shape] and Material button styles.
class ChamferBorder extends OutlinedBorder {
  /// Creates a chamfered border.
  const ChamferBorder({
    super.side,
    this.cut = 12,
    this.corners = ChamferCorners.diagonal,
  });

  /// Length of each cut, in logical pixels.
  final double cut;

  /// Which corners are cut.
  final ChamferCorners corners;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  /// Builds the chamfered outline for [rect].
  Path pathFor(Rect rect, {TextDirection? textDirection}) {
    final ChamferCorners c = textDirection == TextDirection.rtl
        ? corners.flipped
        : corners;
    final double k = math.max(
      0,
      math.min(cut, math.min(rect.width, rect.height) / 2),
    );
    final double l = rect.left, t = rect.top, r = rect.right, b = rect.bottom;
    final Path p = Path();
    p.moveTo(c.topLeft ? l + k : l, t);
    if (c.topRight) {
      p
        ..lineTo(r - k, t)
        ..lineTo(r, t + k);
    } else {
      p.lineTo(r, t);
    }
    if (c.bottomRight) {
      p
        ..lineTo(r, b - k)
        ..lineTo(r - k, b);
    } else {
      p.lineTo(r, b);
    }
    if (c.bottomLeft) {
      p
        ..lineTo(l + k, b)
        ..lineTo(l, b - k);
    } else {
      p.lineTo(l, b);
    }
    if (c.topLeft) {
      p.lineTo(l, t + k);
    }
    return p..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      pathFor(rect.deflate(side.strokeInset), textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      pathFor(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) {
      return;
    }
    final Rect inset = rect.deflate(side.strokeInset / 2);
    canvas.drawPath(
      pathFor(inset, textDirection: textDirection),
      side.toPaint()..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  ShapeBorder scale(double t) =>
      ChamferBorder(side: side.scale(t), cut: cut * t, corners: corners);

  @override
  ChamferBorder copyWith({
    BorderSide? side,
    double? cut,
    ChamferCorners? corners,
  }) => ChamferBorder(
    side: side ?? this.side,
    cut: cut ?? this.cut,
    corners: corners ?? this.corners,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ChamferBorder) {
      return ChamferBorder(
        side: BorderSide.lerp(a.side, side, t),
        cut: lerpDouble(a.cut, cut, t)!,
        corners: t < 0.5 ? a.corners : corners,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ChamferBorder) {
      return ChamferBorder(
        side: BorderSide.lerp(side, b.side, t),
        cut: lerpDouble(cut, b.cut, t)!,
        corners: t < 0.5 ? corners : b.corners,
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) =>
      other is ChamferBorder &&
      other.side == side &&
      other.cut == cut &&
      other.corners == corners;

  @override
  int get hashCode => Object.hash(side, cut, corners);
}
