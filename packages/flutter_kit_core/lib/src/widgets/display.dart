import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/glyphs.dart';
import '../foundation/interaction.dart';
import '../foundation/metrics.dart';
import '../foundation/surface.dart';
import '../theme/kit_part.dart';
import '../theme/kit_theme.dart';
import '../theme/kit_tokens.dart';

/// The emphasis of a [KitBadge].
enum KitBadgeVariant {
  /// Filled with the primary color.
  primary(KitPart.badgePrimary),

  /// Filled with the secondary color.
  secondary(KitPart.badgeSecondary),

  /// Outlined.
  outline(KitPart.badgeOutline),

  /// For errors.
  destructive(KitPart.badgeDestructive);

  const KitBadgeVariant(this.part);

  /// The part the skin paints for this variant.
  final KitPart part;
}

/// A small status label.
class KitBadge extends StatelessWidget {
  /// Creates a badge.
  const KitBadge(
    this.label, {
    super.key,
    this.variant = KitBadgeVariant.primary,
  });

  /// The text.
  final String label;

  /// The emphasis.
  final KitBadgeVariant variant;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return KitSurface(
      part: variant.part,
      textSize: KitTextSize.xs,
      weight: KitFontWeight.medium,
      child: SizedBox(
        height: metrics.badgeHeight,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: metrics.badgePaddingX),
          child: Center(
            widthFactor: 1,
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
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
      ..add(EnumProperty<KitBadgeVariant>('variant', variant));
  }
}

/// A panel that groups related content, with an optional header and footer.
class KitCard extends StatelessWidget {
  /// Creates a card.
  const KitCard({
    super.key,
    this.title,
    this.description,
    this.child,
    this.footer,
  });

  /// An optional title.
  final String? title;

  /// An optional description under the title.
  final String? description;

  /// The body.
  final Widget? child;

  /// An optional footer, usually a row of buttons.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return KitSurface(
      part: KitPart.card,
      child: Padding(
        padding: EdgeInsets.all(metrics.panelPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.spaceLg,
          children: <Widget>[
            if (title != null || description != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: metrics.spaceXs,
                children: <Widget>[
                  if (title != null)
                    Semantics(
                      header: true,
                      child: KitText(
                        title!,
                        size: KitTextSize.lg,
                        weight: KitFontWeight.strong,
                      ),
                    ),
                  if (description != null) KitText(description!, muted: true),
                ],
              ),
            ?child,
            ?footer,
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('title', title, defaultValue: null));
  }
}

/// A callout that draws attention to a message.
class KitAlert extends StatelessWidget {
  /// Creates an alert.
  const KitAlert({
    super.key,
    required this.title,
    this.description,
    this.destructive = false,
    this.icon,
  });

  /// The headline.
  final String title;

  /// Optional detail under [title].
  final String? description;

  /// Whether this reports an error.
  final bool destructive;

