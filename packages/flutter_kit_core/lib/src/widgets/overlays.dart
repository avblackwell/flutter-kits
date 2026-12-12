import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glyphs.dart';
import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';
import 'button.dart';

/// Shows [message] in a small bubble when [child] is hovered or
/// long-pressed.
class KitTooltip extends StatelessWidget {
  /// Creates a tooltip.
  const KitTooltip({super.key, required this.message, required this.child});

  /// The tooltip text.
  final String message;

  /// The widget the tooltip describes.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final KitThemeData theme = KitTheme.of(context);
    final KitMotion motion = theme.motion.resolve(context);
    final KitMetrics metrics = KitMetricsScope.of(context);
    return RawTooltip(
      semanticsTooltip: message,
      hoverDelay: const Duration(milliseconds: 400),
      animationStyle: AnimationStyle(
        duration: motion.fast,
        reverseDuration: motion.fast,
        curve: motion.curve,
      ),
      tooltipBuilder: (BuildContext context, Animation<double> animation) =>
          FadeTransition(
            opacity: animation,
            child: KitTheme(
              data: theme,
              child: KitMetricsScope(
                metrics: metrics,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: KitSurface(
                    part: KitPart.tooltip,
                    textSize: KitTextSize.xs,
                    child: Padding(
                      padding: metrics.tooltipPadding,
                      child: Text(message),
                    ),
                  ),
                ),
              ),
            ),
          ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
  }
}

/// Shows a modal [KitDialog] built by [builder].
///
/// The scrim color and the enter/exit timing come from the active kit.
Future<T?> showKitDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final KitThemeData theme = KitTheme.of(context);
  final KitMetrics metrics = KitMetricsScope.of(context);
  final KitMotion motion = theme.motion.resolve(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Dismiss',
    barrierColor: theme.skin.barrier(theme),
    transitionDuration: motion.slow,
    pageBuilder: (BuildContext dialogContext, _, _) => KitTheme(
      data: theme,
      child: KitMetricsScope(
        metrics: metrics,
        child: Builder(builder: builder),
      ),
    ),
    transitionBuilder:
        (BuildContext context, Animation<double> animation, _, Widget child) {
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: motion.curve,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
              child: child,
            ),
          );
        },
  );
}

/// The content of a modal dialog: a title strip, a body and actions.
///
/// Show it with [showKitDialog]. It is [KitMetrics.dialogWidth] wide (or
/// narrower on small screens) and as tall as its content.
class KitDialog extends StatelessWidget {
  /// Creates a dialog.
  const KitDialog({
    super.key,
    required this.title,
    this.description,
    this.child,
    this.actions = const <Widget>[],
    this.showClose = true,
    this.role = SemanticsRole.dialog,
  });

  /// The semantics role: a dialog, or an alert dialog that needs an answer.
  final SemanticsRole role;

  /// The title, shown in the dialog's title strip.
  final String title;

  /// Optional text under the title.
  final String? description;

  /// Optional extra content.
  final Widget? child;

  /// Buttons along the bottom, usually [KitButton]s.
  final List<Widget> actions;

  /// Whether to show a close button in the title strip.
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final double pad = metrics.panelPadding;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(metrics.spaceLg),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: metrics.dialogWidth),
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            role: role,
            label: title,
            child: KitSurface(
              part: KitPart.dialog,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  KitSurface(
                    part: KitPart.dialogHeader,
                    textSize: KitTextSize.md,
                    weight: KitFontWeight.strong,
                    child: SizedBox(
                      height: metrics.dialogHeaderHeight,
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: pad,
                          end: metrics.spaceSm,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            if (showClose)
                              KitIconButton(
                                onPressed: () => Navigator.maybePop(context),
                                icon: const KitIcon(KitGlyph.close),
                                semanticLabel: 'Close',
                                variant: KitButtonVariant.secondary,
                                size: KitControlSize.sm,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      pad,
                      metrics.spaceSm,
                      pad,
                      pad,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: metrics.spaceLg,
                      children: <Widget>[
                        if (description != null)
                          KitText(description!, muted: true),
                        ?child,
                        if (actions.isNotEmpty)
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: metrics.spaceSm,
                            runSpacing: metrics.spaceSm,
                            children: actions,
                          ),
                      ],
                    ),
                  ),
                ],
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
    properties.add(StringProperty('title', title));
  }
}

/// One choice in a [KitSelect].
@immutable
class KitOption<T> {
  /// Creates an option for [value].
  const KitOption({required this.value, required this.label});

