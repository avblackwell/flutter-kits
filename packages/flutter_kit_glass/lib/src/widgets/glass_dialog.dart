/// @docImport 'glass_button.dart';
library;

import 'dart:ui' show ImageFilter;

import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';

import '../foundation/glass_interaction.dart';
import '../foundation/glass_surface.dart';
import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// Shows a modal glass dialog above the current route.
///
/// The page behind is dimmed and softly blurred. Ambient themes from
/// [context], including [GlassTheme], are carried into the dialog, so it
/// matches the screen that opened it even if the theme sits below the
/// [Navigator].
///
/// Returns a [Future] that completes with the value passed to
/// [Navigator.pop] when the dialog closes.
Future<T?> showGlassDialog<T>({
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
  final GlassThemeData theme = GlassTheme.of(context);
  final Duration motion = GlassTheme.motionOf(context);

  return navigator.push<T>(
    RawDialogRoute<T>(
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: theme.barrierColor,
      transitionDuration: motion == Duration.zero
          ? Duration.zero
          : const Duration(milliseconds: 260),
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return themes.wrap(SafeArea(child: Builder(builder: builder)));
          },
      transitionBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            final CurvedAnimation curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
                child: child,
              ),
            );
          },
    ),
  );
}

/// A frosted glass dialog panel with a [title], [content] and a row of
/// [actions].
///
/// Usually shown with [showGlassDialog]:
///
/// ```dart
/// final bool? ok = await showGlassDialog<bool>(
///   context: context,
///   builder: (context) => GlassDialog(
///     title: const Text('Delete photo?'),
///     content: const Text('This cannot be undone.'),
///     actions: <Widget>[
///       GlassButton(
///         onPressed: () => Navigator.pop(context, false),
///         child: const Text('Cancel'),
///       ),
///       GlassButton(
///         onPressed: () => Navigator.pop(context, true),
///         variant: GlassButtonVariant.tinted,
///         destructive: true,
///         child: const Text('Delete'),
///       ),
///     ],
///   ),
/// );
/// ```
class GlassDialog extends StatelessWidget {
  /// Creates a glass dialog.
  const GlassDialog({
    super.key,
    this.icon,
    this.title,
    this.content,
    this.actions = const <Widget>[],
    this.maxWidth = 420,
    this.alert = true,
  });

  /// An optional icon above the title.
  final Widget? icon;

  /// The dialog's heading, usually a [Text].
  final Widget? title;

  /// The dialog's body.
  final Widget? content;

  /// Buttons along the bottom, usually [GlassButton]s.
  final List<Widget> actions;

  /// The widest the dialog grows.
  final double maxWidth;

  /// Whether this dialog interrupts the user with something to decide,
  /// which screen readers announce as an alert dialog.
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Semantics(
            role: alert ? SemanticsRole.alertDialog : SemanticsRole.dialog,
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            child: BackdropGroup(
              child: GlassSurface(
                elevation: GlassElevation.floating,
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (icon != null) ...<Widget>[
                      IconTheme.merge(
                        data: IconThemeData(color: theme.accentColor, size: 28),
                        child: icon!,
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (title != null)
                      Semantics(
                        header: true,
                        child: DefaultTextStyle.merge(
                          style: theme.textTheme.title.copyWith(
                            color: theme.foregroundColor,
                          ),
                          child: title!,
                        ),
                      ),
                    if (content != null) ...<Widget>[
                      if (title != null) const SizedBox(height: 8),
                      Flexible(
                        child: SingleChildScrollView(
                          child: DefaultTextStyle.merge(
                            style: theme.textTheme.body.copyWith(
                              color: theme.secondaryForegroundColor,
                            ),
                            child: content!,
                          ),
                        ),
                      ),
                    ],
                    if (actions.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 22),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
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

/// A floating glass window with a title bar, for desktop-style panels.
///
/// Unlike [GlassDialog] it is not modal; place it anywhere in your layout.
class GlassWindow extends StatelessWidget {
  /// Creates a glass window.
  const GlassWindow({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.actions = const <Widget>[],
  });

  /// The text in the title bar.
  final String title;

  /// The window's content.
  final Widget child;

  /// Called by the close control in the title bar. Hidden when null.
  final VoidCallback? onClose;

  /// Extra widgets at the end of the title bar.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      child: GlassSurface(
        elevation: GlassElevation.floating,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 10),
              child: Row(
                children: <Widget>[
                  if (onClose != null) ...<Widget>[
                    _WindowDot(
                      color: theme.dangerColor,
                      onTap: onClose!,
                      label: 'Close $title',
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.label.copyWith(
                          color: theme.foregroundColor,
                        ),
                      ),
                    ),
                  ),
                  ...actions,
                ],
              ),
            ),
            Container(height: theme.borderWidth, color: theme.borderColor),
            Flexible(
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
          ],
        ),
      ),
    );
  }
}

class _WindowDot extends StatelessWidget {
  const _WindowDot({
    required this.color,
    required this.onTap,
    required this.label,
  });

  final Color color;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        label: label,
        child: GlassInteractionBuilder(
          onTap: onTap,
          builder: (BuildContext context, Set<WidgetState> states) {
            // A 24px hit area around a 12px dot.
            return GlassFocusRing(
              visible: states.contains(WidgetState.focused),
              borderRadius: BorderRadius.circular(12),
              child: SizedBox.square(
                dimension: 24,
                child: Center(
                  child: AnimatedScale(
                    scale: states.contains(WidgetState.hovered) ? 1.2 : 1,
                    duration: GlassTheme.motionOf(context),
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0x33000000),
                          width: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Blurs and dims whatever is behind it, for custom full-screen sheets.
class GlassScrim extends StatelessWidget {
  /// Creates a scrim.
  const GlassScrim({super.key, this.sigma = 8, this.child});

  /// The blur strength.
  final double sigma;

  /// Content drawn above the scrim.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      child: ColoredBox(
        color: GlassTheme.of(context).barrierColor,
        child: child ?? const SizedBox.expand(),
      ),
    );
  }
}
