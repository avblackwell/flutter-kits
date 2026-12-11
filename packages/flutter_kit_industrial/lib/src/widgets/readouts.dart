import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/painting.dart';
import '../foundation/process_limits.dart';
import '../theme/industrial_theme.dart';
import '../theme/industrial_theme_data.dart';

/// A seven-segment LED display, drawn in code.
///
/// Supports digits, space, `-`, `_`, `.`, `:` and the letters
/// A b C c d E F G H h I J L n O o P r t U u y. Unlit segments are drawn as
/// faint ghosts, like a real display. Unsupported characters render blank.
class SevenSegmentDisplay extends StatelessWidget {
  /// Creates a display.
  const SevenSegmentDisplay({
    super.key,
    required this.text,
    this.digits,
    this.height = 40,
    this.color,
    this.semanticLabel,
  });

  /// Text to show. A `.` attaches to the preceding digit.
  final String text;

  /// Fixed number of digit cells; text is right-aligned. Null fits [text].
  final int? digits;

  /// Digit height.
  final double height;

  /// Lit segment color; defaults to the theme's screen ink.
  final Color? color;

  /// Accessible label; defaults to [text].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final List<_Cell> cells = _parse(text);
    final int n = digits ?? cells.length;
    final List<_Cell> padded = <_Cell>[
      for (int i = cells.length; i < n; i++) const _Cell(0, false, false),
      ...cells.length > n ? cells.sublist(cells.length - n) : cells,
    ];
    final double cellW = height * 0.62;
    return Semantics(
      label: semanticLabel ?? text,
      readOnly: true,
      child: ExcludeSemantics(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: height * 0.18,
            vertical: height * 0.16,
          ),
          decoration: bevelDecoration(t, raised: false, color: t.screen),
          child: CustomPaint(
            size: Size(cellW * padded.length, height),
            painter: _SegmentPainter(
              cells: padded,
              on: color ?? t.screenInk,
              off: (color ?? t.screenInk).withValues(alpha: 0.07),
            ),
          ),
        ),
      ),
    );
  }

  // Segment bits: a=1 b=2 c=4 d=8 e=16 f=32 g=64.
  static const Map<String, int> _glyphs = <String, int>{
    '0': 0x3F, '1': 0x06, '2': 0x5B, '3': 0x4F, '4': 0x66, //
    '5': 0x6D, '6': 0x7D, '7': 0x07, '8': 0x7F, '9': 0x6F,
    ' ': 0x00, '-': 0x40, '_': 0x08, 'A': 0x77, 'b': 0x7C,
    'C': 0x39, 'c': 0x58, 'd': 0x5E, 'E': 0x79, 'F': 0x71,
    'G': 0x3D, 'H': 0x76, 'h': 0x74, 'I': 0x06, 'J': 0x1E,
    'L': 0x38, 'n': 0x54, 'o': 0x5C, 'O': 0x3F, 'P': 0x73, 'r': 0x50,
    't': 0x78, 'U': 0x3E, 'u': 0x1C, 'y': 0x6E,
  };

  static List<_Cell> _parse(String s) {
    final List<_Cell> out = <_Cell>[];
    for (final String ch in s.characters) {
      if (ch == '.' && out.isNotEmpty && !out.last.dot) {
        out[out.length - 1] = out.last.withDot();
      } else if (ch == ':') {
        out.add(const _Cell(0, false, true));
      } else if (ch == '.') {
        out.add(const _Cell(0, true, false));
      } else {
        out.add(
          _Cell(_glyphs[ch] ?? _glyphs[ch.toUpperCase()] ?? 0, false, false),
        );
      }
    }
    return out;
  }
}

@immutable
class _Cell {
  const _Cell(this.bits, this.dot, this.colon);
  final int bits;
  final bool dot;
  final bool colon;
  _Cell withDot() => _Cell(bits, true, colon);

  @override
  bool operator ==(Object o) =>
      o is _Cell && o.bits == bits && o.dot == dot && o.colon == colon;

  @override
  int get hashCode => Object.hash(bits, dot, colon);
}

class _SegmentPainter extends CustomPainter {
  _SegmentPainter({required this.cells, required this.on, required this.off});
  final List<_Cell> cells;
  final Color on;
  final Color off;

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height;
    final double w = h * 0.62;
    final double th = h * 0.11; // segment thickness
    final double sw = w * 0.62; // digit glyph width
    final double skew = h * 0.08; // italic slant
    final Paint pOn = Paint()..color = on;
    final Paint pOff = Paint()..color = off;
    final Paint glow = Paint()
      ..color = on.withValues(alpha: 0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, th * 0.6);

    Offset slant(Offset p) => Offset(p.dx + skew * (1 - p.dy / h), p.dy);

