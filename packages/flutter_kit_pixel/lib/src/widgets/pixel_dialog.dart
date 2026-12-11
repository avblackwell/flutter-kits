import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/pixel_decoration.dart';
import '../foundation/pixel_icon.dart';
import '../foundation/pixel_interaction.dart';
import '../theme/pixel_theme.dart';
import 'pixel_button.dart';

/// A raised window with a title bar, an optional close button and an
/// optional row of [actions].
class PixelWindow extends StatelessWidget {
  /// Creates a window.
  const PixelWindow({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.onClose,
    this.actions = const <Widget>[],
    this.titleColor,
    this.padding,
  });

  /// Text in the title bar.
  final String title;

  /// The window's body.
  final Widget child;

  /// An optional icon in the title bar.
  final PixelIconData? icon;

  /// Shows a close button in the title bar when not null.
  final VoidCallback? onClose;

  /// Buttons shown in a row at the bottom right.
  final List<Widget> actions;

  /// Title bar color. Defaults to [PixelThemeData.secondary].
  final Color? titleColor;

  /// Padding around [child]. Defaults to four art pixels.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final Color bar = titleColor ?? theme.secondary;
    final Color onBar = titleColor == null ? theme.onSecondary : theme.text;
    return PixelPanel(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            color: bar,
            padding: EdgeInsets.fromLTRB(
              theme.px(3),
              theme.px(1),
              theme.px(1),
              theme.px(1),
            ),
            child: Row(
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  PixelIcon(icon!, color: onBar),
                  SizedBox(width: theme.px(2)),
                ],
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: theme.labelStyle.copyWith(color: onBar),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (onClose != null)
                  PixelIconButton(
                    onPressed: onClose,
                    icon: PixelIcons.close,
                    semanticLabel: 'Close',
                  ),
              ],
            ),
          ),
          Container(height: theme.px(1), color: theme.outline),
          Padding(
            padding: padding ?? EdgeInsets.all(theme.px(4)),
            child: child,
          ),
          if (actions.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(
                theme.px(4),
                0,
                theme.px(4),
                theme.px(4),
              ),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: theme.px(3),
                runSpacing: theme.px(3),
                children: actions,
              ),
            ),
        ],
      ),
    );
  }
}

/// Text that types itself out one character at a time.
///
/// The full text is laid out from the start (unrevealed characters are
/// transparent), so lines never reflow while typing. Screen readers get the
/// whole text at once. With reduce motion on, the text appears instantly.
class PixelTypewriterText extends StatefulWidget {
  /// Creates typewriter text.
  const PixelTypewriterText(
    this.text, {
    super.key,
    this.style,
    this.charDuration,
    this.revealAll = false,
    this.onFinished,
  });

  /// The text to reveal.
  final String text;

  /// Text style. Defaults to [PixelThemeData.bodyStyle].
  final TextStyle? style;

  /// Delay between characters. Defaults to
  /// [PixelThemeData.typewriterCharDuration].
  final Duration? charDuration;

  /// Shows the whole text immediately when true.
  final bool revealAll;

  /// Called once the whole text is visible.
  final VoidCallback? onFinished;

  @override
  State<PixelTypewriterText> createState() => _PixelTypewriterTextState();
}

