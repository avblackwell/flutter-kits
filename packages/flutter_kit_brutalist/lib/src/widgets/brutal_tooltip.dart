import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../theme/brutalist_theme.dart';

/// Shows [message] in a small ink-on-paper label when [child] is hovered,
/// focused or long-pressed.
///
/// Built on [RawTooltip], so the message is also exposed to screen readers
/// as the child's tooltip.
class BrutalTooltip extends StatelessWidget {
  /// Creates a tooltip.
  const BrutalTooltip({
    super.key,
    required this.message,
    this.preferBelow = true,
    required this.child,
  });

  /// The tooltip text.
  final String message;

  /// Whether to show below [child] when there is room.
  final bool preferBelow;

  /// The widget that triggers the tooltip.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return RawTooltip(
      semanticsTooltip: message,
      hoverDelay: const Duration(milliseconds: 250),
      positionDelegate: (TooltipPositionContext c) {
        final double gap = theme.spacing * 1.5;
        final bool below = preferBelow
            ? c.target.dy +
                      c.targetSize.height / 2 +
                      gap +
                      c.tooltipSize.height <=
                  c.overlaySize.height
            : c.target.dy -
                      c.targetSize.height / 2 -
                      gap -
                      c.tooltipSize.height <
                  0;
        final double y = below
            ? c.target.dy + c.targetSize.height / 2 + gap
            : c.target.dy -
                  c.targetSize.height / 2 -
                  gap -
                  c.tooltipSize.height;
        final double x = (c.target.dx - c.tooltipSize.width / 2).clamp(
          8,
          (c.overlaySize.width - c.tooltipSize.width - 8).clamp(
            8,
            double.infinity,
          ),
        );
        return Offset(x, y);
      },
      tooltipBuilder: (BuildContext context, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: BrutalBox(
              color: theme.colors.ink,
              shadowScale: 0.5,
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing,
                vertical: theme.spacing * 0.5,
              ),
              child: Text(
                message,
                style: theme.textStyles.caption.copyWith(
                  color: theme.colors.paper,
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
