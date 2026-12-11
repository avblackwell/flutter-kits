import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/bevel.dart';
import '../theme/retro95_theme.dart';
import 'scrollbar.dart';

/// A sunken, single-selection list with a classic scrollbar.
///
/// Controlled: pass [selectedIndex] and update it from [onChanged]. Up / Down
/// / Home / End move the selection when the list has focus.
class Retro95ListBox extends StatefulWidget {
  /// Creates a list box over [items].
  const Retro95ListBox({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 120,
    this.itemExtent = 16,
    this.semanticLabel,
    this.autofocus = false,
  });

  /// The rows, as plain strings.
  final List<String> items;

  /// Selected row, or null for none.
  final int? selectedIndex;

  /// Called with a newly selected row. Null makes the list read-only.
  final ValueChanged<int>? onChanged;

  /// Overall height of the box.
  final double height;

  /// Height of each row.
  final double itemExtent;

  /// Accessible name of the list.
  final String? semanticLabel;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  @override
  State<Retro95ListBox> createState() => _Retro95ListBoxState();
}

class _Retro95ListBoxState extends State<Retro95ListBox> {
  final ScrollController _scroll = ScrollController();
  final FocusNode _focus = FocusNode(debugLabel: 'Retro95ListBox');

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _select(int index) {
    final ValueChanged<int>? onChanged = widget.onChanged;
    if (onChanged == null || widget.items.isEmpty) {
      return;
    }
    final int i = index.clamp(0, widget.items.length - 1);
    onChanged(i);
    _ensureVisible(i);
  }

  void _ensureVisible(int i) {
    if (!_scroll.hasClients) {
      return;
    }
    final double top = i * widget.itemExtent;
    final double bottom = top + widget.itemExtent;
    final ScrollPosition p = _scroll.position;
    if (top < p.pixels) {
      p.jumpTo(top);
    } else if (bottom > p.pixels + p.viewportDimension) {
      p.jumpTo(bottom - p.viewportDimension);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final int current = widget.selectedIndex ?? -1;
    final int page = (widget.height / widget.itemExtent).floor() - 1;
    final int? next = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => current + 1,
      LogicalKeyboardKey.arrowUp => current - 1,
      LogicalKeyboardKey.pageDown => current + page,
      LogicalKeyboardKey.pageUp => current - page,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => widget.items.length - 1,
      _ => null,
    };
    if (next == null) {
      return KeyEventResult.ignored;
    }
    _select(next);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final bool enabled = widget.onChanged != null;
    return Semantics(
      label: widget.semanticLabel,
      container: true,
      explicitChildNodes: true,
      child: Focus(
        focusNode: _focus,
        autofocus: widget.autofocus,
        canRequestFocus: enabled,
        onKeyEvent: _onKey,
        child: SizedBox(
          height: widget.height,
          child: Retro95Bevel(
            style: Retro95BevelStyle.field,
            color: theme.fieldBackground,
            child: Retro95Scrollbar(
              controller: _scroll,
              child: ListView.builder(
                controller: _scroll,
                itemExtent: widget.itemExtent,
                itemCount: widget.items.length,
                itemBuilder: (BuildContext context, int i) {
                  final bool selected = i == widget.selectedIndex;
                  return Semantics(
                    selected: selected,
                    button: enabled,
                    onTap: enabled ? () => _select(i) : null,
                    child: GestureDetector(
                      excludeFromSemantics: true,
                      onTap: enabled
                          ? () {
                              _focus.requestFocus();
                              _select(i);
                            }
                          : null,
                      child: Retro95FocusRing(
                        visible: selected && _focus.hasFocus,
                        color: theme.selectionText,
                        child: Container(
                          color: selected ? theme.selection : null,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          alignment: Alignment.centerLeft,
                          child: Text(
                            widget.items[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textStyle.copyWith(
                              color: selected
                                  ? theme.selectionText
                                  : (enabled ? theme.text : theme.disabledText),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
