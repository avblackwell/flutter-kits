import 'package:flutter/widgets.dart';

import '../painting/gel_painter.dart';
import '../theme/glossy_theme.dart';
import 'pressable.dart';
import 'toggles.dart';

/// A list row with optional leading and trailing widgets. Selected rows show
/// a gel highlight bar; [striped] rows get a faint alternate tint.
class GlossyListTile extends StatelessWidget {
  /// Creates a list row.
  const GlossyListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.selected = false,
    this.striped = false,
    this.onTap,
  });

  /// Primary text.
  final String title;

  /// Secondary text under [title].
  final String? subtitle;

  /// Widget before the text, such as a glyph or avatar.
  final Widget? leading;

  /// Widget after the text, such as a badge or chevron.
  final Widget? trailing;

  /// Whether the row is highlighted.
  final bool selected;

  /// Whether to paint the alternate stripe tint.
  final bool striped;

  /// Called when the row is tapped; null makes it static.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    Widget content(Set<WidgetState> states) {
      final hovered = states.contains(WidgetState.hovered);
      final focused = states.contains(WidgetState.focused);
      final fg = selected ? theme.onAccent : theme.text;
      final row = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: <Widget>[
            if (leading != null) ...<Widget>[
              IconTheme.merge(
                data: IconThemeData(color: fg, size: 20),
                child: leading!,
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.labelStyle.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: theme.labelStyle.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: selected
                            ? theme.onAccent.withValues(alpha: 0.85)
                            : theme.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 10),
              IconTheme.merge(
                data: IconThemeData(color: fg, size: 16),
                child: trailing!,
              ),
            ],
          ],
        ),
      );
      if (selected) {
        return GelSurface(
          color: theme.accent,
          glossStrength: theme.glossStrength * 0.7,
          borderRadius: BorderRadius.circular(theme.radius * 0.4),
          child: row,
        );
      }
      final tint = hovered || focused
          ? theme.accent.withValues(alpha: 0.12)
          : striped
          ? theme.accent.withValues(alpha: 0.05)
          : const Color(0x00000000);
      return ColoredBox(color: tint, child: row);
    }

    return Semantics(
      button: onTap != null,
      selected: selected,
      container: true,
      label: subtitle == null ? title : '$title, $subtitle',
      child: onTap == null
          ? ExcludeSemantics(child: content(const <WidgetState>{}))
          : GlossyPressable(
              onPressed: onTap,
              selected: selected,
              builder: (context, states) => content(states),
            ),
    );
  }
}

/// Wraps a scrollable [child] with a glossy scrollbar: a recessed groove and
/// a draggable gel thumb.
///
/// [controller] must be the same controller given to [child]. The platform
/// default scrollbar is hidden for [child].
class GlossyScrollbar extends StatefulWidget {
  /// Creates a scrollbar.
  const GlossyScrollbar({
    super.key,
    required this.controller,
    required this.child,
    this.thickness = 14,
  });

  /// The scroll controller shared with [child].
  final ScrollController controller;

  /// A vertical scrollable.
  final Widget child;

  /// Width of the groove.
  final double thickness;

  @override
  State<GlossyScrollbar> createState() => _GlossyScrollbarState();
}

class _GlossyScrollbarState extends State<GlossyScrollbar> {
  // Bumped when the scrollable's content or viewport size changes, which the
  // controller itself does not report.
  final ValueNotifier<int> _metricsChanged = ValueNotifier<int>(0);

  @override
  void dispose() {
    _metricsChanged.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(
              context,
            ).copyWith(scrollbars: false),
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: (_) {
                _metricsChanged.value++;
                return false;
              },
              child: widget.child,
            ),
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: widget.thickness,
          child: _ScrollTrack(
            controller: widget.controller,
            metricsChanged: _metricsChanged,
            thickness: widget.thickness,
          ),
        ),
      ],
    );
  }
}

class _ScrollTrack extends StatefulWidget {
  const _ScrollTrack({
    required this.controller,
    required this.metricsChanged,
    required this.thickness,
  });

  final ScrollController controller;
  final Listenable metricsChanged;
  final double thickness;

  @override
  State<_ScrollTrack> createState() => _ScrollTrackState();
}

class _ScrollTrackState extends State<_ScrollTrack> {
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    final radius = BorderRadius.circular(widget.thickness / 2);
    return ExcludeSemantics(
      child: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[
          widget.controller,
          widget.metricsChanged,
        ]),
        builder: (context, _) => LayoutBuilder(
          builder: (context, constraints) {
            final trackHeight = constraints.maxHeight;
            final c = widget.controller;
            if (!c.hasClients || !c.position.hasContentDimensions) {
              return GlossyWell(borderRadius: radius);
            }
            final pos = c.position;
            final total = pos.maxScrollExtent - pos.minScrollExtent;
            final viewport = pos.viewportDimension;
            final fraction = total <= 0
                ? 1.0
                : (viewport / (viewport + total)).clamp(0.08, 1.0);
            final thumbHeight = trackHeight * fraction;
            final travel = trackHeight - thumbHeight;
            final t = total <= 0
                ? 0.0
                : ((pos.pixels - pos.minScrollExtent) / total).clamp(0.0, 1.0);

            void jumpToY(double y) {
              if (travel <= 0) return;
              final tt = ((y - thumbHeight / 2) / travel).clamp(0.0, 1.0);
              pos.jumpTo(pos.minScrollExtent + tt * total);
            }

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => jumpToY(d.localPosition.dy),
              onVerticalDragStart: (d) {
                setState(() => _dragging = true);
                jumpToY(d.localPosition.dy);
              },
              onVerticalDragUpdate: (d) => jumpToY(d.localPosition.dy),
              onVerticalDragEnd: (_) => setState(() => _dragging = false),
              child: Stack(
                children: <Widget>[
                  Positioned.fill(child: GlossyWell(borderRadius: radius)),
                  if (total > 0)
                    Positioned(
                      top: travel * t,
                      left: 1,
                      right: 1,
                      height: thumbHeight,
                      child: GelSurface(
                        color: theme.accent,
                        borderRadius: radius,
                        glossStrength: theme.glossStrength,
                        pressed: _dragging,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
