import 'package:flutter/widgets.dart';

import '../foundation/clay_pressable.dart';
import '../foundation/clay_surface.dart';
import '../theme/clay_theme.dart';
import '../theme/clay_theme_data.dart';

/// One entry in a [ClayTabBar].
@immutable
class ClayTab {
  /// Creates a tab with a text [label] and an optional [icon].
  const ClayTab({required this.label, this.icon});

  /// The tab text, also read by screen readers.
  final String label;

  /// An optional glyph shown before the label.
  final Widget? icon;
}

/// A debossed tray with a puffy pill that slides under the selected tab.
///
/// The bar only reports selection; show the matching page yourself, for
/// example with an [IndexedStack]:
///
/// ```dart
/// ClayTabBar(
///   tabs: const <ClayTab>[ClayTab(label: 'Day'), ClayTab(label: 'Week')],
///   selectedIndex: index,
///   onChanged: (int i) => setState(() => index = i),
/// )
/// ```
class ClayTabBar extends StatelessWidget {
  /// Creates a tab bar.
  const ClayTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 56,
  }) : assert(tabs.length > 0),
       assert(selectedIndex >= 0 && selectedIndex < tabs.length);

  /// The tabs, shown at equal widths.
  final List<ClayTab> tabs;

  /// Index of the selected tab.
  final int selectedIndex;

  /// Called with the index of a tab the user picks. Null disables the bar.
  final ValueChanged<int>? onChanged;

  /// Height of the tray.
  final double height;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final Duration duration = ClayTheme.durationOf(context) * 1.6;
    const double pad = 5;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: ClaySurface(
        height: height,
        depth: -0.7,
        borderRadius: BorderRadius.circular(theme.radiusMedium),
        padding: const EdgeInsets.all(pad),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final double segment = c.maxWidth / tabs.length;
            return Stack(
              children: <Widget>[
                AnimatedPositionedDirectional(
                  duration: duration,
                  curve: Curves.easeOutBack,
                  start: segment * selectedIndex,
                  top: 0,
                  bottom: 0,
                  width: segment,
                  child: ClaySurface(
                    depth: 0.8,
                    color: theme.primary,
                    borderRadius: BorderRadius.circular(
                      theme.radiusMedium - pad,
                    ),
                  ),
                ),
                FocusTraversalGroup(
                  child: Row(
                    children: <Widget>[
                      for (int i = 0; i < tabs.length; i++)
                        Expanded(child: _tab(context, theme, i, duration)),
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

  Widget _tab(
    BuildContext context,
    ClayThemeData theme,
    int i,
    Duration duration,
  ) {
    final ClayTab tab = tabs[i];
    final bool selected = i == selectedIndex;
    return ClayPressable(
      onPressed: onChanged == null ? null : () => onChanged!(i),
      selected: selected,
      semanticLabel: '${tab.label}, tab ${i + 1} of ${tabs.length}',
      builder: (BuildContext context, Set<WidgetState> states) {
        final Color fg = states.contains(WidgetState.disabled)
            ? theme.onSurfaceMuted
            : selected
            ? theme.onPrimary
            : theme.onSurface;
        return AnimatedContainer(
          duration: duration,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(theme.radiusMedium),
            border: Border.all(
              color: states.contains(WidgetState.focused)
                  ? theme.focusRing
                  : const Color(0x00000000),
              width: 2.5,
            ),
          ),
          child: IconTheme(
            data: IconThemeData(color: fg, size: 18),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (tab.icon != null) ...<Widget>[
                  tab.icon!,
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: duration,
                    style: theme.labelStyle.copyWith(color: fg),
                    child: Text(
                      tab.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
