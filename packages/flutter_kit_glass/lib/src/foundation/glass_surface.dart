import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// How far a [GlassSurface] appears to float above the backdrop.
enum GlassElevation {
  /// Sits on the backdrop with no shadow. Used for inline controls.
  flat,

  /// Slightly lifted with a soft shadow. Used for cards and panels.
  raised,

  /// A floating layer with a stronger blur, a more opaque fill and a deeper
  /// shadow. Used for dialogs, menus, tooltips and docks.
  floating,
}

/// Marks a subtree as already sitting on a blurred glass layer.
///
/// Nested [GlassSurface]s read this and skip their own backdrop blur, since
/// blurring an already-blurred layer costs a full extra pass and looks muddy.
class _GlassLayerScope extends InheritedWidget {
  const _GlassLayerScope({required super.child});

  static bool isInside(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_GlassLayerScope>() != null;

  @override
  bool updateShouldNotify(_GlassLayerScope oldWidget) => false;
}

/// The core building block of the kit: a translucent, frosted panel.
///
/// A [GlassSurface] blurs whatever is painted behind it, fills itself with a
/// translucent tint that brightens toward the top-left edge, and outlines
/// itself with a thin light border. Every other widget in the kit is drawn
/// with one.
///
/// Backdrop blur is the expensive part. To keep it cheap:
///
///  * Surfaces use [BackdropFilter.grouped], so placing a [BackdropGroup]
///    above a list of glass items lets the engine share one backdrop capture.
///  * A surface inside another surface does not blur again; it only tints.
///    Set [blur] to `true` or `false` to override this.
class GlassSurface extends StatelessWidget {
  /// Creates a frosted glass surface.
  const GlassSurface({
    super.key,
    this.child,
    this.padding,
    this.borderRadius,
    this.elevation = GlassElevation.flat,
    this.tint,
    this.borderColor,
    this.blur,
    this.blurSigma,
    this.sheen = 1,
  }) : assert(sheen >= 0 && sheen <= 1);

  /// The content of the surface.
  final Widget? child;

  /// Space between the surface's edge and [child].
  final EdgeInsetsGeometry? padding;

  /// The corner radius. Defaults to [GlassThemeData.radiusLarge] for raised
  /// and floating surfaces and [GlassThemeData.radiusMedium] for flat ones.
  final BorderRadiusGeometry? borderRadius;

  /// How far the surface floats above the backdrop.
  final GlassElevation elevation;

  /// The fill color. Defaults to the theme's surface color for the given
  /// [elevation]. Use a translucent color.
  final Color? tint;

  /// The border color. Defaults to [GlassThemeData.borderColor].
  final Color? borderColor;

  /// Whether to blur the backdrop. When null, floating surfaces always blur
  /// and other surfaces blur unless nested inside another glass surface.
  final bool? blur;

  /// Overrides the blur strength from the theme.
  final double? blurSigma;

  /// How strongly the lit top-left sheen shows, from 0 (none) to 1. Lower it
  /// on strongly tinted surfaces so text on them keeps its contrast.
  final double sheen;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final bool floating = elevation == GlassElevation.floating;
    final BorderRadius radius =
        (borderRadius ??
                BorderRadius.circular(
                  elevation == GlassElevation.flat
                      ? theme.radiusMedium
                      : theme.radiusLarge,
                ))
            .resolve(Directionality.maybeOf(context));
    final double sigma =
        blurSigma ?? (floating ? theme.elevatedBlurSigma : theme.blurSigma);
    // Floating layers (menus, tooltips, dialogs) usually live in an overlay
    // but inherit from the widget that opened them, so they always blur.
    final bool shouldBlur =
        (blur ?? (floating || !_GlassLayerScope.isInside(context))) &&
        sigma > 0;

    Widget content = CustomPaint(
      painter: _GlassPainter(
        borderRadius: radius,
        tint:
            tint ??
            (floating ? theme.elevatedSurfaceColor : theme.surfaceColor),
        highlight: theme.highlightColor.withValues(
          alpha: theme.highlightColor.a * sheen,
        ),
        border: borderColor ?? theme.borderColor,
        borderWidth: theme.borderWidth,
      ),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.body.copyWith(color: theme.foregroundColor),
        child: IconTheme.merge(
          data: IconThemeData(color: theme.foregroundColor, size: 20),
          child: _GlassLayerScope(
            child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
          ),
        ),
      ),
    );

    if (shouldBlur) {
      content = ClipRSuperellipse(
        borderRadius: radius,
        child: BackdropFilter.grouped(
          filterConfig: ImageFilterConfig.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            bounded: true,
          ),
          child: content,
        ),
      );
    }

    if (elevation != GlassElevation.flat) {
      content = DecoratedBox(
        decoration: ShapeDecoration(
          shape: RoundedSuperellipseBorder(borderRadius: radius),
          shadows: <BoxShadow>[
            BoxShadow(
              color: theme.shadowColor,
              blurRadius: floating ? 48 : 28,
              offset: Offset(0, floating ? 6 : 3),
              // Outer-only so the shadow never darkens the glass itself.
              blurStyle: BlurStyle.outer,
            ),
          ],
        ),
        child: content,
      );
    }
    return content;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<GlassElevation>('elevation', elevation))
      ..add(ColorProperty('tint', tint, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('blur', blur, defaultValue: null));
  }
}

class _GlassPainter extends CustomPainter {
  const _GlassPainter({
    required this.borderRadius,
    required this.tint,
    required this.highlight,
    required this.border,
    required this.borderWidth,
  });

  final BorderRadius borderRadius;
  final Color tint;
  final Color highlight;
  final Color border;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final RSuperellipse shape = borderRadius.toRSuperellipse(rect);

    // Base tint.
    canvas.drawRSuperellipse(shape, Paint()..color = tint);

    // Soft sheen falling from the lit top-left corner.
    canvas.drawRSuperellipse(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            highlight.withValues(alpha: highlight.a * 0.45),
            highlight.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.6],
        ).createShader(rect),
    );

    // Thin light border, brightest where the light hits.
    if (borderWidth > 0) {
      final Rect inner = rect.deflate(borderWidth / 2);
      canvas.drawRSuperellipse(
        borderRadius.toRSuperellipse(inner),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color.alphaBlend(highlight, border),
              border,
              border.withValues(alpha: border.a * 0.45),
            ],
            stops: const <double>[0, 0.45, 1],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_GlassPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.tint != tint ||
        oldDelegate.highlight != highlight ||
        oldDelegate.border != border ||
        oldDelegate.borderWidth != borderWidth;
  }
}
