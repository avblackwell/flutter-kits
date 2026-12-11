import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/glyphs.dart';
import '../theme/glossy_theme.dart';
import 'toggles.dart';

/// A recessed, glossy-rimmed single or multi-line text field that glows in
/// the accent color when focused.
///
/// It is built on [EditableText], so it needs no Material ancestor.
class GlossyTextField extends StatefulWidget {
  /// Creates a text field.
  const GlossyTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.label,
    this.leading,
    this.obscureText = false,
    this.enabled = true,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  /// Controls the text; one is created internally when null.
  final TextEditingController? controller;

  /// Controls focus; one is created internally when null.
  final FocusNode? focusNode;

  /// Hint shown while the field is empty.
  final String? placeholder;

  /// Accessible name and visible caption above the field.
  final String? label;

  /// Optional glyph shown inside the field before the text.
  final GlossyGlyphs? leading;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// Whether the field accepts input.
  final bool enabled;

  /// Maximum visible lines.
  final int maxLines;

  /// Type of keyboard to show on touch devices.
  final TextInputType? keyboardType;

  /// Action button on touch keyboards.
  final TextInputAction? textInputAction;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits.
  final ValueChanged<String>? onSubmitted;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<GlossyTextField> createState() => _GlossyTextFieldState();
}

class _GlossyTextFieldState extends State<GlossyTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_rebuild);
    _controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(GlossyTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldFocus = oldWidget.focusNode ?? _ownFocusNode;
    if (oldFocus != _focusNode) {
      oldFocus?.removeListener(_rebuild);
      _focusNode.addListener(_rebuild);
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
    _focusNode.removeListener(_rebuild);
    _controller.removeListener(_rebuild);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    final focused = _focusNode.hasFocus;
    final radius = BorderRadius.circular(theme.radius * 0.6);
    final style = theme.labelStyle.copyWith(
      fontWeight: FontWeight.w400,
      fontSize: 14,
    );

    final field = AnimatedContainer(
      duration: theme.animationDuration,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: <BoxShadow>[
          if (focused)
            BoxShadow(color: theme.focusRing, blurRadius: 6, spreadRadius: 2),
          BoxShadow(
            color: const Color(0xFFFFFFFF).withValues(alpha: 0.6),
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: GlossyWell(
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.controlHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              crossAxisAlignment: widget.maxLines == 1
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: <Widget>[
                if (widget.leading != null) ...<Widget>[
                  GlossyGlyph(
                    widget.leading!,
                    size: 16,
                    color: theme.textMuted,
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Stack(
                    children: <Widget>[
                      if (_controller.text.isEmpty &&
                          widget.placeholder != null)
                        ExcludeSemantics(
                          child: Text(
                            widget.placeholder!,
                            style: style.copyWith(color: theme.textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      EditableText(
                        controller: _controller,
                        focusNode: _focusNode,
                        readOnly: !widget.enabled,
                        obscureText: widget.obscureText,
                        maxLines: widget.obscureText ? 1 : widget.maxLines,
                        autofocus: widget.autofocus,
                        keyboardType: widget.keyboardType,
                        textInputAction: widget.textInputAction,
                        onChanged: widget.onChanged,
                        onSubmitted: widget.onSubmitted,
                        style: style,
                        cursorColor: theme.accent,
                        backgroundCursorColor: theme.textMuted,
                        selectionColor: theme.accent.withValues(alpha: 0.3),
                        cursorWidth: 1.5,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Semantics(
      label: widget.label ?? widget.placeholder,
      hint: widget.label != null ? widget.placeholder : null,
      enabled: widget.enabled,
      child: Opacity(
        opacity: widget.enabled ? 1 : theme.disabledOpacity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (widget.label != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 2),
                child: ExcludeSemantics(
                  child: Text(
                    widget.label!,
                    style: theme.labelStyle.copyWith(
                      fontSize: 12,
                      color: theme.textMuted,
                    ),
                  ),
                ),
              ),
            GestureDetector(
              onTap: widget.enabled ? _focusNode.requestFocus : null,
              child: field,
            ),
          ],
        ),
      ),
    );
  }
}
