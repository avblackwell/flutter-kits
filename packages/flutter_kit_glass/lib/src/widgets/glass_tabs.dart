/// @docImport '../foundation/glass_icon.dart';
library;

import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glass_interaction.dart';
import '../foundation/glass_surface.dart';
import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// One tab in a [GlassTabBar].
@immutable
class GlassTab {
  /// Creates a tab.
  const GlassTab({required this.label, this.icon});

  /// The tab's text.
  final String label;

  /// An optional icon shown before [label], usually a [GlassIcon].
  final Widget? icon;
}

/// A row of tabs on a glass track, with a brighter glass pill that slides to
/// the selected tab.
///
/// The bar is stateless: it shows [selectedIndex] and reports taps through
/// [onChanged]. Pair it with an [IndexedStack], [PageView] or any widget
/// that switches content by index. Left and right arrow keys move between
/// tabs when one is focused.
class GlassTabBar extends StatelessWidget {
  /// Creates a glass tab bar.
  const GlassTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.expand = true,
  }) : assert(tabs.length > 1);

  /// The tabs to show.
  final List<GlassTab> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of a tapped tab.
  final ValueChanged<int>? onChanged;

  /// Whether tabs share the available width equally. When false the bar
  /// sizes itself to its tabs.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final double radius = theme.radiusMedium;
    final Duration motion = GlassTheme.motionOf(context);

    final List<Widget> children = <Widget>[
      for (int i = 0; i < tabs.length; i++)
        _GlassTabButton(
          tab: tabs[i],
          selected: i == selectedIndex,
          onTap: onChanged == null ? null : () => onChanged!(i),
          radius: radius - 4,
        ),
    ];

    Widget bar(Widget row) => Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      child: row,
    );

    return GlassSurface(
      borderRadius: BorderRadius.circular(radius),
      padding: const EdgeInsets.all(4),
      child: Shortcuts(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowRight):
              DirectionalFocusIntent(TraversalDirection.right),
          SingleActivator(LogicalKeyboardKey.arrowLeft): DirectionalFocusIntent(
            TraversalDirection.left,
          ),
        },
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            if (!expand || !constraints.maxWidth.isFinite) {
              return bar(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (int i = 0; i < children.length; i++)
                      i == selectedIndex
                          ? GlassSurface(
                              elevation: GlassElevation.raised,
                              borderRadius: BorderRadius.circular(radius - 4),
                              tint: theme.elevatedSurfaceColor,
                              child: children[i],
                            )
                          : children[i],
                  ],
                ),
              );
            }
            final double tabWidth = constraints.maxWidth / tabs.length;
            return Stack(
              children: <Widget>[
                AnimatedPositionedDirectional(
                  duration: motion,
                  curve: Curves.easeOutCubic,
                  start: tabWidth * selectedIndex,
                  top: 0,
                  bottom: 0,
                  width: tabWidth,
                  child: GlassSurface(
                    elevation: GlassElevation.raised,
                    borderRadius: BorderRadius.circular(radius - 4),
                    tint: theme.elevatedSurfaceColor,
                  ),
                ),
                bar(
                  Row(
                    children: <Widget>[
                      for (final Widget child in children)
                        Expanded(child: child),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GlassTabButton extends StatelessWidget {
  const _GlassTabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
    required this.radius,
  });

  final GlassTab tab;
  final bool selected;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final BorderRadius borderRadius = BorderRadius.circular(radius);
    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.tab,
        selected: selected,
        button: true,
        enabled: onTap != null,
        child: GlassInteractionBuilder(
          onTap: onTap,
          selected: selected,
          builder: (BuildContext context, Set<WidgetState> states) {
            final Color color = selected
                ? theme.foregroundColor
                : theme.secondaryForegroundColor;
            return GlassFocusRing(
              visible: states.contains(WidgetState.focused),
              borderRadius: borderRadius,
              child: AnimatedOpacity(
                opacity: glassOpacityFor(states),
                duration: GlassTheme.motionOf(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(color: color, size: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        if (tab.icon != null) ...<Widget>[
                          tab.icon!,
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            tab.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.label.copyWith(color: color),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
