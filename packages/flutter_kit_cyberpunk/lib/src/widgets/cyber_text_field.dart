import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/cyber_motion.dart';
import '../painting/chamfer_border.dart';
import '../painting/cyber_glyph.dart';
import '../theme/cyber_theme.dart';

/// A single or multi line text input with a HUD frame, a label above it and
/// an optional error line below.
///
/// Built on [EditableText] so it has no Material dependency. Mouse and touch
/// selection gestures are handled by [TextSelectionGestureDetectorBuilder].
class CyberTextField extends StatefulWidget {
  /// Creates a text field.
  const CyberTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.errorText,
    this.prefixGlyph,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
  });

  /// Controls the text. Created internally when null.
  final TextEditingController? controller;

  /// Focus node. Created internally when null.
  final FocusNode? focusNode;

  /// Label shown above the field and announced by screen readers.
  final String? label;

  /// Placeholder shown while the field is empty.
  final String? hint;

  /// Error message. When non-null the frame turns to the danger color and the
  /// message is announced.
  final String? errorText;

  /// Optional glyph at the start of the field.
  final CyberGlyphKind? prefixGlyph;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Maximum visible lines. Use null for unlimited growth.
  final int? maxLines;

  /// Keyboard type hint for the platform.
  final TextInputType? keyboardType;

  /// Action button hint for the platform keyboard.
  final TextInputAction? textInputAction;

  /// Optional input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits.
  final ValueChanged<String>? onSubmitted;

  @override
  State<CyberTextField> createState() => _CyberTextFieldState();
}

class _CyberTextFieldState extends State<CyberTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);
  bool _hovered = false;

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ??
      (_ownFocusNode ??= FocusNode(debugLabel: 'CyberTextField'));

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(CyberTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocusChange);
      _focusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _ownFocusNode?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  void _onFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Duration duration = CyberMotion.duration(
      context,
      theme.motionDuration,
    );
    final bool focused = _focusNode.hasFocus;
    final bool hasError = widget.errorText != null;
    final Color color = !widget.enabled
        ? theme.onSurfaceMuted
        : hasError
        ? theme.danger
        : (focused || _hovered ? theme.primary : theme.onSurfaceMuted);
    final TextStyle style = theme.labelStyle(
      size: 15,
      weight: FontWeight.w400,
      color: widget.enabled ? theme.onSurface : theme.onSurfaceMuted,
    );

    final Widget editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: !widget.enabled,
      autofocus: widget.autofocus,
      obscureText: widget.obscureText,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: style,
      cursorColor: theme.primary,
      cursorWidth: 8,
      cursorOpacityAnimates: !CyberMotion.reduceMotion(context),
      backgroundCursorColor: theme.onSurfaceMuted,
      selectionColor: theme.primary.withValues(alpha: 0.35),
      rendererIgnoresPointer: true,
      enableInteractiveSelection: widget.enabled,
    );

    final Widget field = MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: duration,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: ShapeDecoration(
          color: theme.background.withValues(alpha: 0.6),
          shape: ChamferBorder(
            side: BorderSide(color: color, width: theme.borderWidth),
            cut: theme.cutSize * 0.6,
            corners: ChamferCorners.topRightOnly,
          ),
          shadows: theme.glow(color, strength: focused ? 0.8 : 0),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (widget.prefixGlyph != null) ...<Widget>[
              CyberGlyph(widget.prefixGlyph!, size: 16, color: color),
              const SizedBox(width: 10),
            ] else ...<Widget>[
              ExcludeSemantics(
                child: Text('>', style: style.copyWith(color: color)),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Stack(
                children: <Widget>[
                  if (widget.hint != null)
                    ListenableBuilder(
                      listenable: _controller,
                      builder: (BuildContext context, _) =>
                          _controller.text.isEmpty
                          ? ExcludeSemantics(
                              child: Text(
                                widget.hint!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: style.copyWith(
                                  color: theme.onSurfaceMuted.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  _gestures.buildGestureDetector(
                    behavior: HitTestBehavior.translucent,
                    child: editable,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      label: widget.label,
      hint: widget.hint,
      textField: true,
      enabled: widget.enabled,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ExcludeSemantics(
                child: Text(
                  widget.label!.toUpperCase(),
                  style: theme.labelStyle(size: 11, color: color),
                ),
              ),
            ),
          field,
          if (hasError)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Semantics(
                liveRegion: true,
                child: Row(
                  children: <Widget>[
                    CyberGlyph(
                      CyberGlyphKind.warning,
                      size: 14,
                      color: theme.danger,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.errorText!,
                        style: theme.labelStyle(
                          size: 12,
                          weight: FontWeight.w500,
                          color: theme.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
