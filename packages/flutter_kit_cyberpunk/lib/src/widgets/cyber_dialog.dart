import 'package:flutter/widgets.dart';

import '../foundation/cyber_focus.dart';
import '../foundation/cyber_motion.dart';
import '../painting/chamfer_border.dart';
import '../painting/cyber_glyph.dart';
import '../theme/cyber_theme.dart';

/// A HUD dialog window: header bar with a title and optional close control,
/// body content and a row of actions.
///
/// Usually shown with [showCyberDialog].
class CyberDialog extends StatelessWidget {
  /// Creates a dialog.
  const CyberDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const <Widget>[],
    this.tone = CyberTone.primary,
    this.onClose,
    this.closeLabel = 'Close',
    this.maxWidth = 440,
  });

  /// Window title. Also names the route for screen readers.
  final String title;

  /// Body content.
  final Widget content;

  /// Buttons at the bottom, usually `CyberButton`s.
  final List<Widget> actions;

  /// Frame color role. Use [CyberTone.danger] for destructive confirmations.
  final CyberTone tone;

  /// Called by the close control in the header. Null hides the control.
  final VoidCallback? onClose;

  /// Semantic label of the close control.
  final String closeLabel;

  /// Maximum width of the window.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    final Color color = tone.resolve(theme);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: theme.surfaceRaised,
            shape: ChamferBorder(
              side: BorderSide(color: color, width: theme.borderWidth),
              cut: theme.cutSize * 1.4,
            ),
            shadows: theme.glow(color),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Header bar.
              Container(
                margin: EdgeInsetsDirectional.only(start: theme.cutSize * 1.4),
                padding: const EdgeInsetsDirectional.fromSTEB(4, 10, 8, 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: color.withValues(alpha: 0.5)),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Container(width: 6, height: 14, color: color),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title.toUpperCase(),
                        style: theme.labelStyle(size: 14, color: color),
                      ),
                    ),
                    if (onClose != null)
                      Semantics(
                        button: true,
                        label: closeLabel,
                        onTap: onClose,
                        excludeSemantics: true,
                        child: _CloseControl(onTap: onClose!, color: color),
                      ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: DefaultTextStyle.merge(
                    style: theme
                        .labelStyle(
                          size: 14,
                          weight: FontWeight.w400,
                          color: theme.onSurface,
                        )
                        .copyWith(letterSpacing: 0.4, height: 1.5),
                    child: content,
                  ),
                ),
              ),
              if (actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12,
                    runSpacing: 12,
                    children: actions,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CloseControl extends StatefulWidget {
  const _CloseControl({required this.onTap, required this.color});

  final VoidCallback onTap;
  final Color color;

  @override
  State<_CloseControl> createState() => _CloseControlState();
}

class _CloseControlState extends State<_CloseControl> {
  bool _hot = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (bool v) => setState(() => _hot = v),
      onShowFocusHighlight: (bool v) => setState(() => _focused = v),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
      },
      child: GestureDetector(
        onTap: widget.onTap,
        excludeFromSemantics: true,
        child: CyberFocusBrackets(
          visible: _focused,
          color: CyberTheme.of(context).accent,
          child: Container(
            width: 32,
            height: 32,
            color: _hot || _focused
                ? widget.color.withValues(alpha: 0.2)
                : null,
            alignment: Alignment.center,
            child: CyberGlyph(
              CyberGlyphKind.close,
              size: 16,
              color: widget.color,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [builder]'s widget as a modal dialog over a darkened, scanlined
/// backdrop. The window unfolds from its center line; with reduced motion it
/// appears instantly.
///
/// Returns the value passed to `Navigator.pop`.
Future<T?> showCyberDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
}) {
  final CyberThemeData theme = CyberTheme.of(context);
  final bool reduce = CyberMotion.reduceMotion(context);
  return Navigator.of(context).push<T>(
    PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: theme.background.withValues(alpha: 0.78),
      transitionDuration: reduce
          ? Duration.zero
          : const Duration(milliseconds: 260),
      reverseTransitionDuration: reduce
          ? Duration.zero
          : const Duration(milliseconds: 160),
      pageBuilder: (BuildContext ctx, _, _) => CyberTheme(
        data: theme,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Builder(builder: builder),
            ),
          ),
        ),
      ),
      transitionsBuilder:
          (BuildContext ctx, Animation<double> animation, _, Widget child) {
            final Animation<double> curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
                child: AnimatedBuilder(
                  animation: curved,
                  builder: (BuildContext context, Widget? child) =>
                      _UnfoldClip(t: curved.value, child: child!),
                  child: child,
                ),
              ),
            );
          },
    ),
  );
}

class _UnfoldClip extends StatelessWidget {
  const _UnfoldClip({required this.t, required this.child});

  final double t;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (t >= 1) {
      return child;
    }
    return ClipRect(
      clipper: _CenterBandClipper(t.clamp(0.02, 1)),
      child: child,
    );
  }
}

class _CenterBandClipper extends CustomClipper<Rect> {
  const _CenterBandClipper(this.t);

  final double t;

  @override
  Rect getClip(Size size) => Rect.fromCenter(
    center: size.center(Offset.zero),
    width: size.width,
    height: size.height * t,
  );

  @override
  bool shouldReclip(_CenterBandClipper old) => old.t != t;
}
