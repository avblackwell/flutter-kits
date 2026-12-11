import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/pixel_theme.dart';

/// A small bitmap described as rows of characters.
///
/// `#` cells use the icon's main color, `+` cells use its accent color and
/// any other character is transparent. All rows must be the same length.
@immutable
class PixelIconData {
  /// Creates bitmap icon data from [rows].
  const PixelIconData(this.rows);

  /// The rows of the bitmap, top to bottom.
  final List<String> rows;

  /// Width in cells.
  int get width => rows.isEmpty ? 0 : rows.first.length;

  /// Height in cells.
  int get height => rows.length;

  /// A copy flipped left to right.
  PixelIconData mirrored() => PixelIconData(<String>[
    for (final String row in rows) row.split('').reversed.join(),
  ]);

  /// A copy rotated 90 degrees clockwise.
  PixelIconData rotated() => PixelIconData(<String>[
    for (int c = 0; c < width; c++)
      <String>[for (int r = height - 1; r >= 0; r--) rows[r][c]].join(),
  ]);

  @override
  bool operator ==(Object other) =>
      other is PixelIconData && listEquals(other.rows, rows);

  @override
  int get hashCode => Object.hashAll(rows);
}

/// A set of original 8x8 bitmap icons drawn for this kit.
abstract final class PixelIcons {
  /// A heart, for health and favorites.
  static const PixelIconData heart = PixelIconData(<String>[
    '.##..##.',
    '#++##++#',
    '#+######',
    '########',
    '.######.',
    '..####..',
    '...##...',
    '........',
  ]);

  /// An empty heart outline.
  static const PixelIconData heartEmpty = PixelIconData(<String>[
    '.##..##.',
    '#..##..#',
    '#......#',
    '#......#',
    '.#....#.',
    '..#..#..',
    '...##...',
    '........',
  ]);

  /// A star, for ratings and rewards.
  static const PixelIconData star = PixelIconData(<String>[
    '...##...',
    '...##...',
    '.######.',
    '########',
    '..#++#..',
    '.##..##.',
    '.#....#.',
    '........',
  ]);

  /// A coin.
  static const PixelIconData coin = PixelIconData(<String>[
    '..####..',
    '.#++++#.',
    '#+####+#',
    '#+#++#+#',
    '#+#++#+#',
    '#+####+#',
    '.#++++#.',
    '..####..',
  ]);

  /// A short sword.
  static const PixelIconData sword = PixelIconData(<String>[
    '......##',
    '.....#+#',
    '....#+#.',
    '#..#+#..',
    '.##+#...',
    '..##....',
    '.#.##...',
    '#...#...',
  ]);

  /// A shield.
  static const PixelIconData shield = PixelIconData(<String>[
    '.######.',
    '#++++++#',
    '#+####+#',
    '#+####+#',
    '#++##++#',
    '.#++++#.',
    '..#++#..',
    '...##...',
  ]);

  /// A round-bottomed potion flask.
  static const PixelIconData potion = PixelIconData(<String>[
    '...##...',
    '..#..#..',
    '...##...',
    '..#..#..',
    '.#++++#.',
    '#++++++#',
    '#++++++#',
    '.######.',
  ]);

  /// A key.
  static const PixelIconData key = PixelIconData(<String>[
    '........',
    '........',
    '.##.....',
    '#++#####',
    '#++#.#.#',
    '.##.....',
    '........',
    '........',
  ]);

  /// A padlock.
  static const PixelIconData lock = PixelIconData(<String>[
    '..####..',
    '.#....#.',
    '.#....#.',
    '########',
    '###++###',
    '###++###',
    '########',
    '########',
  ]);

  /// A gear, for settings.
  static const PixelIconData gear = PixelIconData(<String>[
    '...##...',
    '.######.',
    '.##..##.',
    '###..###',
    '###..###',
    '.##..##.',
    '.######.',
    '...##...',
  ]);

  /// A house.
  static const PixelIconData home = PixelIconData(<String>[
    '...##...',
    '..####..',
    '.######.',
    '########',
    '.##++##.',
    '.##++##.',
    '.##++##.',
    '.######.',
  ]);

  /// A lightning bolt, for energy or speed.
  static const PixelIconData bolt = PixelIconData(<String>[
    '....###.',
    '...###..',
    '..###...',
    '.######.',
    '...###..',
    '..###...',
    '.###....',
    '.#......',
  ]);

  /// A magnifying glass.
  static const PixelIconData search = PixelIconData(<String>[
    '.####...',
    '#++++#..',
    '#++++#..',
    '#++++#..',
    '.####...',
    '....##..',
    '.....##.',
    '......##',
  ]);

  /// A person silhouette.
  static const PixelIconData person = PixelIconData(<String>[
    '..####..',
    '..####..',
    '..####..',
    '...##...',
    '.######.',
    '########',
    '########',
    '########',
  ]);