  /// The value this option stands for.
  final T value;

  /// The option's text.
  final String label;
}

/// A button that opens a list of options and shows the chosen one.
///
/// The trigger is one medium control tall and fills its width; the list
/// opens below it at the same width.
class KitSelect<T> extends StatefulWidget {
  /// Creates a select.
  const KitSelect({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.placeholder = 'Select…',
    this.semanticLabel,
  });

  /// The chosen value, or null for none.
  final T? value;

  /// The choices.
  final List<KitOption<T>> options;

  /// Called with the chosen value. Null disables the select.
  final ValueChanged<T>? onChanged;

  /// Text shown when nothing is chosen.
  final String placeholder;

  /// What the select picks, for screen readers.
  final String? semanticLabel;

  @override
  State<KitSelect<T>> createState() => _KitSelectState<T>();
}

class _KitSelectState<T> extends State<KitSelect<T>> {
  final MenuController _controller = MenuController();
  final FocusNode _triggerFocus = FocusNode(debugLabel: 'KitSelect');

  @override
  void dispose() {
    _triggerFocus.dispose();
    super.dispose();
  }

  void _choose(T value) {
    _controller.close();
    _triggerFocus.requestFocus();
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitThemeData theme = KitTheme.of(context);
    KitOption<T>? chosen;
    for (final KitOption<T> option in widget.options) {
      if (option.value == widget.value) {
        chosen = option;
      }
    }
    return RawMenuAnchor(
      controller: _controller,
      childFocusNode: _triggerFocus,
      overlayBuilder: (BuildContext context, RawMenuOverlayInfo info) {
        final Rect anchor = info.anchorRect;
        return Stack(
          children: <Widget>[
            Positioned(
              left: anchor.left,
              top: anchor.bottom + metrics.spaceXs,
              width: anchor.width,
              child: TapRegion(
                groupId: info.tapRegionGroupId,
                child: KitTheme(
                  data: theme,
                  child: KitMetricsScope(
                    metrics: metrics,
                    child: Semantics(
                      explicitChildNodes: true,
                      child: FocusScope(
                        child: KitSurface(
                          part: KitPart.popover,
                          child: Padding(
                            padding: EdgeInsets.all(metrics.menuPadding),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                for (final KitOption<T> option
                                    in widget.options)
                                  _SelectItem(
                                    label: option.label,
                                    selected: option.value == widget.value,
                                    autofocus:
                                        option.value == widget.value ||
                                        (chosen == null &&
                                            option == widget.options.first),
                                    onPressed: () => _choose(option.value),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      builder: (BuildContext context, MenuController controller, _) {
        return Semantics(
          button: true,
          label: widget.semanticLabel,
          value: chosen?.label,
          expanded: controller.isOpen,
          enabled: widget.onChanged != null,
          child: KitPressable(
            focusNode: _triggerFocus,
            onPressed: widget.onChanged == null
                ? null
                : () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
            builder: (BuildContext context, Set<WidgetState> states) =>
                KitSurface(
                  part: KitPart.input,
                  states: states,
                  child: SizedBox(
                    height: metrics.controlHeight(KitControlSize.md),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: metrics.spaceMd,
                      ),
                      child: Row(
                        spacing: metrics.spaceSm,
                        children: <Widget>[
                          Expanded(
                            child: KitText(
                              chosen?.label ?? widget.placeholder,
                              muted: chosen == null,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          KitIcon(
                            KitGlyph.chevronDown,
                            size: metrics.iconSize(KitControlSize.md),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
        );
      },
    );
  }
}

class _SelectItem extends StatelessWidget {
  const _SelectItem({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.autofocus = false,
  });

  final String label;
  final bool selected;
  final bool autofocus;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: KitPressable(
        onPressed: onPressed,
        selected: selected,
        autofocus: autofocus,
        builder: (BuildContext context, Set<WidgetState> states) => KitSurface(
          part: KitPart.menuItem,
          // A focused menu item is shown as highlighted, not ringed.
          states: <WidgetState>{
            ...states.difference(<WidgetState>{WidgetState.focused}),
            if (states.contains(WidgetState.focused)) WidgetState.hovered,
          },
          child: SizedBox(
            height: metrics.menuItemHeight,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: metrics.spaceSm),
              child: Row(
                spacing: metrics.spaceSm,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox.square(
                    dimension: metrics.iconSize(KitControlSize.sm),
                    child: selected
                        ? const KitIcon(KitGlyph.check)
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
