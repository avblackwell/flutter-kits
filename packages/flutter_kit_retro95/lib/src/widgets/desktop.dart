import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/bevel.dart';
import '../foundation/icons.dart';
import '../theme/retro95_theme.dart';
import 'button.dart';
import 'window.dart';

/// A full-width bar for the bottom of a desktop: a launcher button on the
/// left, task buttons in the middle and a sunken tray on the right.
class Retro95Taskbar extends StatelessWidget {
  /// Creates a taskbar.
  const Retro95Taskbar({
    super.key,
    this.leading,
    this.tasks = const <Widget>[],
    this.tray,
  });

  /// Usually a bold launcher [Retro95Button].
  final Widget? leading;

  /// Usually [Retro95TaskButton]s, one per open window.
  final List<Widget> tasks;

  /// Content of the sunken tray (clock, status icons).
  final Widget? tray;

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final Widget? leading = this.leading;
    final Widget? tray = this.tray;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Taskbar',
      child: Container(
        height: Retro95Metrics.taskbarHeight,
        decoration: BoxDecoration(
          color: theme.face,
          border: Border(top: BorderSide(color: theme.light)),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: theme.highlight)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
            child: Row(
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  leading,
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Row(
                    children: <Widget>[
                      for (final Widget t in tasks)
                        Flexible(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 160),
                            child: Padding(
                              padding: const EdgeInsets.only(right: 3),
                              child: t,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (tray != null)
                  Retro95Bevel(
                    style: Retro95BevelStyle.sunkenThin,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Center(
                      widthFactor: 1,
                      child: Retro95Label(child: tray),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A taskbar button that looks pressed while its window is [active].
class Retro95TaskButton extends StatelessWidget {
  /// Creates a task button.
  const Retro95TaskButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.active = false,
  });

  /// Window title.
  final String label;

  /// Called when clicked (usually activates or minimizes the window).
  final VoidCallback onPressed;

  /// Small leading icon.
  final Widget? icon;

  /// Whether the window is the active one.
  final bool active;

  @override
  Widget build(BuildContext context) {
    final Widget? icon = this.icon;
    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          SizedBox.square(dimension: 16, child: icon),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: active ? const TextStyle(fontWeight: FontWeight.bold) : null,
          ),
        ),
      ],
    );
    return Semantics(
      selected: active,
      child: active
          ? GestureDetector(
              onTap: onPressed,
              child: Retro95Bevel(
                style: Retro95BevelStyle.pressed,
                padding: const EdgeInsets.fromLTRB(5, 2, 3, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Retro95Label(child: content),
                ),
              ),
            )
          : Retro95Button(
              onPressed: onPressed,
              minSize: const Size(0, 22),
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Align(alignment: Alignment.centerLeft, child: content),
            ),
    );
  }
}

/// The standard buttons a [showRetro95MessageBox] can offer.
enum Retro95MessageBoxButton {
  /// "OK".
  ok('OK'),

  /// "Cancel".
  cancel('Cancel'),

  /// "Yes".
  yes('Yes'),

  /// "No".
  no('No');

  const Retro95MessageBoxButton(this.label);

  /// Button caption.
  final String label;
}

/// Shows a modal message box and completes with the button the user chose,
/// or null if it was dismissed with the close button or Escape.
Future<Retro95MessageBoxButton?> showRetro95MessageBox({
  required BuildContext context,
  required String title,
  required String message,
  Retro95IconKind? icon = Retro95IconKind.info,
  List<Retro95MessageBoxButton> buttons = const <Retro95MessageBoxButton>[
    Retro95MessageBoxButton.ok,
  ],
}) {
  return showRetro95Dialog<Retro95MessageBoxButton>(
    context: context,
    builder: (BuildContext context) => Retro95MessageBox(
      title: title,
      message: message,
      icon: icon,
      buttons: buttons,
    ),
  );
}

/// Pushes [builder]'s widget as a modal dialog route, centred over the app
/// with a transparent (non-dimming) barrier.
Future<T?> showRetro95Dialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = false,
}) {
  final Retro95ThemeData theme = Retro95Theme.of(context);
  return Navigator.of(context).push<T>(
    RawDialogRoute<T>(
      barrierDismissible: barrierDismissible,
      barrierLabel: 'Dismiss',
      barrierColor: const Color(0x00000000),
      transitionDuration: Duration.zero,
      pageBuilder: (BuildContext context, _, _) => Retro95Theme(
        data: theme,
        child: Center(child: builder(context)),
      ),
    ),
  );
}

/// The body of [showRetro95MessageBox]: an icon, a message and a row of
/// buttons in a window. The first button is the default and takes focus.
class Retro95MessageBox extends StatelessWidget {
  /// Creates a message box.
  const Retro95MessageBox({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.buttons = const <Retro95MessageBoxButton>[Retro95MessageBoxButton.ok],
  });

  /// Window title.
  final String title;

  /// Message text.
  final String message;

  /// Optional icon at the left.
  final Retro95IconKind? icon;

  /// Buttons, left to right.
  final List<Retro95MessageBoxButton> buttons;

  @override
  Widget build(BuildContext context) {
    final Retro95IconKind? icon = this.icon;
    void close([Retro95MessageBoxButton? b]) => Navigator.of(context).pop(b);
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): close,
      },
      child: Semantics(
        role: SemanticsRole.alertDialog,
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 240, maxWidth: 420),
          child: IntrinsicWidth(
            child: Retro95Window(
              title: title,
              onClose: close,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (icon != null) ...<Widget>[
                          Retro95Icon(icon),
                          const SizedBox(width: 14),
                        ],
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Retro95Label(child: Text(message)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        for (int i = 0; i < buttons.length; i++) ...<Widget>[
                          if (i > 0) const SizedBox(width: 6),
                          Retro95Button(
                            isDefault: i == 0,
                            autofocus: i == 0,
                            onPressed: () => close(buttons[i]),
                            child: Text(buttons[i].label),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
