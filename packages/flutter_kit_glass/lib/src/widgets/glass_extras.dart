import 'dart:async';

import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';

import '../foundation/glass_icon.dart';
import '../foundation/glass_interaction.dart';
import '../foundation/glass_surface.dart';
import '../theme/glass_theme.dart';
import '../theme/glass_theme_data.dart';

/// A compact glass pill for filters, tags and choices.
///
/// Set [onSelected] to make the chip toggleable, and [onDeleted] to show a
/// remove control.
class GlassChip extends StatelessWidget {
  /// Creates a chip.
  const GlassChip({
    super.key,
    required this.label,
    this.leading,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
  });

  /// The chip's text.
  final String label;

  /// An optional widget before the label, usually a [GlassIcon].
  final Widget? leading;

  /// Whether the chip is selected.
  final bool selected;

  /// Called with the new selection when the chip is tapped.
  final ValueChanged<bool>? onSelected;

  /// Called when the remove control is tapped. Hidden when null.
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final BorderRadius radius = BorderRadius.circular(999);
    final Color fg = selected ? theme.onAccentColor : theme.foregroundColor;

    final Widget chip = GlassInteractionBuilder(
      onTap: onSelected == null ? null : () => onSelected!(!selected),
      selected: selected,
      builder: (BuildContext context, Set<WidgetState> states) {
        final Set<WidgetState> visual = onSelected == null
            ? states.difference(<WidgetState>{WidgetState.disabled})
            : states;
        return GlassFocusRing(
          visible: states.contains(WidgetState.focused),
          borderRadius: radius,
          child: AnimatedOpacity(
            opacity: glassOpacityFor(visual),
            duration: GlassTheme.motionOf(context),
            child: GlassSurface(
              borderRadius: radius,
              tint: glassStateTint(
                theme,
                selected
                    ? theme.accentColor.withValues(alpha: 0.8)
                    : theme.surfaceColor,
                states,
              ),
              padding: EdgeInsetsDirectional.only(
                start: 12,
                end: onDeleted != null ? 4 : 12,
                top: 6,
                bottom: 6,
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: fg, size: 15),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (leading != null) ...<Widget>[
                      leading!,
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: theme.textTheme.label.copyWith(
                        color: fg,
                        fontSize: 13,
                      ),
                    ),
                    if (onDeleted != null) ...<Widget>[
                      const SizedBox(width: 2),
                      Semantics(
                        button: true,
                        label: 'Remove $label',
                        excludeSemantics: true,
                        onTap: onDeleted,
                        child: GestureDetector(
                          onTap: onDeleted,
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: GlassIcon(GlassIcons.close, size: 14),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    final Widget annotated = Semantics(
      button: onSelected != null,
      selected: onSelected != null ? selected : null,
      child: chip,
    );
    // Merge the chip into one node, unless it has a separate remove action
    // that must stay its own button.
    return onDeleted == null ? MergeSemantics(child: annotated) : annotated;
  }
}

/// Shows [message] on a small glass bubble when [child] is hovered,
/// long-pressed or focused.
///
/// Built on the framework's [RawTooltip], which also exposes [message] to
/// screen readers.
class GlassTooltip extends StatelessWidget {
  /// Creates a tooltip.
  const GlassTooltip({super.key, required this.message, required this.child});

  /// The tooltip text.
  final String message;

  /// The widget the tooltip describes.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final CapturedThemes themes = InheritedTheme.capture(
      from: context,
      to: Overlay.of(context).context,
    );
    return RawTooltip(
      semanticsTooltip: message,
      hoverDelay: const Duration(milliseconds: 400),
      tooltipBuilder: (BuildContext context, Animation<double> animation) {
        return themes.wrap(
          FadeTransition(
            opacity: animation,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: GlassSurface(
                elevation: GlassElevation.floating,
                borderRadius: BorderRadius.circular(theme.radiusSmall),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Text(
                  message,
                  style: theme.textTheme.caption.copyWith(
                    color: theme.foregroundColor,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// One destination in a [GlassNavigationBar].
@immutable
class GlassNavigationItem {
  /// Creates a navigation item.
  const GlassNavigationItem({required this.icon, required this.label});

  /// The destination's icon, usually a [GlassIcon].
  final Widget icon;

  /// The destination's name.
  final String label;
}

/// A floating glass dock for switching between top-level destinations.
///
/// The selected destination shows its label; the others show only their
/// icon, with the label available to screen readers and as a tooltip.
class GlassNavigationBar extends StatelessWidget {
  /// Creates a navigation bar.
  const GlassNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
  }) : assert(items.length > 1);

  /// The destinations.
  final List<GlassNavigationItem> items;

  /// The index of the current destination.
  final int selectedIndex;

  /// Called with the index of a tapped destination.
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final Duration motion = GlassTheme.motionOf(context);
    return Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      child: GlassSurface(
        elevation: GlassElevation.floating,
        borderRadius: BorderRadius.circular(999),
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < items.length; i++)
              Semantics(
                role: SemanticsRole.tab,
                selected: i == selectedIndex,
                button: true,
                label: items[i].label,
                excludeSemantics: true,
                onTap: () => onChanged(i),
                child: GlassInteractionBuilder(
                  onTap: () => onChanged(i),
                  selected: i == selectedIndex,
                  builder: (BuildContext context, Set<WidgetState> states) {
                    final bool selected = i == selectedIndex;
                    final Color fg = selected
                        ? theme.onAccentColor
                        : theme.secondaryForegroundColor;
                    return GlassFocusRing(
                      visible: states.contains(WidgetState.focused),
                      borderRadius: BorderRadius.circular(999),
                      child: AnimatedContainer(
                        duration: motion,
                        curve: Curves.easeOutCubic,
                        padding: EdgeInsets.symmetric(
                          horizontal: selected ? 16 : 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: selected
                              ? theme.accentColor.withValues(alpha: 0.85)
                              : glassStateTint(
                                  theme,
                                  const Color(0x00FFFFFF),
                                  states,
                                ),
                        ),
                        child: IconTheme.merge(
                          data: IconThemeData(color: fg, size: 20),
                          child: AnimatedSize(
                            duration: motion,
                            curve: Curves.easeOutCubic,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                items[i].icon,
                                if (selected) ...<Widget>[
                                  const SizedBox(width: 8),
                                  Text(
                                    items[i].label,
                                    style: theme.textTheme.label.copyWith(
                                      color: fg,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shows a short glass notification at the top of the screen that hides
/// itself after [duration].
///
/// Screen readers announce the message when it appears.
void showGlassToast(
  BuildContext context, {
  required String message,
  Widget? icon,
  Duration duration = const Duration(seconds: 3),
}) {
  final OverlayState overlay = Overlay.of(context, rootOverlay: true);
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: overlay.context,
  );
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (BuildContext context) => themes.wrap(
      _GlassToast(
        message: message,
        icon: icon,
        duration: duration,
        onDismissed: () {
          entry
            ..remove()
            ..dispose();
        },
      ),
    ),
  );
  overlay.insert(entry);
}

class _GlassToast extends StatefulWidget {
  const _GlassToast({
    required this.message,
    required this.icon,
    required this.duration,
    required this.onDismissed,
  });

  final String message;
  final Widget? icon;
  final Duration duration;
  final VoidCallback onDismissed;

  @override
  State<_GlassToast> createState() => _GlassToastState();
}

class _GlassToastState extends State<_GlassToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(widget.duration, _hide);
  }

  Future<void> _hide() async {
    _timer?.cancel();
    await _controller.reverse();
    if (mounted) {
      widget.onDismissed();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    final CurvedAnimation curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -0.4),
                end: Offset.zero,
              ).animate(curve),
              child: Semantics(
                liveRegion: true,
                container: true,
                child: GestureDetector(
                  onTap: _hide,
                  child: GlassSurface(
                    elevation: GlassElevation.floating,
                    borderRadius: BorderRadius.circular(999),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (widget.icon != null) ...<Widget>[
                          IconTheme.merge(
                            data: IconThemeData(
                              color: theme.accentColor,
                              size: 18,
                            ),
                            child: widget.icon!,
                          ),
                          const SizedBox(width: 10),
                        ],
                        Flexible(
                          child: Text(
                            widget.message,
                            style: theme.textTheme.label.copyWith(
                              color: theme.foregroundColor,
                            ),
                          ),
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
    );
  }
}
