import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/eink_theme.dart';
import '../theme/eink_theme_data.dart';

/// A single- or multi-line text field drawn as a labelled line on the page.
///
/// The label sits above in small type; the input sits on a hairline that
/// thickens to a rule while focused. Helper or error text sits below. Built
/// directly on [EditableText], so it needs no Material dependency.
class EinkTextField extends StatefulWidget {
  /// Creates a text field.
  const EinkTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.helper,
    this.errorText,
    this.enabled = true,
    this.obscureText = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.autofillHints,
  });

  /// Controls the text. One is created if omitted.
  final TextEditingController? controller;

  /// Controls focus. One is created if omitted.
  final FocusNode? focusNode;

  /// Label above the line, also used as the accessible name.
  final String? label;

  /// Shown in faint ink while the field is empty.
  final String? hint;

  /// Small text below the line.
  final String? helper;

  /// Replaces [helper] and marks the field invalid.
  final String? errorText;

  /// Whether the field accepts input.
  final bool enabled;

  /// Hides the text, for passwords.
  final bool obscureText;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Maximum visible lines; null grows without limit.
  final int? maxLines;

  /// Minimum visible lines.
  final int? minLines;

  /// Keyboard type.
  final TextInputType? keyboardType;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits.
  final ValueChanged<String>? onSubmitted;

  /// Autofill hints.
  final Iterable<String>? autofillHints;

  @override
  State<EinkTextField> createState() => _EinkTextFieldState();
}

class _EinkTextFieldState extends State<EinkTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'EinkTextField'));

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    _controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(EinkTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldFocus = oldWidget.focusNode ?? _ownFocus;
    if (oldFocus != _focus) {
      oldFocus?.removeListener(_rebuild);
      _focus.addListener(_rebuild);
    }
    final oldController = oldWidget.controller ?? _ownController;
    if (oldController != _controller) {
      oldController?.removeListener(_rebuild);
      _controller.addListener(_rebuild);
    }
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_rebuild);
    _controller.removeListener(_rebuild);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final EinkThemeData theme = EinkTheme.of(context);
    final bool focused = _focus.hasFocus;
    final bool hasError = widget.errorText != null;
    final Color line = !widget.enabled ? theme.faintInk : theme.ink;
    final TextStyle inputStyle = theme.typography.body.copyWith(
      color: widget.enabled ? theme.ink : theme.faintInk,
    );
    final String? below = widget.errorText ?? widget.helper;

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focus,
      readOnly: !widget.enabled,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      autofillHints: widget.autofillHints,
      style: inputStyle,
      cursorColor: theme.ink,
      cursorWidth: 2,
      cursorOpacityAnimates: false,
      backgroundCursorColor: theme.faintInk,
      selectionColor: theme.wash,
      selectionControls: emptyTextSelectionControls,
      rendererIgnoresPointer: true,
      mouseCursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.basic,
    );

    final Widget field = Stack(
      children: <Widget>[
        if (_controller.text.isEmpty && widget.hint != null)
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Text(
                  widget.hint!,
                  style: inputStyle.copyWith(
                    color: theme.faintInk,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        editable,
      ],
    );

    return Semantics(
      label: widget.label,
      hint: widget.hint,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.label != null)
            ExcludeSemantics(
              child: Padding(
                padding: EdgeInsets.only(bottom: theme.unit / 2),
                child: Text(
                  widget.label!.toUpperCase(),
                  style: theme.typography.caption.copyWith(
                    color: widget.enabled ? theme.ink : theme.faintInk,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          _gestures.buildGestureDetector(
            behavior: HitTestBehavior.translucent,
            child: Container(
              constraints: BoxConstraints(minHeight: theme.controlHeight),
              padding: EdgeInsets.symmetric(vertical: theme.unit),
              alignment: AlignmentDirectional.centerStart,
              decoration: BoxDecoration(
                color: focused ? theme.wash.withValues(alpha: 0.4) : null,
                border: Border(
                  bottom: BorderSide(
                    color: line,
                    width: focused || hasError
                        ? theme.ruleWidth
                        : theme.hairlineWidth,
                  ),
                ),
              ),
              child: field,
            ),
          ),
          if (below != null)
            Padding(
              padding: EdgeInsets.only(top: theme.unit / 2),
              child: Semantics(
                liveRegion: hasError,
                child: Text(
                  hasError ? '✕ $below' : below,
                  style: theme.typography.caption.copyWith(
                    color: hasError ? theme.ink : theme.faintInk,
                    fontStyle: hasError ? FontStyle.italic : FontStyle.normal,
                    fontWeight: hasError ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
