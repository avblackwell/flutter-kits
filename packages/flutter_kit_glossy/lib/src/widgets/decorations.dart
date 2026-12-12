/// @docImport 'button.dart';
library;

import 'package:flutter/widgets.dart';

import '../painting/gel_painter.dart';
import '../theme/glossy_theme.dart';

/// Draws [child] with a mirrored, fading reflection beneath it, as if it
/// stood on a polished floor.
///
/// The reflection is decorative and hidden from screen readers and hit
/// testing.
class GlossyReflection extends StatelessWidget {
  /// Creates a reflection.
  const GlossyReflection({
    super.key,
    required this.child,
    this.fraction = 0.4,
    this.opacity = 0.35,
    this.gap = 2,
  }) : assert(fraction > 0 && fraction <= 1);

  /// The widget to reflect.
  final Widget child;

  /// Portion of [child]'s height that is reflected.
  final double fraction;

  /// Opacity at the top of the reflection.
  final double opacity;

  /// Space between [child] and its reflection.
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        child,
        SizedBox(height: gap),
        ExcludeSemantics(
          child: IgnorePointer(
            child: ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: fraction,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  // The visible strip is the top [fraction] of the flipped
                  // child, so fade from [opacity] at its top edge to clear.
                  shaderCallback: (bounds) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      const Color(0xFFFFFFFF).withValues(alpha: opacity),
                      const Color(0x00FFFFFF),
                    ],
                    stops: <double>[0, fraction],
                  ).createShader(bounds),
                  child: Transform.flip(flipY: true, child: child),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A small gel pill for counts and status labels.
class GlossyBadge extends StatelessWidget {
  /// Creates a badge.
  const GlossyBadge({super.key, required this.label, this.color});

  /// Text in the badge.
  final String label;

  /// Gel color; defaults to the theme accent.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return GelSurface(
      color: color ?? theme.accent,
      borderRadius: BorderRadius.circular(20),
      glossStrength: theme.glossStrength,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          label,
          style: theme.labelStyle.copyWith(
            color: theme.onAccent,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// A metal toolbar strip that lays out its [children] in a row with even
/// spacing.
class GlossyToolbar extends StatelessWidget {
  /// Creates a toolbar.
  const GlossyToolbar({super.key, required this.children, this.spacing = 8});

  /// Toolbar items, usually [GlossyOrbButton]s.
  final List<Widget> children;

  /// Space between items.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Wrap(
        spacing: spacing,
        runSpacing: spacing,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    );
  }
}
