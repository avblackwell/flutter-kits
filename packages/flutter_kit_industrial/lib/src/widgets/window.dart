import 'package:flutter/widgets.dart';

import '../foundation/alarm.dart';
import '../foundation/painting.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';
import 'buttons.dart';
import 'panel.dart';

/// A framed faceplate window with a title bar, used for dialogs, popups and
/// docked panels. A [severity] colors the title bar; critical severity adds
/// hazard stripes.
class IndustrialWindow extends StatelessWidget {
  /// Creates a window.
  const IndustrialWindow({
    super.key,
    required this.title,
    required this.child,
    this.actions = const <Widget>[],
    this.severity,
    this.onClose,
    this.width,
  });

  /// Title text.
  final String title;

  /// Window body.
  final Widget child;

  /// Buttons along the bottom edge, right-aligned.
  final List<Widget> actions;

  /// Optional severity for confirmation and alarm popups.
  final AlarmSeverity? severity;

  /// Shows a close button in the title bar.
  final VoidCallback? onClose;

  /// Fixed width; sizes to content when null.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final Color bar = severity == null
        ? t.panelSunken
        : t.severityColor(severity!);
    final Color barInk = severity == null ? t.ink : t.onColor(bar);
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: bevelDecoration(
          t,
          raised: true,
          color: t.panel,
          shadows: const <BoxShadow>[
            BoxShadow(
              color: Color(0x80000000),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (severity == AlarmSeverity.critical)
              const HazardStripe(height: 8),
            Container(
              color: bar,
              padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
              constraints: const BoxConstraints(minHeight: 40),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title.toUpperCase(),
                        style: t.titleStyle.copyWith(color: barInk),
                      ),
                    ),
                  ),
                  if (onClose != null)
                    IndustrialButton(
                      onPressed: onClose,
                      label: 'Close',
                      minWidth: 0,
                    ),
                ],
              ),
            ),
            Flexible(
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 10,
                  children: actions,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shows a modal dialog built by [builder], usually an [IndustrialWindow],
/// over a dimmed barrier. Escape or a barrier tap dismisses it when
/// [barrierDismissible] is true.
///
/// Built on [showGeneralDialog] so no Material ancestor is needed. The
/// current [IndustrialTheme] is carried into the dialog route.
Future<T?> showIndustrialDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
}) {
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context).context,
  );
  final bool reduceMotion =
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: const Color(0x99000000),
    transitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 140),
    pageBuilder: (BuildContext ctx, _, _) => themes.wrap(
      Builder(
        builder: (BuildContext inner) {
          final IndustrialThemeData t = IndustrialTheme.of(inner);
          return DefaultTextStyle(
            style: t.bodyStyle,
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Semantics(
                    scopesRoute: true,
                    namesRoute: true,
                    explicitChildNodes: true,
                    child: builder(inner),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
    transitionBuilder:
        (BuildContext ctx, Animation<double> a, _, Widget child) =>
            FadeTransition(
              opacity: a,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1).animate(a),
                child: child,
              ),
            ),
  );
}

/// Shows a two-button confirmation, the usual guard before a command such as
/// "Start pump P-101". Resolves to true only when confirmed.
Future<bool> showIndustrialConfirm({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  AlarmSeverity? severity,
}) async {
  final bool? result = await showIndustrialDialog<bool>(
    context: context,
    builder: (BuildContext ctx) => IndustrialWindow(
      title: title,
      severity: severity,
      width: 420,
      actions: <Widget>[
        IndustrialButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          label: cancelLabel,
          autofocus: true,
        ),
        IndustrialButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          label: confirmLabel,
          variant: severity == null || severity == AlarmSeverity.advisory
              ? IndustrialButtonVariant.primary
              : IndustrialButtonVariant.stop,
        ),
      ],
      child: Text(message),
    ),
  );
  return result ?? false;
}
