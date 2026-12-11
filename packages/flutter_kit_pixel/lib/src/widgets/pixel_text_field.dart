import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/pixel_decoration.dart';
import '../foundation/pixel_interaction.dart';
import '../theme/pixel_theme.dart';

/// A sunken, single-line text input with a chunky block cursor.
///
/// Built directly on [EditableText], so it needs no Material ancestor. The
/// optional [label] is merged into the field's semantics.
class PixelTextField extends StatefulWidget {
  /// Creates a pixel text field.
  const PixelTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.maxLength,
  });

  /// Controls the text being edited. One is created if null.
  final TextEditingController? controller;

  /// Controls focus. One is created if null.
  final FocusNode? focusNode;

  /// Text shown above the field and announced with it.
  final String? label;

  /// Placeholder shown while the field is empty.
  final String? hintText;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// The type of on-screen keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// Formatters applied to input.
  final List<TextInputFormatter>? inputFormatters;

  /// Called whenever the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits, such as by pressing Enter.
  final ValueChanged<String>? onSubmitted;

  /// The maximum number of characters, if any.
  final int? maxLength;

  @override
  State<PixelTextField> createState() => _PixelTextFieldState();
}

class _PixelTextFieldState extends State<PixelTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  late final TextSelectionGestureDetectorBuilder _gestureBuilder =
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
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(PixelTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocusChanged);
      _focusNode.addListener(_onFocusChanged);
    }
  }

  void _onFocusChanged() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final TextStyle style = theme.bodyStyle.copyWith(
      color: widget.enabled ? theme.text : theme.textMuted,
    );
    final double fontSize = style.fontSize ?? 16;

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: !widget.enabled,
      autofocus: widget.autofocus,
      obscureText: widget.obscureText,
      obscuringCharacter: '*',
      style: style,
      cursorColor: theme.primary,
      backgroundCursorColor: theme.disabled,
      cursorWidth: theme.px(2),
      cursorHeight: fontSize,
      cursorOpacityAnimates: false,
      selectionColor: theme.secondary.withValues(alpha: 0.5),
      selectionControls: emptyTextSelectionControls,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: <TextInputFormatter>[
        if (widget.maxLength != null)
          LengthLimitingTextInputFormatter(widget.maxLength),
        ...?widget.inputFormatters,
      ],
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      maxLines: 1,
      rendererIgnoresPointer: true,
    );

    final Widget field = PixelFocusOutline(
      visible: _focusNode.hasFocus,
      child: Container(
        decoration: PixelDecoration.fromTheme(
          theme,
          bevel: PixelBevel.sunken,
          color: widget.enabled ? null : theme.disabled,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: theme.px(2),
          vertical: theme.px(1),
        ),
        child: MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          child: Stack(
            children: <Widget>[
              if (widget.hintText != null)
                Positioned.fill(
                  child: ListenableBuilder(
                    listenable: _controller,
                    builder: (BuildContext context, Widget? child) {
                      return Visibility(
                        visible: _controller.text.isEmpty,
                        child: child!,
                      );
                    },
                    child: ExcludeSemantics(
                      child: Text(
                        widget.hintText!,
                        style: style.copyWith(color: theme.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                      ),
                    ),
                  ),
                ),
              _gestureBuilder.buildGestureDetector(
                behavior: HitTestBehavior.translucent,
                child: editable,
              ),
            ],
          ),
        ),
      ),
    );

    return MergeSemantics(
      child: Semantics(
        hint: widget.hintText,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (widget.label != null) ...<Widget>[
              Text(widget.label!, style: theme.labelStyle),
              SizedBox(height: theme.px(1)),
            ],
            field,
          ],
        ),
      ),
    );
  }
}