  /// A thick X, for closing.
  static const PixelIconData close = PixelIconData(<String>[
    '##....##',
    '###..###',
    '.######.',
    '..####..',
    '..####..',
    '.######.',
    '###..###',
    '##....##',
  ]);

  /// A check mark.
  static const PixelIconData check = PixelIconData(<String>[
    '.......#',
    '......##',
    '.....##.',
    '#...##..',
    '##.##...',
    '.###....',
    '..#.....',
    '........',
  ]);

  /// A plus sign.
  static const PixelIconData plus = PixelIconData(<String>[
    '...##...',
    '...##...',
    '...##...',
    '########',
    '########',
    '...##...',
    '...##...',
    '...##...',
  ]);

  /// A minus sign.
  static const PixelIconData minus = PixelIconData(<String>[
    '........',
    '........',
    '........',
    '########',
    '########',
    '........',
    '........',
    '........',
  ]);

  /// Three horizontal bars.
  static const PixelIconData menu = PixelIconData(<String>[
    '########',
    '########',
    '........',
    '########',
    '########',
    '........',
    '########',
    '########',
  ]);

  /// An arrow pointing right.
  static const PixelIconData arrowRight = PixelIconData(<String>[
    '...#....',
    '...##...',
    '...###..',
    '#######.',
    '#######.',
    '...###..',
    '...##...',
    '...#....',
  ]);

  /// An arrow pointing left.
  static final PixelIconData arrowLeft = arrowRight.mirrored();

  /// An arrow pointing down.
  static final PixelIconData arrowDown = arrowRight.rotated();

  /// An arrow pointing up.
  static final PixelIconData arrowUp = arrowLeft.rotated();

  /// A solid triangle used as a selection cursor in menus.
  static const PixelIconData cursor = PixelIconData(<String>[
    '#....',
    '##...',
    '###..',
    '####.',
    '###..',
    '##...',
    '#....',
  ]);

  /// A small downward triangle used as a "continue" prompt.
  static const PixelIconData more = PixelIconData(<String>[
    '#######',
    '.#####.',
    '..###..',
    '...#...',
  ]);
}

/// Paints a [PixelIconData] bitmap with crisp, unblended cells.
class PixelBitmapPainter extends CustomPainter {
  /// Creates a painter for [data].
  const PixelBitmapPainter({
    required this.data,
    required this.color,
    required this.accent,
  });

  /// The bitmap to paint.
  final PixelIconData data;

  /// Color of `#` cells.
  final Color color;

  /// Color of `+` cells.
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.width == 0) {
      return;
    }
    final double cw = size.width / data.width;
    final double ch = size.height / data.height;
    final Paint main = Paint()
      ..color = color
      ..isAntiAlias = false;
    final Paint extra = Paint()
      ..color = accent
      ..isAntiAlias = false;
    for (int r = 0; r < data.height; r++) {
      final String row = data.rows[r];
      for (int c = 0; c < row.length; c++) {
        final String cell = row[c];
        final Paint? paint = switch (cell) {
          '#' => main,
          '+' => extra,
          _ => null,
        };
        if (paint != null) {
          // Overdraw by a hair so neighbouring cells never show seams.
          canvas.drawRect(
            Rect.fromLTWH(c * cw, r * ch, cw + 0.01, ch + 0.01),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(PixelBitmapPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.color != color ||
        oldDelegate.accent != accent;
  }
}

/// Draws a bitmap icon from [PixelIconData].
///
/// The icon's color follows the nearest [IconTheme] and then the
/// [PixelThemeData.text] color. By default each cell is one art pixel, so an
/// 8x8 icon is `8 * pixelSize` logical pixels square.
class PixelIcon extends StatelessWidget {
  /// Creates a pixel icon.
  const PixelIcon(
    this.icon, {
    super.key,
    this.color,
    this.accent,
    this.scale = 1,
    this.semanticLabel,
  });

  /// The bitmap to draw.
  final PixelIconData icon;

  /// Color of the icon's main cells.
  final Color? color;

  /// Color of the icon's accent cells. Defaults to a lighter [color].
  final Color? accent;

  /// How many art pixels each cell covers.
  final double scale;

  /// Label announced by screen readers. The icon is decorative when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final PixelThemeData theme = PixelTheme.of(context);
    // Only an explicit IconTheme ancestor counts; IconTheme.of falls back
    // to black, which would ignore the pixel theme.
    final Color? inherited = context
        .dependOnInheritedWidgetOfExactType<IconTheme>()
        ?.data
        .color;
    final Color main = color ?? inherited ?? theme.text;
    final Color extra =
        accent ?? Color.lerp(main, const Color(0xFFFFFFFF), 0.45)!;
    final double cell = theme.pixelSize * scale;
    final Widget painted = CustomPaint(
      size: Size(icon.width * cell, icon.height * cell),
      painter: PixelBitmapPainter(data: icon, color: main, accent: extra),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: painted);
    }
    return Semantics(label: semanticLabel, image: true, child: painted);
  }
}
