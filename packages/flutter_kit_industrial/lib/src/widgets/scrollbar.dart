import 'package:flutter/widgets.dart';

import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// A chunky, always-visible scrollbar with a recessed track and a ribbed
/// thumb, sized for gloved or touch-panel use.
///
/// Wraps [RawScrollbar]; pass the same [controller] as the scroll view.
class IndustrialScrollbar extends StatelessWidget {
  /// Creates a scrollbar.
  const IndustrialScrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thickness = 12,
    this.thumbVisibility = true,
  });

  /// The scroll view.
  final Widget child;

  /// The scroll view's controller.
  final ScrollController? controller;

  /// Track and thumb thickness.
  final double thickness;

  /// Whether the thumb stays visible when idle.
  final bool thumbVisibility;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return RawScrollbar(
      controller: controller,
      thumbVisibility: thumbVisibility,
      trackVisibility: thumbVisibility,
      thickness: thickness,
      radius: Radius.circular(t.radius),
      trackRadius: Radius.circular(t.radius),
      thumbColor: Color.lerp(t.panelRaised, t.edgeLight, 0.35),
      trackColor: t.panelSunken,
      trackBorderColor: t.edgeDark,
      minThumbLength: 36,
      interactive: true,
      child: child,
    );
  }
}
