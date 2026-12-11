import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_skeuomorphic/flutter_kit_skeuomorphic.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_harness.dart';

void main() {
  group('SkeuoButton', () {
    testWidgets('calls onPressed on tap and exposes button semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      int presses = 0;
      await tester.pumpWidget(
        harness(
          SkeuoButton(onPressed: () => presses++, child: const Text('SAVE')),
        ),
      );
      await tester.tap(find.text('SAVE'));
      expect(presses, 1);
      expect(
        tester.getSemantics(find.byType(SkeuoButton)),
        isSemantics(
          label: 'SAVE',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('is disabled when onPressed is null', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(const SkeuoButton(onPressed: null, child: Text('NOPE'))),
      );
      await tester.tap(find.text('NOPE'));
      expect(
        tester.getSemantics(find.byType(SkeuoButton)),
        isSemantics(
          label: 'NOPE',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      semantics.dispose();
    });

    testWidgets('activates with Enter when focused', (
      WidgetTester tester,
    ) async {
      int presses = 0;
      await tester.pumpWidget(
        harness(
          SkeuoButton(
            autofocus: true,
            onPressed: () => presses++,
            child: const Text('GO'),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(presses, 2);
    });
  });

  testWidgets('SkeuoCheckbox toggles from its label', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    bool value = false;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              SkeuoCheckbox(
                value: value,
                onChanged: (bool v) => setState(() => value = v),
                label: const Text('Waxed'),
              ),
        ),
      ),
    );
    await tester.tap(find.text('Waxed'));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    final SemanticsData data = tester
        .getSemantics(find.byType(SkeuoCheckbox))
        .getSemanticsData();
    expect(data.flagsCollection.isChecked, CheckedState.isTrue);
    expect(data.label, 'Waxed');
    semantics.dispose();
  });

  testWidgets('SkeuoRadio selects within a RadioGroup', (
    WidgetTester tester,
  ) async {
    int? group = 1;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              RadioGroup<int>(
                groupValue: group,
                onChanged: (int? v) => setState(() => group = v),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SkeuoRadio<int>(value: 1, label: Text('One')),
                    SkeuoRadio<int>(value: 2, label: Text('Two')),
                  ],
                ),
              ),
        ),
      ),
    );
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(group, 2);
    await tester.tap(find.byType(RawRadio<int>).first);
    await tester.pumpAndSettle();
    expect(group, 1);
  });

  testWidgets('SkeuoToggleSwitch flips and reports toggled state', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    bool on = false;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              SkeuoToggleSwitch(
                value: on,
                semanticLabel: 'Power',
                onChanged: (bool v) => setState(() => on = v),
              ),
        ),
      ),
    );
    await tester.tap(find.byType(SkeuoToggleSwitch));
    await tester.pumpAndSettle();
    expect(on, isTrue);
    final SemanticsData data = tester
        .getSemantics(find.byType(SkeuoToggleSwitch))
        .getSemanticsData();
    expect(data.flagsCollection.isToggled, Tristate.isTrue);
    expect(data.label, 'Power');
    semantics.dispose();
  });

  group('SkeuoSlider', () {
    testWidgets('responds to arrow keys and snaps to divisions', (
      WidgetTester tester,
    ) async {
      double value = 2;
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) =>
                  SkeuoSlider(
                    autofocus: true,
                    value: value,
                    max: 4,
                    divisions: 4,
                    onChanged: (double v) => setState(() => value = v),
                  ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(value, 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(value, 0);
    });

    testWidgets('dragging moves the value and semantics can increase', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      double value = 0.5;
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) =>
                  SkeuoSlider(
                    value: value,
                    semanticLabel: 'Volume',
                    onChanged: (double v) => setState(() => value = v),
                  ),
            ),
          ),
        ),
      );
      await tester.drag(find.byType(SkeuoSlider), const Offset(-500, 0));
      await tester.pump();
      expect(value, 0);
      final SemanticsNode node = tester.getSemantics(find.byType(SkeuoSlider));
      expect(node.label, 'Volume');
      expect(node.value, '0%');
      tester.semantics.performAction(
        find.semantics.byLabel('Volume'),
        SemanticsAction.increase,
      );
      await tester.pump();
      expect(value, closeTo(0.05, 1e-9));
      semantics.dispose();
    });
  });

  testWidgets('SkeuoDial turns with keys and the mouse wheel', (
    WidgetTester tester,
  ) async {
    double value = 5;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => SkeuoDial(
            autofocus: true,
            value: value,
            max: 10,
            divisions: 10,
            label: 'Tone',
            onChanged: (double v) => setState(() => value = v),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(value, 6);
    final TestPointer pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(
      pointer.hover(tester.getCenter(find.byType(CustomPaint).last)),
    );
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 20)));
    await tester.pump();
    expect(value, 5);
  });

  testWidgets('SkeuoProgressBar reports a percentage and runs indeterminate', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SkeuoProgressBar(value: 0.5, semanticLabel: 'Upload'),
            SkeuoProgressBar(semanticLabel: 'Working'),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel('Upload'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(SkeuoProgressBar).first).value,
      '50%',
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);
    semantics.dispose();
  });

  testWidgets('SkeuoGauge exposes its reading', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(const SkeuoGauge(value: 42, label: 'PSI', redline: 80)),
    );
    await tester.pumpAndSettle();
    final SemanticsNode node = tester.getSemantics(find.byType(SkeuoGauge));
    expect(node.label, 'PSI');
    expect(node.value, '42');
    semantics.dispose();
  });

  testWidgets('SkeuoTextField edits text and hides its placeholder', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    final List<String> changes = <String>[];
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          child: SkeuoTextField(
            controller: controller,
            label: 'Name',
            placeholder: 'Your name',
            onChanged: changes.add,
          ),
        ),
      ),
    );
    expect(find.text('Your name'), findsOneWidget);
    await tester.tap(find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), 'Ada');
    await tester.pump();
    expect(controller.text, 'Ada');
    expect(changes.last, 'Ada');
    expect(find.text('Your name'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Name')), findsWidgets);
  });

  testWidgets('SkeuoTabBar selects tabs with tab semantics', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    int index = 0;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => SkeuoTabBar(
            tabs: const <String>['One', 'Two'],
            selectedIndex: index,
            onChanged: (int i) => setState(() => index = i),
          ),
        ),
      ),
    );
    await tester.tap(find.text('TWO'));
    await tester.pumpAndSettle();
    expect(index, 1);
    final SemanticsData two = tester
        .getSemantics(find.text('TWO'))
        .getSemanticsData();
    expect(two.role, SemanticsRole.tab);
    expect(two.flagsCollection.isSelected, Tristate.isTrue);
    semantics.dispose();
  });

  testWidgets('SkeuoMenuAnchor opens, runs an item and closes', (
    WidgetTester tester,
  ) async {
    String? chosen;
    await tester.pumpWidget(
      harness(
        SkeuoMenuAnchor(
          menuChildren: <Widget>[
            SkeuoMenuItem(
              onPressed: () => chosen = 'open',
              child: const Text('Open'),
            ),
            const SkeuoMenuDivider(),
            const SkeuoMenuItem(onPressed: null, child: Text('Disabled')),
          ],
          builder: (BuildContext context, MenuController controller, _) =>
              SkeuoButton(
                onPressed: controller.open,
                child: const Text('FILE'),
              ),
        ),
      ),
    );
    expect(find.text('Open'), findsNothing);
    await tester.tap(find.text('FILE'));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
    await tester.tap(find.text('Disabled'));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(chosen, 'open');
    expect(find.text('Open'), findsNothing);
  });

  testWidgets('SkeuoMenuAnchor closes on Escape', (WidgetTester tester) async {
    await tester.pumpWidget(
      harness(
        SkeuoMenuAnchor(
          menuChildren: <Widget>[
            SkeuoMenuItem(
              autofocus: true,
              onPressed: () {},
              child: const Text('Item'),
            ),
          ],
          builder: (BuildContext context, MenuController controller, _) =>
              SkeuoButton(onPressed: controller.open, child: const Text('M')),
        ),
      ),
    );
    await tester.tap(find.text('M'));
    await tester.pumpAndSettle();
    expect(find.text('Item'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Item'), findsNothing);
  });

  testWidgets('SkeuoDropdown shows and changes the selection', (
    WidgetTester tester,
  ) async {
    String value = 'a';
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              SkeuoDropdown<String>(
                value: value,
                items: const <SkeuoDropdownItem<String>>[
                  SkeuoDropdownItem<String>(value: 'a', label: 'Alpha'),
                  SkeuoDropdownItem<String>(value: 'b', label: 'Beta'),
                ],
                onChanged: (String v) => setState(() => value = v),
              ),
        ),
      ),
    );
    expect(find.text('Alpha'), findsOneWidget);
    await tester.tap(find.text('Alpha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(value, 'b');
    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);
  });

  testWidgets('showSkeuoDialog returns the popped value and keeps the theme', (
    WidgetTester tester,
  ) async {
    bool? result;
    SkeuoThemeData? dialogTheme;
    await tester.pumpWidget(
      harness(
        theme: const SkeuoThemeData.ebony(),
        Builder(
          builder: (BuildContext context) => SkeuoButton(
            onPressed: () async {
              result = await showSkeuoDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  dialogTheme = SkeuoTheme.of(context);
                  return SkeuoDialog(
                    title: 'Seal?',
                    content: const Text('Body'),
                    actions: <Widget>[
                      SkeuoButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('YES'),
                      ),
                    ],
                  );
                },
              );
            },
            child: const Text('OPEN'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    expect(find.text('Seal?'), findsOneWidget);
    expect(dialogTheme, const SkeuoThemeData.ebony());
    await tester.tap(find.text('YES'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.text('Seal?'), findsNothing);
  });

  testWidgets('SkeuoListTile reports selection and handles taps', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    int taps = 0;
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          child: SkeuoListTile(
            selected: true,
            title: const Text('Compass'),
            subtitle: const Text('Brass'),
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Compass'));
    expect(taps, 1);
    final SemanticsData data = tester
        .getSemantics(find.byType(SkeuoListTile))
        .getSemanticsData();
    expect(data.flagsCollection.isSelected, Tristate.isTrue);
    expect(data.flagsCollection.isButton, isTrue);
    semantics.dispose();
  });

  testWidgets('SkeuoScrollbar thumb drag scrolls the list', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          height: 300,
          child: SkeuoScrollbar(
            controller: controller,
            child: ListView.builder(
              controller: controller,
              itemCount: 50,
              itemExtent: 40,
              itemBuilder: (BuildContext context, int i) => Text('Row $i'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final Rect box = tester.getRect(find.byType(SkeuoScrollbar));
    // Drag the thumb, which starts at the top of the groove.
    await tester.dragFrom(
      Offset(box.right - 7, box.top + 10),
      const Offset(0, 100),
    );
    await tester.pump();
    expect(controller.offset, greaterThan(0));
    final double afterDrag = controller.offset;
    // Clicking the groove below the thumb pages down.
    await tester.tapAt(Offset(box.right - 7, box.bottom - 5));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(afterDrag));
  });

  testWidgets('Decorative surfaces paint under both presets', (
    WidgetTester tester,
  ) async {
    for (final SkeuoThemeData theme in const <SkeuoThemeData>[
      SkeuoThemeData.saddle(),
      SkeuoThemeData.ebony(),
    ]) {
      await tester.pumpWidget(
        harness(
          theme: theme,
          const SkeuoDesk(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SkeuoLeather(child: Text('Leather')),
                SkeuoPaper(ruleSpacing: 20, marginLine: 20, child: Text('P')),
                SkeuoMetalPlate(brass: true, child: Text('Plate')),
                SkeuoLamp(on: true, semanticLabel: 'Lamp'),
                SkeuoEngravedText('Engraved'),
                SkeuoIcon(SkeuoGlyph.star, semanticLabel: 'Star'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Leather'), findsOneWidget);
    }
  });
}
