import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Builds a control for the callback that invokes an intent, or null while
/// no enabled action handles it.
typedef KitIntentWidgetBuilder =
    Widget Function(BuildContext context, VoidCallback? onInvoke);

/// Ties a control to an [Intent], so a button, menu item and keyboard
/// shortcut all run the same [Action] and enable or disable together.
///
/// Finds the nearest [Action] for [intent] in the surrounding [Actions] and
/// passes [builder] a callback that invokes it, or null while there is no
/// such action or it is disabled. It rebuilds when the action reports a
/// change with [Action.notifyActionListeners].
///
/// The shared buttons and menu items take an `intent` directly; use this to
/// tie your own widgets to one.
class KitIntentBinding extends StatefulWidget {
  /// Binds [builder] to [intent].
  const KitIntentBinding({
    super.key,
    required this.intent,
    required this.builder,
  });

  /// The intent to invoke.
  final Intent intent;

  /// Builds the control.
  final KitIntentWidgetBuilder builder;

  @override
  State<KitIntentBinding> createState() => _KitIntentBindingState();
}

class _KitIntentBindingState extends State<KitIntentBinding> {
  Action<Intent>? _action;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _listen();
  }

  @override
  void didUpdateWidget(KitIntentBinding oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.intent.runtimeType != widget.intent.runtimeType) {
      _listen();
    }
  }

  void _listen() {
    final Action<Intent>? next = Actions.maybeFind<Intent>(
      context,
      intent: widget.intent,
    );
    if (identical(next, _action)) {
      return;
    }
    _action?.removeActionListener(_changed);
    _action = next;
    _action?.addActionListener(_changed);
  }

  void _changed(Action<Intent> action) {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _action?.removeActionListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, Actions.handler<Intent>(context, widget.intent));
}

/// Builds a control that runs [onPressed], or [intent] when [onPressed] is
/// null. Used by the shared widgets that accept either.
Widget kitBindPress({
  required VoidCallback? onPressed,
  required Intent? intent,
  required KitIntentWidgetBuilder builder,
}) {
  if (intent == null || onPressed != null) {
    return Builder(
      builder: (BuildContext context) => builder(context, onPressed),
    );
  }
  return KitIntentBinding(intent: intent, builder: builder);
}

/// The text for a keyboard shortcut, as menus show it: `⌘⇧S` on Apple
/// platforms and `Ctrl+Shift+S` elsewhere.
String kitShortcutLabel(SingleActivator activator, {TargetPlatform? platform}) {
  final TargetPlatform p = platform ?? defaultTargetPlatform;
  final bool apple = p == TargetPlatform.macOS || p == TargetPlatform.iOS;
  final String key = _keyName(activator.trigger, apple: apple);
  if (apple) {
    return <String>[
      if (activator.control) '⌃',
      if (activator.alt) '⌥',
      if (activator.shift) '⇧',
      if (activator.meta) '⌘',
      key,
    ].join();
  }
  return <String>[
    if (activator.control) 'Ctrl',
    if (activator.meta) 'Win',
    if (activator.alt) 'Alt',
    if (activator.shift) 'Shift',
    key,
  ].join('+');
}

String _keyName(LogicalKeyboardKey key, {required bool apple}) {
  final String? named = switch (key) {
    LogicalKeyboardKey.arrowUp => '↑',
    LogicalKeyboardKey.arrowDown => '↓',
    LogicalKeyboardKey.arrowLeft => '←',
    LogicalKeyboardKey.arrowRight => '→',
    LogicalKeyboardKey.enter => apple ? '↩' : 'Enter',
    LogicalKeyboardKey.escape => apple ? '⎋' : 'Esc',
    LogicalKeyboardKey.backspace => apple ? '⌫' : 'Backspace',
    LogicalKeyboardKey.delete => apple ? '⌦' : 'Del',
    LogicalKeyboardKey.tab => apple ? '⇥' : 'Tab',
    LogicalKeyboardKey.space => 'Space',
    LogicalKeyboardKey.pageUp => 'PgUp',
    LogicalKeyboardKey.pageDown => 'PgDn',
    _ => null,
  };
  if (named != null) {
    return named;
  }
  final String label = key.keyLabel;
  return label.length == 1 ? label.toUpperCase() : label;
}
