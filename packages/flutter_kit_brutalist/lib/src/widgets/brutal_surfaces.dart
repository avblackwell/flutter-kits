import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../foundation/brutal_icon.dart';
import '../theme/brutalist_theme.dart';
import '../theme/brutalist_theme_data.dart';

/// A raised content block, optionally with a colored header strip.
class BrutalCard extends StatelessWidget {
  /// Creates a card.
  const BrutalCard({
    super.key,
    this.title,
    this.tone = BrutalTone.neutral,
    this.headerTone,
    this.padding,
    required this.child,
  });

  /// Text for the header strip. No header is drawn when null.
  final String? title;

  /// The body fill color role.
  final BrutalTone tone;

  /// The header fill color role. Defaults to [BrutalTone.primary].
  final BrutalTone? headerTone;

  /// Space around [child]. Defaults to twice the theme spacing.
  final EdgeInsetsGeometry? padding;

  /// The body.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final BrutalTone header = headerTone ?? BrutalTone.primary;
    final Widget body = Padding(
      padding: padding ?? EdgeInsets.all(theme.spacing * 2),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: theme.colors.onToneOf(tone)),
        child: child,
      ),
    );
    return Semantics(
      container: true,
      child: BrutalBox(
        color: theme.colors.tone(tone),
        clip: Clip.antiAlias,
        child: title == null
            ? body
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: theme.spacing * 2,
                      vertical: theme.spacing * 1.25,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colors.tone(header),
                      border: Border(bottom: theme.border),
                    ),
                    child: Semantics(
                      header: true,
                      child: Text(
                        title!,
                        style: theme.textStyles.title.copyWith(
                          color: theme.colors.onToneOf(header),
                        ),
                      ),
                    ),
                  ),
                  body,
                ],
              ),
      ),
    );
  }
}

/// A small label slapped onto things: a status, a count, "NEW!".
///
/// Give it a [rotation] (in degrees) for a sticker look.
class BrutalBadge extends StatelessWidget {
  /// Creates a badge.
  const BrutalBadge({
    super.key,
    required this.label,
    this.tone = BrutalTone.danger,
    this.rotation = 0,
  });

  /// The badge text. Kept short.
  final String label;

  /// The fill color role.
  final BrutalTone tone;

  /// Tilt in degrees.
  final double rotation;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return Transform.rotate(
      angle: rotation * math.pi / 180,
      child: BrutalBox(
        color: theme.colors.tone(tone),
        shadowScale: 0.5,
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing,
          vertical: theme.spacing * 0.25,
        ),
        child: Text(
          label.toUpperCase(),
          style: theme.textStyles.label.copyWith(
            fontSize: 12,
            letterSpacing: 1,
            color: theme.colors.onToneOf(tone),
          ),
        ),
      ),
    );
  }
}

/// An inline message box with an icon, for info, success, warnings and
/// errors.
///
/// Set [assertive] for messages that appear in response to an action and
/// should be announced by screen readers straight away.
class BrutalAlert extends StatelessWidget {
  /// Creates an alert.
  const BrutalAlert({
    super.key,
    required this.message,
    this.title,
    this.tone = BrutalTone.accent,
    this.icon,
    this.onDismissed,
    this.assertive = false,
  });

  /// The body text.
  final String message;

  /// Bold text above [message].
  final String? title;

  /// The fill color role.
  final BrutalTone tone;

  /// Overrides the icon chosen from [tone].
  final BrutalIcons? icon;

  /// Shows a close button that calls this.
  final VoidCallback? onDismissed;

