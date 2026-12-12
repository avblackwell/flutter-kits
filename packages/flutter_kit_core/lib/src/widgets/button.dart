/// @docImport '../foundation/glyphs.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/commands.dart';
import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_tokens.dart';

/// The emphasis of a [KitButton].
enum KitButtonVariant {
  /// The main call to action.
  primary(KitPart.buttonPrimary),

  /// A lower-emphasis filled button.
  secondary(KitPart.buttonSecondary),

  /// An outlined button.
  outline(KitPart.buttonOutline),

  /// A button with no chrome until hovered.
  ghost(KitPart.buttonGhost),

  /// A button for a dangerous action.
  destructive(KitPart.buttonDestructive),

  /// A button that looks like a text link.
  link(KitPart.link);

  const KitButtonVariant(this.part);

  /// The part the skin paints for this variant.
  final KitPart part;
}

/// A push button.
///
/// Its height and padding come from [KitMetrics] for [size]; its width hugs
/// [label] (plus [leading] and [trailing]) unless constrained by its parent.
/// A null [onPressed] disables it.
class KitButton extends StatelessWidget {
  /// Creates a button.
  const KitButton({
    super.key,
    this.onPressed,
    this.intent,
    required this.label,
    this.variant = KitButtonVariant.primary,
    this.size = KitControlSize.md,
    this.leading,
    this.trailing,
    this.focusNode,
    this.autofocus = false,
  });

  /// Called when the button is activated. Null disables it, unless
  /// [intent] is given.
  final VoidCallback? onPressed;

  /// An intent to invoke instead of [onPressed]. The button is enabled
  /// while an enabled [Action] for it is in scope, so it stays in step with
  /// the same command's menu item and keyboard shortcut.
  final Intent? intent;

  /// The button's text.
  final String label;

  /// The emphasis.
  final KitButtonVariant variant;

  /// The size.
  final KitControlSize size;

  /// An optional widget before the label, usually a [KitIcon].
  final Widget? leading;

  /// An optional widget after the label.
  final Widget? trailing;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return kitBindPress(
      onPressed: onPressed,
      intent: intent,
      builder: (BuildContext context, VoidCallback? onPressed) => Semantics(
        button: true,
        enabled: onPressed != null,
        child: KitPressable(
          onPressed: onPressed,
          focusNode: focusNode,
          autofocus: autofocus,
          builder: (BuildContext context, Set<WidgetState> states) =>
              KitSurface(
                part: variant.part,
                states: states,
                weight: KitFontWeight.medium,
                iconSize: metrics.iconSize(size),
                child: SizedBox(
                  height: metrics.controlHeight(size),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: metrics.controlPaddingX(size),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: metrics.spaceSm,
                      children: <Widget>[
                        ?leading,
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ?trailing,
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(EnumProperty<KitButtonVariant>('variant', variant))
      ..add(EnumProperty<KitControlSize>('size', size))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

/// A square button holding only an icon.
///
/// Its side equals the control height for [size]. [semanticLabel] is
/// required because there is no visible text.
class KitIconButton extends StatelessWidget {
  /// Creates an icon button.
  const KitIconButton({
    super.key,
    this.onPressed,
    this.intent,
    required this.icon,
    required this.semanticLabel,
    this.variant = KitButtonVariant.ghost,
    this.size = KitControlSize.md,
    this.focusNode,
  });

  /// Called when the button is activated. Null disables it, unless
  /// [intent] is given.
  final VoidCallback? onPressed;

  /// An intent to invoke instead of [onPressed]. The button is enabled
  /// while an enabled [Action] for it is in scope, so it stays in step with
  /// the same command's menu item and keyboard shortcut.
  final Intent? intent;

  /// The icon, usually a [KitIcon].
  final Widget icon;

  /// What the button does, for screen readers.
  final String semanticLabel;

  /// The emphasis.
  final KitButtonVariant variant;

  /// The size.
  final KitControlSize size;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return kitBindPress(
      onPressed: onPressed,
      intent: intent,
      builder: (BuildContext context, VoidCallback? onPressed) => Semantics(
        button: true,
        enabled: onPressed != null,
        label: semanticLabel,
        excludeSemantics: true,
        child: KitPressable(
          onPressed: onPressed,
          focusNode: focusNode,
          builder: (BuildContext context, Set<WidgetState> states) =>
              KitSurface(
                part: variant.part,
                states: states,
                iconSize: metrics.iconSize(size),
                child: SizedBox.square(
                  dimension: metrics.controlHeight(size),
                  child: Center(child: icon),
                ),
              ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(EnumProperty<KitButtonVariant>('variant', variant));
  }
}

/// A two-state button that stays pressed while [value] is true.
class KitToggle extends StatelessWidget {
  /// Creates a toggle button.
  const KitToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.child,
    this.semanticLabel,
    this.size = KitControlSize.md,
  });

  /// Whether the toggle is on.
  final bool value;

  /// Called with the new value. Null disables the toggle.
  final ValueChanged<bool>? onChanged;

  /// The content, usually a [KitIcon] or a short label.
  final Widget child;

  /// A label for screen readers, required when [child] is only an icon.
  final String? semanticLabel;

  /// The size.
  final KitControlSize size;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final double height = metrics.controlHeight(size);
    return Semantics(
      button: true,
      toggled: value,
      enabled: onChanged != null,
      label: semanticLabel,
      child: KitPressable(
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        selected: value,
        builder: (BuildContext context, Set<WidgetState> states) => KitSurface(
          part: KitPart.toggle,
          states: states,
          weight: KitFontWeight.medium,
          iconSize: metrics.iconSize(size),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: height),
            child: SizedBox(
              height: height,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: metrics.spaceSm),
                child: Center(widthFactor: 1, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('value', value: value, ifTrue: 'on'));
  }
}
