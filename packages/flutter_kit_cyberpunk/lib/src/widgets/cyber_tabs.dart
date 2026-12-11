import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/cyber_focus.dart';
import '../foundation/cyber_interactive.dart';
import '../foundation/cyber_motion.dart';
import '../painting/chamfer_border.dart';
import '../theme/cyber_theme.dart';

/// A row of angled HUD tabs.
///
/// Stateless: the parent owns [selectedIndex] and updates it from
/// [onChanged]. Left and right arrow keys move between tabs. Exposes the tab
/// bar and tab semantics roles to assistive technology.
class CyberTabBar extends StatelessWidget {
  /// Creates a tab bar.
  const CyberTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.tone = CyberTone.primary,
  }) : assert(tabs.length > 0);

  /// Tab labels.
  final List<String> tabs;

  /// Index of the active tab.
  final int selectedIndex;

  /// Called with the index of a tab the user picks.
  final ValueChanged<int> onChanged;

  /// Color role of the active tab.
  final CyberTone tone;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowRight): DirectionalFocusIntent(
          TraversalDirection.right,
        ),
        SingleActivator(LogicalKeyboardKey.arrowLeft): DirectionalFocusIntent(
          TraversalDirection.left,
        ),
      },
      child: FocusTraversalGroup(
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: tone.resolve(theme), width: 1),
            ),
          ),
          child: Semantics(
            role: SemanticsRole.tabBar,
            explicitChildNodes: true,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              runSpacing: 4,
              children: <Widget>[
                for (int i = 0; i < tabs.length; i++)
                  _CyberTab(
                    label: tabs[i],
                    selected: i == selectedIndex,
                    tone: tone,
                    onTap: () => onChanged(i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CyberTab extends StatelessWidget {
  const _CyberTab({
    required this.label,
    required this.selected,
    required this.tone,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final CyberTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Duration duration = CyberMotion.duration(
      context,
      theme.motionDuration,
    );
    final Color color = tone.resolve(theme);
    return CyberInteractive(
      semantics: SemanticsProperties(
        role: SemanticsRole.tab,
        selected: selected,
        enabled: true,
        button: true,
        label: label,
        onTap: onTap,
      ),
      onTap: onTap,
      selected: selected,
      builder: (BuildContext context, Set<WidgetState> states) {
        final bool hot = states.contains(WidgetState.hovered);
        final Color fg = selected
            ? theme.onPrimary
            : (hot ? color : theme.onSurfaceMuted);
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 4),
          child: CyberFocusBrackets(
            visible: states.contains(WidgetState.focused),
            color: theme.accent,
            child: AnimatedContainer(
              duration: duration,
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              decoration: ShapeDecoration(
                color: selected
                    ? color
                    : color.withValues(alpha: hot ? 0.12 : 0.03),
                shape: ChamferBorder(
                  side: BorderSide(
                    color: selected || hot
                        ? color
                        : theme.onSurfaceMuted.withValues(alpha: 0.4),
                    width: 1,
                  ),
                  cut: 10,
                  corners: ChamferCorners.topRightOnly,
                ),
                shadows: selected ? theme.glow(color, strength: 0.7) : null,
              ),
              child: Text(
                label.toUpperCase(),
                style: theme.labelStyle(size: 12, color: fg),
              ),
            ),
          ),
        );
      },
    );
  }
}
