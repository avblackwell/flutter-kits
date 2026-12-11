import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/terminal_control.dart';
import '../theme/terminal_theme.dart';
import 'terminal_box.dart';

/// A row of text tabs: ` 1:FILES │ 2:EDIT │ 3:VIEW `.
///
/// Controlled: pass [selectedIndex] and update it from [onSelected]. Each tab
/// is focusable; Left/Right move focus between tabs and Enter/Space selects.
/// Number keys 1–9 select a tab directly while any tab has focus.
class TerminalTabBar extends StatelessWidget {
  /// Creates a tab bar.
  const TerminalTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.numbered = true,
  });

  /// Tab labels.
  final List<String> tabs;

  /// Index of the selected tab.
  final int selectedIndex;

  /// Called when a tab is chosen.
  final ValueChanged<int> onSelected;

  /// Whether to prefix labels with their number key.
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final Map<ShortcutActivator, Intent> numberKeys =
        <ShortcutActivator, Intent>{
          for (int i = 0; i < tabs.length && i < 9; i++)
            SingleActivator(
              LogicalKeyboardKey(LogicalKeyboardKey.digit1.keyId + i),
            ): _SelectTabIntent(
              i,
            ),
        };
    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        const SingleActivator(LogicalKeyboardKey.arrowLeft):
            const DirectionalFocusIntent(TraversalDirection.left),
        const SingleActivator(LogicalKeyboardKey.arrowRight):
            const DirectionalFocusIntent(TraversalDirection.right),
        ...numberKeys,
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _SelectTabIntent: CallbackAction<_SelectTabIntent>(
            onInvoke: (_SelectTabIntent i) => onSelected(i.index),
          ),
        },
        child: FocusTraversalGroup(
          child: Semantics(
            role: SemanticsRole.tabBar,
            container: true,
            explicitChildNodes: true,
            child: Wrap(
              children: <Widget>[
                for (int i = 0; i < tabs.length; i++) ...<Widget>[
                  if (i > 0)
                    ExcludeSemantics(
                      child: Text('|', style: theme.styleFor(theme.dim)),
                    ),
                  Semantics(
                    role: SemanticsRole.tab,
                    selected: i == selectedIndex,
                    label: tabs[i],
                    child: TerminalControl(
                      selected: i == selectedIndex,
                      onActivate: () => onSelected(i),
                      builder: (BuildContext context, Set<WidgetState> states) {
                        final String prefix = numbered && i < 9
                            ? '${i + 1}:'
                            : '';
                        return TerminalInk.resolve(theme, states).paint(
                          theme,
                          ExcludeSemantics(
                            child: Text(' $prefix${tabs[i].toUpperCase()} '),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectTabIntent extends Intent {
  const _SelectTabIntent(this.index);
  final int index;
}

/// One page of a [TerminalTabs].
@immutable
class TerminalTab {
  /// Creates a tab.
  const TerminalTab({required this.label, required this.child});

  /// Tab label.
  final String label;

  /// Page content.
  final Widget child;
}

/// A [TerminalTabBar] above a framed page, managing its own selection.
class TerminalTabs extends StatefulWidget {
  /// Creates tabs.
  const TerminalTabs({
    super.key,
    required this.tabs,
    this.initialIndex = 0,
    this.onChanged,
  });

  /// The pages.
  final List<TerminalTab> tabs;

  /// Initially selected index.
  final int initialIndex;

  /// Called after the selection changes.
  final ValueChanged<int>? onChanged;

  @override
  State<TerminalTabs> createState() => _TerminalTabsState();
}

class _TerminalTabsState extends State<TerminalTabs> {
  @override
  void initState() {
    super.initState();
    assert(widget.tabs.isNotEmpty, 'TerminalTabs needs at least one tab.');
  }

  late int _index = widget.initialIndex.clamp(0, widget.tabs.length - 1);

  @override
  void didUpdateWidget(TerminalTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.tabs.length) _index = widget.tabs.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TerminalTabBar(
          tabs: <String>[for (final TerminalTab t in widget.tabs) t.label],
          selectedIndex: _index,
          onSelected: (int i) {
            if (i == _index) return;
            setState(() => _index = i);
            widget.onChanged?.call(i);
          },
        ),
        Semantics(
          role: SemanticsRole.tabPanel,
          container: true,
          child: TerminalBox(
            key: ValueKey<int>(_index),
            child: widget.tabs[_index].child,
          ),
        ),
      ],
    );
  }
}
