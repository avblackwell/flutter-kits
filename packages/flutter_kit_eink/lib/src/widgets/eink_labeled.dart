import 'package:flutter/widgets.dart';

import '../theme/eink_theme.dart';

/// Lays out a small control beside its label at the kit's minimum touch
/// height. Used by checkboxes, radios and switches.
class EinkLabeled extends StatelessWidget {
  /// Places [control] before [label].
  const EinkLabeled({
    super.key,
    required this.control,
    this.label,
    this.disabled = false,
    this.hovered = false,
  });

  /// The control visual.
  final Widget control;

  /// Optional label text.
  final String? label;

  /// Draws the label in faint ink.
  final bool disabled;

  /// Underlines the label, the kit's quiet hover cue.
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final theme = EinkTheme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: theme.minTapTarget,
        minWidth: theme.minTapTarget,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          control,
          if (label != null) ...<Widget>[
            SizedBox(width: theme.unit * 1.5),
            Flexible(
              child: Text(
                label!,
                style: theme.typography.body.copyWith(
                  color: disabled ? theme.faintInk : theme.ink,
                  decoration: hovered ? TextDecoration.underline : null,
                  decorationColor: theme.ink,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