    Path hSeg(double x, double y) {
      final double l = sw - th * 0.4;
      return Path()..addPolygon(<Offset>[
        slant(Offset(x + th * 0.2, y)),
        slant(Offset(x + th * 0.7, y - th / 2)),
        slant(Offset(x + l - th * 0.3, y - th / 2)),
        slant(Offset(x + l + th * 0.2, y)),
        slant(Offset(x + l - th * 0.3, y + th / 2)),
        slant(Offset(x + th * 0.7, y + th / 2)),
      ], true);
    }

    Path vSeg(double x, double y0, double y1) => Path()
      ..addPolygon(<Offset>[
        slant(Offset(x, y0 + th * 0.2)),
        slant(Offset(x + th / 2, y0 + th * 0.7)),
        slant(Offset(x + th / 2, y1 - th * 0.7)),
        slant(Offset(x, y1 - th * 0.2)),
        slant(Offset(x - th / 2, y1 - th * 0.7)),
        slant(Offset(x - th / 2, y0 + th * 0.7)),
      ], true);

    for (final (int i, _Cell cell) in cells.indexed) {
      final double x0 = i * w + th / 2;
      final double top = th / 2;
      final double mid = h / 2;
      final double bot = h - th / 2;
      if (cell.colon) {
        for (final double y in <double>[h * 0.32, h * 0.68]) {
          canvas.drawCircle(slant(Offset(x0 + sw / 2, y)), th * 0.6, pOn);
        }
        continue;
      }
      final List<Path> segs = <Path>[
        hSeg(x0, top), // a
        vSeg(x0 + sw, top, mid), // b
        vSeg(x0 + sw, mid, bot), // c
        hSeg(x0, bot), // d
        vSeg(x0, mid, bot), // e
        vSeg(x0, top, mid), // f
        hSeg(x0, mid), // g
      ];
      for (int s = 0; s < 7; s++) {
        final bool lit = cell.bits & (1 << s) != 0;
        if (lit) canvas.drawPath(segs[s], glow);
        canvas.drawPath(segs[s], lit ? pOn : pOff);
      }
      canvas.drawCircle(
        Offset(x0 + sw + th * 1.3, bot),
        th * 0.6,
        cell.dot ? pOn : pOff,
      );
    }
  }

  @override
  bool shouldRepaint(_SegmentPainter old) =>
      old.on != on || old.off != off || !listEquals(old.cells, cells);
}

/// A boxed process value: tag, description, large numeric value and unit.
///
/// In the normal state it is drawn in neutral greys; outside its limits the
/// box takes the warning or alarm color and shows a text tag (LO, HI, LL,
/// HH) so the state is not conveyed by color alone. A null value shows
/// dashes and is announced as "no data".
class ProcessValueReadout extends StatelessWidget {
  /// Creates a readout.
  const ProcessValueReadout({
    super.key,
    required this.tag,
    required this.value,
    this.unit,
    this.description,
    this.limits = ProcessLimits.none,
    this.fractionDigits = 1,
    this.width = 160,
  });

  /// Instrument tag, for example "TT-204".
  final String tag;

  /// Current value, or null for bad quality / no data.
  final double? value;

  /// Engineering unit.
  final String? unit;

  /// Short description, for example "Reactor outlet temp".
  final String? description;

  /// Limits to evaluate [value] against.
  final ProcessLimits limits;

  /// Decimals shown.
  final int fractionDigits;

  /// Box width.
  final double width;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    final LimitState state = value == null
        ? LimitState.normal
        : limits.evaluate(value!);
    final Color? lc = t.limitColor(state);
    final Color fg = lc == null ? t.screenInk : t.onColor(lc);
    final String shown = formatValue(value, fractionDigits);
    final String spoken = value == null
        ? 'no data'
        : '$shown${unit == null ? '' : ' $unit'}${state.isAbnormal ? ', ${state.name} limit' : ''}';
    return Semantics(
      label: description == null ? tag : '$tag, $description',
      value: spoken,
      readOnly: true,
      container: true,
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    tag.toUpperCase(),
                    style: t.labelStyle.copyWith(color: t.ink),
                  ),
                  if (description != null) ...<Widget>[
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelStyle.copyWith(
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
                decoration: bevelDecoration(
                  t,
                  raised: false,
                  color: lc ?? t.screen,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    if (state.isAbnormal)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          state.shortLabel,
                          style: t.titleStyle.copyWith(color: fg, fontSize: 12),
                        ),
                      ),
                    Expanded(
                      child: Text(
                        shown,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        style: t.valueStyle.copyWith(color: fg, fontSize: 24),
                      ),
                    ),
                    if (unit != null) ...<Widget>[
                      const SizedBox(width: 6),
                      Text(unit!, style: t.labelStyle.copyWith(color: fg)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
