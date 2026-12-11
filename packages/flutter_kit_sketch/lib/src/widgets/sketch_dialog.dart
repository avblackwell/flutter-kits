import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../painting/sketch_decoration.dart';
import '../painting/sketcher.dart';
import '../theme/sketch_theme.dart';
import 'interactive.dart';
import 'sketch_box.dart';
import 'sketch_button.dart';
import 'sketch_icon.dart';

/// Shows a modal sketch dialog that drops onto the page with a slight tilt.
///
/// Returns the value passed to [Navigator.pop].
Future<T?> showSketchDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
}) {
  final SketchThemeData theme = SketchTheme.of(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: theme.scrimColor,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) => SketchScope(
          data: theme,
          child: SafeArea(
            child: Center(child: Builder(builder: builder)),
          ),
        ),
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          final double t = Curves.easeOutBack.transform(animation.value);
          return FadeTransition(
            opacity: animation,
            child: Transform.rotate(
              angle: (1 - t) * -0.06,
              child: Transform.scale(scale: 0.9 + 0.1 * t, child: child),
            ),
          );
        },
  );
}

/// A hand-drawn dialog card with a title, content and action buttons.
///
/// Show it with [showSketchDialog].
class SketchDialog extends StatelessWidget {
  /// Creates a dialog.
  const SketchDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const <Widget>[],
    this.icon,
    this.maxWidth = 420,
  });

  /// Heading text.
  final String? title;

  /// Body, usually [Text].
  final Widget? content;

  /// Buttons along the bottom, usually [SketchButton]s.
  final List<Widget> actions;

  /// Optional icon beside the title.
  final Widget? icon;

  /// Maximum width.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    return Semantics(
      role: SemanticsRole.dialog,
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SketchBox(
            backgroundColor: theme.surfaceColor,
            shadow: true,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
            seed: Sketcher.seedFor('dialog', title),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (title != null)
                  Row(
                    children: <Widget>[
                      if (icon != null) ...<Widget>[
                        icon!,
                        const SizedBox(width: 10),
                      ],
                      Expanded(child: Text(title!, style: theme.headingStyle)),
                    ],
                  ),
                if (title != null) const SketchDivider(thickness: 18),
                if (content != null)
                  Flexible(
                    child: SingleChildScrollView(
                      child: DefaultTextStyle.merge(
                        style: theme.textStyle,
                        child: content!,
                      ),
                    ),
                  ),
                if (actions.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12,
                    runSpacing: 12,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A framed panel with a hatched title strip and optional close button,
/// like a window drawn on a whiteboard.
class SketchWindow extends StatelessWidget {
  /// Creates a window.
  const SketchWindow({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.all(16),
  });

  /// Title in the strip.
  final String title;

  /// Window content.
  final Widget child;

  /// Shows a close button when non-null.
  final VoidCallback? onClose;

  /// Extra widgets at the end of the title strip.
  final List<Widget> actions;

  /// Padding around [child].
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    final int seed = Sketcher.seedFor('window', title);
    return Semantics(
      container: true,
      label: title,
      explicitChildNodes: true,
      child: SketchBox(
        shape: SketchShape.rectangle,
        backgroundColor: theme.surfaceColor,
        shadow: true,
        padding: EdgeInsets.zero,
        seed: seed,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            CustomPaint(
              painter: _TitleStripPainter(theme: theme, seed: seed + 1),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 2, 2, 4),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: theme.textStyle.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    ...actions,
                    if (onClose != null)
                      SketchIconButton(
                        onPressed: onClose,
                        tooltip: 'Close $title',
                        outlined: false,
                        icon: const SketchIcon(SketchIcons.close),
                      ),
                  ],
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _TitleStripPainter extends SketchPainter {
  _TitleStripPainter({required super.theme, required super.seed});

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    final Rect strip = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(strip)
      ..drawPath(
        sketcher.hatch(
          strip,
          gap: theme.hatchGap * 1.4,
          angle: theme.hatchAngle,
        ),
        inkPaint(theme.mutedInkColor.withValues(alpha: 0.35), widthFactor: 0.7),
      )
      ..restore();
    final Path p = Path();
    sketcher.line(
      p,
      Offset(0, size.height - 1),
      Offset(size.width, size.height - 1),
      overshoot: 2,
    );
    canvas.drawPath(p, inkPaint(theme.inkColor));
  }

  @override
  bool shouldRepaint(_TitleStripPainter oldDelegate) =>
      oldDelegate.theme != theme;
}

/// A hand-drawn list row with optional leading and trailing widgets.
///
/// When [selected], a highlighter stroke is swiped behind it.
class SketchListTile extends StatelessWidget {
  /// Creates a list tile.
  const SketchListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.showDivider = true,
  });

  /// Main text.
  final Widget title;

  /// Secondary text.
  final Widget? subtitle;

  /// Widget before the text.
  final Widget? leading;

  /// Widget after the text.
  final Widget? trailing;

  /// Makes the row tappable.
  final VoidCallback? onTap;

  /// Whether to highlight the row.
  final bool selected;

  /// Whether to draw a pencil rule under the row.
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final SketchThemeData theme = SketchTheme.of(context);
    Widget row(Set<WidgetState> states) {
      final bool active =
          states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.pressed);
      final Widget content = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  DefaultTextStyle.merge(
                    style: theme.textStyle.copyWith(
                      fontWeight: selected ? FontWeight.w700 : null,
                      color: selected || active ? theme.onHighlightColor : null,
                    ),
                    child: title,
                  ),
                  if (subtitle != null)
                    DefaultTextStyle.merge(
                      style: theme.captionStyle.copyWith(
                        color: selected || active
                            ? theme.onHighlightColor.withValues(alpha: 0.75)
                            : null,
                      ),
                      child: subtitle!,
                    ),
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 10),
              trailing!,
            ],
          ],
        ),
      );
      return SketchFocusRing(
        visible: states.contains(WidgetState.focused),
        outset: 0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: CustomPaint(
            painter: _ListTilePainter(
              theme: theme,
              seed: title.hashCode & 0xffff,
              selected: selected,
              active: active,
              divider: showDivider,
            ),
            child: content,
          ),
        ),
      );
    }

    return MergeSemantics(
      child: Semantics(
        selected: selected,
        button: onTap != null,
        child: onTap == null
            ? row(const <WidgetState>{})
            : SketchInteractive(
                onTap: onTap,
                selected: selected,
                builder: (BuildContext context, Set<WidgetState> states) =>
                    row(states),
              ),
      ),
    );
  }
}