  /// Whether screen readers should announce the alert as it appears.
  final bool assertive;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final Color fg = theme.colors.onToneOf(tone);
    final BrutalIcons glyph =
        icon ??
        switch (tone) {
          BrutalTone.success => BrutalIcons.check,
          BrutalTone.warning || BrutalTone.danger => BrutalIcons.warning,
          _ => BrutalIcons.info,
        };
    return Semantics(
      role: assertive ? SemanticsRole.alert : SemanticsRole.status,
      container: true,
      explicitChildNodes: true,
      child: BrutalBox(
        color: theme.colors.tone(tone),
        padding: EdgeInsets.all(theme.spacing * 1.5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            BrutalIcon(glyph, size: 26, color: fg),
            SizedBox(width: theme.spacing * 1.5),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (title != null)
                    Text(
                      title!,
                      style: theme.textStyles.label.copyWith(
                        color: fg,
                        fontSize: 16,
                      ),
                    ),
                  Text(
                    message,
                    style: theme.textStyles.body.copyWith(color: fg),
                  ),
                ],
              ),
            ),
            if (onDismissed != null)
              Semantics(
                container: true,
                button: true,
                label: 'Dismiss',
                child: GestureDetector(
                  onTap: onDismissed,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox.square(
                    dimension: 40,
                    child: Center(
                      child: BrutalIcon(BrutalIcons.close, color: fg),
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

/// A thick horizontal rule.
class BrutalDivider extends StatelessWidget {
  /// Creates a divider.
  const BrutalDivider({super.key, this.spacing});

  /// Total vertical space taken. Defaults to twice the theme spacing.
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return SizedBox(
      height: spacing ?? theme.spacing * 2,
      child: Center(
        child: Container(height: theme.borderWidth, color: theme.colors.ink),
      ),
    );
  }
}

/// A heavy header bar for the top of a screen.
class BrutalTopBar extends StatelessWidget {
  /// Creates a top bar.
  const BrutalTopBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const <Widget>[],
    this.tone = BrutalTone.primary,
  });

  /// The title text.
  final String title;

  /// A widget before the title, such as a menu button.
  final Widget? leading;

  /// Widgets after the title, such as icon buttons.
  final List<Widget> actions;

  /// The fill color role.
  final BrutalTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final double top = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(
        theme.spacing * 2,
        top + theme.spacing,
        theme.spacing * 2,
        theme.spacing,
      ),
      decoration: BoxDecoration(
        color: theme.colors.tone(tone),
        border: Border(bottom: theme.border),
      ),
      child: Row(
        children: <Widget>[
          if (leading != null) ...<Widget>[
            leading!,
            SizedBox(width: theme.spacing * 2),
          ],
          Expanded(
            child: Semantics(
              header: true,
              headingLevel: 1,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyles.title.copyWith(
                  fontSize: 24,
                  color: theme.colors.onToneOf(tone),
                ),
              ),
            ),
          ),
          for (final Widget a in actions) ...<Widget>[
            SizedBox(width: theme.spacing * 1.5),
            a,
          ],
        ],
      ),
    );
  }
}

/// A banner of text scrolling sideways forever, like a ticker tape.
///
/// It stands still under reduced motion. Screen readers read [text] once.
class BrutalMarquee extends StatefulWidget {
  /// Creates a marquee.
  const BrutalMarquee({
    super.key,
    required this.text,
    this.tone = BrutalTone.secondary,
    this.speed = 60,
    this.separator = '  ★  ',
  });

  /// The repeated text.
  final String text;

  /// The fill color role.
  final BrutalTone tone;

  /// Scrolling speed in logical pixels per second.
  final double speed;

  /// Printed between repeats.
  final String separator;

  @override
  State<BrutalMarquee> createState() => _BrutalMarqueeState();
}

class _BrutalMarqueeState extends State<BrutalMarquee>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final TextStyle style = theme.textStyles.label.copyWith(
      fontSize: 18,
      color: theme.colors.onToneOf(widget.tone),
    );
    final String unit = '${widget.text.toUpperCase()}${widget.separator}';
    final TextPainter painter = TextPainter(
      text: TextSpan(text: unit, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final double unitWidth = painter.width;
    painter.dispose();
    final int ms = (unitWidth / widget.speed * 1000).round().clamp(1, 600000);
    if (_controller.duration!.inMilliseconds != ms) {
      _controller.duration = Duration(milliseconds: ms);
      if (_controller.isAnimating) {
        _controller.repeat();
      }
    }

    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: theme.colors.tone(widget.tone),
          border: Border.symmetric(horizontal: theme.border),
        ),
        clipBehavior: Clip.hardEdge,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final int copies = (constraints.maxWidth / unitWidth).ceil() + 1;
            return AnimatedBuilder(
              animation: _controller,
              builder: (BuildContext context, Widget? child) =>
                  Transform.translate(
                    offset: Offset(-_controller.value * unitWidth, 0),
                    child: child,
                  ),
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                maxWidth: double.infinity,
                child: Text(
                  List<String>.filled(copies, unit).join(),
                  maxLines: 1,
                  softWrap: false,
                  textDirection: TextDirection.ltr,
                  style: style,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
