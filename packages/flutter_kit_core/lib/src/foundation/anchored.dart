import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';
import 'metrics.dart';
import 'surface.dart';

/// Where a floating panel opens relative to the widget that opened it.
enum KitPlacement {
  /// Below the anchor, start-aligned, flipping above if there is no room.
  below,

  /// Beside the anchor's trailing edge, top-aligned, flipping to the
  /// leading side if there is no room. Used for submenus.
  side,

  /// At a point inside the anchor, such as where a context menu was
  /// requested.
  point,
}

/// Lays out [child] next to [anchor] inside the overlay, keeping it on
/// screen.
///
/// Use it as the root of a `RawMenuAnchor` or `OverlayPortal` overlay. The
/// child is laid out loosely; it never makes the overlay itself any bigger.
class KitAnchoredLayout extends StatelessWidget {
  /// Positions [child] relative to [anchor].
  const KitAnchoredLayout({
    super.key,
    required this.anchor,
    required this.child,
    this.placement = KitPlacement.below,
    this.point,
    this.matchAnchorWidth = false,
    this.minWidth = 0,
  });

  /// The anchor's rectangle in the overlay's coordinates.
  final Rect anchor;

  /// How to place [child].
  final KitPlacement placement;

  /// For [KitPlacement.point], the point relative to [anchor]'s top left.
  final Offset? point;

  /// Whether [child] is exactly as wide as [anchor].
  final bool matchAnchorWidth;

  /// The minimum width of [child].
  final double minWidth;

  /// The panel.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return CustomSingleChildLayout(
      delegate: _AnchoredDelegate(
        anchor: anchor,
        placement: placement,
        point: point,
        matchAnchorWidth: matchAnchorWidth,
        minWidth: minWidth,
        gap: metrics.overlayGap,
        margin: metrics.overlayMargin,
        textDirection: Directionality.of(context),
      ),
      child: child,
    );
  }
}

class _AnchoredDelegate extends SingleChildLayoutDelegate {
  _AnchoredDelegate({
    required this.anchor,
    required this.placement,
    required this.point,
    required this.matchAnchorWidth,
    required this.minWidth,
    required this.gap,
    required this.margin,
    required this.textDirection,
  });

  final Rect anchor;
  final KitPlacement placement;
  final Offset? point;
  final bool matchAnchorWidth;
  final double minWidth;
  final double gap;
  final double margin;
  final TextDirection textDirection;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final double maxWidth = math.max(0, constraints.maxWidth - margin * 2);
    final double maxHeight = math.max(0, constraints.maxHeight - margin * 2);
    if (matchAnchorWidth) {
      final double w = math.min(anchor.width, maxWidth);
      return BoxConstraints(minWidth: w, maxWidth: w, maxHeight: maxHeight);
    }
    return BoxConstraints(
      minWidth: math.min(minWidth, maxWidth),
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final bool rtl = textDirection == TextDirection.rtl;
    double x;
    double y;
    switch (placement) {
      case KitPlacement.below:
        x = rtl ? anchor.right - child.width : anchor.left;
        y = anchor.bottom + gap;
        if (y + child.height > size.height - margin &&
            anchor.top - gap - child.height >= margin) {
          y = anchor.top - gap - child.height;
        }
      case KitPlacement.side:
        final double after = rtl ? anchor.left - child.width : anchor.right;
        final double before = rtl ? anchor.right : anchor.left - child.width;
        final bool fits = rtl
            ? after >= margin
            : after + child.width <= size.width - margin;
        x = fits ? after : before;
        y = anchor.top;
      case KitPlacement.point:
        final Offset p = anchor.topLeft + (point ?? Offset.zero);
        x = p.dx;
        y = p.dy;
        if (x + child.width > size.width - margin) {
          x = p.dx - child.width;
        }
        if (y + child.height > size.height - margin) {
          y = p.dy - child.height;
        }
    }
    x = x.clamp(margin, math.max(margin, size.width - margin - child.width));
    y = y.clamp(margin, math.max(margin, size.height - margin - child.height));
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_AnchoredDelegate old) =>
      old.anchor != anchor ||
      old.placement != placement ||
      old.point != point ||
      old.matchAnchorWidth != matchAnchorWidth ||
      old.minWidth != minWidth ||
      old.gap != gap ||
      old.margin != margin ||
      old.textDirection != textDirection;
}

/// A floating panel: the kit's [KitPart.popover] surface, padded, fading in
/// with the kit's motion.
///
/// The panel scrolls if its content is taller than the space it is given.
class KitPanel extends StatefulWidget {
  /// Creates a floating panel.
  const KitPanel({
    super.key,
    required this.child,
    this.padding,
    this.width,
    this.part = KitPart.popover,
  });

  /// The content.
  final Widget child;

  /// Padding around [child]. Defaults to [KitMetrics.spaceLg].
  final EdgeInsetsGeometry? padding;

  /// A fixed width, or null to size to the content.
  final double? width;

  /// The part to paint. Usually [KitPart.popover].
  final KitPart part;

  @override
  State<KitPanel> createState() => _KitPanelState();
}

class _KitPanelState extends State<KitPanel> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _shown = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitMotion motion = KitTheme.of(context).motion.resolve(context);
    Widget panel = KitSurface(
      part: widget.part,
      child: SingleChildScrollView(
        primary: false,
        padding: widget.padding ?? EdgeInsets.all(metrics.spaceLg),
        child: widget.child,
      ),
    );
    if (widget.width != null) {
      panel = SizedBox(width: widget.width, child: panel);
    }
    return AnimatedOpacity(
      opacity: _shown || motion.fast == Duration.zero ? 1 : 0,
      alwaysIncludeSemantics: true,
      duration: motion.fast,
      curve: motion.curve,
      child: panel,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<KitPart>('part', widget.part));
  }
}
