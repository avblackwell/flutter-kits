import 'package:flutter/widgets.dart';

import '../painting/brushed_metal_painter.dart';
import '../painting/gel_painter.dart';
import '../painting/glyphs.dart';
import '../theme/glossy_theme.dart';
import 'button.dart';

/// A brushed metal panel with a bevelled edge and soft drop shadow.
class GlossyMetalPanel extends StatelessWidget {
  /// Creates a metal panel.
  const GlossyMetalPanel({
    super.key,
    this.child,
    this.padding = const EdgeInsets.all(12),
    this.borderRadius,
    this.elevated = true,
  });

  /// Content of the panel.
  final Widget? child;

  /// Space around [child].
  final EdgeInsetsGeometry padding;

  /// Corner radii; defaults to the theme radius.
  final BorderRadius? borderRadius;

  /// Whether to cast a drop shadow.
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    final radius = borderRadius ?? BorderRadius.circular(theme.radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: theme.border),
        boxShadow: elevated
            ? <BoxShadow>[
                BoxShadow(
                  color: theme.shadow,
                  blurRadius: theme.shadowBlur * 1.5,
                  offset: Offset(0, theme.shadowBlur / 2),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: BrushedMetalPainter(
          light: theme.metalLight,
          dark: theme.metalDark,
          borderRadius: radius,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border(
              top: BorderSide(
                color: const Color(0xFFFFFFFF).withValues(alpha: 0.6),
              ),
            ),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// A floating window: a brushed metal title bar with a centered, embossed
/// title and gel control orbs, above a light content area.
class GlossyWindow extends StatelessWidget {
  /// Creates a window frame.
  const GlossyWindow({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.onMinimize,
    this.toolbar,
    this.padding = const EdgeInsets.all(16),
    this.expandBody = false,
  });

  /// Title shown in the title bar.
  final String title;

  /// Window content.
  final Widget child;

  /// Shows a close orb when non-null.
  final VoidCallback? onClose;

  /// Shows a minimize orb when non-null.
  final VoidCallback? onMinimize;

  /// Optional row under the title bar, on the same metal.
  final Widget? toolbar;

  /// Space around [child].
  final EdgeInsetsGeometry padding;

  /// Whether the body fills the height given to the window, for a window
  /// that is the whole screen. Leave false for windows sized by content.
  final bool expandBody;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    final radius = Radius.circular(theme.radius);
    final body = Padding(padding: padding, child: child);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(radius),
          border: Border.all(color: theme.border),
          color: theme.surface,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: theme.shadow,
              blurRadius: theme.shadowBlur * 3,
              offset: Offset(0, theme.shadowBlur),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.all(radius),
          child: Column(
            mainAxisSize: expandBody ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              GlossyMetalPanel(
                elevated: false,
                borderRadius: BorderRadius.zero,
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SizedBox(
                      height: 24,
                      child: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.labelStyle.copyWith(
                                fontWeight: FontWeight.w700,
                                shadows: <Shadow>[
                                  // Embossed look: a light edge below in
                                  // light themes, a dark one in dark themes.
                                  Shadow(
                                    color: theme.brightness == Brightness.light
                                        ? const Color(0xB3FFFFFF)
                                        : const Color(0xB3000000),
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                if (onMinimize != null)
                                  GlossyOrbButton(
                                    onPressed: onMinimize,
                                    semanticLabel: 'Minimize',
                                    size: 18,
                                    color: theme.neutral,
                                    child: GlossyGlyph(
                                      GlossyGlyphs.minus,
                                      color: theme.text,
                                    ),
                                  ),
                                if (onClose != null) ...<Widget>[
                                  const SizedBox(width: 6),
                                  GlossyOrbButton(
                                    onPressed: onClose,
                                    semanticLabel: 'Close',
                                    size: 18,
                                    child: const GlossyGlyph(
                                      GlossyGlyphs.close,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (toolbar != null) ...<Widget>[
                      const SizedBox(height: 6),
                      toolbar!,
                    ],
                  ],
                ),
              ),
              Container(height: 1, color: theme.border),
              if (expandBody) Expanded(child: body) else body,
            ],
          ),
        ),
      ),
    );
  }
}

/// The content of a modal dialog: a [GlossyWindow] with a message and a row
/// of action buttons. Show it with [showGlossyDialog].
class GlossyDialog extends StatelessWidget {
  /// Creates a dialog body.
  const GlossyDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const <Widget>[],
    this.glyph,
    this.maxWidth = 420,
  });

  /// Window title.
  final String title;

  /// Message or form.
  final Widget content;

  /// Buttons, laid out at the end of the dialog.
  final List<Widget> actions;

  /// Optional large glyph shown in a gel orb beside [content].
  final GlossyGlyphs? glyph;

  /// Maximum dialog width.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: GlossyWindow(
        title: title,
        onClose: () => Navigator.maybePop(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (glyph != null) ...<Widget>[
                  SizedBox.square(
                    dimension: 44,
                    child: GelSurface(
                      color: theme.accent,
                      borderRadius: BorderRadius.circular(22),
                      glossStrength: theme.glossStrength,
                      shadowColor: theme.shadow,
                      shadowBlur: theme.shadowBlur / 2,
                      child: Center(
                        child: GlossyGlyph(
                          glyph!,
                          size: 24,
                          color: theme.onAccent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: theme.labelStyle.copyWith(
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      height: 1.4,
                    ),
                    child: content,
                  ),
                ),
              ],
            ),
            if (actions.isNotEmpty) ...<Widget>[
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 8,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shows [builder]'s widget (usually a [GlossyDialog]) as a modal route that
/// zooms in with a soft bounce over a dimmed backdrop.
///
/// Needs a [Navigator] above [context], such as the one in [WidgetsApp].
Future<T?> showGlossyDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
}) {
  final glossy = GlossyTheme.of(context);
  final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return Navigator.of(context).push<T>(
    PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: const Color(0x66000000),
      transitionDuration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 260),
      reverseTransitionDuration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 160),
      pageBuilder: (context, _, _) => GlossyTheme(
        data: glossy,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Builder(builder: builder),
            ),
          ),
        ),
      ),
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
              reverseCurve: Curves.easeIn,
            ),
          ),
          child: child,
        ),
      ),
    ),
  );
}
