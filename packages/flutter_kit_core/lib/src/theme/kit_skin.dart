/// @docImport '../foundation/metrics.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'kit_part.dart';
import 'kit_theme.dart';

/// How a kit paints the shared widgets.
///
/// A skin never lays anything out. Every widget sizes and positions itself
/// with [KitMetrics] first; whatever [paint] returns is then stretched over
/// the finished box with `Positioned.fill`, behind the content. A skin can
/// therefore draw borders, fills, blur, bevels, shadows and glows (which may
/// spill outside the box), but it cannot make anything bigger, smaller or
/// move. That rule is what makes swapping kits a pure theme change.
///
/// Implement [paint] as one exhaustive `switch` over [KitPart] with no
/// `default`, so adding a part to the library is a compile error in every
/// kit until it is handled.
@immutable
abstract class KitSkin with Diagnosticable {
  /// Lets subclasses be const.
  const KitSkin();

  /// Paints [spec] to fill the box it is given.
  ///
  /// The result is placed behind the widget's content and ignores pointer
  /// events. It may paint outside its box (shadows, glows), but its own size
  /// is always exactly the box.
  Widget paint(BuildContext context, KitThemeData theme, KitSurfaceSpec spec);

  /// The color for text, icons and glyphs drawn on [spec].
  Color foreground(KitThemeData theme, KitSurfaceSpec spec);

  /// Paints the keyboard focus indicator for [part], over the whole box.
  ///
  /// Shown only while the widget has keyboard focus. Like [paint], it may
  /// draw outside the box but never changes its size.
  Widget focus(BuildContext context, KitThemeData theme, KitPart part);

  /// The outline of [part], used to clip content that must follow the
  /// part's shape, such as an avatar image.
  ShapeBorder shape(KitThemeData theme, KitPart part);

  /// The color of the scrim behind dialogs.
  Color barrier(KitThemeData theme);

  /// Stroke width of line glyphs (check marks, chevrons, crosses).
  double get glyphStrokeWidth => 2;

  /// End cap of line glyphs. A pixel-style kit might pick [StrokeCap.square].
  StrokeCap get glyphStrokeCap => StrokeCap.round;
}
