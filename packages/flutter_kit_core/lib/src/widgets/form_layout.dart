import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glyphs.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';
import 'input.dart';

/// What a message under a form field is about.
enum KitFieldMessageKind {
  /// Something is wrong and must be fixed.
  error,

  /// Something may be wrong but is allowed.
  warning,

  /// Help or extra detail.
  info,
}

class _FormScope extends InheritedWidget {
  const _FormScope({
    required this.labelWidth,
    required this.labelAlign,
    required this.delimiter,
    required super.child,
  });

  final double labelWidth;
  final TextAlign labelAlign;
  final String delimiter;

  static _FormScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FormScope>();

  @override
  bool updateShouldNotify(_FormScope old) =>
      old.labelWidth != labelWidth ||
      old.labelAlign != labelAlign ||
      old.delimiter != delimiter;
}

/// A desktop form: labels in a column on the start side, fields beside
/// them, and a message under any field that needs one.
///
/// The label column is [labelWidth] wide (or [KitMetrics.formLabelWidth]),
/// so the fields line up and switching kits never moves them. Children are
/// [KitFormRow]s, [KitFormTextRow]s, or anything else, which then spans
/// the field column.
///
/// ```dart
/// KitFormLayout(children: <Widget>[
///   KitFormRow(label: 'Name', child: KitInput(controller: name)),
///   KitFormRow(
///     label: 'Port',
///     child: KitNumberField(value: port, onChanged: setPort, min: 1),
///     message: 'Ports below 1024 need admin rights.',
///     messageKind: KitFieldMessageKind.warning,
///   ),
/// ])
/// ```
class KitFormLayout extends StatelessWidget {
  /// Creates a form layout.
  const KitFormLayout({
    super.key,
    required this.children,
    this.labelWidth,
    this.labelAlign = TextAlign.end,
    this.delimiter = ':',
  });

  /// The rows.
  final List<Widget> children;

  /// The width of the label column.
  final double? labelWidth;

  /// How labels align in their column: [TextAlign.end] puts them next to
  /// their fields, as desktop dialogs do.
  final TextAlign labelAlign;

  /// Text added after every label, such as ":". Empty for none.
  final String delimiter;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return _FormScope(
      labelWidth: labelWidth ?? metrics.formLabelWidth,
      labelAlign: labelAlign,
      delimiter: delimiter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.spaceMd,
        children: children,
      ),
    );
  }
}

/// One row of a [KitFormLayout]: a label, a field and an optional message.
///
/// Outside a form layout it lays out the same way with the default label
/// column.
class KitFormRow extends StatelessWidget {
  /// Creates a form row.
  const KitFormRow({
    super.key,
    required this.label,
    required this.child,
    this.message,
    this.messageKind = KitFieldMessageKind.info,
    this.required = false,
  });

  /// The label.
  final String label;

  /// The field.
  final Widget child;

  /// A message under the field.
  final String? message;

  /// What [message] is about, which sets its icon and color.
  final KitFieldMessageKind messageKind;

  /// Whether the field must be filled in, shown with a mark after the
  /// label.
  final bool required;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final _FormScope? scope = _FormScope.of(context);
    final double width = scope?.labelWidth ?? metrics.formLabelWidth;
    final TextAlign align = scope?.labelAlign ?? TextAlign.end;
    final String delimiter = scope?.delimiter ?? ':';
    return Semantics(
      container: true,
      label: required ? '$label, required' : label,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: metrics.spaceMd,
        children: <Widget>[
          ExcludeSemantics(
            child: SizedBox(
              width: width,
              // As tall as a standard control, so the label sits level with
              // the first line of the field.
              height: metrics.controlHeight(KitControlSize.md),
              child: Align(
                alignment: align == TextAlign.end
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: KitText(
                  label.isEmpty
                      ? ''
                      : '$label${required ? ' *' : ''}$delimiter',
                  weight: KitFontWeight.medium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: align,
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: metrics.spaceXs,
              children: <Widget>[
                child,
                if (message != null)
                  KitFieldMessage(message!, kind: messageKind),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', label));
  }
}

/// A message under a form field, with an icon for its [kind].
class KitFieldMessage extends StatelessWidget {
  /// Creates a field message.
  const KitFieldMessage(
    this.message, {
    super.key,
    this.kind = KitFieldMessageKind.info,
  });

  /// The text.
  final String message;

  /// What the message is about.
  final KitFieldMessageKind kind;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitColors c = KitTheme.of(context).colors;
    final Color color = switch (kind) {
      KitFieldMessageKind.error => c.destructive,
      KitFieldMessageKind.warning => c.foreground,
      KitFieldMessageKind.info => c.mutedForeground,
    };
    return Semantics(
      liveRegion: kind == KitFieldMessageKind.error,
      label: switch (kind) {
        KitFieldMessageKind.error => 'Error: $message',
        KitFieldMessageKind.warning => 'Warning: $message',
        KitFieldMessageKind.info => message,
      },
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: metrics.spaceXs,
        children: <Widget>[
          SizedBox(
            height: metrics.lineHeight(KitTextSize.xs),
            child: Center(
              child: KitIcon(
                kind == KitFieldMessageKind.info
                    ? KitGlyph.info
                    : KitGlyph.warning,
                size: metrics.lineHeight(KitTextSize.xs) - 2,
                color: color,
              ),
            ),
          ),
          Expanded(
            child: KitText(message, size: KitTextSize.xs, color: color),
          ),
        ],
      ),
    );
  }
}

/// A [KitFormRow] holding a text field that takes part in a [Form]: its
/// validator's message shows under the field as an error.
class KitFormTextRow extends FormField<String> {
  /// Creates a validated text row.
  KitFormTextRow({
    super.key,
    required String label,
    String? help,
    String? placeholder,
    TextEditingController? controller,
    ValueChanged<String>? onChanged,
    super.validator,
    super.onSaved,
    super.autovalidateMode,
    bool required = false,
    bool obscureText = false,
    TextInputType? keyboardType,
  }) : super(
         initialValue: controller?.text ?? '',
         builder: (FormFieldState<String> state) => KitFormRow(
           label: label,
           required: required,
           message: state.errorText ?? help,
           messageKind: state.hasError
               ? KitFieldMessageKind.error
               : KitFieldMessageKind.info,
           child: KitInput(
             controller: controller,
             placeholder: placeholder,
             obscureText: obscureText,
             keyboardType: keyboardType,
             error: state.hasError,
             semanticLabel: label,
             onChanged: (String v) {
               state.didChange(v);
               onChanged?.call(v);
             },
           ),
         ),
       );
}