class _PixelTypewriterTextState extends State<PixelTypewriterText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this)
    ..addStatusListener(_onStatus);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _restart();
    }
  }

  @override
  void didUpdateWidget(PixelTypewriterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _restart();
    } else if (widget.revealAll && !oldWidget.revealAll) {
      _controller.value = 1;
    }
  }

  void _restart() {
    final Duration per =
        widget.charDuration ?? PixelTheme.of(context).typewriterCharDuration;
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final int length = widget.text.characters.length;
    if (widget.revealAll ||
        reduceMotion ||
        length == 0 ||
        per == Duration.zero) {
      _controller.value = 1;
      // Report completion after this frame, outside of build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onFinished?.call();
        }
      });
      return;
    }
    _controller
      ..duration = per * length
      ..forward(from: 0);
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onFinished?.call();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final TextStyle style = widget.style ?? theme.bodyStyle;
    final Characters chars = widget.text.characters;
    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final int shown = (_controller.value * chars.length).floor();
          return Text.rich(
            TextSpan(
              style: style,
              children: <TextSpan>[
                TextSpan(text: chars.take(shown).toString()),
                TextSpan(
                  text: chars.skip(shown).toString(),
                  style: const TextStyle(color: Color(0x00000000)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A story-style dialog box: an optional speaker name tag, typewriter text,
/// and a blinking "more" arrow once a page is fully shown.
///
/// Tapping, Enter or Space first finishes the current page, then advances to
/// the next. After the last page, [onFinished] is called.
class PixelDialogBox extends StatefulWidget {
  /// Creates a dialog box that shows [pages] in order.
  const PixelDialogBox({
    super.key,
    required this.pages,
    this.speaker,
    this.portrait,
    this.onFinished,
    this.autofocus = false,
  }) : assert(pages.length > 0);

  /// The text of each page.
  final List<String> pages;

  /// Optional name shown in a tag above the box.
  final String? speaker;

  /// Optional portrait shown to the left of the text.
  final Widget? portrait;

  /// Called when the reader advances past the last page.
  final VoidCallback? onFinished;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<PixelDialogBox> createState() => _PixelDialogBoxState();
}

class _PixelDialogBoxState extends State<PixelDialogBox> {
  int _page = 0;
  bool _typing = true;

  bool get _isLast => _page == widget.pages.length - 1;

  @override
  void didUpdateWidget(PixelDialogBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pages != widget.pages) {
      _page = 0;
      _typing = true;
    }
  }

  void _advance() {
    if (_typing) {
      setState(() => _typing = false);
    } else if (!_isLast) {
      setState(() {
        _page++;
        _typing = true;
      });
    } else {
      widget.onFinished?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    final Widget box = PixelPanel(
      padding: EdgeInsets.all(theme.px(4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.portrait != null) ...<Widget>[
            PixelPanel(
              bevel: PixelBevel.sunken,
              padding: EdgeInsets.all(theme.px(1)),
              child: widget.portrait,
            ),
            SizedBox(width: theme.px(4)),
          ],
          Expanded(
            child: Stack(
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(bottom: theme.px(6)),
                  child: PixelTypewriterText(
                    widget.pages[_page],
                    key: ValueKey<int>(_page),
                    revealAll: !_typing,
                    onFinished: () {
                      if (_typing && mounted) {
                        setState(() => _typing = false);
                      }
                    },
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Visibility.maintain(
                    visible: !_typing,
                    child: PixelBlink(
                      child: PixelIcon(
                        _isLast ? PixelIcons.cursor : PixelIcons.more,
                        color: theme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      hint: _isLast ? 'Close' : 'Next page',
      onTap: _advance,
      child: PixelTappable(
        onTap: _advance,
        autofocus: widget.autofocus,
        builder: (BuildContext context, PixelControlState state) {
          return PixelFocusOutline(
            visible: state.focused,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              verticalDirection: VerticalDirection.up,
              children: <Widget>[
                box,
                if (widget.speaker != null)
                  Padding(
                    padding: EdgeInsets.only(left: theme.px(4)),
                    child: Transform.translate(
                      offset: Offset(0, theme.px(2)),
                      child: PixelPanel(
                        color: theme.primary,
                        shadow: false,
                        padding: EdgeInsets.symmetric(horizontal: theme.px(2)),
                        child: Text(
                          widget.speaker!,
                          style: theme.labelStyle.copyWith(
                            color: theme.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A modal alert built from a [PixelWindow]: a title, a message and buttons.
class PixelAlertDialog extends StatelessWidget {
  /// Creates an alert dialog.
  const PixelAlertDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const <Widget>[],
    this.icon,
    this.maxWidth = 420,
  });

  /// The dialog's title.
  final String title;

  /// The dialog's body, usually a [Text].
  final Widget content;

  /// Buttons, usually [PixelButton]s that pop the route.
  final List<Widget> actions;

  /// Optional title bar icon.
  final PixelIconData? icon;

  /// Maximum width in logical pixels.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(theme.px(8)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Semantics(
            role: SemanticsRole.alertDialog,
            label: title,
            explicitChildNodes: true,
            child: PixelWindow(
              title: title,
              icon: icon,
              actions: actions,
              child: DefaultTextStyle.merge(
                style: theme.bodyStyle,
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a modal [builder] over a dimmed backdrop with a stepped "wipe"
/// entrance. Escape or tapping the backdrop dismisses it when
/// [barrierDismissible] is true.
///
/// Works under a plain [WidgetsApp]; no Material ancestor is needed.
Future<T?> showPixelDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
}) {
  final PixelThemeData theme = PixelTheme.of(context);
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context).context,
  );
  final bool reduceMotion =
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: theme.outline.withValues(alpha: 0.6),
    transitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 180),
    pageBuilder: (BuildContext context, _, _) {
      return themes.wrap(
        Shortcuts(
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
          },
          child: Actions(
            actions: <Type, Action<Intent>>{
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) {
                  if (barrierDismissible) {
                    Navigator.of(context).maybePop();
                  }
                  return null;
                },
              ),
            },
            child: FocusScope(
              autofocus: true,
              child: Builder(builder: builder),
            ),
          ),
        ),
      );
    },
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          return AnimatedBuilder(
            animation: animation,
            builder: (BuildContext context, Widget? child) => _Wipe(
              t: const PixelSteppedCurve(6).transform(animation.value),
              child: child!,
            ),
            child: child,
          );
        },
  );
}

/// Reveals [child] from its vertical center outwards as [t] goes 0 to 1.
class _Wipe extends StatelessWidget {
  const _Wipe({required this.t, required this.child});

  final double t;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(clipper: _CenterClipper(t), child: child);
  }
}

class _CenterClipper extends CustomClipper<Rect> {
  const _CenterClipper(this.t);

  final double t;

  @override
  Rect getClip(Size size) {
    final double h = size.height * t;
    return Rect.fromLTWH(0, (size.height - h) / 2, size.width, h);
  }

  @override
  bool shouldReclip(_CenterClipper oldClipper) => oldClipper.t != t;
}

/// A page route with a stepped wipe transition, for use as
/// [WidgetsApp.pageRouteBuilder] or with [Navigator.push].
class PixelPageRoute<T> extends PageRouteBuilder<T> {
  /// Creates a route that shows the page built by [builder].
  PixelPageRoute({required WidgetBuilder builder, super.settings})
    : super(
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) => builder(context),
        transitionsBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
              Widget child,
            ) {
              final bool reduceMotion =
                  MediaQuery.maybeDisableAnimationsOf(context) ?? false;
              if (reduceMotion) {
                return child;
              }
              return _Wipe(
                t: const PixelSteppedCurve(6).transform(animation.value),
                child: child,
              );
            },
      );
}
