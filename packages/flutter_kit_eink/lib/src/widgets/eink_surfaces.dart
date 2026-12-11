import 'package:flutter/widgets.dart';

import '../foundation/eink_focus_frame.dart';
import '../foundation/eink_glyph.dart';
import '../foundation/eink_pressable.dart';
import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';

/// A horizontal or vertical rule.
class EinkDivider extends StatelessWidget {
  /// A hairline rule.
  const EinkDivider({
    super.key,
    this.heavy = false,
    this.doubled = false,
    this.vertical = false,
    this.indent = 0,
  });

  /// Uses [EinkThemeData.ruleWidth] instead of a hairline.
  final bool heavy;

  /// Draws two hairlines, the classic typographic double rule.
  final bool doubled;

  /// Draws a vertical rule.
  final bool vertical;

  /// Inset on both ends.
  final double indent;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final double w = heavy ? theme.ruleWidth : theme.hairlineWidth;
    Widget line() => vertical
        ? Container(width: w, color: theme.ink)
        : Container(height: w, color: theme.ink);
    final Widget rule = doubled
        ? Flex(
            direction: vertical ? Axis.horizontal : Axis.vertical,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              line(),
              const SizedBox(width: 2, height: 2),
              line(),
            ],
          )
        : line();
    return ExcludeSemantics(
      child: Padding(
        padding: vertical
            ? EdgeInsets.symmetric(vertical: indent)
            : EdgeInsetsDirectional.only(start: indent, end: indent),
        child: rule,
      ),
    );
  }
}

/// A small-caps section heading followed by a hairline that runs to the edge.
class EinkSectionHeader extends StatelessWidget {
  /// Creates a section header.
  const EinkSectionHeader(this.text, {super.key});

