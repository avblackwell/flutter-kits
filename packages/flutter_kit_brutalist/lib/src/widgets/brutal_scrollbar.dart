import 'package:flutter/widgets.dart';

import '../theme/brutalist_theme.dart';

/// A thick, square scrollbar: a solid ink thumb in an outlined track.
///
/// Wraps [RawScrollbar], so it supports dragging the thumb and tapping the
/// track. Give it the same [controller] as the scroll view it wraps.
class BrutalScrollbar extends StatelessWidget {
  /// Creates a scrollbar around [child].
  const BrutalScrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thumbVisibility = true,
    this.trackVisibility = true,
    this.thickness = 14,
  });

  /// The scrollable to decorate.
  final Widget child;

  /// The scroll controller shared with [child].
  final ScrollController? controller;

  /// Whether the thumb shows even when not scrolling.
  final bool thumbVisibility;

  /// Whether the track shows.
  final bool trackVisibility;

  /// The width of the bar.
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final Radius radius = Radius.circular(
      theme.radius == 0 ? 0 : thickness / 2,
    );
    return RawScrollbar(
      controller: controller,
      thumbVisibility: thumbVisibility,
      trackVisibility: trackVisibility,
      thickness: thickness,
      radius: radius,
      trackRadius: radius,
      thumbColor: theme.colors.ink,
      trackColor: theme.colors.muted,
      trackBorderColor: theme.colors.ink,
      crossAxisMargin: 2,
      minThumbLength: 36,
      interactive: true,
      child: child,
    );
  }
}
