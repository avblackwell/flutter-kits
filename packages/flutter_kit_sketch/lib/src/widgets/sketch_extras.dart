import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';
import 'interactive.dart';
import 'sketch_icon.dart';

/// A small rounded tag. Selectable when [onSelected] is set, removable when
/// [onDeleted] is set.
class SketchChip extends StatelessWidget {
  /// Creates a chip.
  const SketchChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.icon,
  });

  /// Chip text.
  final String label;

  /// Whether the chip is selected (filled with highlighter).
  final bool selected;

  /// Called with the new selection state when tapped.
  final ValueChanged<bool>? onSelected;

  /// Shows a small × that calls this.
  final VoidCallback? onDeleted;

  /// Optional leading icon.
  final SketchIcons? icon;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    Widget body(Set<WidgetState> states) => ConstrainedBox(
      // Keeps a 48px touch target around the smaller visual chip.
      constraints: const BoxConstraints(minHeight: 48),
      child: Center(
        widthFactor: 1,
        child: SketchFocusRing(
          visible: states.contains(WidgetState.focused),
          child: DecoratedBox(
            decoration: SketchDecoration.fromTheme(
              theme,
              fill: selected ? SketchFill.solid : SketchFill.none,
              fillColor: theme.highlightColor,
              strokeWidth: states.contains(WidgetState.hovered)
                  ? theme.strokeWidth + 0.6
                  : null,
              seed: Sketcher.seedFor('chip', label),
            ).copyWith(cornerRadius: 16),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                12,
                6,
                onDeleted == null ? 12 : 4,
                6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (selected || icon != null) ...<Widget>[
                    SketchIcon(
                      selected ? SketchIcons.check : icon!,
                      size: 16,
                      color: selected ? theme.onHighlightColor : null,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: theme.textStyle.copyWith(
                      fontSize: theme.fontSize * 0.9,
                      color: selected ? theme.onHighlightColor : null,
                    ),
                  ),
                  if (onDeleted != null)
                    Semantics(
                      button: true,
                      label: 'Remove $label',
                      child: GestureDetector(
                        onTap: onDeleted,
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: SketchIcon(SketchIcons.close, size: 16),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      selected: onSelected != null ? selected : null,
      button: onSelected != null,
      child: onSelected == null
          ? body(const <WidgetState>{})
          : SketchInteractive(
              onTap: () => onSelected!(!selected),
              selected: selected,
              builder: (BuildContext context, Set<WidgetState> states) =>
                  body(states),
            ),
    );
  }
}

/// A scribbled circle with a count or short label, for notifications.
class SketchBadge extends StatelessWidget {
  /// Creates a badge over [child], or a standalone badge if [child] is null.
  const SketchBadge({super.key, required this.label, this.child});

  /// Count or short text.
  final String label;

  /// Widget the badge sits on.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    final Widget badge = DecoratedBox(
      decoration: SketchDecoration.fromTheme(
        theme,
        shape: SketchShape.ellipse,
        color: theme.dangerColor,
        fill: SketchFill.solid,
        fillColor: theme.dangerColor.withValues(alpha: 0.2),
        seed: Sketcher.seedFor('badge', label),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: theme.textStyle.copyWith(
                fontSize: theme.fontSize * 0.75,
                fontWeight: FontWeight.w700,
                color: theme.dangerColor,
              ),
            ),
          ),
        ),
      ),
    );
    if (child == null) {
      return badge;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child!,
        PositionedDirectional(top: -10, end: -12, child: badge),
      ],
    );
  }
}

/// A tilted sticky note with a curled corner, for annotations on prototypes.
class SketchStickyNote extends StatelessWidget {
  /// Creates a sticky note.
  const SketchStickyNote({
    super.key,
    required this.child,
    this.color,
    this.angle = -0.03,
    this.width = 200,
  });

  /// Note content.
  final Widget child;

  /// Paper colour. Defaults to the theme's highlight colour.
  final Color? color;

  /// Tilt in radians.
  final double angle;

