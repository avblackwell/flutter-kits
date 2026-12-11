import 'dart:ui' show CheckedState;

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('BrutalCheckbox toggles from its label', (
    WidgetTester tester,
  ) async {
    bool? value = false;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              BrutalCheckbox(
                value: value,
                label: const Text('Agree'),
                onChanged: (bool? v) => setState(() => value = v),
              ),
        ),
      ),
    );
    await tester.tap(find.text('Agree'));
    await tester.pump();
    expect(value, isTrue);
    await tester.tap(find.text('Agree'));
    await tester.pump();
    expect(value, isFalse);
  });

  testWidgets('tristate BrutalCheckbox cycles false, true, null', (
    WidgetTester tester,
  ) async {
    final List<bool?> seen = <bool?>[];
    bool? value = false;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              BrutalCheckbox(
                value: value,
                tristate: true,
                onChanged: (bool? v) => setState(() {
                  value = v;
                  seen.add(v);
                }),
              ),
        ),
      ),
    );
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(BrutalCheckbox));
      await tester.pump();
    }
    expect(seen, <bool?>[true, null, false]);
  });

  testWidgets('BrutalCheckbox semantics merge the label and state', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        BrutalCheckbox(
          value: true,
          label: const Text('Pickles'),
          onChanged: (_) {},
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(BrutalCheckbox)),
      matchesSemantics(
        label: 'Pickles',
        hasCheckedState: true,
        isChecked: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('BrutalSwitch flips and reports toggled', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    var on = false;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => BrutalSwitch(
            value: on,
            label: const Text('Wi-Fi'),
            onChanged: (bool v) => setState(() => on = v),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Wi-Fi'));
    await tester.pumpAndSettle();
    expect(on, isTrue);
    expect(
      tester.getSemantics(find.byType(BrutalSwitch)),
      matchesSemantics(
        label: 'Wi-Fi',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('BrutalRadio selects within a RadioGroup', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    String? value = 'a';
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              RadioGroup<String>(
                groupValue: value,
                onChanged: (String? v) => setState(() => value = v),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    BrutalRadio<String>(value: 'a', label: Text('Alpha')),
                    BrutalRadio<String>(value: 'b', label: Text('Beta')),
                    BrutalRadio<String>(
                      value: 'c',
                      label: Text('Gamma'),
                      enabled: false,
                    ),
                  ],
                ),
              ),
        ),
      ),
    );
    await tester.tap(find.text('Beta'));
    await tester.pump();
    expect(value, 'b');
    await tester.tap(find.text('Gamma'), warnIfMissed: false);
    await tester.pump();
    expect(value, 'b');
    final SemanticsNode beta = tester.getSemantics(find.text('Beta'));
    expect(beta.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
    expect(beta.flagsCollection.isChecked, CheckedState.isTrue);
    handle.dispose();
  });
}
