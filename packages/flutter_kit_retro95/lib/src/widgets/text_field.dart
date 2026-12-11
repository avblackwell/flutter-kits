import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/bevel.dart';
import '../theme/retro95_theme.dart';
import 'scrollbar.dart';

/// A sunken single- or multi-line text box.
///
/// Built directly on [EditableText] with the framework's standard selection
/// gestures, so it needs no Material ancestor.
class Retro95TextField extends StatefulWidget {
  /// Creates a text box.
  const Retro95TextField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.semanticLabel,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.expands = false,
    this.showScrollbar = false,
    this.style,
  });

  /// Controls the text being edited. One is created if omitted.
  final TextEditingController? controller;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// Grey text shown while the field is empty.
  final String? placeholder;

  /// Accessible name, announced by screen readers.
  final String? semanticLabel;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether to hide the text (passwords).
  final bool obscureText;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// Maximum number of lines. Null means unlimited.
  final int? maxLines;

  /// Minimum number of lines.
  final int? minLines;

  /// {@macro flutter.widgets.editableText.keyboardType}
  final TextInputType? keyboardType;

  /// {@macro flutter.widgets.editableText.textInputAction}
  final TextInputAction? textInputAction;

  /// {@macro flutter.widgets.editableText.inputFormatters}
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits (Enter on a single-line field).
  final ValueChanged<String>? onSubmitted;

  /// Whether the field grows to fill its parent's height. Requires
  /// [maxLines] and [minLines] to be null.
  final bool expands;

  /// Show a [Retro95Scrollbar] inside the field (for multi-line fields).
  final bool showScrollbar;

  /// Overrides merged into the theme's text style (e.g. a larger font size).
  final TextStyle? style;

  @override
  State<Retro95TextField> createState() => _Retro95TextFieldState();
}

class _Retro95TextFieldState extends State<Retro95TextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownController;
  final ScrollController _scrollController = ScrollController();
  FocusNode? _ownFocusNode;
  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focusNode =>
      widget.focusNode ??
      (_ownFocusNode ??= FocusNode(debugLabel: 'Retro95TextField'));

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
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(Retro95TextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_onTextChanged);
      _controller.addListener(_onTextChanged);
    }
  }

  // Rebuild so the placeholder hides / shows.
  void _onTextChanged() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Retro95ThemeData theme = Retro95Theme.of(context);
    final TextStyle style = theme.textStyle
        .merge(widget.style)
        .copyWith(color: widget.enabled ? theme.text : theme.disabledText);
    final String? placeholder = widget.placeholder;

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: widget.readOnly || !widget.enabled,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      expands: widget.expands,
      scrollController: _scrollController,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: style,
      cursorColor: theme.text,
      cursorWidth: 1,
      backgroundCursorColor: theme.disabledText,
      selectionColor: theme.selection.withValues(alpha: 0.4),
      rendererIgnoresPointer: true,
      enableInteractiveSelection: widget.enabled,
      showCursor: widget.enabled && !widget.readOnly,
    );

    final Widget input = MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.basic,
      child: _gestures.buildGestureDetector(
        behavior: HitTestBehavior.translucent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
          child: Stack(
            children: <Widget>[
              if (placeholder != null && _controller.text.isEmpty)
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: Text(
                      placeholder,
                      style: style.copyWith(color: theme.disabledText),
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                    ),
                  ),
                ),
              editable,
            ],
          ),
        ),
      ),
    );

    return MergeSemantics(
      child: Semantics(
        label: widget.semanticLabel,
        child: Retro95Bevel(
          style: Retro95BevelStyle.field,
          color: widget.enabled ? theme.fieldBackground : theme.face,
          child: widget.showScrollbar
              ? Retro95Scrollbar(controller: _scrollController, child: input)
              : input,
        ),
      ),
    );
  }
}
