import 'package:flutter/widgets.dart';

import '../foundation/pixel_decoration.dart';
import '../foundation/pixel_icon.dart';
import '../theme/pixel_theme.dart';

/// A small flat tag, such as "NEW", "LV 12" or "x3".
class PixelBadge extends StatelessWidget {
  /// Creates a badge.
  const PixelBadge({
    super.key,
    required this.label,
    this.color,
    this.textColor,
  });

  /// The badge text.
  final String label;

  /// Fill color. Defaults to [PixelThemeData.danger].
  final Color? color;

  /// Text color. Defaults to [PixelThemeData.onDanger].
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return DecoratedBox(
      decoration: PixelDecoration(
        color: color ?? theme.danger,
        outline: theme.outline,
        pixelSize: theme.pixelSize,
        bevel: PixelBevel.flat,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: theme.px(2)),
        child: Text(
          label,
          style: theme.labelStyle.copyWith(color: textColor ?? theme.onDanger),
        ),
      ),
    );
  }
}

/// An icon with a number next to it, for coins, keys, lives and so on.
class PixelCounter extends StatelessWidget {
  /// Creates a counter.
  const PixelCounter({
    super.key,
    required this.icon,
    required this.value,
    required this.semanticLabel,
    this.iconColor,
    this.digits = 0,
  });

  /// The icon shown before the number.
  final PixelIconData icon;

  /// The number to show.
  final int value;

  /// What is being counted, for screen readers, such as "Coins".
  final String semanticLabel;

  /// Icon color. Defaults to [PixelThemeData.warning].
  final Color? iconColor;

  /// Minimum digits; shorter numbers are padded with zeros.
  final int digits;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return Semantics(
      label: semanticLabel,
      value: '$value',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          PixelIcon(icon, color: iconColor ?? theme.warning),
          SizedBox(width: theme.px(2)),
          Text(
            '×${value.toString().padLeft(digits, '0')}',
            style: theme.labelStyle,
          ),
        ],
      ),
    );
  }
}

/// A framed tooltip shown on hover or long press.
class PixelTooltip extends StatelessWidget {
  /// Creates a tooltip with [message] for [child].
  const PixelTooltip({super.key, required this.message, required this.child});

  /// The tooltip text.
  final String message;

  /// The widget the tooltip describes.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return RawTooltip(
      semanticsTooltip: message,
      hoverDelay: const Duration(milliseconds: 300),
      tooltipBuilder: (BuildContext context, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: PixelTheme(
            data: theme,
            child: PixelPanel(
              color: theme.surfaceSunken,
              bevel: PixelBevel.flat,
              shadow: false,
              padding: EdgeInsets.symmetric(horizontal: theme.px(2)),
              child: Text(message, style: theme.bodyStyle),
            ),
          ),
        );
      },
      child: child,
    );
  }
}
