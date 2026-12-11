import 'package:flutter/widgets.dart';

import '../theme/terminal_theme.dart';

/// Builds a widget for the current interaction [states].
typedef TerminalStateBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// The ink and paper colours for a control in a given set of states.
///
/// Terminal UIs show focus and selection with inverse video: the phosphor
/// colour becomes the background and the text is drawn in the screen colour.
@immutable
class TerminalInk {
  /// Creates an ink pair.
  const TerminalInk({
    required this.text,
    required this.fill,
    required this.glow,
  });

  /// Resolves colours for [states] from [theme].
  factory TerminalInk.resolve(
    TerminalThemeData theme,
    Set<WidgetState> states, {
    Color? color,
  }) {
    final Color base = color ?? theme.foreground;
    if (states.contains(WidgetState.disabled)) {
      return TerminalInk(
        text: theme.dim.withValues(alpha: 0.75),
        fill: null,
        glow: false,
      );
    }
    if (states.contains(WidgetState.pressed)) {
      return TerminalInk(
        text: theme.background,
        fill: theme.accent,
        glow: false,
      );
    }
    if (states.contains(WidgetState.focused) ||
        states.contains(WidgetState.selected) ||
        states.contains(WidgetState.hovered)) {
      return TerminalInk(text: theme.background, fill: base, glow: false);
    }
    return TerminalInk(text: base, fill: null, glow: true);
  }

  /// Text colour.
  final Color text;

  /// Background fill, or null for none.
  final Color? fill;

  /// Whether text should glow.
  final bool glow;

  /// A text style for this ink based on [theme].
  TextStyle style(TerminalThemeData theme) => glow
      ? theme.styleFor(text)
      : theme.textStyle.copyWith(color: text, shadows: const <Shadow>[]);

  /// Wraps [child] in the fill and text style for this ink.
  Widget paint(TerminalThemeData theme, Widget child) {
    Widget result = DefaultTextStyle.merge(style: style(theme), child: child);
    if (fill != null) {
      result = DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          boxShadow: theme.glowRadius > 0
              ? <BoxShadow>[
                  BoxShadow(
                    color: fill!.withValues(alpha: theme.glowOpacity * 0.6),
                    blurRadius: theme.glowRadius,
                  ),
                ]
              : null,
        ),
        child: result,
      );
    }
    return result;
  }
}

/// A focusable, hoverable, pressable region that reports its
/// [WidgetState]s to a [builder].
///
/// This is the interaction core shared by the kit's buttons and toggles. It
/// handles keyboard activation (Enter / Space via the app's default
/// shortcuts), pointer taps, focus and hover tracking, and the mouse cursor.
class TerminalControl extends StatefulWidget {
  /// Creates an interactive control.
  const TerminalControl({
    super.key,
    required this.onActivate,
    required this.builder,
    this.focusNode,
    this.autofocus = false,
    this.selected = false,
    this.shortcuts,
    this.actions,
    this.onFocusChange,
    this.onTapDown,
  });

  /// Called when the control is tapped or activated from the keyboard. If null
  /// the control is disabled.
  final VoidCallback? onActivate;

  /// Builds the control's visuals.
  final TerminalStateBuilder builder;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first built.
  final bool autofocus;

  /// Adds [WidgetState.selected] to the reported states.
  final bool selected;

  /// Extra keyboard shortcuts active while focused.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// Extra actions available while focused.
  final Map<Type, Action<Intent>>? actions;

  /// Called when focus changes.
  final ValueChanged<bool>? onFocusChange;

  /// Called with the local position when a pointer goes down.
  final GestureTapDownCallback? onTapDown;

  @override
  State<TerminalControl> createState() => _TerminalControlState();
}

class _TerminalControlState extends State<TerminalControl> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onActivate != null;

  Set<WidgetState> get _states => <WidgetState>{
    if (!_enabled) WidgetState.disabled,
    if (_hovered && _enabled) WidgetState.hovered,
    if (_focused && _enabled) WidgetState.focused,
    if (_pressed && _enabled) WidgetState.pressed,
    if (widget.selected) WidgetState.selected,
  };

  void _activate() {
    if (!_enabled) return;
    widget.onActivate!();
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final Map<Type, Action<Intent>> actions = <Type, Action<Intent>>{
      ActivateIntent: CallbackAction<ActivateIntent>(
        onInvoke: (_) => _activate(),
      ),
      ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
        onInvoke: (_) => _activate(),
      ),
      ...?widget.actions,
    };
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      shortcuts: widget.shortcuts,
      actions: actions,
      mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
      onFocusChange: (bool v) {
        setState(() => _focused = v);
        widget.onFocusChange?.call(v);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled
            ? (TapDownDetails d) {
                _setPressed(true);
                widget.onTapDown?.call(d);
              }
            : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: _enabled ? _activate : null,
        child: Builder(
          builder: (BuildContext context) => widget.builder(context, _states),
        ),
      ),
    );
  }
}
