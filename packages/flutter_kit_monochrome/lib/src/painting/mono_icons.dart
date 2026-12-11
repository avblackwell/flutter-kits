import 'package:flutter/widgets.dart';

import '../theme/mono_theme.dart';

/// A tiny one-bit bitmap described by rows of characters:
/// `#` is ink, `.` is paper, and a space is transparent.
@immutable
class MonoBitmap {
  /// Creates a bitmap. All [rows] must be the same length.
  const MonoBitmap(this.rows);

  /// The pixel rows, top to bottom.
  final List<String> rows;

  /// Width in bitmap pixels.
  int get width => rows.isEmpty ? 0 : rows.first.length;

  /// Height in bitmap pixels.
  int get height => rows.length;

  /// Paints the bitmap at [offset] with each bitmap pixel [scale] logical
  /// pixels wide.
  void paint(
    Canvas canvas,
    Offset offset, {
    required Color ink,
    required Color paper,
    double scale = 1,
  }) {
    final Paint inkPaint = Paint()
      ..color = ink
      ..isAntiAlias = false;
    final Paint paperPaint = Paint()
      ..color = paper
      ..isAntiAlias = false;
    for (int y = 0; y < rows.length; y++) {
      final String row = rows[y];
      for (int x = 0; x < row.length; x++) {
        final String c = row[x];
        if (c == ' ') {
          continue;
        }
        canvas.drawRect(
          Rect.fromLTWH(
            offset.dx + x * scale,
            offset.dy + y * scale,
            scale,
            scale,
          ),
          c == '#' ? inkPaint : paperPaint,
        );
      }
    }
  }
}

/// The kit's original one-bit icon set, drawn pixel by pixel.
abstract final class MonoIcons {
  /// A page with a folded corner.
  static const MonoBitmap document = MonoBitmap(<String>[
    '                ',
    '   #######      ',
    '   #.....##     ',
    '   #.....#.#    ',
    '   #.....#..#   ',
    '   #.....####   ',
    '   #........#   ',
    '   #.####...#   ',
    '   #........#   ',
    '   #.######.#   ',
    '   #........#   ',
    '   #.######.#   ',
    '   #........#   ',
    '   #.####...#   ',
    '   ##########   ',
    '                ',
  ]);

  /// A tabbed folder.
  static const MonoBitmap folder = MonoBitmap(<String>[
    '                ',
    '                ',
    '  ####          ',
    ' #....#         ',
    ' #.....#######  ',
    ' #...........#  ',
    ' #############  ',
    ' #...........#  ',
    ' #...........#  ',
    ' #...........#  ',
    ' #...........#  ',
    ' #...........#  ',
    ' #...........#  ',
    ' #############  ',
    '                ',
    '                ',
  ]);

  /// A ribbed waste bin.
  static const MonoBitmap trash = MonoBitmap(<String>[
    '                ',
    '      ####      ',
    '  ############  ',
    '  #..........#  ',
    '  ############  ',
    '   #........#   ',
    '   #..#..#..#   ',
    '   #..#..#..#   ',
    '   #..#..#..#   ',
    '   #..#..#..#   ',
    '   #..#..#..#   ',
    '   #..#..#..#   ',
    '   #........#   ',
    '   ##########   ',
    '                ',
    '                ',
  ]);

  /// A storage cartridge with a label.
  static const MonoBitmap disk = MonoBitmap(<String>[
    '                ',
    ' ############## ',
    ' #..#......#..# ',
    ' #..#..##..#..# ',
    ' #..#..##..#..# ',
    ' #..#......#..# ',
    ' #..########..# ',
    ' #............# ',
    ' #.##########.# ',
    ' #.#........#.# ',
    ' #.#.######.#.# ',
    ' #.#........#.# ',
    ' #.#.######.#.# ',
    ' #.#........#.# ',
    ' ############## ',
    '                ',
  ]);

  /// An exclamation mark in a rounded box.
  static const MonoBitmap alert = MonoBitmap(<String>[
    '                ',
    '                ',
    '   ##########   ',
    '  #..........#  ',
    ' #.....##.....# ',
    ' #.....##.....# ',
    ' #.....##.....# ',
    ' #.....##.....# ',
    ' #.....##.....# ',
    ' #............# ',
    ' #.....##.....# ',
    ' #.....##.....# ',
    '  #..........#  ',
    '   ##########   ',
    '                ',
    '                ',
  ]);

