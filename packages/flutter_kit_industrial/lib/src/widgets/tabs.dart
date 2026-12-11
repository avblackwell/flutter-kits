import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../foundation/pressable.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// A row of selector keys used as tabs. The selected key is pressed in and
/// shows a lit indicator strip.
///
/// Exposed with tab and tab-bar semantics roles. Left and right arrow keys
/// move the selection.
class IndustrialTabBar extends StatelessWidget {
  /// Creates a tab bar.
  const IndustrialTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.expand = false,
  });

  /// Tab titles.
  final List<String> tabs;

  /// Index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the chosen tab.
  final ValueChanged<int>? onSelected;

  /// Whether tabs share the full width equally.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final List<Widget> keys = <Widget>[
      for (final (int i, String title) in tabs.indexed)
        _TabKey(
          title: title,
          selected: i == selectedIndex,
          position: 'Tab ${i + 1} of ${tabs.length}',
          onTap: onSelected == null ? null : () => onSelected!(i),
          theme: t,
        ),
    ];
    return Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      child: Shortcuts(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowRight): _MoveTab(1),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveTab(-1),
        },
        child: Actions(
          actions: <Type, Action<Intent>>{
            _MoveTab: CallbackAction<_MoveTab>(
              onInvoke: (_MoveTab m) {
                final int next = (selectedIndex + m.delta).clamp(
                  0,
                  tabs.length - 1,
                );
                if (next != selectedIndex) onSelected?.call(next);
                return null;
              },
            ),
          },
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: bevelDecoration(t, raised: false),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              spacing: 4,
              children: <Widget>[
                for (final Widget k in keys) expand ? Expanded(child: k) : k,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MoveTab extends Intent {
  const _MoveTab(this.delta);
  final int delta;
}

class _TabKey extends StatelessWidget {
  const _TabKey({
    required this.title,
    required this.selected,
    required this.position,
    required this.onTap,
    required this.theme,
  });

  final String title;
  final bool selected;
  final String position;
  final VoidCallback? onTap;
  final IndustrialThemeData theme;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = theme;
    return Semantics(
      container: true,
      role: SemanticsRole.tab,
      selected: selected,
      label: title,
      hint: position,
      enabled: onTap != null,
      child: Pressable(
        onActivate: onTap,
        selected: selected,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool down = selected || states.contains(WidgetState.pressed);
          return FocusRing(
            focused: states.contains(WidgetState.focused),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              decoration: bevelDecoration(
                t,
                raised: !down,
                color: selected ? t.panelSunken : t.panelRaised,
              ),
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: t.labelStyle.copyWith(
                        color: selected ? t.ink : t.inkMuted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      height: 3,
                      width: 28,
                      decoration: BoxDecoration(
                        color: selected ? t.accent : t.lampOff,
                        boxShadow: selected
                            ? <BoxShadow>[
                                BoxShadow(
                                  color: t.accent.withValues(alpha: 0.6),
                                  blurRadius: 6,
                                ),
                              ]
                            : null,
                      ),
                    ),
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