  /// Heading text.
  final String text;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return Semantics(
      header: true,
      label: text,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: theme.unit),
        child: Row(
          children: <Widget>[
            Text(
              text.toUpperCase(),
              style: theme.typography.label.copyWith(
                color: theme.ink,
                letterSpacing: 2,
              ),
            ),
            SizedBox(width: theme.unit * 1.5),
            Expanded(
              child: Container(height: theme.hairlineWidth, color: theme.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// A bordered paper surface, optionally titled.
class EinkPanel extends StatelessWidget {
  /// Creates a panel.
  const EinkPanel({
    super.key,
    required this.child,
    this.title,
    this.padding,
    this.raised = false,
  });

  /// Contents.
  final Widget child;

  /// Optional title set above a hairline.
  final String? title;

  /// Inner padding; defaults to two units.
  final EdgeInsetsGeometry? padding;

  /// Adds a hard offset shadow, like a card laid on the page.
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.paper,
        border: Border.all(color: theme.ink, width: theme.hairlineWidth),
        boxShadow: raised
            ? <BoxShadow>[
                BoxShadow(color: theme.ink, offset: const Offset(4, 4)),
              ]
            : null,
      ),
      child: Padding(
        padding: padding ?? EdgeInsets.all(theme.unit * 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (title != null) ...<Widget>[
              Semantics(
                header: true,
                child: Text(
                  title!,
                  style: theme.typography.title.copyWith(color: theme.ink),
                ),
              ),
              SizedBox(height: theme.unit),
              Container(height: theme.hairlineWidth, color: theme.ink),
              SizedBox(height: theme.unit * 1.5),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// A compact label. When [onSelected] is given it acts as a filter toggle:
/// selected chips invert.
class EinkChip extends StatelessWidget {
  /// Creates a chip.
  const EinkChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
  });

  /// Chip text.
  final String label;

  /// Whether the chip is selected.
  final bool selected;

  /// Called with the new selection; makes the chip interactive.
  final ValueChanged<bool>? onSelected;

  /// Adds a close glyph that calls this.
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    Widget body(Set<WidgetState> states) {
      final bool inverted = selected != states.contains(WidgetState.pressed);
      final Color fg = inverted ? theme.paper : theme.ink;
      return EinkFocusFrame(
        focused: states.contains(WidgetState.focused),
        gap: 2,
        child: Container(
          height: 30,
          padding: EdgeInsets.symmetric(horizontal: theme.unit * 1.25),
          decoration: BoxDecoration(
            color: inverted
                ? theme.ink
                : states.contains(WidgetState.hovered)
                ? theme.wash
                : theme.paper,
            border: Border.all(color: theme.ink, width: theme.hairlineWidth),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (selected) ...<Widget>[
                EinkGlyph(EinkGlyphs.check, size: 14, color: fg),
                SizedBox(width: theme.unit / 2),
              ],
              Text(
                label,
                style: theme.typography.caption.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (onDeleted != null) ...<Widget>[
                SizedBox(width: theme.unit / 2),
                Semantics(
                  button: true,
                  label: 'Remove $label',
                  onTap: onDeleted,
                  child: GestureDetector(
                    onTap: onDeleted,
                    child: EinkGlyph(EinkGlyphs.close, size: 14, color: fg),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (onSelected == null) {
      return Semantics(
        label: label,
        excludeSemantics: onDeleted == null,
        child: body(const <WidgetState>{}),
      );
    }
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      child: EinkPressable(
        onPressed: () => onSelected!(!selected),
        selected: selected,
        builder: (BuildContext context, Set<WidgetState> states) =>
            ExcludeSemantics(excluding: onDeleted == null, child: body(states)),
      ),
    );
  }
}

/// A small inverted count or status mark.
class EinkBadge extends StatelessWidget {
  /// Creates a badge.
  const EinkBadge(this.text, {super.key, this.semanticLabel});

  /// Badge text, for example "3" or "New".
  final String text;

  /// Overrides [text] for screen readers, for example "3 unread".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    return Semantics(
      label: semanticLabel ?? text,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
        padding: const EdgeInsets.symmetric(horizontal: 5),
        alignment: Alignment.center,
        color: theme.ink,
        child: Text(
          text,
          style: theme.typography.caption.copyWith(
            color: theme.paper,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

/// The tone of an [EinkNotice]. Tones differ by rule weight and glyph, never
/// by colour, so they survive a monochrome panel.
enum EinkNoticeTone {
  /// Neutral information: hairline frame.
  info,

  /// Something needs attention: heavy leading rule.
  warning,

  /// Something went wrong: inverted block.
  error,
}

/// An inline message block, for status or validation summaries.
class EinkNotice extends StatelessWidget {
  /// Creates a notice.
  const EinkNotice({
    super.key,
    required this.message,
    this.title,
    this.tone = EinkNoticeTone.info,
    this.onDismissed,
  });

  /// Body text.
  final String message;

  /// Optional bold lead-in.
  final String? title;

  /// Visual tone.
  final EinkNoticeTone tone;

  /// Adds a dismiss button.
  final VoidCallback? onDismissed;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final bool inverted = tone == EinkNoticeTone.error;
    final Color fg = inverted ? theme.paper : theme.ink;
    final Border border = switch (tone) {
      EinkNoticeTone.info => Border.all(
        color: theme.ink,
        width: theme.hairlineWidth,
      ),
      EinkNoticeTone.warning => Border(
        left: BorderSide(color: theme.ink, width: theme.ruleWidth * 3),
        top: theme.hairline,
        right: theme.hairline,
        bottom: theme.hairline,
      ),
      EinkNoticeTone.error => Border.all(
        color: theme.ink,
        width: theme.ruleWidth,
      ),
    };
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          color: inverted ? theme.ink : theme.paper,
          border: border,
        ),
        padding: EdgeInsets.all(theme.unit * 1.5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    if (title != null)
                      TextSpan(
                        text: '$title  ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    TextSpan(text: message),
                  ],
                ),
                style: theme.typography.body.copyWith(color: fg),
              ),
            ),
            if (onDismissed != null)
              Semantics(
                button: true,
                label: 'Dismiss',
                child: EinkPressable(
                  excludeChildSemantics: true,
                  onPressed: onDismissed,
                  builder: (BuildContext context, Set<WidgetState> states) =>
                      EinkFocusFrame(
                        focused: states.contains(WidgetState.focused),
                        gap: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: EinkGlyph(
                            EinkGlyphs.close,
                            size: 18,
                            color: fg,
                          ),
                        ),
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A paragraph opening with a drop capital that spans [lines] lines.
class EinkDropCapParagraph extends StatelessWidget {
  /// Creates a paragraph from [text]; its first character becomes the cap.
  const EinkDropCapParagraph(this.text, {super.key, this.lines = 3})
    : assert(text.length > 1),
      assert(lines >= 2);

  /// Paragraph text.
  final String text;

  /// How many body lines the cap spans.
  final int lines;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final TextStyle body = theme.typography.body.copyWith(color: theme.ink);
    final double lineHeight = (body.fontSize ?? 16) * (body.height ?? 1.5);
    final double capSize = lineHeight * lines * 0.92;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final capPainter = TextPainter(
            text: TextSpan(
              text: text.substring(0, 1),
              style: theme.typography.display.copyWith(
                fontSize: capSize,
                height: 0.82,
                color: theme.ink,
              ),
            ),
            textDirection: Directionality.of(context),
            textScaler: scaler,
          )..layout();
          final double capWidth = capPainter.width + theme.unit;
          capPainter.dispose();

          final String rest = text.substring(1);
          final restPainter = TextPainter(
            text: TextSpan(text: rest, style: body),
            textDirection: Directionality.of(context),
            textScaler: scaler,
          )..layout(maxWidth: constraints.maxWidth - capWidth);
          final int lineCount = restPainter.computeLineMetrics().length;
          final int split = lineCount <= lines
              ? rest.length
              : restPainter
                    .getPositionForOffset(
                      Offset(0, scaler.scale(lineHeight) * lines + 1),
                    )
                    .offset;
          restPainter.dispose();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: capWidth,
                    child: Text(
                      text.substring(0, 1),
                      style: theme.typography.display.copyWith(
                        fontSize: capSize,
                        height: 0.82,
                        color: theme.ink,
                      ),
                    ),
                  ),
                  Expanded(child: Text(rest.substring(0, split), style: body)),
                ],
              ),
              if (split < rest.length)
                Text(rest.substring(split).trimLeft(), style: body),
            ],
          );
        },
      ),
    );
  }
}
