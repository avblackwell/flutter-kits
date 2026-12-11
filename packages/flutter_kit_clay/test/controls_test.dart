import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_clay/flutter_kit_clay.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('ClayButton', () {
    testWidgets('calls onPressed on tap and announces itself as a button', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      int taps = 0;
      await tester.pumpWidget(
        clayHost(ClayButton(onPressed: () => taps++, child: const Text('Go'))),
      );
      await tester.tap(find.text('Go'));
      expect(taps, 1);
      expect(
        tester.getSemantics(find.byType(ClayButton)),
        isSemantics(
          label: 'Go',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('does nothing when disabled', (WidgetTester tester) async {
      await tester.pumpWidget(
        clayHost(const ClayButton(onPressed: null, child: Text('No'))),
      );
      await tester.tap(find.text('No'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('activates with Enter and Space when focused', (
      WidgetTester tester,
    ) async {
      final FocusNode node = FocusNode();
      addTearDown(node.dispose);
      int taps = 0;
      await tester.pumpWidget(
        clayHost(
          ClayButton(
            focusNode: node,
            onPressed: () => taps++,
            child: const Text('Key'),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(taps, 2);
    });

    testWidgets('sinks while pressed', (WidgetTester tester) async {
      await tester.pumpWidget(
        clayHost(ClayButton(onPressed: () {}, child: const Text('Push'))),
      );
      double depth() => tester
          .widget<ClaySurface>(
            find.descendant(
              of: find.byType(ClayButton),
              matching: find.byType(ClaySurface),
            ),
          )
          .depth;
      expect(depth(), greaterThan(0));
      final TestGesture g = await tester.startGesture(
        tester.getCenter(find.text('Push')),
      );
      await tester.pump();
      expect(depth(), lessThan(0));
      await g.up();
      await tester.pumpAndSettle();
      expect(depth(), greaterThan(0));
    });

    testWidgets('icon button uses its semantic label', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        clayHost(
          ClayIconButton(
            semanticLabel: 'Add item',
            icon: const ClayGlyph(ClayGlyphs.plus),
            onPressed: () {},
          ),
        ),
      );
      expect(find.bySemanticsLabel('Add item'), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('ClayChip toggles and reports checked state', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    bool on = false;
    await tester.pumpWidget(
      clayHost(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => ClayChip(
            label: 'Calm',
            selected: on,
            onSelected: (bool v) => setState(() => on = v),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Calm'));
    await tester.pump();
    expect(on, isTrue);
    expect(
      tester.getSemantics(find.byType(ClayChip)),
      isSemantics(label: 'Calm', isChecked: true, isSelected: true),
    );
    semantics.dispose();
  });

  testWidgets('ClayCheckbox toggles from the box and from its label', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    bool value = false;
    await tester.pumpWidget(
      clayHost(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => ClayCheckbox(
            label: 'Glaze',
            value: value,
            onChanged: (bool v) => setState(() => value = v),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Glaze'));
    await tester.pump();
    expect(value, isTrue);
    expect(
      tester.getSemantics(find.byType(ClayCheckbox)),
      isSemantics(label: 'Glaze', isChecked: true, hasCheckedState: true),
    );
    await tester.tap(find.byType(ClayCheckbox));
    await tester.pump();
    expect(value, isFalse);
    semantics.dispose();
  });

  testWidgets('ClaySwitch toggles on tap and announces toggled state', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    bool value = false;
    await tester.pumpWidget(
      clayHost(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => ClaySwitch(
            label: 'Sound',
            value: value,
            onChanged: (bool v) => setState(() => value = v),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(ClaySwitch));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    expect(
      tester.getSemantics(find.byType(ClaySwitch)),
      isSemantics(label: 'Sound', isToggled: true, hasToggledState: true),
    );
    semantics.dispose();
  });

  testWidgets('ClayRadio selects through its RadioGroup', (
    WidgetTester tester,
  ) async {
    String? value = 'a';
    await tester.pumpWidget(
      clayHost(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              RadioGroup<String>(
                groupValue: value,
                onChanged: (String? v) => setState(() => value = v),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ClayRadio<String>(value: 'a', label: 'Apple'),
                    ClayRadio<String>(value: 'b', label: 'Berry'),
                    ClayRadio<String>(
                      value: 'c',
                      label: 'Cherry',
                      enabled: false,
                    ),
                  ],
                ),
              ),
        ),
      ),
    );
    await tester.tap(find.text('Berry'));
    await tester.pump();
    expect(value, 'b');
    await tester.tap(find.text('Cherry'));
    await tester.pump();
    expect(value, 'b');
  });

  group('ClaySlider', () {
    Widget slider(ValueChanged<double> onChanged, {double value = 0.5}) =>
        clayHost(
          SizedBox(
            width: 300,
            child: ClaySlider(
              semanticLabel: 'Level',
              value: value,
              divisions: 10,
              onChanged: onChanged,
            ),
          ),
        );

    testWidgets('jumps to a tapped position', (WidgetTester tester) async {
      double? got;
      await tester.pumpWidget(slider((double v) => got = v));
      final Rect r = tester.getRect(find.byType(ClaySlider));
      await tester.tapAt(Offset(r.right - 2, r.center.dy));
      expect(got, 1.0);
    });

    testWidgets('moves by one step with the arrow keys', (
      WidgetTester tester,
    ) async {
      double? got;
      await tester.pumpWidget(slider((double v) => got = v));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(got, closeTo(0.6, 1e-9));
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      expect(got, 1.0);
    });

    testWidgets('exposes slider semantics with increase and decrease', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      double? got;
      await tester.pumpWidget(slider((double v) => got = v));
      expect(
        tester.getSemantics(find.byType(ClaySlider)),
        isSemantics(
          label: 'Level',
          value: '50%',
          increasedValue: '60%',
          decreasedValue: '40%',
          isSlider: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      tester.semantics.performAction(
        find.semantics.byLabel('Level'),
        SemanticsAction.increase,
      );
      expect(got, closeTo(0.6, 1e-9));
      semantics.dispose();
    });
  });

  testWidgets('ClayTextField edits text and shows errors', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    final List<String> changes = <String>[];
    await tester.pumpWidget(
      clayHost(
        ClayTextField(
          label: 'Email',
          placeholder: 'you@example.com',
          controller: controller,
          onChanged: changes.add,
          errorText: 'Required',
        ),
      ),
    );
    expect(find.text('you@example.com'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'hi@clay.dev');
    await tester.pump();
    expect(controller.text, 'hi@clay.dev');
    expect(changes.last, 'hi@clay.dev');
    expect(find.text('you@example.com'), findsNothing);
    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(isTextField: true, label: 'Email'),
    );
    semantics.dispose();
  });

  testWidgets('ClayTextField focuses when its well is tapped', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      clayHost(const ClayTextField(placeholder: 'Type here')),
    );
    await tester.tap(find.text('Type here'));
    await tester.pump();
    final EditableTextState state = tester.state(find.byType(EditableText));
    expect(state.widget.focusNode.hasFocus, isTrue);
  });

  testWidgets('ClayTabBar reports taps and marks the selected tab', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    int index = 0;
    await tester.pumpWidget(
      clayHost(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => SizedBox(
            width: 360,
            child: ClayTabBar(
              tabs: const <ClayTab>[
                ClayTab(label: 'Day'),
                ClayTab(label: 'Week'),
              ],
              selectedIndex: index,
              onChanged: (int i) => setState(() => index = i),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    expect(index, 1);
    expect(
      find.semantics.byPredicate(
        (SemanticsNode n) =>
            n.label == 'Week, tab 2 of 2' &&
            n.flagsCollection.isSelected == Tristate.isTrue,
      ),
      findsOne,
    );
    semantics.dispose();
  });
}
