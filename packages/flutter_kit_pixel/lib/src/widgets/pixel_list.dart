/// @docImport '../foundation/pixel_icon.dart';
library;

import 'package:flutter/widgets.dart';

import '../foundation/pixel_interaction.dart';
import '../theme/pixel_theme.dart';

/// A row for lists: optional [leading], a title and subtitle, and optional
/// [trailing]. Tappable when [onTap] is set; [selected] rows are
/// highlighted with an accent bar.
class PixelListTile extends StatelessWidget {
  /// Creates a list row.
  const PixelListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.selected = false,
    this.onTap,
  });

  /// The main text.
  final String title;

  /// Secondary text below [title].
  final String? subtitle;

  /// A widget before the text, usually a [PixelIcon].
  final Widget? leading;

  /// A widget after the text.
  final Widget? trailing;

  /// Whether the row is the current selection.
  final bool selected;

  /// Called when the row is tapped or activated.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    Widget row(PixelControlState state) {
      final bool active = state.hovered || state.focused;
      final Color? background = selected
          ? theme.surfaceSunken
          : active
          ? Color.lerp(theme.surface, theme.surfaceSunken, 0.5)
          : null;
      return PixelFocusOutline(
        visible: state.focused,
        child: Container(
          color: background,
          child: Row(
            children: <Widget>[
              Container(
                width: theme.px(1),
                height: theme.px(12),
                color: selected ? theme.primary : null,
              ),
              SizedBox(width: theme.px(3)),
              if (leading != null) ...<Widget>[
                IconTheme.merge(
                  data: IconThemeData(
                    color: selected ? theme.primary : theme.text,
                  ),
                  child: leading!,
                ),
                SizedBox(width: theme.px(3)),
              ],
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: theme.px(2)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        style: theme.labelStyle.copyWith(
                          color: selected ? theme.primary : theme.text,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: theme.bodyStyle.copyWith(
                            color: theme.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (trailing != null) ...<Widget>[
                SizedBox(width: theme.px(3)),
                trailing!,
              ],
              SizedBox(width: theme.px(3)),
            ],
          ),
        ),
      );
    }

    if (onTap == null) {
      return MergeSemantics(
        child: Semantics(
          selected: selected,
          child: row(const PixelControlState()),
        ),
      );
    }
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        onTap: onTap,
        child: PixelTappable(
          onTap: onTap,
          builder: (BuildContext context, PixelControlState state) =>
              row(state),
        ),
      ),
    );
  }
}

/// A dashed horizontal rule, one art pixel thick.
class PixelDivider extends StatelessWidget {
  /// Creates a divider.
  const PixelDivider({super.key, this.color, this.indent = 0});

  /// Line color. Defaults to [PixelThemeData.shade].
  final Color? color;

  /// Empty space on both ends.
  final double indent;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: indent, vertical: theme.px(1)),
      child: CustomPaint(
        size: Size(double.infinity, theme.pixelSize),
        painter: _DashPainter(color ?? theme.shade, theme.pixelSize),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color, this.p);

  final Color color;
  final double p;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (double x = 0; x < size.width; x += p * 3) {
      canvas.drawRect(Rect.fromLTWH(x, 0, p * 2, p), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color || old.p != p;
}

/// A chunky, square-cornered scrollbar with a framed track.
///
/// Wraps [RawScrollbar]; use it like any scrollbar, or install
/// [PixelScrollBehavior] to get it on every scrollable automatically.
class PixelScrollbar extends StatelessWidget {
  /// Creates a scrollbar around a scrollable [child].
  const PixelScrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thumbVisibility = true,
  });

  /// The scrollable widget.
  final Widget child;

  /// The scroll controller shared with [child], if any.
  final ScrollController? controller;

  /// Whether the thumb shows even when not scrolling.
  final bool thumbVisibility;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return RawScrollbar(
      controller: controller,
      thumbVisibility: thumbVisibility,
      trackVisibility: thumbVisibility,
      thickness: theme.px(5),
      thumbColor: theme.primary,
      trackColor: theme.surfaceSunken,
      trackBorderColor: theme.outline,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: theme.outline, width: theme.pixelSize),
      ),
      minThumbLength: theme.px(10),
      fadeDuration: Duration.zero,
      timeToFade: const Duration(milliseconds: 800),
      child: child,
    );
  }
}

/// A [ScrollBehavior] that uses [PixelScrollbar] on desktop, clamps at the
/// edges instead of stretching or glowing.
class PixelScrollBehavior extends ScrollBehavior {
  /// Creates the pixel scroll behavior.
  const PixelScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    switch (axisDirectionToAxis(details.direction)) {
      case Axis.horizontal:
        return child;
      case Axis.vertical:
        switch (getPlatform(context)) {
          case TargetPlatform.linux:
          case TargetPlatform.macOS:
          case TargetPlatform.windows:
            return PixelScrollbar(controller: details.controller, child: child);
          case TargetPlatform.android:
          case TargetPlatform.fuchsia:
          case TargetPlatform.iOS:
            return child;
        }
    }
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();
}
