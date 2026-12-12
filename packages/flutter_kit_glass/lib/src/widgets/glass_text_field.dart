/// @docImport '../foundation/glass_icon.dart';
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glass_interaction.dart';
import '../foundation/glass_surface.dart';
import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// A single- or multi-line glass text input.
///
/// Built directly on [EditableText] with the framework's
/// [TextSelectionGestureDetectorBuilder], so tapping, double-tap word
/// selection, mouse drag selection and keyboard shortcuts all behave the
/// way they do in other Flutter text fields.
class GlassTextField extends StatefulWidget {
  /// Creates a glass text field.
  const GlassTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.prefix,
    this.suffix,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
  });

  /// Controls the text being edited. One is created if null.
  final TextEditingController? controller;

  /// Controls focus. One is created if null.
  final FocusNode? focusNode;

  /// A short label shown above the field and announced by screen readers.
  final String? label;

  /// Hint text shown while the field is empty.
  final String? placeholder;

  /// Supporting text shown below the field.
  final String? helperText;

  /// An error message shown below the field instead of [helperText].
  /// Setting it also tints the border with [GlassThemeData.dangerColor].
  final String? errorText;

  /// A widget before the text, usually a [GlassIcon].
  final Widget? prefix;

  /// A widget after the text, such as a clear button.
  final Widget? suffix;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether the field focuses itself when first shown.
  final bool autofocus;

  /// The minimum number of visible lines.
  final int? minLines;

  /// The maximum number of visible lines. Null grows without limit.
  final int? maxLines;

  /// The maximum number of characters allowed.
  final int? maxLength;

  /// The type of keyboard to show.
  final TextInputType? keyboardType;

  /// The action button on the soft keyboard.
  final TextInputAction? textInputAction;

  /// How to capitalize typed text.
  final TextCapitalization textCapitalization;

  /// Hints for platform autofill services.
  final Iterable<String>? autofillHints;

  /// Extra input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Called whenever the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits from the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user finishes editing.
  final VoidCallback? onEditingComplete;

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();
}

class _GlassTextFieldState extends State<GlassTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocusNode;
  bool _hovered = false;

  late final TextSelectionGestureDetectorBuilder _gestureBuilder =
      TextSelectionGestureDetectorBuilder(delegate: this);

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode
      ..canRequestFocus = widget.enabled
      ..addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(GlassTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)?.removeListener(_onFocusChanged);
      _focusNode.addListener(_onFocusChanged);
    }
    _focusNode.canRequestFocus = widget.enabled;
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _ownedController?.dispose();
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final Duration motion = GlassTheme.motionOf(context);
    final bool focused = _focusNode.hasFocus;
    final bool hasError = widget.errorText != null;
    final BorderRadius radius = BorderRadius.circular(theme.radiusMedium);
    final TextStyle textStyle = theme.textTheme.body.copyWith(
      color: theme.foregroundColor,
    );
    final Set<WidgetState> states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (_hovered) WidgetState.hovered,
      if (focused) WidgetState.focused,
      if (hasError) WidgetState.error,
    };

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: widget.readOnly || !widget.enabled,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      style: textStyle,
      cursorColor: theme.accentColor,
      backgroundCursorColor: theme.secondaryForegroundColor,
      selectionColor: theme.accentColor.withValues(alpha: 0.3),
      selectionControls: emptyTextSelectionControls,
      rendererIgnoresPointer: true,
      cursorWidth: 2,
      cursorRadius: const Radius.circular(1),
      minLines: widget.minLines,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: <TextInputFormatter>[
        ...?widget.inputFormatters,
        if (widget.maxLength != null)
          LengthLimitingTextInputFormatter(widget.maxLength),
      ],
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      keyboardAppearance: theme.brightness,
    );

    final Widget field = MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GlassFocusRing(
        visible: focused,
        borderRadius: radius,
        child: AnimatedOpacity(
          opacity: glassOpacityFor(states),
          duration: motion,
          child: GlassSurface(
            borderRadius: radius,
            tint: glassStateTint(
              theme,
              theme.surfaceColor,
              states.difference(<WidgetState>{WidgetState.focused}),
            ),
            borderColor: hasError ? theme.dangerColor : null,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: IconTheme.merge(
              data: IconThemeData(
                color: theme.secondaryForegroundColor,
                size: 18,
              ),
              child: Row(
                crossAxisAlignment: widget.maxLines == 1
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: <Widget>[
                  if (widget.prefix != null) ...<Widget>[
                    widget.prefix!,
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: _gestureBuilder.buildGestureDetector(
                      behavior: HitTestBehavior.translucent,
                      child: Stack(
                        children: <Widget>[
                          if (widget.placeholder != null)
                            ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _controller,
                              builder:
                                  (
                                    BuildContext context,
                                    TextEditingValue value,
                                    _,
                                  ) => value.text.isEmpty
                                  ? ExcludeSemantics(
                                      child: Text(
                                        widget.placeholder!,
                                        style: textStyle.copyWith(
                                          color: theme.secondaryForegroundColor
                                              .withValues(
                                                alpha:
                                                    theme
                                                        .secondaryForegroundColor
                                                        .a *
                                                    0.8,
                                              ),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          editable,
                        ],
                      ),
                    ),
                  ),
                  if (widget.suffix != null) ...<Widget>[
                    const SizedBox(width: 10),
                    widget.suffix!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final String? below = widget.errorText ?? widget.helperText;
    return Semantics(
      label: widget.label ?? widget.placeholder,
      hint: widget.label != null ? widget.placeholder : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.label != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
              child: ExcludeSemantics(
                child: Text(
                  widget.label!,
                  style: theme.textTheme.caption.copyWith(
                    color: theme.secondaryForegroundColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          field,
          if (below != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, top: 6),
              child: Semantics(
                liveRegion: hasError,
                child: Text(
                  below,
                  style: theme.textTheme.caption.copyWith(
                    color: hasError
                        ? theme.dangerColor
                        : theme.secondaryForegroundColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