  /// A lowercase i in a rounded box.
  static const MonoBitmap info = MonoBitmap(<String>[
    '                ',
    '                ',
    '   ##########   ',
    '  #..........#  ',
    ' #.....##.....# ',
    ' #.....##.....# ',
    ' #............# ',
    ' #....###.....# ',
    ' #.....##.....# ',
    ' #.....##.....# ',
    ' #.....##.....# ',
    ' #....####....# ',
    '  #..........#  ',
    '   ##########   ',
    '                ',
    '                ',
  ]);

  /// A question mark in a rounded box.
  static const MonoBitmap question = MonoBitmap(<String>[
    '                ',
    '                ',
    '   ##########   ',
    '  #..........#  ',
    ' #....####....# ',
    ' #...##..##...# ',
    ' #.......##...# ',
    ' #......##....# ',
    ' #.....##.....# ',
    ' #.....##.....# ',
    ' #............# ',
    ' #.....##.....# ',
    '  #..........#  ',
    '   ##########   ',
    '                ',
    '                ',
  ]);

  /// A check mark.
  static const MonoBitmap check = MonoBitmap(<String>[
    '        #',
    '       ##',
    '      ## ',
    '#    ##  ',
    '##  ##   ',
    ' ####    ',
    '  ##     ',
  ]);

  /// A small solid triangle pointing up.
  static const MonoBitmap arrowUp = MonoBitmap(<String>[
    '   #   ',
    '  ###  ',
    ' ##### ',
    '#######',
  ]);

  /// A small solid triangle pointing down.
  static const MonoBitmap arrowDown = MonoBitmap(<String>[
    '#######',
    ' ##### ',
    '  ###  ',
    '   #   ',
  ]);

  /// A small solid triangle pointing left.
  static const MonoBitmap arrowLeft = MonoBitmap(<String>[
    '   #',
    '  ##',
    ' ###',
    '####',
    ' ###',
    '  ##',
    '   #',
  ]);

  /// A small solid triangle pointing right.
  static const MonoBitmap arrowRight = MonoBitmap(<String>[
    '#   ',
    '##  ',
    '### ',
    '####',
    '### ',
    '##  ',
    '#   ',
  ]);

  /// Every icon, keyed by name. Handy for galleries and tests.
  static const Map<String, MonoBitmap> all = <String, MonoBitmap>{
    'document': document,
    'folder': folder,
    'trash': trash,
    'disk': disk,
    'alert': alert,
    'info': info,
    'question': question,
    'check': check,
    'arrowUp': arrowUp,
    'arrowDown': arrowDown,
    'arrowLeft': arrowLeft,
    'arrowRight': arrowRight,
  };
}

/// Draws a [MonoBitmap] in the current theme's ink and paper.
///
/// Decorative by default; give a [semanticLabel] when the icon carries
/// meaning on its own.
class MonoIcon extends StatelessWidget {
  /// Creates an icon.
  const MonoIcon(
    this.bitmap, {
    super.key,
    this.scale,
    this.semanticLabel,
    this.inverted = false,
  });

  /// The bitmap to draw.
  final MonoBitmap bitmap;

  /// Logical pixels per bitmap pixel. Defaults to the theme's pixel size.
  final double? scale;

  /// Accessibility label. When null the icon is excluded from semantics.
  final String? semanticLabel;

  /// Swap ink and paper, for use on inverted (selected) backgrounds.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final theme = MonoTheme.of(context);
    final double s = scale ?? theme.pixel;
    final Widget paint = CustomPaint(
      size: Size(bitmap.width * s, bitmap.height * s),
      painter: _BitmapPainter(
        bitmap,
        inverted ? theme.paper : theme.ink,
        inverted ? theme.ink : theme.paper,
        s,
      ),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: paint);
    }
    return Semantics(label: semanticLabel, image: true, child: paint);
  }
}

class _BitmapPainter extends CustomPainter {
  _BitmapPainter(this.bitmap, this.ink, this.paper, this.scale);

  final MonoBitmap bitmap;
  final Color ink;
  final Color paper;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) =>
      bitmap.paint(canvas, Offset.zero, ink: ink, paper: paper, scale: scale);

  @override
  bool shouldRepaint(_BitmapPainter old) =>
      old.bitmap != bitmap ||
      old.ink != ink ||
      old.paper != paper ||
      old.scale != scale;
}
