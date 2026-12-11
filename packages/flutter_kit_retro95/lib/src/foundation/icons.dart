import 'package:flutter/widgets.dart';

/// Original, code-drawn desktop icons in a retro style.
enum Retro95IconKind {
  /// A blue speech-bubble "i" for information messages.
  info,

  /// A yellow triangle with "!" for warnings.
  warning,

  /// A red disc with a white "x" for errors.
  error,

  /// A blue speech-bubble "?" for questions.
  question,

  /// A manila folder.
  folder,

  /// A sheet of paper with ruled lines.
  document,

  /// A beige monitor.
  computer,
}

/// Paints a [Retro95IconKind] at [size] logical pixels.
class Retro95Icon extends StatelessWidget {
  /// Creates an icon.
  const Retro95Icon(this.kind, {super.key, this.size = 32, this.semanticLabel});

  /// Which icon.
  final Retro95IconKind kind;

  /// Width and height.
  final double size;

  /// Accessible description. Icons without one are hidden from screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget icon = CustomPaint(
      size: Size.square(size),
      painter: _IconPainter(kind),
    );
    final String? label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: icon)
        : Semantics(label: label, image: true, child: icon);
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.kind);

  final Retro95IconKind kind;

  static const Color _black = Color(0xFF000000);
  static const Color _white = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    // Draw on a 32x32 design grid and scale.
    canvas
      ..save()
      ..scale(size.width / 32, size.height / 32);
    final Paint fill = Paint();
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = _black;

    switch (kind) {
      case Retro95IconKind.info:
      case Retro95IconKind.question:
        final Path bubble = Path()
          ..addOval(const Rect.fromLTWH(2, 2, 26, 22))
          ..moveTo(9, 21)
          ..lineTo(6, 30)
          ..lineTo(15, 23);
        canvas
          ..drawPath(bubble, fill..color = _white)
          ..drawPath(bubble, stroke);
        _glyph(
          canvas,
          kind == Retro95IconKind.info ? 'i' : '?',
          const Offset(15, 13),
          const Color(0xFF0000C0),
          18,
        );
      case Retro95IconKind.warning:
        final Path tri = Path()
          ..moveTo(16, 2)
          ..lineTo(30, 28)
          ..lineTo(2, 28)
          ..close();
        canvas
          ..drawPath(tri, fill..color = const Color(0xFFFFE000))
          ..drawPath(tri, stroke);
        _glyph(canvas, '!', const Offset(16, 18), _black, 18);
      case Retro95IconKind.error:
        canvas
          ..drawCircle(
            const Offset(16, 16),
            14,
            fill..color = const Color(0xFFE00000),
          )
          ..drawCircle(const Offset(16, 16), 14, stroke);
        final Paint x = Paint()
          ..color = _white
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.square;
        canvas
          ..drawLine(const Offset(10, 10), const Offset(22, 22), x)
          ..drawLine(const Offset(22, 10), const Offset(10, 22), x);
      case Retro95IconKind.folder:
        final Path tab = Path()
          ..moveTo(3, 8)
          ..lineTo(5, 5)
          ..lineTo(12, 5)
          ..lineTo(14, 8)
          ..close();
        const Rect body = Rect.fromLTWH(3, 8, 26, 19);
        canvas
          ..drawPath(tab, fill..color = const Color(0xFFE8C860))
          ..drawPath(tab, stroke)
          ..drawRect(body, fill..color = const Color(0xFFF8E080))
          ..drawRect(body, stroke)
          ..drawLine(
            const Offset(4, 11),
            const Offset(28, 11),
            Paint()
              ..color = _white
              ..strokeWidth = 1,
          );
      case Retro95IconKind.document:
        final Path page = Path()
          ..moveTo(6, 2)
          ..lineTo(20, 2)
          ..lineTo(26, 8)
          ..lineTo(26, 30)
          ..lineTo(6, 30)
          ..close();
        canvas
          ..drawPath(page, fill..color = _white)
          ..drawPath(page, stroke);
        final Paint line = Paint()
          ..color = const Color(0xFF000080)
          ..strokeWidth = 1;
        for (double y = 12; y <= 26; y += 3) {
          canvas.drawLine(Offset(9, y), Offset(23, y), line);
        }
        canvas.drawPath(
          Path()
            ..moveTo(20, 2)
            ..lineTo(20, 8)
            ..lineTo(26, 8),
          stroke,
        );
      case Retro95IconKind.computer:
        const Rect monitor = Rect.fromLTWH(4, 3, 24, 19);
        const Rect screen = Rect.fromLTWH(7, 6, 18, 13);
        canvas
          ..drawRect(monitor, fill..color = const Color(0xFFE0DCC8))
          ..drawRect(monitor, stroke)
          ..drawRect(screen, fill..color = const Color(0xFF008080))
          ..drawRect(screen, stroke)
          ..drawRect(
            const Rect.fromLTWH(13, 22, 6, 3),
            fill..color = const Color(0xFFC8C4B0),
          )
          ..drawRect(
            const Rect.fromLTWH(7, 25, 18, 4),
            fill..color = const Color(0xFFE0DCC8),
          )
          ..drawRect(const Rect.fromLTWH(7, 25, 18, 4), stroke);
        // A little highlight on the screen.
        canvas.drawLine(
          const Offset(9, 8),
          const Offset(15, 8),
          Paint()
            ..color = const Color(0xFF80E0E0)
            ..strokeWidth = 1,
        );
    }
    canvas.restore();
  }

  void _glyph(
    Canvas canvas,
    String s,
    Offset center,
    Color color,
    double size,
  ) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w900,
          fontFamily: 'serif',
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.kind != kind;
}
