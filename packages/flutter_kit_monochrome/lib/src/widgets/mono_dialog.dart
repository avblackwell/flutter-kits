import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../painting/mono_icons.dart';
import '../painting/mono_painting.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_button.dart';

/// Shows a modal dialog built by [builder] above the current route.
///
/// Appears instantly with no scrim (in keeping with one-bit screens) and
/// carries the caller's [MonoTheme] into the dialog route. Escape closes it
/// when [barrierDismissible] is true.
Future<T?> showMonoDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = false,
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
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: const Color(0x00000000),
    transitionDuration: Duration.zero,
    pageBuilder: (BuildContext ctx, Animation<double> _, Animation<double> _) {
      return themes.wrap(
        SafeArea(
          child: Center(child: Builder(builder: builder)),
        ),
      );
    },
  );
}

/// The frame of a modal dialog: a heavy double outline with a drop shadow.
///
/// Announced to assistive technology as a dialog named by [semanticLabel].
class MonoDialog extends StatelessWidget {
  /// Creates a dialog frame.
  const MonoDialog({
    super.key,
    required this.child,
    this.semanticLabel,
    this.padding = const EdgeInsets.all(16),
    this.width,
    this.isAlert = false,
  });

  /// Dialog contents.
  final Widget child;

  /// Name announced when the dialog opens.
  final String? semanticLabel;

  /// Padding inside the inner outline.
  final EdgeInsets padding;

  /// Fixed width. Sized to content when null.
  final double? width;

  /// Use the alert dialog role instead of the plain dialog role.
  final bool isAlert;

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final double px = theme.pixel;
    final double outer = theme.stroke;
    final double gap = 2 * px;
    final double inner = 3 * px;
    return Semantics(
      role: isAlert ? SemanticsRole.alertDialog : SemanticsRole.dialog,
      scopesRoute: true,
      namesRoute: semanticLabel != null,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Padding(
        padding: EdgeInsets.only(right: theme.shadow, bottom: theme.shadow),
        child: CustomPaint(
          painter: _DialogPainter(theme, outer, gap, inner),
          child: SizedBox(
            width: width,
            child: Padding(
              padding: padding + EdgeInsets.all(outer + gap + inner),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogPainter extends CustomPainter {
  const _DialogPainter(this.theme, this.outer, this.gap, this.inner);

  final MonoThemeData theme;
  final double outer;
  final double gap;
  final double inner;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    MonoPainting.fill(canvas, r, theme.paper);
    MonoPainting.frame(canvas, r, theme.ink, outer);
    MonoPainting.frame(canvas, r.deflate(outer + gap), theme.ink, inner);
    MonoPainting.dropShadow(canvas, r, theme.ink, theme.shadow);
  }

  @override
  bool shouldRepaint(_DialogPainter old) =>
      old.theme != theme ||
      old.outer != outer ||
      old.gap != gap ||
      old.inner != inner;
}

/// The kind of icon shown in a [MonoAlert].
enum MonoAlertKind {
  /// Exclamation mark: something needs attention.
  caution,

  /// Letter i: neutral information.
  note,

  /// Question mark: a choice is required.
  question,
}

/// A button in a [MonoAlert].
@immutable
class MonoAlertAction<T> {
  /// Creates an alert button.
  const MonoAlertAction({
    required this.label,
    required this.value,
    this.isDefault = false,
  });

  /// Button text.
  final String label;

  /// Value the alert returns when this button is chosen.
  final T value;

  /// Whether this is the default button (heavy ring, initial focus).
  final bool isDefault;
}

/// A ready-made alert: icon, message and a row of buttons. Each button pops
/// the route with its [MonoAlertAction.value].
class MonoAlert<T> extends StatelessWidget {
  /// Creates an alert.
  const MonoAlert({
    super.key,
    required this.message,
    required this.actions,
    this.title,
    this.kind = MonoAlertKind.caution,
  });

  /// Optional bold first line.
  final String? title;

  /// Body text.
  final String message;

  /// Buttons, left to right.
  final List<MonoAlertAction<T>> actions;

  /// Icon to show.
  final MonoAlertKind kind;

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final MonoBitmap icon = switch (kind) {
      MonoAlertKind.caution => MonoIcons.alert,
      MonoAlertKind.note => MonoIcons.info,
      MonoAlertKind.question => MonoIcons.question,
    };
    return MonoDialog(
      isAlert: true,
      semanticLabel: title ?? message,
      width: 360,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              MonoIcon(icon, scale: theme.pixel * 2, semanticLabel: kind.name),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (title != null) ...<Widget>[
                      Text(title!, style: theme.titleStyle),
                      const SizedBox(height: 6),
                    ],
                    Text(message),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              for (final MonoAlertAction<T> a in actions)
                MonoButton.text(
                  a.label,
                  isDefault: a.isDefault,
                  autofocus: a.isDefault,
                  onPressed: () => Navigator.of(context).pop<T>(a.value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shows a [MonoAlert] and returns the chosen action's value, or null if
/// dismissed with Escape.
Future<T?> showMonoAlert<T>({
  required BuildContext context,
  required String message,
  required List<MonoAlertAction<T>> actions,
  String? title,
  MonoAlertKind kind = MonoAlertKind.caution,
}) {
  return showMonoDialog<T>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) => MonoAlert<T>(
      title: title,
      message: message,
      actions: actions,
      kind: kind,
    ),
  );
}
