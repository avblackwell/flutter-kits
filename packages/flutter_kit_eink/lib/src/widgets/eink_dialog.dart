import 'package:flutter/widgets.dart';

import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';
import 'eink_button.dart';

/// A dialog sheet: paper with a heavy ink border, a title over a rule, a
/// body, and right-aligned actions.
class EinkDialog extends StatelessWidget {
  /// Creates a dialog.
  const EinkDialog({
    super.key,
    this.title,
    required this.content,
    this.actions = const <Widget>[],
    this.maxWidth = 440,
  });

  /// Optional title.
  final String? title;

  /// The body.
  final Widget content;

  /// Buttons, usually [EinkButton]s; the last is the primary action.
  final List<Widget> actions;

  /// Maximum sheet width.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final double pad = theme.unit * 3;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(theme.unit * 3),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: title,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.paper,
                border: Border.all(color: theme.ink, width: theme.ruleWidth),
                boxShadow: <BoxShadow>[
                  BoxShadow(color: theme.ink, offset: const Offset(6, 6)),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(pad),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (title != null) ...<Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          title!,
                          style: theme.typography.headline.copyWith(
                            color: theme.ink,
                          ),
                        ),
                      ),
                      SizedBox(height: theme.unit),
                      Container(height: theme.hairlineWidth, color: theme.ink),
                      SizedBox(height: theme.unit * 2),
                    ],
                    Flexible(
                      child: SingleChildScrollView(
                        child: DefaultTextStyle.merge(
                          style: theme.typography.body.copyWith(
                            color: theme.ink,
                          ),
                          child: content,
                        ),
                      ),
                    ),
                    if (actions.isNotEmpty) ...<Widget>[
                      SizedBox(height: theme.unit * 3),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: theme.unit * 1.5,
                        runSpacing: theme.unit,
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
    );
  }
}

/// Shows a modal dialog built by [builder], with no transition.
///
/// The barrier is a translucent sheet of paper, so the page behind fades
/// rather than darkens.
Future<T?> showEinkDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
}) {
  final EinkThemeData theme = EinkTheme.of(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: theme.paper.withValues(alpha: 0.72),
    transitionDuration: Duration.zero,
    pageBuilder: (BuildContext dialogContext, _, _) => EinkTheme(
      data: theme,
      child: Builder(builder: builder),
    ),
  );
}

/// Shows a yes/no dialog and returns true if the user confirmed.
Future<bool> showEinkConfirm({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'OK',
  String cancelLabel = 'Cancel',
}) async {
  final bool? result = await showEinkDialog<bool>(
    context: context,
    builder: (BuildContext context) => EinkDialog(
      title: title,
      content: Text(message),
      actions: <Widget>[
        EinkButton(
          label: cancelLabel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        EinkButton.filled(
          label: confirmLabel,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return result ?? false;
}
