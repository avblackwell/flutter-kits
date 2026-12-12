/// @docImport 'brutal_button.dart';
library;

import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../foundation/brutal_box.dart';
import '../foundation/brutal_icon.dart';
import '../foundation/brutal_pressable.dart';
import '../theme/brutalist_theme.dart';
import '../theme/brutalist_theme_data.dart';

/// A framed panel with a loud title bar, the kit's take on a window.
///
/// Use it inline as a panel, or inside [BrutalDialog] for modal dialogs.
class BrutalWindow extends StatelessWidget {
  /// Creates a window.
  const BrutalWindow({
    super.key,
    required this.title,
    this.titleTone = BrutalTone.accent,
    this.onClose,
    this.closeLabel = 'Close',
    this.padding,
    required this.child,
  });

  /// The title bar text.
  final String title;

  /// The title bar fill color role.
  final BrutalTone titleTone;

  /// Shows a close button in the title bar that calls this.
  final VoidCallback? onClose;

  /// The screen reader label of the close button.
  final String closeLabel;

  /// Space around [child]. Defaults to two and a half spacing units.
  final EdgeInsetsGeometry? padding;

  /// The window body.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final Color fg = theme.colors.onToneOf(titleTone);
    return BrutalBox(
      color: theme.colors.surface,
      clip: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            constraints: BoxConstraints(minHeight: theme.controlHeight),
            padding: EdgeInsetsDirectional.only(start: theme.spacing * 2),
            decoration: BoxDecoration(
              color: theme.colors.tone(titleTone),
              border: Border(bottom: theme.border),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: theme.textStyles.title.copyWith(color: fg),
                    ),
                  ),
                ),
                if (onClose != null)
                  _CloseButton(onPressed: onClose!, label: closeLabel),
              ],
            ),
          ),
          Flexible(
            child: Padding(
              padding: padding ?? EdgeInsets.all(theme.spacing * 2.5),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onPressed, required this.label});

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return Semantics(
      button: true,
      label: label,
      child: BrutalPressable(
        onPressed: onPressed,
        builder: (BuildContext context, Set<WidgetState> states) {
          final bool hot =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.pressed);
          return Container(
            width: theme.controlHeight,
            height: theme.controlHeight,
            decoration: BoxDecoration(
              color: hot ? theme.colors.danger : theme.colors.surface,
              border: BorderDirectional(start: theme.border),
            ),
            child: Center(
              child: BrutalIcon(
                BrutalIcons.close,
                color: hot ? theme.colors.onTone : theme.colors.ink,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The content of a modal dialog: a [BrutalWindow] with a message and a
/// row of action buttons. Show it with [showBrutalDialog].
class BrutalDialog extends StatelessWidget {
  /// Creates a dialog.
  const BrutalDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const <Widget>[],
    this.titleTone = BrutalTone.accent,
    this.showCloseButton = true,
    this.isAlert = false,
    this.maxWidth = 480,
  });

  /// The title bar text, also the dialog's accessible name.
  final String title;

  /// The body, usually a [Text].
  final Widget? content;

  /// Buttons along the bottom, usually [BrutalButton]s.
  final List<Widget> actions;

  /// The title bar fill color role.
  final BrutalTone titleTone;

  /// Whether to show a close button that pops the dialog.
  final bool showCloseButton;

  /// Whether this dialog demands a response, such as a destructive
  /// confirmation. Screen readers treat it as an alert dialog.
  final bool isAlert;

  /// The widest the dialog will grow.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return Semantics(
      role: isAlert ? SemanticsRole.alertDialog : SemanticsRole.dialog,
      namesRoute: true,
      scopesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: BrutalWindow(
          title: title,
          titleTone: titleTone,
          onClose: showCloseButton ? () => Navigator.maybePop(context) : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (content != null)
                Flexible(
                  child: SingleChildScrollView(
                    child: DefaultTextStyle.merge(
                      style: theme.textStyles.body,
                      child: content!,
                    ),
                  ),
                ),
              if (actions.isNotEmpty) ...<Widget>[
                SizedBox(height: theme.spacing * 3),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: theme.spacing * 1.5,
                  runSpacing: theme.spacing * 1.5,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows a modal dialog above an ink-tinted barrier and returns
/// the value it is popped with.
///
/// The dialog drops in from slightly above, or appears instantly under
/// reduced motion. The current [BrutalistTheme] is carried into the
/// dialog's route.
Future<T?> showBrutalDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
  bool useRootNavigator = true,
}) {
  final theme = BrutalistTheme.of(context);
  final Duration motion = BrutalistTheme.motionOf(context) * 2;
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: useRootNavigator).context,
  );
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: theme.colors.ink.withValues(alpha: 0.55),
    transitionDuration: motion,
    pageBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          return themes.wrap(
            SafeArea(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(theme.spacing * 3),
                  child: Builder(builder: builder),
                ),
              ),
            ),
          );
        },
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: animation.drive(_dropIn),
              child: child,
            ),
          );
        },
  );
}

final Animatable<Offset> _dropIn = Tween<Offset>(
  begin: const Offset(0, -0.08),
  end: Offset.zero,
).chain(CurveTween(curve: Curves.easeOutBack));
