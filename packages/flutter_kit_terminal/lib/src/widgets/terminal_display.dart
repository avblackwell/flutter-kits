import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/terminal_control.dart';
import '../theme/terminal_theme.dart';

/// A selectable row in a list: `> TITLE            trailing`.
class TerminalListTile extends StatelessWidget {
  /// Creates a list tile.
  const TerminalListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.selected = false,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
  });

  /// Main text.
  final String title;

  /// Secondary text shown dimmed under the title.
  final String? subtitle;

  /// Short text before the title, such as an index or type tag.
  final String? leading;

  /// Text aligned to the right edge, such as a size or date.
  final String? trailing;

  /// Whether the row is selected. Selected rows show a `>` marker and inverse
  /// video.
  final bool selected;

  /// Called when activated. Null makes the row non-interactive.
  final VoidCallback? onTap;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    Widget content(Set<WidgetState> states) {
      final bool enabled =
          !states.contains(WidgetState.disabled) || onTap == null;
      final Set<WidgetState> visual = onTap == null
          ? <WidgetState>{if (selected) WidgetState.selected}
          : states;
      final TerminalInk ink = TerminalInk.resolve(theme, visual);
      final bool marked = selected || states.contains(WidgetState.focused);
      final TextStyle sub = ink.fill == null
          ? theme.styleFor(theme.dim)
          : ink.style(theme).copyWith(color: ink.text.withValues(alpha: 0.75));
      return ink.paint(
        theme,
        ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: theme.cellWidth / 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(marked && enabled ? '> ' : '  '),
                if (leading != null) Text('$leading '),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                if (trailing != null) Text(' $trailing'),
              ],
            ),
          ),
        ),
      );
    }

    return Semantics(
      button: onTap != null,
      selected: selected,
      label: subtitle == null ? title : '$title, $subtitle',
      value: trailing,
      child: onTap == null
          ? content(const <WidgetState>{})
          : TerminalControl(
              onActivate: onTap,
              selected: selected,
              focusNode: focusNode,
              autofocus: autofocus,
              builder: (BuildContext context, Set<WidgetState> states) =>
                  content(states),
            ),
    );
  }
}

/// A scrollbar styled as a text-mode track with a solid thumb.
///
/// Wrap a scrollable and pass the same [controller] to both.
class TerminalScrollbar extends StatelessWidget {
  /// Creates a scrollbar.
  const TerminalScrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thumbVisibility = true,
  });

  /// The scrollable.
  final Widget child;

  /// The scroll controller shared with [child].
  final ScrollController? controller;

  /// Whether the thumb is always shown.
  final bool thumbVisibility;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return RawScrollbar(
      controller: controller,
      thumbVisibility: thumbVisibility,
      trackVisibility: thumbVisibility,
      thickness: theme.cellWidth,
      radius: Radius.zero,
      trackRadius: Radius.zero,
      thumbColor: theme.foreground,
      trackColor: theme.foreground.withValues(alpha: 0.12),
      trackBorderColor: theme.dim.withValues(alpha: 0.5),
      minThumbLength: theme.lineHeight,
      interactive: true,
      child: child,
    );
  }
}

/// One key hint in a [TerminalStatusBar]: `F1 Help`.
@immutable
class TerminalKeyHint {
  /// Creates a key hint.
  const TerminalKeyHint({
    required this.keyLabel,
    required this.label,
    this.onPressed,
  });

  /// The key name, such as `F1` or `^X`.
  final String keyLabel;

  /// What the key does.
  final String label;

  /// Optional pointer action, mirroring the key.
  final VoidCallback? onPressed;
}

/// A bottom bar of function-key hints, like `F1 Help  F2 Save  F10 Quit`.
///
/// This widget only displays hints. Bind the keys themselves with
/// [CallbackShortcuts] or [Shortcuts] around your screen.
class TerminalStatusBar extends StatelessWidget {
  /// Creates a status bar.
  const TerminalStatusBar({super.key, required this.hints, this.message});

  /// Key hints, left to right.
  final List<TerminalKeyHint> hints;