class _ListTilePainter extends SketchPainter {
  _ListTilePainter({
    required super.theme,
    required super.seed,
    required this.selected,
    required this.active,
    required this.divider,
  });

  final bool selected;
  final bool active;
  final bool divider;

  @override
  void paintSketch(Canvas canvas, Size size, Sketcher sketcher) {
    if (selected || active) {
      // A fat highlighter stroke, slightly tilted, behind the row.
      final Rect band = Rect.fromLTRB(
        4,
        size.height * 0.18,
        size.width - 4,
        size.height * 0.82,
      );
      final Path swipe = Path();
      final double tilt = sketcher.jitter(2);
      swipe
        ..moveTo(band.left, band.top + tilt)
        ..lineTo(band.right, band.top - tilt)
        ..lineTo(band.right - 3, band.bottom - tilt)
        ..lineTo(band.left + 2, band.bottom + tilt)
        ..close();
      canvas.drawPath(
        swipe,
        Paint()
          ..color = theme.highlightColor.withValues(
            alpha: selected ? 0.85 : 0.4,
          ),
      );
    }
    if (divider) {
      final Path p = Path();
      sketcher.line(
        p,
        Offset(8, size.height - 1),
        Offset(size.width - 8, size.height - 1),
      );
      canvas.drawPath(
        p,
        inkPaint(theme.mutedInkColor.withValues(alpha: 0.6), widthFactor: 0.8),
      );
    }
  }

  @override
  bool shouldRepaint(_ListTilePainter oldDelegate) =>
      oldDelegate.selected != selected ||
      oldDelegate.active != active ||
      oldDelegate.divider != divider ||
      oldDelegate.theme != theme;
}

/// A small helper so [SketchDialog] callers can quickly build a
/// confirm/cancel pair.
class SketchDialogActions {
  const SketchDialogActions._();

  /// Returns Cancel and confirm buttons that pop `false` and `true`.
  static List<Widget> confirm(
    BuildContext context, {
    String cancelLabel = 'Cancel',
    String confirmLabel = 'OK',
    bool destructive = false,
  }) {
    return <Widget>[
      SketchButton(
        variant: SketchButtonVariant.text,
        onPressed: () => Navigator.of(context).pop(false),
        child: Text(cancelLabel),
      ),
      SketchButton(
        variant: destructive
            ? SketchButtonVariant.danger
            : SketchButtonVariant.primary,
        autofocus: true,
        onPressed: () => Navigator.of(context).pop(true),
        child: Text(confirmLabel),
      ),
    ];
  }
}
