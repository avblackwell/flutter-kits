import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

enum Size3 { small, medium, large }

void main() {
  group('EinkButton', () {
    testWidgets('calls onPressed on tap and schedules no animation', (
      tester,
    ) async {
      var taps = 0;
      await pumpEink(
        tester,
        EinkButton(label: 'Open', onPressed: () => taps++),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      expect(taps, 1);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('activates with keyboard', (tester) async {
      var taps = 0;
      await pumpEink(
        tester,
        EinkButton.filled(
          label: 'Go',
          autofocus: true,
          onPressed: () => taps++,
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(taps, 2);
    });

    testWidgets('disabled button exposes disabled semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpEink(tester, const EinkButton(label: 'Nope', onPressed: null));
      expect(
        tester.getSemantics(find.byType(EinkButton)),
        matchesSemantics(
          label: 'Nope',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('meets tap target and contrast guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpEink(
        tester,
        Wrap(
          spacing: 8,
          children: <Widget>[
            EinkButton(label: 'One', onPressed: () {}),
            EinkButton.filled(label: 'Two', onPressed: () {}),
            EinkIconButton(
              glyph: EinkGlyphs.menu,
              semanticLabel: 'Menu',
              onPressed: () {},
            ),
          ],
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });

  group('EinkCheckbox', () {
    testWidgets('toggles via label tap', (tester) async {
      var value = false;
      await pumpStateful(
        tester,
        (context, setState) => EinkCheckbox(
          value: value,
          label: 'Sync',
          onChanged: (v) => setState(() => value = v!),
        ),
      );
      await tester.tap(find.text('Sync'));
      await tester.pump();
      expect(value, isTrue);
    });

    testWidgets('tristate cycles false, true, null', (tester) async {
      bool? value = false;
      final seen = <bool?>[];
      await pumpStateful(
        tester,
        (context, setState) => EinkCheckbox(
          value: value,
          tristate: true,
          label: 'All',
          onChanged: (v) => setState(() {
            value = v;
            seen.add(v);
          }),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('All'));
        await tester.pump();
      }
      expect(seen, <bool?>[true, null, false]);
    });

    testWidgets('semantics report checked state', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpEink(
        tester,
        EinkCheckbox(value: true, label: 'Done', onChanged: (_) {}),
      );
      expect(
        tester.getSemantics(find.byType(EinkCheckbox)),
        matchesSemantics(
          label: 'Done',
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );
      handle.dispose();
    });
  });

  testWidgets('EinkRadio selects within a RadioGroup', (tester) async {
    Size3? value = Size3.small;
    await pumpStateful(
      tester,
      (context, setState) => RadioGroup<Size3>(
        groupValue: value,
        onChanged: (v) => setState(() => value = v),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            EinkRadio<Size3>(value: Size3.small, label: 'Small'),
            EinkRadio<Size3>(value: Size3.medium, label: 'Medium'),
            EinkRadio<Size3>(value: Size3.large, label: 'Large'),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Large'));
    await tester.pump();
    expect(value, Size3.large);
  });

  testWidgets('EinkSwitch toggles and reports toggled semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var on = false;
    await pumpStateful(
      tester,
      (context, setState) => EinkSwitch(
        value: on,
        label: 'Wi-Fi',
        onChanged: (v) => setState(() => on = v),
      ),
    );
    await tester.tap(find.byType(EinkSwitch));
    await tester.pump();
    expect(on, isTrue);
    expect(
      tester.getSemantics(find.byType(EinkSwitch)),
      matchesSemantics(
        label: 'Wi-Fi',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });

  group('EinkSlider', () {
    testWidgets('snaps to divisions when tapped', (tester) async {
      var v = 0.0;
      await pumpStateful(
        tester,
        (context, setState) => SizedBox(
          width: 300,
          child: EinkSlider(
            value: v,
            divisions: 4,
            onChanged: (x) => setState(() => v = x),
          ),
        ),
      );
      final rect = tester.getRect(find.byType(EinkSlider));
      await tester.tapAt(Offset(rect.left + rect.width * 0.55, rect.center.dy));
      await tester.pump();
      expect(v, 0.5);
    });

    testWidgets('keyboard nudges and Home/End', (tester) async {
      var v = 50.0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpStateful(
        tester,
        (context, setState) => SizedBox(
          width: 300,
          child: EinkSlider(
            value: v,
            min: 0,
            max: 100,
            divisions: 10,
            focusNode: node,
            onChanged: (x) => setState(() => v = x),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(v, 60);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(v, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(v, 100);
    });

    testWidgets('exposes slider semantics with increase action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpEink(
        tester,
        SizedBox(
          width: 300,
          child: EinkSlider(value: 0.5, label: 'Size', onChanged: (_) {}),
        ),
      );
      final node = tester.getSemantics(find.byType(EinkSlider));
      expect(node.label, 'Size');
      expect(node.value, '50%');
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.increase),
        isTrue,
      );
      handle.dispose();
    });
  });

  group('EinkTextField', () {
    testWidgets('accepts input and shows hint only while empty', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpEink(
        tester,
        SizedBox(
          width: 300,
          child: EinkTextField(
            controller: controller,
            label: 'Title',
            hint: 'Untitled',
          ),
        ),
      );
      expect(find.text('Untitled'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Moby');
      await tester.pump();
      expect(controller.text, 'Moby');
      expect(find.text('Untitled'), findsNothing);
    });

    testWidgets('shows error text with a glyph, not colour', (tester) async {
      await pumpEink(
        tester,
        const SizedBox(
          width: 300,
          child: EinkTextField(label: 'Email', errorText: 'Required'),
        ),
      );
      expect(find.text('✕ Required'), findsOneWidget);
    });
  });

  testWidgets('EinkProgressBar semantics value', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpEink(
      tester,
      const SizedBox(
        width: 200,
        child: EinkProgressBar(value: 0.42, label: 'Sync'),
      ),
    );
    final node = tester.getSemantics(find.byType(EinkProgressBar));
    expect(node.label, 'Sync');
    expect(node.value, '42%');
    handle.dispose();
  });

  testWidgets('indeterminate progress does not animate', (tester) async {
    await pumpEink(
      tester,
      const SizedBox(width: 200, child: EinkProgressBar()),
    );
    expect(tester.binding.transientCallbackCount, 0);
  });
}
