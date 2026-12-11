import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../foundation/brutal_pressable.dart';
import '../theme/brutalist_theme.dart';
import '../theme/brutalist_theme_data.dart';

/// A row of folder-style tabs. The selected tab is filled with [tone] and
/// stands taller than the others. Place a [BrutalTabPanel] directly below
/// so the tabs sit on its top edge.
///
/// The bar is controlled: pass [selectedIndex] and update it in
/// [onChanged]. Pair it with any widget that switches content by index,
/// such as an [IndexedStack].
class BrutalTabBar extends StatelessWidget {
  /// Creates a tab bar.
  const BrutalTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.tone = BrutalTone.primary,
    this.expand = false,
  }) : assert(tabs.length > 0);

  /// The tab labels.
  final List<String> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of a tab the user picks.
  final ValueChanged<int> onChanged;

  /// The fill color role of the selected tab.
  final BrutalTone tone;

  /// Whether tabs share the full width equally.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final List<Widget> children = <Widget>[
      for (int i = 0; i < tabs.length; i++)
        _Tab(
          label: tabs[i],
          selected: i == selectedIndex,
          tone: tone,
          onPressed: () => onChanged(i),
        ),
    ];
    // The tab bar role must sit directly above the tabs, so it wraps the
    // Row rather than the scroll view.
    Widget bar(List<Widget> tabs) => Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: tabs),
    );
    return FocusTraversalGroup(
      child: SizedBox(
        height: theme.controlHeight + 8,
        child: expand
            ? bar(<Widget>[for (final Widget c in children) Expanded(child: c)])
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: bar(children),
              ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.tone,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final BrutalTone tone;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final double r = theme.radius;
    return Semantics(
      role: SemanticsRole.tab,
      selected: selected,
      container: true,
      child: BrutalPressable(
        onPressed: onPressed,
        selected: selected,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool hot =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          return Padding(
            padding: EdgeInsets.only(right: theme.spacing * 0.75),
            child: BrutalFocusRing(
              visible: states.contains(WidgetState.focused),
              gap: 2,
              child: Container(
                height: theme.controlHeight + (selected ? 8 : (hot ? 4 : 0)),
                padding: EdgeInsets.symmetric(horizontal: theme.spacing * 2.5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colors.tone(tone)
                      : hot
                      ? theme.colors.surface
                      : theme.colors.muted,
                  border: Border(
                    top: theme.border,
                    left: theme.border,
                    right: theme.border,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(r)),
                ),
                child: Text(
                  label,
                  style: theme.textStyles.label.copyWith(
                    color: selected
                        ? theme.colors.onToneOf(tone)
                        : theme.colors.ink,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A content panel framed to sit directly under a [BrutalTabBar].
class BrutalTabPanel extends StatelessWidget {
  /// Creates a tab panel.
  const BrutalTabPanel({super.key, this.padding, required this.child});

  /// Space inside the panel. Defaults to twice the theme spacing.
  final EdgeInsetsGeometry? padding;

  /// The panel content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return Semantics(
      role: SemanticsRole.tabPanel,
      container: true,
      child: BrutalBox(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(theme.radius),
        ),
        padding: padding ?? EdgeInsets.all(theme.spacing * 2),
        child: child,
      ),
    );
  }
}
