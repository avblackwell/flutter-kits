/// @docImport '../foundation/clay_glyph.dart';
library;

import 'package:flutter/widgets.dart';

import '../foundation/clay_surface.dart';
import '../theme/clay_theme.dart';
import '../theme/clay_theme_data.dart';

/// Shows a modal clay dialog that pops up with a soft squash-and-stretch.
///
/// The current [ClayTheme] (and other inherited themes) is carried into the
/// dialog route. Escape and a tap on the barrier dismiss it when
/// [barrierDismissible] is true.
Future<T?> showClayDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
  bool useRootNavigator = true,
}) {
  final ClayThemeData theme = ClayTheme.of(context);
  final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: useRootNavigator).context,
  );
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: theme.shade.withValues(alpha: 0.55),
    transitionDuration: reduce
        ? Duration.zero
        : const Duration(milliseconds: 320),
    pageBuilder: (BuildContext context, _, _) =>
        themes.wrap(SafeArea(child: Builder(builder: builder))),
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
          Widget child,
        ) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.86, end: 1).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutBack,
                  reverseCurve: Curves.easeIn,
                ),
              ),
              child: child,
            ),
          );
        },
  );
}

/// A puffy clay panel with an optional [icon], a [title], [content] and a
/// row of [actions]. Show it with [showClayDialog].
class ClayDialog extends StatelessWidget {
  /// Creates a dialog.
  const ClayDialog({
    super.key,
    required this.title,
    this.content,
    this.icon,
    this.actions = const <Widget>[],
    this.maxWidth = 420,
  });

  /// The heading, also used to name the route for screen readers.
  final String title;

  /// The body.
  final Widget? content;

  /// An optional badge above the title, such as a [ClayGlyph].
  final Widget? icon;

  /// Buttons along the bottom, in reading order.
  final List<Widget> actions;

  /// The widest the panel grows.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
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
            child: ClaySurface(
              depth: 1.4,
              borderRadius: BorderRadius.circular(theme.radiusLarge),
              padding: const EdgeInsets.fromLTRB(26, 26, 26, 22),
              child: DefaultTextStyle(
                style: theme.bodyStyle.copyWith(color: theme.onSurfaceMuted),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (icon != null) ...<Widget>[
                      ClaySurface(
                        width: 56,
                        height: 56,
                        shape: BoxShape.circle,
                        depth: 0.9,
                        color: theme.secondary,
                        alignment: Alignment.center,
                        child: IconTheme(
                          data: IconThemeData(
                            color: theme.onSecondary,
                            size: 26,
                          ),
                          child: icon!,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    Semantics(
                      header: true,
                      child: Text(title, style: theme.titleStyle),
                    ),
                    if (content != null) ...<Widget>[
                      const SizedBox(height: 10),
                      Flexible(child: SingleChildScrollView(child: content)),
                    ],
                    if (actions.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 24),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          alignment: WrapAlignment.end,
                          children: actions,
                        ),
                      ),
                    ],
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