  /// Optional status text shown at the right.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return Semantics(
      container: true,
      child: ColoredBox(
        color: theme.foreground.withValues(alpha: 0.12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Wrap(
                spacing: theme.cellWidth,
                children: <Widget>[
                  for (final TerminalKeyHint h in hints)
                    Semantics(
                      button: h.onPressed != null,
                      label: '${h.keyLabel}, ${h.label}',
                      child: ExcludeSemantics(
                        child: GestureDetector(
                          onTap: h.onPressed,
                          child: MouseRegion(
                            cursor: h.onPressed == null
                                ? MouseCursor.defer
                                : SystemMouseCursors.click,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                ColoredBox(
                                  color: theme.foreground,
                                  child: Text(
                                    h.keyLabel,
                                    style: theme.textStyle.copyWith(
                                      color: theme.background,
                                    ),
                                  ),
                                ),
                                Text(' ${h.label}', style: theme.baseTextStyle),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (message != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: theme.cellWidth),
                child: Semantics(
                  liveRegion: true,
                  child: Text(message!, style: theme.styleFor(theme.accent)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A plain text-mode data table with an inverse header row.
///
/// Exposes table, row, column-header and cell semantics roles.
class TerminalTable extends StatelessWidget {
  /// Creates a table.
  const TerminalTable({
    super.key,
    required this.columns,
    required this.rows,
    this.columnFlex,
  });

  /// Header labels.
  final List<String> columns;

  /// Cell text, one list per row, each the same length as [columns].
  final List<List<String>> rows;

  /// Optional relative column widths, one per column. Defaults to equal.
  final List<int>? columnFlex;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final EdgeInsets cellPad = EdgeInsets.symmetric(
      horizontal: theme.cellWidth / 2,
    );
    final TextStyle header = theme.textStyle.copyWith(color: theme.background);
    final BorderSide rule = BorderSide(color: theme.dim.withValues(alpha: 0.6));

    Widget row(List<String> cells, {required bool isHeader, Color? fill}) {
      return Semantics(
        role: SemanticsRole.row,
        container: true,
        explicitChildNodes: true,
        child: DecoratedBox(
          decoration: BoxDecoration(color: fill),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int c = 0; c < columns.length; c++)
                  Expanded(
                    flex: columnFlex?[c] ?? 1,
                    child: Semantics(
                      role: isHeader
                          ? SemanticsRole.columnHeader
                          : SemanticsRole.cell,
                      container: true,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: c == 0 ? null : Border(left: rule),
                        ),
                        child: Padding(
                          padding: cellPad,
                          child: Text(
                            c < cells.length
                                ? (isHeader ? cells[c].toUpperCase() : cells[c])
                                : '',
                            style: isHeader ? header : theme.baseTextStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Semantics(
      role: SemanticsRole.table,
      container: true,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          row(columns, isHeader: true, fill: theme.foreground),
          for (int r = 0; r < rows.length; r++)
            row(
              rows[r],
              isHeader: false,
              fill: r.isOdd ? theme.foreground.withValues(alpha: 0.06) : null,
            ),
        ],
      ),
    );
  }
}

/// A blinking block cursor `█`, drawn as a box so it does not depend on the
/// font containing the glyph.
class TerminalCursor extends StatefulWidget {
  /// Creates a cursor.
  const TerminalCursor({super.key, this.color});

  /// Cursor colour; defaults to the theme foreground.
  final Color? color;

  @override
  State<TerminalCursor> createState() => _TerminalCursorState();
}

class _TerminalCursorState extends State<TerminalCursor> {
  Timer? _timer;
  bool _visible = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final TerminalThemeData theme = TerminalTheme.of(context);
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _timer?.cancel();
    _timer = null;
    _visible = true;
    if (!reduce) {
      _timer = Timer.periodic(
        theme.cursorBlinkInterval,
        (_) => setState(() => _visible = !_visible),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final Color c = widget.color ?? theme.foreground;
    return ExcludeSemantics(
      child: SizedBox(
        width: theme.cellWidth,
        height: theme.lineHeight,
        child: Center(
          child: Opacity(
            opacity: _visible ? 1 : 0,
            child: Container(
              width: theme.cellWidth,
              height: theme.textStyle.fontSize,
              decoration: BoxDecoration(
                color: c,
                boxShadow: <BoxShadow>[
                  if (theme.glowRadius > 0)
                    BoxShadow(
                      color: c.withValues(alpha: theme.glowOpacity),
                      blurRadius: theme.glowRadius,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Text that types itself out one character at a time, followed by a
/// [TerminalCursor].
///
/// Screen readers receive the full text immediately. When the platform asks
/// to reduce motion, the full text is shown at once.
class TerminalTypewriter extends StatefulWidget {
  /// Creates typewriter text.
  const TerminalTypewriter({
    super.key,
    required this.text,
    this.characterDelay = const Duration(milliseconds: 35),
    this.showCursor = true,
    this.style,
    this.onComplete,
  });

  /// The full text.
  final String text;

  /// Delay between characters.
  final Duration characterDelay;

  /// Whether a blinking cursor follows the text.
  final bool showCursor;

  /// Overrides the theme text style.
  final TextStyle? style;

  /// Called once all text is shown.
  final VoidCallback? onComplete;

  @override
  State<TerminalTypewriter> createState() => _TerminalTypewriterState();
}

class _TerminalTypewriterState extends State<TerminalTypewriter> {
  Timer? _timer;
  int _shown = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer == null && _shown == 0) _start();
  }

  @override
  void didUpdateWidget(TerminalTypewriter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _timer?.cancel();
      _timer = null;
      _shown = 0;
      _start();
    }
  }

  void _start() {
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce || widget.text.isEmpty) {
      _shown = widget.text.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onComplete?.call();
      });
      return;
    }
    _timer = Timer.periodic(widget.characterDelay, (Timer t) {
      setState(() => _shown++);
      if (_shown >= widget.text.length) {
        t.cancel();
        widget.onComplete?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final TextStyle style = widget.style ?? theme.baseTextStyle;
    return Semantics(
      label: widget.text,
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            text: widget.text.substring(0, _shown.clamp(0, widget.text.length)),
            children: <InlineSpan>[
              if (widget.showCursor)
                const WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: TerminalCursor(),
                ),
            ],
          ),
          style: style,
        ),
      ),
    );
  }
}
