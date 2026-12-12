/// @docImport 'mono_desktop.dart';
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/mono_painting.dart';
import '../painting/mono_pattern.dart';
import '../theme/mono_theme.dart';
import '../theme/mono_theme_data.dart';
import 'mono_common.dart';

/// A document window: framed, shadowed, with a pinstriped title bar holding
/// a close box on the left and a zoom box on the right.
///
/// Inactive windows ([active] false) draw a plain title bar with no stripes
/// or boxes. Wire [onTitleBarDrag] to move the window; [MonoDesktop] does
/// this for you.
class MonoWindow extends StatelessWidget {
  /// Creates a window.
  const MonoWindow({
    super.key,
    required this.title,
    required this.child,
    this.active = true,
    this.onClose,
    this.onZoom,
    this.onTitleBarDrag,
    this.padding = EdgeInsets.zero,
    this.width,
    this.height,
  });

  /// Title text, centered in the title bar.
  final String title;

  /// Window contents.
  final Widget child;

  /// Whether this is the frontmost window.
  final bool active;

  /// Called by the close box. Null hides the box.
  final VoidCallback? onClose;

  /// Called by the zoom box. Null hides the box.
  final VoidCallback? onZoom;

  /// Called while the title bar is dragged.
  final GestureDragUpdateCallback? onTitleBarDrag;

  /// Padding around [child].
  final EdgeInsets padding;

  /// Fixed outer width.
  final double? width;

  /// Fixed outer height. When set, [child] fills the remaining height.
  final double? height;

  /// Minimum height of the title bar. It grows with [MonoThemeData.pixel]
  /// so the pinstripes keep their proportions.
  static const double titleBarHeight = 20;

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    final Widget body = Padding(padding: padding, child: child);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      child: SizedBox(
        width: width,
        height: height,
        child: MonoFrame(
          shadow: true,
          child: Column(
            mainAxisSize: height == null ? MainAxisSize.min : MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _TitleBar(
                title: title,
                active: active,
                onClose: onClose,
                onZoom: onZoom,
                onDrag: onTitleBarDrag,
                theme: theme,
              ),
              if (height == null) body else Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

class _TitleBar extends StatelessWidget {
  const _TitleBar({
    required this.title,
    required this.active,
    required this.onClose,
    required this.onZoom,
    required this.onDrag,
    required this.theme,
  });

  final String title;
  final bool active;
  final VoidCallback? onClose;
  final VoidCallback? onZoom;
  final GestureDragUpdateCallback? onDrag;
  final MonoThemeData theme;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: onDrag,
      child: CustomPaint(
        painter: _TitleBarPainter(theme, active),
        child: SizedBox(
          height:
              math.max(MonoWindow.titleBarHeight, 19 * theme.pixel + 1) +
              theme.stroke,
          child: Padding(
            padding: EdgeInsets.only(bottom: theme.stroke),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                ColoredBox(
                  color: theme.paper,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: theme.titleStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                if (active && onClose != null)
                  Positioned(
                    left: 6,
                    child: _BoxButton(
                      label: 'Close',
                      onPressed: onClose!,
                      zoom: false,
                    ),
                  ),
                if (active && onZoom != null)
                  Positioned(
                    right: 6,
                    child: _BoxButton(
                      label: 'Zoom',
                      onPressed: onZoom!,
                      zoom: true,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TitleBarPainter extends CustomPainter {
  const _TitleBarPainter(this.theme, this.active);

  final MonoThemeData theme;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final double px = theme.pixel;
    final double s = theme.stroke;
    MonoPainting.fill(canvas, Offset.zero & size, theme.paper);
    if (active) {
      // Six pinstripes, inset from the frame.
      final double top =
          ((size.height - s - 11 * px) / 2 / px).floorToDouble() * px;
      final Rect stripes = Rect.fromLTRB(
        2 * px,
        top,
        size.width - 2 * px,
        top + 11 * px,
      );
      MonoPainting.fillPattern(
        canvas,
        stripes,
        MonoPattern.pinstripe,
        ink: theme.ink,
        paper: theme.paper,
        pixel: px,
        origin: stripes.topLeft,
      );
    }
    MonoPainting.fill(
      canvas,
      Rect.fromLTWH(0, size.height - s, size.width, s),
      theme.ink,
    );
  }

  @override
  bool shouldRepaint(_TitleBarPainter old) =>
      old.theme != theme || old.active != active;
}

class _BoxButton extends StatefulWidget {
  const _BoxButton({
    required this.label,
    required this.onPressed,
    required this.zoom,
  });

  final String label;
  final VoidCallback onPressed;
  final bool zoom;

  @override
  State<_BoxButton> createState() => _BoxButtonState();
}

class _BoxButtonState extends State<_BoxButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final MonoThemeData theme = MonoTheme.of(context);
    return Semantics(
      container: true,
      button: true,
      label: widget.label,
      onTap: widget.onPressed,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          excludeFromSemantics: true,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onPressed,
          child: ColoredBox(
            color: theme.paper,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 2 * theme.pixel),
              child: CustomPaint(
                size: Size.square(11 * theme.pixel),
                painter: _BoxPainter(theme, _pressed, widget.zoom),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BoxPainter extends CustomPainter {
  const _BoxPainter(this.theme, this.pressed, this.zoom);

  final MonoThemeData theme;
  final bool pressed;
  final bool zoom;

  @override
  void paint(Canvas canvas, Size size) {
    final double px = theme.pixel;
    final Rect r = Offset.zero & size;
    MonoPainting.fill(canvas, r, theme.paper);
    MonoPainting.frame(canvas, r, theme.ink, theme.stroke);
    if (zoom) {
      MonoPainting.frame(
        canvas,
        Rect.fromLTWH(0, 0, 6 * px, 6 * px),
        theme.ink,
        theme.stroke,
      );
    }
    if (pressed) {
      // A small asterisk-like burst shows the box is being pressed.
      final Paint ink = Paint()
        ..color = theme.ink
        ..isAntiAlias = false;
      final Offset c = r.center;
      for (int i = -3; i <= 3; i++) {
        canvas
          ..drawRect(
            Rect.fromLTWH(c.dx + i * px - px / 2, c.dy - px / 2, px, px),
            ink,
          )
          ..drawRect(
            Rect.fromLTWH(c.dx - px / 2, c.dy + i * px - px / 2, px, px),
            ink,
          )
          ..drawRect(
            Rect.fromLTWH(
              c.dx + i * px - px / 2,
              c.dy + i * px - px / 2,
              px,
              px,
            ),
            ink,
          )
          ..drawRect(
            Rect.fromLTWH(
              c.dx + i * px - px / 2,
              c.dy - i * px - px / 2,
              px,
              px,
            ),
            ink,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) =>
      old.theme != theme || old.pressed != pressed || old.zoom != zoom;
}
