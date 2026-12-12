import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';
import 'metrics.dart';

/// Lays out [child] and asks the active skin to paint [part] behind it.
///
/// This is the one place a skin's drawing enters the widget tree. The skin's
/// painting is stretched over the box with `Positioned.fill` and cannot
/// affect layout: the box's size comes from [child] and the constraints
/// alone. Text and icons inside get the skin's foreground color for [part].
class KitSurface extends StatelessWidget {
  /// Paints [part] behind [child].
  const KitSurface({
    super.key,
    required this.part,
    this.states = const <WidgetState>{},
    this.animation = 0,
    this.textSize = KitTextSize.sm,
    this.weight = KitFontWeight.regular,
    this.iconSize,
    this.child,
  });

  /// The part the skin paints.
  final KitPart part;

  /// The interaction states passed to the skin.
  final Set<WidgetState> states;

  /// An ambient animation value passed to the skin, from 0 to 1.
  final double animation;

  /// The default text size for [child].
  final KitTextSize textSize;

  /// The default text weight for [child].
  final KitFontWeight weight;

  /// The default icon size for [child]. Defaults to the line height of
  /// [textSize] minus 4.
  final double? iconSize;

  /// The content. When null, the surface fills its constraints.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final KitThemeData theme = KitTheme.of(context);
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitSurfaceSpec spec = KitSurfaceSpec(
      part,
      states: states,
      animation: animation,
    );
    final Color foreground = theme.skin.foreground(theme, spec);
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: <Widget>[
        Positioned.fill(
          child: IgnorePointer(child: theme.skin.paint(context, theme, spec)),
        ),
        ?switch (child) {
          null => null,
          final Widget content => DefaultTextStyle(
            style: theme.typography.style(
              metrics,
              textSize,
              weight: weight,
              color: foreground,
            ),
            child: IconTheme.merge(
              data: IconThemeData(
                color: foreground,
                size: iconSize ?? metrics.lineHeight(textSize) - 4,
              ),
              child: content,
            ),
          ),
        },
        if (states.contains(WidgetState.focused))
          Positioned.fill(
            child: IgnorePointer(child: theme.skin.focus(context, theme, part)),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<KitPart>('part', part))
      ..add(IterableProperty<WidgetState>('states', states));
  }
}

/// Text on the shared type scale.
///
/// Uses the color of the surrounding [KitSurface] unless [muted] is set, in
/// which case it uses the theme's muted foreground.
class KitText extends StatelessWidget {
  /// Creates text.
  const KitText(
    this.data, {
    super.key,
    this.size = KitTextSize.sm,
    this.weight = KitFontWeight.regular,
    this.muted = false,
    this.color,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  /// The text.
  final String data;

  /// The step on the type scale.
  final KitTextSize size;

  /// The weight.
  final KitFontWeight weight;

  /// Whether to use the theme's muted foreground color.
  final bool muted;

  /// An explicit color, overriding [muted] and the inherited color.
  final Color? color;

  /// See [Text.maxLines].
  final int? maxLines;

  /// See [Text.overflow].
  final TextOverflow? overflow;

  /// See [Text.textAlign].
  final TextAlign? textAlign;

  /// The muted text color of the theme in [context].
  static Color mutedColor(BuildContext context) =>
      KitTheme.of(context).colors.mutedForeground;

  @override
  Widget build(BuildContext context) {
    final KitThemeData theme = KitTheme.of(context);
    final Color resolved =
        color ??
        (muted
            ? theme.colors.mutedForeground
            : DefaultTextStyle.of(context).style.color ??
                  theme.colors.foreground);
    return Text(
      data,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      style: theme.typography.style(
        KitMetricsScope.of(context),
        size,
        weight: weight,
        color: resolved,
      ),
    );
  }
}
