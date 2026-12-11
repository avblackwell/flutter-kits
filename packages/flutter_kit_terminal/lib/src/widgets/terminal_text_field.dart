import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/terminal_theme.dart';

/// A command-line style text input: `> _` with a block cursor.
///
/// Built directly on [EditableText] with the framework's
/// [TextSelectionGestureDetectorBuilder], so it supports tap-to-place the
/// cursor, drag selection, keyboard editing and IME input without depending on
/// Material.
class TerminalTextField extends StatefulWidget {
  /// Creates a text field.
  const TerminalTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.prompt = '> ',
    this.hintText,
    this.errorText,
    this.obscureText = false,
    this.autofocus = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
  });

  /// Controls the text. One is created internally if null.
  final TextEditingController? controller;

  /// Focus node. One is created internally if null.
  final FocusNode? focusNode;

  /// Label shown above the field and read by screen readers.
  final String? label;

  /// Prompt drawn before the text.
  final String prompt;

  /// Placeholder shown while the field is empty.
  final String? hintText;

  /// Error message shown below the field.
  final String? errorText;

  /// Whether to mask the text (for passwords).
  final bool obscureText;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Whether the field accepts input.
  final bool enabled;

  /// Keyboard type.
  final TextInputType? keyboardType;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Maximum number of characters.
  final int? maxLength;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits (Enter).
  final ValueChanged<String>? onSubmitted;

  @override
  State<TerminalTextField> createState() => _TerminalTextFieldState();
}

class _TerminalTextFieldState extends State<TerminalTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleChange);
  }

  @override
  void didUpdateWidget(TerminalTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_handleChange);
      _focusNode.addListener(_handleChange);
    }
  }

  void _handleChange() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_handleChange);
    _ownFocusNode?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData theme = TerminalTheme.of(context);
    final bool focused = _focusNode.hasFocus;
    final Color ink = widget.enabled ? theme.foreground : theme.dim;
    final TextStyle style = theme.styleFor(ink);

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: !widget.enabled,
      style: style,
      cursorColor: theme.foreground,
      backgroundCursorColor: theme.dim,
      cursorWidth: theme.cellWidth,
      cursorHeight: theme.textStyle.fontSize,
      cursorOpacityAnimates: false,
      selectionColor: theme.foreground.withValues(alpha: 0.35),
      obscureText: widget.obscureText,
      obscuringCharacter: '*',
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: <TextInputFormatter>[
        if (widget.maxLength != null)
          LengthLimitingTextInputFormatter(widget.maxLength),
      ],
      maxLines: 1,
      rendererIgnoresPointer: true,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      mouseCursor: MouseCursor.defer,
    );

    final Widget input = Row(
      children: <Widget>[
        ExcludeSemantics(
          child: Text(
            widget.prompt,
            style: theme.styleFor(focused ? theme.accent : theme.dim),
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder:
                (BuildContext context, TextEditingValue value, Widget? child) =>
                    Stack(
                      children: <Widget>[
                        if (value.text.isEmpty && widget.hintText != null)
                          ExcludeSemantics(
                            child: Text(
                              widget.hintText!,
                              style: theme.styleFor(theme.dim),
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                            ),
                          ),
                        child!,
                      ],
                    ),
            child: editable,
          ),
        ),
      ],
    );

    return Semantics(
      label: widget.label,
      hint: widget.hintText,
      enabled: widget.enabled,
      validationResult: widget.errorText == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.label != null)
            ExcludeSemantics(
              child: Text(
                widget.label!.toUpperCase(),
                style: theme.styleFor(focused ? theme.foreground : theme.dim),
              ),
            ),
          MouseRegion(
            cursor: widget.enabled
                ? SystemMouseCursors.text
                : MouseCursor.defer,
            child: _gestures.buildGestureDetector(
              behavior: HitTestBehavior.translucent,
              child: input,
            ),
          ),
          if (widget.errorText != null)
            Text('! ${widget.errorText}', style: theme.styleFor(theme.error)),
        ],
      ),
    );
  }
}
