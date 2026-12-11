import 'package:flutter/widgets.dart';

import '../painting/terminal_painters.dart';
import '../theme/terminal_theme.dart';
import 'terminal_button.dart';

/// A panel framed by a box-drawing border, with an optional title set into the
/// top edge, like `┌─[ TITLE ]────┐`.
class TerminalBox extends StatelessWidget {
  /// Creates a framed panel.
  const TerminalBox({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.borderStyle,
    this.color,
    this.padding,
    this.fill,
  });

  /// The panel content.
  final Widget child;

  /// Optional title shown in the top border.
  final String? title;

  /// Optional widget shown at the right of the top border (for example a
  /// close button).
  final Widget? trailing;

  /// Overrides the theme's [TerminalThemeData.borderStyle].
  final TerminalBorderStyle? borderStyle;

  /// Line colour; defaults to the theme foreground.
  final Color? color;

  /// Content padding; defaults to one spacing unit vertically and two
  /// horizontally.
  final EdgeInsetsGeometry? padding;

  /// Background fill; defaults to the theme background so the box covers
  /// whatever is behind it.
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final TerminalBorderStyle style = borderStyle ?? theme.borderStyle;
    final Color line = color ?? theme.foreground;
    final double inset = TerminalBorderPainter.insetFor(
      style,
      theme.borderWidth,
    );
    final bool hasHeader = title != null || trailing != null;
    final double headerHalf = hasHeader ? theme.lineHeight / 2 : 0;
    final Color paper = fill ?? theme.background;

    final Widget framed = CustomPaint(
      painter: TerminalBorderPainter(
        color: line,
        style: style,
        strokeWidth: theme.borderWidth,
        glowRadius: theme.glowRadius,
        glowOpacity: theme.glowOpacity * 0.6,
        fill: paper,
      ),
      child: Padding(
        padding: EdgeInsets.all(inset).add(
          padding ??
              EdgeInsets.fromLTRB(
                theme.spacing * 1.5,
                theme.spacing + headerHalf,
                theme.spacing * 1.5,
                theme.spacing,
              ),
        ),
        child: child,
      ),
    );

    if (!hasHeader) return framed;

    Widget label(Widget w) => ColoredBox(
      color: paper,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: theme.cellWidth / 2),
        child: w,
      ),
    );

    return Stack(
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(top: headerHalf),
          child: framed,
        ),
        Positioned(
          top: 0,
          left: theme.spacing * 1.5,
          right: theme.spacing * 1.5,
          height: theme.lineHeight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              if (title != null)
                Flexible(
                  child: label(
                    Semantics(
                      header: true,
                      child: Text(
                        '[ ${title!.toUpperCase()} ]',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.styleFor(line),
                      ),
                    ),
                  ),
                ),
              if (trailing != null) label(trailing!),
            ],
          ),
        ),
      ],
    );
  }
}

/// A titled window: a [TerminalBox] with a double border by default and an
/// optional `[X]` close control in the title bar.
class TerminalWindow extends StatelessWidget {
  /// Creates a window.
  const TerminalWindow({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.borderStyle = TerminalBorderStyle.double,
    this.padding,
  });

  /// Window title.
  final String title;

  /// Window content.
  final Widget child;

  /// Called when the close control is activated. If null, no close control is
  /// shown.
  final VoidCallback? onClose;

  /// Frame style.
  final TerminalBorderStyle borderStyle;

  /// Content padding.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return TerminalBox(
      title: title,
      borderStyle: borderStyle,
      padding: padding,
      trailing: onClose == null
          ? null
          : TerminalButton(
              onPressed: onClose,
              label: 'X',
              semanticLabel: 'Close $title',
              dense: true,
            ),
      child: child,
    );
  }
}

/// A horizontal rule drawn in a box-drawing line style, with an optional
/// centred label: `──── LABEL ────`.
class TerminalDivider extends StatelessWidget {
  /// Creates a divider.
  const TerminalDivider({super.key, this.label, this.borderStyle, this.color});

  /// Optional label in the middle of the rule.
  final String? label;

  /// Overrides the theme border style.
  final TerminalBorderStyle? borderStyle;

  /// Line colour; defaults to the theme's dim colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final Color c = color ?? theme.dim;
    final Widget rule = SizedBox(
      height: theme.lineHeight,
      child: CustomPaint(
        painter: TerminalRulePainter(
          color: c,
          style: borderStyle ?? theme.borderStyle,
          strokeWidth: theme.borderWidth,
        ),
        size: Size.infinite,
      ),
    );
    if (label == null) return ExcludeSemantics(child: rule);
    return Row(
      children: <Widget>[
        SizedBox(
          width: theme.cellWidth * 3,
          child: ExcludeSemantics(child: rule),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.cellWidth),
          child: Text(label!.toUpperCase(), style: theme.styleFor(c)),
        ),
        Expanded(child: ExcludeSemantics(child: rule)),
      ],
    );
  }
}
