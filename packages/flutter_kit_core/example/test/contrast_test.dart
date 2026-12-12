import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_kit_gallery/kits.dart';
import 'package:flutter_test/flutter_test.dart';

/// One surface that carries text or a glyph, in one set of states.
class _Case {
  const _Case(this.part, [this.states = const <WidgetState>{}]);

  final KitPart part;
  final Set<WidgetState> states;

  bool get disabled => states.contains(WidgetState.disabled);

  @override
  String toString() => states.isEmpty
      ? part.name
      : '${part.name} {${states.map((WidgetState s) => s.name).join(', ')}}';
}

const Set<WidgetState> _hovered = <WidgetState>{WidgetState.hovered};
const Set<WidgetState> _pressed = <WidgetState>{WidgetState.pressed};
const Set<WidgetState> _disabled = <WidgetState>{WidgetState.disabled};
const Set<WidgetState> _selected = <WidgetState>{WidgetState.selected};
const Set<WidgetState> _selectedDisabled = <WidgetState>{
  WidgetState.selected,
  WidgetState.disabled,
};
const Set<WidgetState> _error = <WidgetState>{WidgetState.error};

/// Every part and state where the skin's foreground colour is drawn as text
/// or a glyph straight on the part's own paint.
final List<_Case> _cases = <_Case>[
  for (final KitPart p in <KitPart>[
    KitPart.buttonPrimary,
    KitPart.buttonSecondary,
    KitPart.buttonOutline,
    KitPart.buttonDestructive,
  ]) ...<_Case>[
    _Case(p),
    _Case(p, _hovered),
    _Case(p, _pressed),
    _Case(p, _disabled),
  ],
  const _Case(KitPart.buttonGhost, _hovered),
  const _Case(KitPart.buttonGhost, _disabled),
  const _Case(KitPart.toggle, _selected),
  const _Case(KitPart.toggle, _selectedDisabled),
  const _Case(KitPart.badgePrimary),
  const _Case(KitPart.badgeSecondary),
  const _Case(KitPart.badgeOutline),
  const _Case(KitPart.badgeDestructive),
  const _Case(KitPart.alert),
  const _Case(KitPart.alertDestructive),
  const _Case(KitPart.input),
  const _Case(KitPart.input, _error),
  const _Case(KitPart.input, _disabled),
  const _Case(KitPart.checkbox, _selected),
  const _Case(KitPart.checkbox, _selectedDisabled),
  const _Case(KitPart.tab, _selected),
  const _Case(KitPart.tab),
  const _Case(KitPart.menuItem, _hovered),
  const _Case(KitPart.menubarItem, _selected),
  const _Case(KitPart.navItem, _selected),
  const _Case(KitPart.tableRow, _selected),
  const _Case(KitPart.listItem, _selected),
  const _Case(KitPart.listItem, _hovered),
  const _Case(KitPart.tableColumnHeader),
  const _Case(KitPart.tableColumnHeader, _selected),
  const _Case(KitPart.spinnerButton),
  const _Case(KitPart.spinnerButton, _pressed),
  const _Case(KitPart.scrollbarButton),
  const _Case(KitPart.toolbar),
  const _Case(KitPart.toolbarButton),
  const _Case(KitPart.toolbarButton, _hovered),
  const _Case(KitPart.toolbarButton, _selected),
  const _Case(KitPart.statusBar),
  const _Case(KitPart.statusField),
  const _Case(KitPart.calendarDay, _selected),
  const _Case(KitPart.tooltip),
  const _Case(KitPart.toast),
  const _Case(KitPart.toast, _error),
  const _Case(KitPart.dialogHeader),
  const _Case(KitPart.kbd),
  const _Case(KitPart.avatar),
  const _Case(KitPart.card),
  const _Case(KitPart.popover),
  const _Case(KitPart.dialog),
];

/// Text must reach this contrast against the paint behind it. Body text
/// should reach 4.5 (WCAG AA); 3.0 is the floor for the bold, short labels
/// these parts carry, and catches text that has simply vanished.
const double _minContrast = 3;

/// Disabled text is exempt from WCAG contrast, but it must still be legible.
const double _minDisabledContrast = 1.8;

double _luminance(Color c) => c.computeLuminance();

double _contrast(Color a, Color b) {
  final double la = _luminance(a);
  final double lb = _luminance(b);
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

const double _w = 160;
const double _h = 40;

/// Paints [c]'s part over a card, the surface most widgets sit on, and
/// returns the average colour of the middle of the box, where text goes.
Future<Color> _paintedBackground(
  WidgetTester tester,
  KitThemeData theme,
  _Case c,
) async {
  final GlobalKey key = GlobalKey();
  await tester.pumpWidget(
    KitApp(
      theme: theme,
      home: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox(
            width: _w + 40,
            height: _h + 40,
            child: Builder(
              builder: (BuildContext context) {
                final KitSkin skin = theme.skin;
                return Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: skin.paint(
                        context,
                        theme,
                        const KitSurfaceSpec(KitPart.page),
                      ),
                    ),
                    if (c.part != KitPart.card &&
                        c.part != KitPart.dialog &&
                        c.part != KitPart.popover)
                      Positioned.fill(
                        child: skin.paint(
                          context,
                          theme,
                          const KitSurfaceSpec(KitPart.card),
                        ),
                      ),
                    Positioned(
                      left: 20,
                      top: 20,
                      width: _w,
                      height: _h,
                      child: skin.paint(
                        context,
                        theme,
                        KitSurfaceSpec(c.part, states: c.states),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  final RenderRepaintBoundary boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final ByteData bytes = (await tester.runAsync<ByteData?>(() async {
    final ui.Image image = await boundary.toImage();
    final ByteData? data = await image.toByteData();
    image.dispose();
    return data;
  }))!;
  final int stride = (_w + 40).toInt();
  double r = 0;
  double g = 0;
  double b = 0;
  int n = 0;
  // The middle third of the part's box, where its label sits.
  for (int y = 20 + (_h ~/ 3); y < 20 + 2 * (_h ~/ 3); y++) {
    for (int x = 20 + (_w ~/ 3); x < 20 + 2 * (_w ~/ 3); x++) {
      final int i = (y * stride + x) * 4;
      r += bytes.getUint8(i);
      g += bytes.getUint8(i + 1);
      b += bytes.getUint8(i + 2);
      n++;
    }
  }
  return Color.fromARGB(255, r ~/ n, g ~/ n, b ~/ n);
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..physicalSize = const Size(400, 300)
      ..devicePixelRatio = 1;
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });

  for (final GalleryKit kit in GalleryKit.values) {
    testWidgets('${kit.label}: text stays readable on every part', (
      WidgetTester tester,
    ) async {
      final KitThemeData theme = kit.theme;
      final List<String> failures = <String>[];
      for (final _Case c in _cases) {
        final Color bg = await _paintedBackground(tester, theme, c);
        final Color fg = Color.alphaBlend(
          theme.skin.foreground(
            theme,
            KitSurfaceSpec(c.part, states: c.states),
          ),
          bg,
        );
        final double ratio = _contrast(fg, bg);
        final double min = c.disabled ? _minDisabledContrast : _minContrast;
        if (ratio < min) {
          failures.add('$c: ${ratio.toStringAsFixed(2)} (needs $min)');
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }
}
