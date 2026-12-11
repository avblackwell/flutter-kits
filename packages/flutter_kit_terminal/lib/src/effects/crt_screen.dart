import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/terminal_theme.dart';

/// A CRT monitor surface: screen colour, scanlines, vignette and an optional
/// subtle flicker with a slow refresh band.
///
/// The effects sit in an [IgnorePointer] layer above [child] inside a
/// [RepaintBoundary], so they never intercept input and animating them does
/// not repaint the content. Motion is disabled automatically when the
/// platform requests reduced motion ([MediaQuery.disableAnimationsOf]).
class CrtScreen extends StatefulWidget {
  /// Creates a CRT surface.
  const CrtScreen({
    super.key,
    required this.child,
    this.scanlines = true,
    this.vignette = true,
    this.flicker,
  });

  /// The screen content.
  final Widget child;

  /// Whether to draw scanlines.
  final bool scanlines;

  /// Whether to darken the screen edges.
  final bool vignette;

  /// Overrides [TerminalThemeData.flicker] when non-null.
  final bool? flicker;

  @override
  State<CrtScreen> createState() => _CrtScreenState();
}

class _CrtScreenState extends State<CrtScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(CrtScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bool animate = (widget.flicker ?? theme.flicker) && !reduceMotion;
    if (animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!animate && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return ColoredBox(
      color: theme.background,
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _CrtOverlayPainter(
                      animation: _controller,
                      scanlineOpacity: widget.scanlines
                          ? theme.scanlineOpacity
                          : 0,
                      scanlineSpacing: theme.scanlineSpacing,
                      vignette: widget.vignette ? theme.vignetteStrength : 0,
                      tint: theme.foreground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CrtOverlayPainter extends CustomPainter {
  _CrtOverlayPainter({
    required this.animation,
    required this.scanlineOpacity,
    required this.scanlineSpacing,
    required this.vignette,
    required this.tint,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final double scanlineOpacity;
  final double scanlineSpacing;
  final double vignette;
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect bounds = Offset.zero & size;
    final double t = animation.value;
    final bool animating = animation.status == AnimationStatus.forward;

    if (scanlineOpacity > 0 && scanlineSpacing > 0) {
      // Brightness flicker modulates the scanline darkness very slightly.
      final double flicker = animating
          ? 0.04 *
                math.sin(t * math.pi * 2 * 37) *
                math.sin(t * math.pi * 2 * 3)
          : 0;
      final Paint line = Paint()
        ..color = const Color(0xFF000000)
            .withValues(alpha: (scanlineOpacity + flicker).clamp(0.0, 1.0));
      final double h = scanlineSpacing / 2;
      for (double y = 0; y < size.height; y += scanlineSpacing) {
        canvas.drawRect(Rect.fromLTWH(0, y + h, size.width, h), line);
      }
    }

    if (animating) {
      // A soft refresh band drifting down the screen.
      final double bandH = size.height * 0.18;
      final double y = t * (size.height + bandH) - bandH;
      final Rect band = Rect.fromLTWH(0, y, size.width, bandH);
      canvas.drawRect(
        band,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              tint.withValues(alpha: 0),
              tint.withValues(alpha: 0.035),
              tint.withValues(alpha: 0),
            ],
          ).createShader(band),
      );
    }

    if (vignette > 0) {
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = RadialGradient(
            radius: 0.9,
            colors: <Color>[
              const Color(0x00000000),
              const Color(0xFF000000).withValues(alpha: vignette),
            ],
            stops: const <double>[0.7, 1.0],
          ).createShader(bounds),
      );
    }
  }

  @override
  bool shouldRepaint(_CrtOverlayPainter oldDelegate) =>
      oldDelegate.scanlineOpacity != scanlineOpacity ||
      oldDelegate.scanlineSpacing != scanlineSpacing ||
      oldDelegate.vignette != vignette ||
      oldDelegate.tint != tint ||
      oldDelegate.animation != animation;
}
