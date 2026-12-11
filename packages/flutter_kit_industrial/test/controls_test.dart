import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('RockerSwitch toggles on tap and keyboard, exposes toggled', (
    WidgetTester tester,
  ) async {
    bool value = false;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => RockerSwitch(
            value: value,
            label: 'Main power',
            onChanged: (bool v) => setState(() => value = v),
          ),
        ),
      ),
    );
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byType(RockerSwitch)),
      isSemantics(
        label: 'Main power',
        isToggled: false,
        hasToggledState: true,
        hasTapAction: true,
        isFocusable: true,
      ),
    );
    await tester.tap(find.byType(RockerSwitch));
    await tester.pump();
    expect(value, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(value, isFalse);
    handle.dispose();
  });

  testWidgets('disabled RockerSwitch ignores taps', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(const RockerSwitch(value: false, onChanged: null)),
    );
    await tester.tap(find.byType(RockerSwitch));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('IndustrialButton calls onPressed and is a labelled button', (
    WidgetTester tester,
  ) async {
    int presses = 0;
    await tester.pumpWidget(
      host(IndustrialButton(onPressed: () => presses++, label: 'Apply')),
    );
    final SemanticsHandle handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Apply'), findsOneWidget);
    await tester.tap(find.byType(IndustrialButton));
    expect(presses, 1);
    handle.dispose();
  });

  testWidgets('EmergencyStopButton latches and requests release', (
    WidgetTester tester,
  ) async {
    bool engaged = false;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              EmergencyStopButton(
                engaged: engaged,
                onChanged: (bool v) => setState(() => engaged = v),
              ),
        ),
      ),
    );
    await tester.tap(find.byType(EmergencyStopButton));
    await tester.pump();
    expect(engaged, isTrue);
    expect(find.textContaining('LATCHED'), findsOneWidget);
    await tester.tap(find.byType(EmergencyStopButton));
    await tester.pump();
    expect(engaged, isFalse);
  });

  testWidgets('IndustrialCheckbox cycles through tristate values', (
    WidgetTester tester,
  ) async {
    bool? value = false;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              IndustrialCheckbox(
                value: value,
                tristate: true,
                label: 'All',
                onChanged: (bool? v) => setState(() => value = v),
              ),
        ),
      ),
    );
    await tester.tap(find.byType(IndustrialCheckbox));
    await tester.pump();
    expect(value, isTrue);
    await tester.tap(find.byType(IndustrialCheckbox));
    await tester.pump();
    expect(value, isNull);
    await tester.tap(find.byType(IndustrialCheckbox));
    await tester.pump();
    expect(value, isFalse);
  });

  testWidgets('IndustrialRadioGroup selects and marks options as checked', (
    WidgetTester tester,
  ) async {
    String value = 'a';
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              IndustrialRadioGroup<String>(
                value: value,
                onChanged: (String v) => setState(() => value = v),
                options: const <IndustrialRadioOption<String>>[
                  IndustrialRadioOption<String>(value: 'a', label: 'Alpha'),
                  IndustrialRadioOption<String>(value: 'b', label: 'Bravo'),
                  IndustrialRadioOption<String>(
                    value: 'c',
                    label: 'Charlie',
                    enabled: false,
                  ),
                ],
              ),
        ),
      ),
    );
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.tap(find.text('Bravo'));
    await tester.pump();
    expect(value, 'b');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Bravo')),
      isSemantics(
        label: 'Bravo',
        isChecked: true,
        hasCheckedState: true,
        isInMutuallyExclusiveGroup: true,
        isFocusable: true,
        hasTapAction: true,
        isEnabled: true,
        hasEnabledState: true,
      ),
    );
    await tester.tap(find.text('Charlie'));
    await tester.pump();
    expect(value, 'b');
    handle.dispose();
  });

  testWidgets('SelectorSwitch cycles on tap and steps with arrow keys', (
    WidgetTester tester,
  ) async {
    int value = 0;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              SelectorSwitch<int>(
                label: 'Mode',
                value: value,
                onChanged: (int v) => setState(() => value = v),
                positions: const <SelectorPosition<int>>[
                  SelectorPosition<int>(value: 0, label: 'Hand'),
                  SelectorPosition<int>(value: 1, label: 'Off'),
                  SelectorPosition<int>(value: 2, label: 'Auto'),
                ],
              ),
        ),
      ),
    );
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.tap(find.byType(SelectorSwitch<int>));
    await tester.pumpAndSettle();
    expect(value, 1);
    expect(
      tester.getSemantics(find.byType(SelectorSwitch<int>)),
      isSemantics(
        label: 'Mode',
        value: 'Off',
        increasedValue: 'Auto',
        decreasedValue: 'Hand',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
        hasTapAction: true,
        isFocusable: true,
        isEnabled: true,
        hasEnabledState: true,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(value, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(value, 2, reason: 'clamped at last position');
    handle.dispose();
  });

  testWidgets(
    'IndustrialSlider snaps, responds to keys and semantics actions',
    (WidgetTester tester) async {
      double value = 50;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) =>
                  IndustrialSlider(
                    label: 'Damper',
                    value: value,
                    divisions: 10,
                    unit: '%',
                    onChanged: (double v) => setState(() => value = v),
                  ),
            ),
          ),
        ),
      );
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(value, 60);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(value, 100);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(value, 0);

      final SemanticsNode node = tester.getSemantics(
        find.byType(IndustrialSlider),
      );
      expect(node.value, '0 %');
      tester.semantics.increase(find.semantics.byLabel('Damper'));
      await tester.pump();
      expect(value, 10);

      // Tap near the right end jumps there.
      final Rect r = tester.getRect(find.byType(CustomPaint).last);
      await tester.tapAt(Offset(r.right - 2, r.center.dy));
      await tester.pump();
      expect(value, 100);
      handle.dispose();
    },
  );

  testWidgets('IndustrialTextField edits, submits and shows errors', (
    WidgetTester tester,
  ) async {
    String? changed;
    String? submitted;
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 300,
          child: IndustrialTextField(
            label: 'Setpoint',
            unit: 'bar',
            hint: 'Enter value',
            errorText: 'Out of range',
            onChanged: (String v) => changed = v,
            onSubmitted: (String v) => submitted = v,
          ),
        ),
      ),
    );
    expect(find.text('Enter value'), findsOneWidget);
    expect(find.text('Out of range'), findsOneWidget);
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), '12.5');
    await tester.pump();
    expect(changed, '12.5');
    expect(find.text('Enter value'), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, '12.5');
  });

  testWidgets('IndustrialTabBar selects tabs and moves with arrows', (
    WidgetTester tester,
  ) async {
    int index = 0;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              IndustrialTabBar(
                tabs: const <String>['One', 'Two', 'Three'],
                selectedIndex: index,
                onSelected: (int i) => setState(() => index = i),
              ),
        ),
      ),
    );
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.tap(find.text('THREE'));
    await tester.pump();
    expect(index, 2);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Three')),
      isSemantics(isSelected: true),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(index, 1);
    handle.dispose();
  });
}
