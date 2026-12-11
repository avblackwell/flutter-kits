import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_monochrome/flutter_kit_monochrome.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

enum Fruit { apple, pear }

void main() {
  group('MonoButton', () {
    testWidgets('calls onPressed on tap and exposes button semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      int taps = 0;
      await pumpMono(tester, MonoButton.text('Go', onPressed: () => taps++));
      await tester.tap(find.text('Go'));
      expect(taps, 1);
      expect(
        tester.getSemantics(find.byType(MonoButton)),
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
      handle.dispose();
    });

    testWidgets('disabled button ignores taps', (WidgetTester tester) async {
      await pumpMono(tester, MonoButton.text('Nope', onPressed: null));
      await tester.tap(find.text('Nope'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('activates with the keyboard when focused', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await pumpMono(
        tester,
        MonoButton.text('Key', autofocus: true, onPressed: () => taps++),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(taps, 1);
    });
  });

  testWidgets('MonoCheckbox toggles, and cycles through mixed when tristate', (
    WidgetTester tester,
  ) async {
    bool? value = false;
    await pumpMono(
      tester,
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => MonoCheckbox(
          value: value,
          tristate: true,
          label: const Text('Box'),
          onChanged: (bool? v) => setState(() => value = v),
        ),
      ),
    );
    await tester.tap(find.text('Box'));
    await tester.pump();
    expect(value, isTrue);
    await tester.tap(find.text('Box'));
    await tester.pump();
    expect(value, isNull);
    await tester.tap(find.text('Box'));
    await tester.pump();
    expect(value, isFalse);
  });

  testWidgets('MonoRadio selects through RadioGroup', (
    WidgetTester tester,
  ) async {
    Fruit? fruit = Fruit.apple;
    await pumpMono(
      tester,
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) =>
            RadioGroup<Fruit>(
              groupValue: fruit,
              onChanged: (Fruit? f) => setState(() => fruit = f),
              child: const Column(
                children: <Widget>[
                  MonoRadio<Fruit>(value: Fruit.apple, label: Text('Apple')),
                  MonoRadio<Fruit>(value: Fruit.pear, label: Text('Pear')),
                ],
              ),
            ),
      ),
    );
    await tester.tap(find.text('Pear'));
    await tester.pump();
    expect(fruit, Fruit.pear);
  });

  testWidgets('MonoSwitch toggles and reports toggled semantics', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    bool on = false;
    await pumpMono(
      tester,
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => MonoSwitch(
          value: on,
          label: const Text('Wi-Fi'),
          onChanged: (bool v) => setState(() => on = v),
        ),
      ),
    );
    await tester.tap(find.text('Wi-Fi'));
    await tester.pumpAndSettle();
    expect(on, isTrue);
    expect(
      tester.getSemantics(find.byType(MonoSwitch)).flagsCollection.isToggled,
      isNotNull,
    );
    handle.dispose();
  });

  group('MonoSlider', () {
    testWidgets('arrow keys step by division', (WidgetTester tester) async {
      double v = 2;
      await pumpMono(
        tester,
        SizedBox(
          width: 200,
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) => MonoSlider(
              value: v,
              max: 4,
              divisions: 4,
              autofocus: true,
              onChanged: (double n) => setState(() => v = n),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(v, 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(v, 0);
    });

    testWidgets('tapping the track seeks', (WidgetTester tester) async {
      double v = 0;
      await pumpMono(
        tester,
        SizedBox(
          width: 200,
          child: MonoSlider(value: v, onChanged: (double n) => v = n),
        ),
      );
      final Rect r = tester.getRect(find.byType(MonoSlider));
      await tester.tapAt(Offset(r.right - 4, r.center.dy));
      expect(v, greaterThan(0.9));
    });

    testWidgets('exposes slider semantics with a percentage value', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpMono(
        tester,
        SizedBox(
          width: 200,
          child: MonoSlider(
            value: 0.5,
            semanticLabel: 'Vol',
            onChanged: (_) {},
          ),
        ),
      );
      final SemanticsNode node = tester.getSemantics(find.byType(MonoSlider));
      expect(node.label, 'Vol');
      expect(node.value, '50%');
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.increase),
        isTrue,
      );
      handle.dispose();
    });
  });

  testWidgets('MonoTextField edits text and hides the placeholder', (
    WidgetTester tester,
  ) async {
    final TextEditingController c = TextEditingController();
    addTearDown(c.dispose);
    String? changed;
    await pumpMono(
      tester,
      SizedBox(
        width: 200,
        child: MonoTextField(
          controller: c,
          placeholder: 'Name',
          onChanged: (String s) => changed = s,
        ),
      ),
    );
    expect(find.text('Name'), findsOneWidget);
    await tester.tap(find.byType(MonoTextField));
    await tester.enterText(find.byType(EditableText), 'Ada');
    await tester.pump();
    expect(c.text, 'Ada');
    expect(changed, 'Ada');
    expect(find.text('Name'), findsNothing);
  });

  testWidgets('disabled MonoTextField cannot take focus', (
    WidgetTester tester,
  ) async {
    final FocusNode node = FocusNode();
    addTearDown(node.dispose);
    await pumpMono(
      tester,
      SizedBox(
        width: 200,
        child: MonoTextField(focusNode: node, enabled: false),
      ),
    );
    await tester.tap(find.byType(MonoTextField));
    await tester.pump();
    expect(node.hasFocus, isFalse);
  });

  testWidgets(
    'MonoProgressBar reports its value and animates when indeterminate',
    (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpMono(
        tester,
        const SizedBox(
          width: 200,
          child: Column(
            children: <Widget>[
              MonoProgressBar(value: 0.25, semanticLabel: 'Copy'),
              MonoProgressBar(),
            ],
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(MonoProgressBar).first).value,
        '25%',
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      handle.dispose();
    },
  );
}