  /// The leading icon. Defaults to an info or warning glyph.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return Semantics(
      container: true,
      liveRegion: destructive,
      child: KitSurface(
        part: destructive ? KitPart.alertDestructive : KitPart.alert,
        child: Padding(
          padding: EdgeInsets.all(metrics.spaceLg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: metrics.spaceMd,
            children: <Widget>[
              SizedBox(
                height: metrics.lineHeight(KitTextSize.sm),
                child: Center(
                  child:
                      icon ??
                      KitIcon(
                        destructive ? KitGlyph.warning : KitGlyph.info,
                        size: metrics.iconSize(KitControlSize.md),
                      ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: metrics.spaceXs,
                  children: <Widget>[
                    KitText(title, weight: KitFontWeight.medium),
                    if (description != null)
                      KitText(description!, muted: !destructive),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(FlagProperty('destructive', value: destructive, ifTrue: 'error'));
  }
}

/// A label for a form control, with an optional helper line underneath.
///
/// Put the control in [child]: the label stacks above it with the standard
/// gap, and screen readers announce the two together.
class KitLabel extends StatelessWidget {
  /// Creates a label.
  const KitLabel(this.text, {super.key, this.child, this.helper, this.error});

  /// The label text.
  final String text;

  /// The control being labeled.
  final Widget? child;

  /// Optional helper text under the control.
  final String? helper;

  /// Optional error text under the control, shown instead of [helper].
  final String? error;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitThemeData theme = KitTheme.of(context);
    final String? below = error ?? helper;
    final Widget label = KitText(text, weight: KitFontWeight.medium);
    if (child == null && below == null) {
      return label;
    }
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.spaceSm,
        children: <Widget>[
          label,
          ?child,
          if (below != null)
            KitText(
              below,
              size: KitTextSize.xs,
              muted: error == null,
              color: error == null ? null : theme.colors.destructive,
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('text', text));
  }
}

/// A thin line that separates content.
class KitSeparator extends StatelessWidget {
  /// Creates a separator.
  const KitSeparator({super.key, this.axis = Axis.horizontal});

  /// The direction the line runs in.
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final double thickness = KitMetricsScope.of(context).separatorThickness;
    return ExcludeSemantics(
      child: SizedBox(
        height: axis == Axis.horizontal ? thickness : null,
        width: axis == Axis.vertical ? thickness : null,
        child: const KitSurface(part: KitPart.separator),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis));
  }
}

/// A round (or kit-shaped) picture of a person, falling back to initials.
class KitAvatar extends StatelessWidget {
  /// Creates an avatar.
  const KitAvatar({
    super.key,
    required this.initials,
    this.image,
    this.semanticLabel,
    this.size = KitControlSize.md,
  });

  /// One or two letters shown when there is no [image].
  final String initials;

  /// An optional picture, clipped to the kit's avatar shape.
  final ImageProvider? image;

  /// Who this is, for screen readers.
  final String? semanticLabel;

  /// The size.
  final KitControlSize size;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitThemeData theme = KitTheme.of(context);
    final double side = metrics.avatarSize(size);
    return Semantics(
      label: semanticLabel ?? initials,
      image: image != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: side,
        child: KitSurface(
          part: KitPart.avatar,
          weight: KitFontWeight.medium,
          textSize: size == KitControlSize.lg ? KitTextSize.lg : KitTextSize.sm,
          child: image == null
              ? Center(child: Text(initials, maxLines: 1))
              : ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: theme.skin.shape(theme, KitPart.avatar),
                    textDirection: Directionality.maybeOf(context),
                  ),
                  child: Image(image: image!, fit: BoxFit.cover),
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('initials', initials));
  }
}

/// A placeholder block shown while content loads.
///
/// Give it a size (or put it in a sized parent). It pulses if the kit's
/// motion has a pulse and the platform does not ask to reduce motion.
class KitSkeleton extends StatefulWidget {
  /// Creates a skeleton block.
  const KitSkeleton({super.key, this.width, this.height});

  /// The width. Null fills the parent's width.
  final double? width;

  /// The height. Null uses one line of body text.
  final double? height;

  @override
  State<KitSkeleton> createState() => _KitSkeletonState();
}

class _KitSkeletonState extends State<KitSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Duration pulse = KitTheme.of(context).motion.resolve(context).pulse;
    if (pulse == Duration.zero) {
      _controller
        ..stop()
        ..value = 0;
    } else if (_controller.duration != pulse || !_controller.isAnimating) {
      _controller
        ..duration = pulse
        ..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: widget.width ?? double.infinity,
        height: widget.height ?? metrics.lineHeight(KitTextSize.sm),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, _) =>
              KitSurface(part: KitPart.skeleton, animation: _controller.value),
        ),
      ),
    );
  }
}

/// A keyboard key, as in a shortcut hint like "⌘K".
class KitKbd extends StatelessWidget {
  /// Shows [keys] as a key cap.
  const KitKbd(this.keys, {super.key});

  /// The key or keys, such as "⌘K" or "Esc".
  final String keys;

  @override
  Widget build(BuildContext context) {
    final KitMetrics metrics = KitMetricsScope.of(context);
    final KitThemeData theme = KitTheme.of(context);
    return Semantics(
      label: keys,
      excludeSemantics: true,
      child: KitSurface(
        part: KitPart.kbd,
        textSize: KitTextSize.xs,
        weight: KitFontWeight.medium,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: metrics.kbdHeight),
          child: SizedBox(
            height: metrics.kbdHeight,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: metrics.kbdPaddingX),
              child: Center(
                widthFactor: 1,
                child: Text(
                  keys,
                  maxLines: 1,
                  style: TextStyle(fontFamily: theme.typography.monoFontFamily),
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
    properties.add(StringProperty('keys', keys));
  }
}

/// An inline text link.
class KitLink extends StatelessWidget {
  /// Creates a link.
  const KitLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = KitTextSize.sm,
  });

  /// The link text.
  final String label;

  /// Called when the link is followed. Null shows it as plain text.
  final VoidCallback? onPressed;

  /// The step on the type scale.
  final KitTextSize size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: KitPressable(
        onPressed: onPressed,
        builder: (BuildContext context, Set<WidgetState> states) => KitSurface(
          part: KitPart.link,
          states: states,
          textSize: size,
          child: Text(
            label,
            style: TextStyle(
              decoration: states.contains(WidgetState.hovered)
                  ? TextDecoration.underline
                  : TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', label));
  }
}
