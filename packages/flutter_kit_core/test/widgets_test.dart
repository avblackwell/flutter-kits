import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child, {KitDensity density = KitDensity.standard}) => KitApp(
  theme: PlainKit.light(),
  density: density,
  home: Center(child: SizedBox(width: 300, child: child)),
);

void main() {
  group('KitMetrics', () {
    test('sits on the 4 px grid and responds to density', () {
      for (final KitDensity d in KitDensity.values) {
        final KitMetrics m = KitMetrics(density: d);
        for (final KitControlSize s in KitControlSize.values) {
          expect(m.controlHeight(s) % KitMetrics.grid, 0);
        }
      }
      expect(
        const KitMetrics(
          density: KitDensity.compact,
        ).controlHeight(KitControlSize.md),
        36,
      );
      expect(KitMetrics.standard.controlHeight(KitControlSize.md), 40);
      expect(
        const KitMetrics(
          density: KitDensity.comfortable,
        ).controlHeight(KitControlSize.md),
        44,
      );
    });

    test('type scale is the same at every density', () {
      for (final KitTextSize s in KitTextSize.values) {
        expect(
          const KitMetrics(density: KitDensity.compact).lineHeight(s),
          KitMetrics.standard.lineHeight(s),
        );
      }
    });
  });

  group('KitTheme', () {
    testWidgets('falls back to the plain kit', (WidgetTester tester) async {
      late KitThemeData seen;
      await tester.pumpWidget(
        Builder(
          builder: (BuildContext context) {
            seen = KitTheme.of(context);
            return const SizedBox();
          },
        ),
      );
      expect(seen, PlainKit.light());
    });

    test('equality and copyWith', () {
      expect(PlainKit.light(), PlainKit.light());
      expect(PlainKit.light(), isNot(PlainKit.dark()));
      expect(PlainKit.light().copyWith(name: 'X').name, 'X');
    });

    testWidgets('typography fixes the line height', (
      WidgetTester tester,
    ) async {
      final TextStyle style = const KitTypography(
        fontFamily: 'Anything',
      ).style(KitMetrics.standard, KitTextSize.sm);
      expect(style.fontSize! * style.height!, 20);
    });
  });

  testWidgets('KitButton: height from metrics, tap and keyboard', (
    WidgetTester tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      host(
        Align(
          child: KitButton(
            onPressed: () => taps++,
            label: 'Go',
            autofocus: true,
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(KitButton)).height, 40);
    await tester.tap(find.text('Go'));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(taps, 3);
  });

  testWidgets('KitButton: null onPressed disables', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(const Align(child: KitButton(onPressed: null, label: 'No'))),
    );
    expect(
      tester.getSemantics(find.byType(KitButton)),
      isSemantics(isButton: true, isEnabled: false),
    );
  });

  testWidgets('KitIconButton is square and labeled', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        Align(
          child: KitIconButton(
            onPressed: () {},
            icon: const KitIcon(KitGlyph.plus),
            semanticLabel: 'Add',
            size: KitControlSize.lg,
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(KitIconButton)), const Size(48, 48));
    expect(find.bySemanticsLabel('Add'), findsOneWidget);
  });

  testWidgets('KitToggle flips', (WidgetTester tester) async {
    bool? next;
    await tester.pumpWidget(
      host(
        Align(
          child: KitToggle(
            value: false,
            onChanged: (bool v) => next = v,
            child: const KitText('B'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('B'));
    expect(next, isTrue);
  });

  testWidgets('KitCheckbox cycles, including tristate', (
    WidgetTester tester,
  ) async {
    bool? value = false;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => host(
          KitCheckbox(
            value: value,
            tristate: true,
            label: 'All',
            onChanged: (bool? v) => setState(() => value = v),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(KitCheckbox)).height, 48);
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(value, isTrue);
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(value, isNull);
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(value, isFalse);
  });

  testWidgets('KitRadioGroup picks one value', (WidgetTester tester) async {
    String? value = 'a';
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => host(
          KitRadioGroup<String>(
            value: value,
            onChanged: (String? v) => setState(() => value = v),
            child: const Column(
              children: <Widget>[
                KitRadio<String>(value: 'a', label: 'A'),
                KitRadio<String>(value: 'b', label: 'B'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('B'));
    await tester.pump();
    expect(value, 'b');
  });

  testWidgets('KitSwitch toggles and keeps its size', (
    WidgetTester tester,
  ) async {
    bool value = false;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => host(
          Align(
            child: KitSwitch(
              value: value,
              semanticLabel: 'Wifi',
              onChanged: (bool v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );
    final Size before = tester.getSize(find.byType(KitSwitch));
    await tester.tap(find.byType(KitSwitch));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    expect(tester.getSize(find.byType(KitSwitch)), before);
  });

  testWidgets('KitSlider: tap, drag and arrow keys', (
    WidgetTester tester,
  ) async {
    double value = 0.5;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => host(
          KitSlider(
            value: value,
            divisions: 10,
            onChanged: (double v) => setState(() => value = v),
          ),
        ),
      ),
    );
    final Rect rect = tester.getRect(find.byType(KitSlider));
    await tester.tapAt(rect.centerLeft + const Offset(10, 0));
    await tester.pump();
    expect(value, 0);
    await tester.tapAt(rect.centerRight - const Offset(10, 0));
    await tester.pump();
    expect(value, 1);
    // Focus via keyboard traversal, then step down.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(value, closeTo(0.9, 1e-9));
  });

  testWidgets('KitProgress fills a fraction of its track', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(host(const KitProgress(value: 0.25)));
    await tester.pumpAndSettle();
    final Finder surfaces = find.byType(KitSurface);
    expect(tester.getSize(surfaces.last).width, 75);
  });

  testWidgets('KitInput: single and multi-line heights, typing', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        Column(
          children: <Widget>[
            KitInput(controller: controller, placeholder: 'Name'),
            const KitInput.multiline(lines: 3),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byType(KitInput).first).height, 40);
    expect(tester.getSize(find.byType(KitInput).last).height, 3 * 20 + 20);
    expect(find.text('Name'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'Ada');
    await tester.pump();
    expect(controller.text, 'Ada');
    expect(find.text('Name'), findsNothing);
  });

  testWidgets('KitSelect opens, picks and closes', (WidgetTester tester) async {
    String? value;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => host(
          KitSelect<String>(
            value: value,
            placeholder: 'Pick',
            options: const <KitOption<String>>[
              KitOption<String>(value: 'x', label: 'Ex'),
              KitOption<String>(value: 'y', label: 'Why'),
            ],
            onChanged: (String v) => setState(() => value = v),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(KitSelect<String>)).height, 40);
    await tester.tap(find.text('Pick'));
    await tester.pump();
    expect(find.text('Why'), findsOneWidget);
    await tester.tap(find.text('Why'));
    await tester.pump();
    expect(value, 'y');
    expect(find.text('Ex'), findsNothing);
  });

  testWidgets('KitTabs selects and is one control tall', (
    WidgetTester tester,
  ) async {
    String value = 'a';
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => host(
          KitTabs<String>(
            value: value,
            expand: true,
            onChanged: (String v) => setState(() => value = v),
            tabs: const <KitTab<String>>[
              KitTab<String>(value: 'a', label: 'One'),
              KitTab<String>(value: 'b', label: 'Two'),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(KitTabs<String>)).height, 40);
    await tester.tap(find.text('Two'));
    await tester.pump();
    expect(value, 'b');
  });

  testWidgets('display widgets build at their metric sizes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            KitBadge('New'),
            KitSeparator(),
            KitAvatar(initials: 'AB'),
            KitSkeleton(width: 100),
            KitAlert(title: 'Hi', description: 'There', destructive: true),
            KitCard(title: 'T', description: 'D', child: KitLabel('L')),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getSize(find.byType(KitBadge)).height, 22);
    expect(tester.getSize(find.byType(KitSeparator)).height, 1);
    expect(tester.getSize(find.byType(KitAvatar)), const Size(40, 40));
    expect(tester.getSize(find.byType(KitSkeleton)), const Size(100, 20));
    expect(find.text('There'), findsOneWidget);
    expect(find.text('T'), findsOneWidget);
  });

  testWidgets('KitTooltip shows on long press', (WidgetTester tester) async {
    await tester.pumpWidget(
      host(
        const Align(
          child: KitTooltip(message: 'Hint', child: KitText('Target')),
        ),
      ),
    );
    await tester.longPress(find.text('Target'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Hint'), findsOneWidget);
  });

  testWidgets('showKitDialog shows and dismisses', (WidgetTester tester) async {
    await tester.pumpWidget(
      host(
        Builder(
          builder: (BuildContext context) => KitButton(
            label: 'Open',
            onPressed: () => showKitDialog<void>(
              context: context,
              builder: (_) => const KitDialog(title: 'Title', description: 'D'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsNothing);
  });
}
