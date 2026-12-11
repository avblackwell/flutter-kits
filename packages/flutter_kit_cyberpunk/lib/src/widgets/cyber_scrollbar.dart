import 'package:flutter/widgets.dart';

import '../painting/chamfer_border.dart';
import '../theme/cyber_theme.dart';

/// A thin neon scrollbar with a chamfered thumb and a faint track.
///
/// Wraps [RawScrollbar], so it supports dragging the thumb and tapping the
/// track. Pass the same [controller] to the scrollable [child].
class CyberScrollbar extends StatelessWidget {
  /// Creates a scrollbar around [child].
  const CyberScrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thumbVisibility = true,
    this.thickness = 6,
    this.tone = CyberTone.primary,
  });

  /// The scrollable widget.
  final Widget child;

  /// Scroll controller shared with [child].
  final ScrollController? controller;

  /// Whether the thumb stays visible when not scrolling.
  final bool thumbVisibility;

  /// Thumb width.
  final double thickness;

  /// Thumb color role.
  final CyberTone tone;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    return RawScrollbar(
      controller: controller,
      thumbVisibility: thumbVisibility,
      trackVisibility: thumbVisibility,
      thickness: thickness,
      thumbColor: tone.resolve(theme),
      trackColor: theme.gridLine,
      trackBorderColor: const Color(0x00000000),
      crossAxisMargin: 1,
      mainAxisMargin: 2,
      minThumbLength: 28,
      shape: ChamferBorder(cut: thickness * 0.8, corners: ChamferCorners.all),
      child: child,
    );
  }
}