  /// Width of the note.
  final double width;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return Transform.rotate(
      angle: angle,
      child: SizedBox(
        width: width,
        child: CustomPaint(
          painter: _StickyPainter(
            theme: theme,
            seed: Sketcher.seedFor('sticky', width),
            color: color ?? theme.highlightColor,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            child: DefaultTextStyle.merge(
              style: theme.textStyle.copyWith(color: const Color(0xFF2B2B2E)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _StickyPainter extends SketchPainter {
  _StickyPainter({
    required super.theme,
    required super.seed,
    required this.color,
  });

  final Color color;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    const double curl = 18;
    final Path note = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - curl)
      ..lineTo(size.width - curl, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      note.shift(const Offset(3, 4)),
      Paint()..color = const Color(0x22000000),
    );
    canvas.drawPath(note, Paint()..color = color);
    final Paint ink = inkPaint(
      const Color(0xFF2B2B2E).withValues(alpha: 0.7),
      widthFactor: 0.9,
    );
    canvas.drawPath(sketcher.roughen(note), ink);
    final Path fold = Path();
    sketcher.polyline(fold, <Offset>[
      Offset(size.width, size.height - curl),
      Offset(size.width - curl + 2, size.height - curl + 2),
      Offset(size.width - curl, size.height),
    ]);
    canvas.drawPath(fold, ink);
    // A strip of tape across the top.
    final Rect tape = Rect.fromCenter(
      center: Offset(size.width / 2, 0),
      width: 60,
      height: 16,
    );
    canvas.drawRect(tape, Paint()..color = const Color(0x55FFFFFF));
    canvas.drawPath(
      sketcher.rectangle(tape),
      inkPaint(const Color(0x552B2B2E), widthFactor: 0.6),
    );
  }

  @override
  bool shouldRepaint(_StickyPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.theme != theme;
}

/// The classic wireframe image placeholder: a box with a cross through it.
class SketchImagePlaceholder extends StatelessWidget {
  /// Creates a placeholder.
  const SketchImagePlaceholder({
    super.key,
    this.width,
    this.height = 140,
    this.label,
    this.semanticLabel = 'Image placeholder',
  });

  /// Width, or fill available width when null.
  final double? width;

  /// Height.
  final double height;

  /// Optional caption drawn in the middle.
  final String? label;

  /// Screen reader label.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return Semantics(
      image: true,
      label: semanticLabel,
      child: SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: CustomPaint(
          painter: _PlaceholderPainter(
            theme: theme,
            seed: Sketcher.seedFor('img', label, height),
          ),
          child: label == null
              ? null
              : Center(
                  child: Container(
                    color: theme.paperColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    child: ExcludeSemantics(
                      child: Text(label!, style: theme.captionStyle),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _PlaceholderPainter extends SketchPainter {
  _PlaceholderPainter({required super.theme, required super.seed});

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final Rect r = (Offset.zero & size).deflate(theme.strokeWidth + 1);
    final Path p = sketcher.rectangle(r, passes: theme.doubleStroke ? 2 : 1)
      ..addPath(sketcher.cross(r), Offset.zero);
    canvas.drawPath(p, inkPaint(theme.mutedInkColor));
  }

  @override
  bool shouldRepaint(_PlaceholderPainter oldDelegate) =>
      oldDelegate.theme != theme;
}

/// A sketched circular avatar with initials, or a head-and-shoulders doodle
/// when no initials are given.
class SketchAvatar extends StatelessWidget {
  /// Creates an avatar.
  const SketchAvatar({
    super.key,
    this.initials,
    this.size = 44,
    this.semanticLabel,
  });

  /// One or two letters.
  final String? initials;

  /// Diameter.
  final double size;

  /// Screen reader label, such as the person's name.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return Semantics(
      image: true,
      label: semanticLabel,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: SketchDecoration.fromTheme(
            theme,
            shape: SketchShape.ellipse,
            fill: SketchFill.hatch,
            fillColor: theme.accentColor.withValues(alpha: 0.3),
            seed: Sketcher.seedFor('avatar', initials),
          ),
          child: Center(
            child: ExcludeSemantics(
              child: initials == null
                  ? SketchIcon(SketchIcons.user, size: size * 0.55)
                  : Text(
                      initials!,
                      style: theme.textStyle.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: size * 0.38,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Text with a highlighter swipe behind it.
class SketchHighlight extends StatelessWidget {
  /// Creates highlighted text.
  const SketchHighlight(this.text, {super.key, this.color, this.style});

  /// The text.
  final String text;

  /// Highlighter colour. Defaults to the theme's.
  final Color? color;

  /// Optional text style.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return CustomPaint(
      painter: _HighlightPainter(
        theme: theme,
        seed: Sketcher.seedFor('hl', text),
        color: color ?? theme.highlightColor,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          text,
          style: (style ?? const TextStyle()).copyWith(
            color: style?.color ?? theme.onHighlightColor,
          ),
        ),
      ),
    );
  }
}

class _HighlightPainter extends SketchPainter {
  _HighlightPainter({
    required super.theme,
    required super.seed,
    required this.color,
  });

  final Color color;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final double top = size.height * 0.35;
    final double bottom = size.height * 0.95;
    final Path p = Path()
      ..moveTo(sketcher.jitter(2), top + sketcher.jitter(2))
      ..lineTo(size.width + sketcher.jitter(3), top + sketcher.jitter(2))
      ..lineTo(size.width - 2 + sketcher.jitter(2), bottom + sketcher.jitter(1))
      ..lineTo(2 + sketcher.jitter(2), bottom + sketcher.jitter(1))
      ..close();
    canvas.drawPath(p, Paint()..color = color.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(_HighlightPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.theme != theme;
}

/// A hand-drawn arrow pointing from one corner of its box to the other, for
/// annotating prototypes. Pair with a [Stack] and [Positioned].
class SketchArrow extends StatelessWidget {
  /// Creates an arrow.
  const SketchArrow({
    super.key,
    this.width = 80,
    this.height = 40,
    this.direction = AxisDirection.right,
    this.curved = true,
    this.color,
  });

  /// Box width.
  final double width;

  /// Box height.
  final double height;

  /// Which way the head points.
  final AxisDirection direction;

  /// Whether the shaft curves.
  final bool curved;

  /// Arrow colour. Defaults to the accent colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _ArrowPainter(
            theme: theme,
            seed: Sketcher.seedFor('arrow', direction, width),
            direction: direction,
            curved: curved,
            color: color ?? theme.accentColor,
          ),
        ),
      ),
    );
  }
}

class _ArrowPainter extends SketchPainter {
  _ArrowPainter({
    required super.theme,
    required super.seed,
    required this.direction,
    required this.curved,
    required this.color,
  });

  final AxisDirection direction;
  final bool curved;
  final Color color;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final (Offset from, Offset to) = switch (direction) {
      AxisDirection.right => (
        Offset(4, size.height - 6),
        Offset(size.width - 4, size.height / 2),
      ),
      AxisDirection.left => (
        Offset(size.width - 4, size.height - 6),
        Offset(4, size.height / 2),
      ),
      AxisDirection.down => (
        Offset(size.width / 2 - 10, 4),
        Offset(size.width / 2, size.height - 4),
      ),
      AxisDirection.up => (
        Offset(size.width / 2 - 10, size.height - 4),
        Offset(size.width / 2, 4),
      ),
    };
    final Paint paint = inkPaint(color, widthFactor: 1.2);
    if (!curved) {
      canvas.drawPath(sketcher.arrow(from, to), paint);
      return;
    }
    final Offset mid = Offset.lerp(from, to, 0.5)!;
    final Offset dir = to - from;
    final Offset normal = Offset(-dir.dy, dir.dx) / dir.distance;
    final Offset control = mid + normal * (dir.distance * 0.25);
    final Path shaft = Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);
    canvas.drawPath(sketcher.roughen(shaft, step: 8), paint);
    // Head follows the curve's final tangent.
    final Offset tangent = to - control;
    final Offset back = tangent / tangent.distance;
    final Path head = Path();
    for (final double sign in <double>[-1, 1]) {
      final double a = math.atan2(-back.dy, -back.dx) + 0.5 * sign;
      sketcher.line(head, to, to + Offset(math.cos(a), math.sin(a)) * 11);
    }
    canvas.drawPath(head, paint);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      oldDelegate.direction != direction ||
      oldDelegate.curved != curved ||
      oldDelegate.color != color ||
      oldDelegate.theme != theme;
}

/// A hand-drawn tooltip shown on hover or long press, built on [RawTooltip].
class SketchTooltip extends StatelessWidget {
  /// Creates a tooltip.
  const SketchTooltip({super.key, required this.message, required this.child});

  /// Tooltip text, also read by screen readers.
  final String message;

  /// The widget the tooltip describes.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return RawTooltip(
      semanticsTooltip: message,
      hoverDelay: const Duration(milliseconds: 400),
      tooltipBuilder: (BuildContext context, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SketchScope(
            data: theme,
            child: DecoratedBox(
              decoration: SketchDecoration.fromTheme(
                theme,
                fill: SketchFill.solid,
                fillColor: theme.surfaceColor,
                seed: Sketcher.seedFor('tip', message),
              ).copyWith(doubleStroke: false),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Text(
                  message,
                  style: theme.captionStyle.copyWith(color: theme.inkColor),
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// A top bar with a title, optional leading widget and actions, underlined
/// with a pencil rule.
class SketchToolbar extends StatelessWidget {
  /// Creates a toolbar.
  const SketchToolbar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const <Widget>[],
  });

  /// Title widget, usually [Text].
  final Widget title;

  /// Widget before the title, such as a menu button.
  final Widget? leading;

  /// Widgets at the end.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return DecoratedBox(
      decoration: SketchDecoration.fromTheme(
        theme,
        shape: SketchShape.underline,
        seed: 404,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        child: Row(
          children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Semantics(
                header: true,
                child: DefaultTextStyle.merge(
                  style: theme.headingStyle,
                  child: title,
                ),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}
