import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../foundation/brutal_icon.dart';
import '../foundation/brutal_pressable.dart';
import '../theme/brutalist_theme.dart';
import '../theme/brutalist_theme_data.dart';

/// A compact, selectable pill for filters and tags.
///
/// Selected chips show a check and the [tone] fill. Give [onDeleted] to
/// add a remove button.
class BrutalChip extends StatelessWidget {
  /// Creates a chip.
  const BrutalChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.tone = BrutalTone.secondary,
  });

  /// The chip text.
  final String label;

  /// Whether the chip is selected.
  final bool selected;

  /// Called with the new selection. Null makes the chip non-interactive.
  final ValueChanged<bool>? onSelected;

  /// Called when the remove button is pressed. Null hides the button.
  final VoidCallback? onDeleted;

  /// The fill color role when selected.
  final BrutalTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final Color fg = selected ? theme.colors.onToneOf(tone) : theme.colors.ink;
    final Widget remove = onDeleted == null
        ? const SizedBox.shrink()
        : Padding(
            padding: EdgeInsetsDirectional.only(start: theme.spacing * 0.5),
            child: Semantics(
              container: true,
              button: true,
              label: 'Remove $label',
              child: GestureDetector(
                onTap: onDeleted,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: BrutalIcon(BrutalIcons.close, size: 16, color: fg),
                ),
              ),
            ),
          );
    return Semantics(
      container: true,
      button: onSelected != null,
      selected: selected,
      label: label,
      excludeSemantics: onDeleted == null,
      child: BrutalPressable(
        onPressed: onSelected == null ? null : () => onSelected!(!selected),
        selected: selected,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool interactive = onSelected != null;
          return Padding(
            // Keeps the chip at a comfortable 48 high touch target while
            // the painted pill stays compact.
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: BrutalFocusRing(
              visible: states.contains(WidgetState.focused),
              gap: 2,
              child: BrutalBox(
                color: selected
                    ? theme.colors.tone(tone)
                    : theme.colors.surface,
                shadowScale: 0.5,
                borderRadius: BorderRadius.circular(theme.radius == 0 ? 0 : 18),
                depth: interactive
                    ? BrutalPressable.depthFor(states)
                    : BrutalDepth.raised,
                constraints: const BoxConstraints(minHeight: 36),
                padding: EdgeInsets.symmetric(horizontal: theme.spacing * 1.5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (selected) ...<Widget>[
                      BrutalIcon(BrutalIcons.check, size: 16, color: fg),
                      SizedBox(width: theme.spacing * 0.5),
                    ],
                    ExcludeSemantics(
                      child: Text(
                        label,
                        style: theme.textStyles.label.copyWith(
                          fontSize: 14,
                          color: fg,
                        ),
                      ),
                    ),
                    remove,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
