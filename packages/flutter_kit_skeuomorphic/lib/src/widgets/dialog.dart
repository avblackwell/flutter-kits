import 'package:flutter/widgets.dart';

import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'surfaces.dart';

/// Shows a modal [SkeuoDialog] (or any widget) above the current route.
///
/// The current [SkeuoTheme] and other inherited themes are captured, so the
/// dialog looks right even when the theme sits below the [Navigator].
Future<T?> showSkeuoDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
  bool useRootNavigator = true,
}) {
  final SkeuoThemeData theme = SkeuoTheme.of(context);
  final NavigatorState navigator = Navigator.of(
    context,
    rootNavigator: useRootNavigator,
  );
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: navigator.context,
  );
  return navigator.push<T>(
    RawDialogRoute<T>(
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: theme.shadow.withValues(alpha: 0.55),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) => themes.wrap(Builder(builder: builder)),
      transitionBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            final CurvedAnimation curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
              reverseCurve: Curves.easeIn,
            );
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              ),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.88, end: 1).animate(curved),
                child: child,
              ),
            );
          },
    ),
  );
}

/// A leather-bound dialog: an engraved title, a paper insert for the
/// [content] and a row of [actions].
class SkeuoDialog extends StatelessWidget {
  /// Creates a dialog.
  const SkeuoDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const <Widget>[],
    this.maxWidth = 440,
  });

  /// Heading stamped into the leather; also names the route for screen
  /// readers.
  final String title;

  /// Body written on the paper insert.
  final Widget content;

  /// Buttons along the bottom, usually `SkeuoButton`s.
  final List<Widget> actions;

  /// Maximum width.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: title,
            child: SkeuoLeather(
              elevation: 2.5,
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: SkeuoEngravedText(
                      title,
                      style: theme.titleStyle.copyWith(color: theme.engraving),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: SkeuoPaper(
                      elevation: 0.4,
                      child: SingleChildScrollView(child: content),
                    ),
                  ),
                  if (actions.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 10,
                      runSpacing: 10,
                      children: actions,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
