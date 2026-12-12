/// @docImport 'terminal_button.dart';
library;

import 'package:flutter/widgets.dart';

import '../theme/terminal_theme.dart';
import 'terminal_box.dart';

/// A modal dialog window with a title, content and a row of actions.
///
/// Show it with [showTerminalDialog].
class TerminalDialog extends StatelessWidget {
  /// Creates a dialog.
  const TerminalDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const <Widget>[],
    this.maxWidth = 520,
    this.borderStyle = TerminalBorderStyle.double,
  });

  /// Window title.
  final String title;

  /// Dialog body.
  final Widget content;

  /// Buttons shown at the bottom right, typically [TerminalButton]s.
  final List<Widget> actions;

  /// Maximum width in logical pixels.
  final double maxWidth;

  /// Frame style.
  final TerminalBorderStyle borderStyle;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(theme.spacing * 2),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Semantics(
            namesRoute: true,
            label: title,
            explicitChildNodes: true,
            child: DefaultTextStyle.merge(
              style: theme.baseTextStyle,
              child: TerminalWindow(
                title: title,
                borderStyle: borderStyle,
                child: FocusTraversalGroup(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      content,
                      if (actions.isNotEmpty) ...<Widget>[
                        SizedBox(height: theme.spacing * 2),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: theme.cellWidth * 2,
                          runSpacing: theme.spacing,
                          children: actions,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a modal terminal dialog above the current route.
///
/// The dialog inherits the caller's [TerminalTheme]. It opens with a short
/// vertical "power-on" expansion (skipped when the platform requests reduced
/// motion), traps focus while open, and closes on Escape or a barrier tap when
/// [barrierDismissible] is true.
Future<T?> showTerminalDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
  bool useRootNavigator = true,
}) {
  final NavigatorState navigator = Navigator.of(
    context,
    rootNavigator: useRootNavigator,
  );
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: navigator.context,
  );
  final TerminalThemeData theme = TerminalTheme.of(context);
  return navigator.push<T>(
    RawDialogRoute<T>(
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: theme.background.withValues(alpha: 0.75),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (
        BuildContext ctx,
        Animation<double> a,
        Animation<double> b,
      ) => themes.wrap(Builder(builder: builder)),
      transitionBuilder:
          (
            BuildContext ctx,
            Animation<double> animation,
            Animation<double> _,
            Widget child,
          ) {
            if (MediaQuery.maybeDisableAnimationsOf(ctx) ?? false) return child;
            final Animation<double> curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: AnimatedBuilder(
                animation: curved,
                builder: (BuildContext context, Widget? child) => Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.diagonal3Values(
                    1,
                    0.02 + 0.98 * curved.value,
                    1,
                  ),
                  child: child,
                ),
                child: child,
              ),
            );
          },
    ),
  );
}
