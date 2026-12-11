import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_cyberpunk/flutter_kit_cyberpunk.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

enum _Pick { a, b }

void main() {
  group('CyberButton', () {
    testWidgets('calls onPressed on tap', (WidgetTester tester) async {
      int taps = 0;
      await pumpCyber(
        tester,
        CyberButton(label: 'Go', onPressed: () => taps++),
      );
      await tester.tap(find.text('GO'));
      expect(taps, 1);
    });

    testWidgets('activates with keyboard', (WidgetTester tester) async {
      int taps = 0;
      await pumpCyber(
        tester,
        CyberButton(label: 'Go', autofocus: true, onPressed: () => taps++),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(taps, 2);
    });

    testWidgets('exposes button semantics and disabled state', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpCyber(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[CyberButton(label: 'Off', onPressed: null)],
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Off')),
        matchesSemantics(
          label: 'Off',
          isButton: true,
          hasEnabledState: true,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('meets tap target and label guidelines', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpCyber(tester, CyberButton(label: 'Go', onPressed: () {}));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });

  group('CyberCheckbox', () {
    testWidgets('toggles and reports checked semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      bool value = false;
      await pumpCyber(
        tester,
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              CyberCheckbox(
                value: value,
                label: 'Encrypt',
                onChanged: (bool v) => setState(() => value = v),
              ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Encrypt')),
        matchesSemantics(
          label: 'Encrypt',
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );
      await tester.tap(find.text('Encrypt'));
      await tester.pump();
      expect(value, isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Encrypt')),
        matchesSemantics(
          label: 'Encrypt',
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

    testWidgets('does nothing when disabled', (WidgetTester tester) async {
      await pumpCyber(
        tester,
        const CyberCheckbox(value: false, onChanged: null, label: 'Locked'),
      );
      await tester.tap(find.text('Locked'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('CyberSwitch', () {
    testWidgets('toggles and reports toggled semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      bool value = true;
      await pumpCyber(
        tester,
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => CyberSwitch(
            value: value,
            label: 'Overclock',
            onChanged: (bool v) => setState(() => value = v),
          ),
        ),
      );
      await tester.tap(find.byType(CyberSwitch));
      await tester.pumpAndSettle();
      expect(value, isFalse);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Overclock')),
        matchesSemantics(
          label: 'Overclock',
          hasToggledState: true,
          isToggled: false,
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

  group('CyberRadio', () {
    testWidgets('selects through RadioGroup', (WidgetTester tester) async {
      _Pick? picked = _Pick.a;
      await pumpCyber(
        tester,
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              RadioGroup<_Pick>(
                groupValue: picked,
                onChanged: (_Pick? v) => setState(() => picked = v),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    CyberRadio<_Pick>(value: _Pick.a, label: 'Alpha'),
                    CyberRadio<_Pick>(value: _Pick.b, label: 'Bravo'),
                  ],
                ),
              ),
        ),
      );
      await tester.tap(find.text('Bravo'));
      await tester.pump();
      expect(picked, _Pick.b);
    });

    testWidgets('is disabled without a RadioGroup', (
      WidgetTester tester,
    ) async {
      await pumpCyber(
        tester,
        const CyberRadio<_Pick>(value: _Pick.a, label: 'Alone'),
      );
      await tester.tap(find.text('Alone'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('CyberSlider', () {
    Widget slider(ValueChanged<double> onChanged, double value) => SizedBox(
      width: 200,
      child: CyberSlider(
        value: value,
        label: 'Gain',
        divisions: 10,
        autofocus: true,
        onChanged: onChanged,
      ),
    );

    testWidgets('tapping sets the value', (WidgetTester tester) async {
      double? got;
      await pumpCyber(tester, slider((double v) => got = v, 0));
      final Rect r = tester.getRect(find.byType(CyberSlider));
      await tester.tapAt(Offset(r.right - 1, r.center.dy));
      expect(got, 1);
    });

    testWidgets('arrow keys step by one division', (WidgetTester tester) async {
      double value = 0.5;
      await pumpCyber(
        tester,
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              slider((double v) => setState(() => value = v), value),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(value, closeTo(0.6, 1e-9));
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(value, 0);
    });

    testWidgets('exposes slider semantics with increase and decrease', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpCyber(tester, slider((_) {}, 0.5));
      await tester.pump();
      expect(
        tester.getSemantics(find.byType(CyberSlider)),
        matchesSemantics(
          label: 'Gain',
          value: '50%',
          increasedValue: '60%',
          decreasedValue: '40%',
          isSlider: true,
          hasEnabledState: true,
          isEnabled: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
          isFocusable: true,
          isFocused: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('CyberTextField', () {
    testWidgets('accepts text and reports label', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final TextEditingController c = TextEditingController();
      addTearDown(c.dispose);
      String? changed;
      await pumpCyber(
        tester,
        SizedBox(
          width: 300,
          child: CyberTextField(
            controller: c,
            label: 'Handle',
            hint: 'alias',
            onChanged: (String v) => changed = v,
          ),
        ),
      );
      expect(find.text('alias'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'kira');
      await tester.pump();
      expect(c.text, 'kira');
      expect(changed, 'kira');
      expect(find.text('alias'), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Handle')), findsWidgets);
      handle.dispose();
    });

    testWidgets('shows error text', (WidgetTester tester) async {
      await pumpCyber(
        tester,
        const SizedBox(
          width: 300,
          child: CyberTextField(label: 'Code', errorText: 'Bad checksum'),
        ),
      );
      expect(find.text('Bad checksum'), findsOneWidget);
    });

    testWidgets('is read only when disabled', (WidgetTester tester) async {
      final TextEditingController c = TextEditingController(text: 'fixed');
      addTearDown(c.dispose);
      await pumpCyber(
        tester,
        SizedBox(
          width: 300,
          child: CyberTextField(controller: c, enabled: false),
        ),
      );
      final EditableText e = tester.widget(find.byType(EditableText));
      expect(e.readOnly, isTrue);
    });
  });

  group('CyberTabBar', () {
    testWidgets('changes tab and marks selection', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      int index = 0;
      await pumpCyber(
        tester,
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => CyberTabBar(
            tabs: const <String>['One', 'Two'],
            selectedIndex: index,
            onChanged: (int i) => setState(() => index = i),
          ),
        ),
      );
      await tester.tap(find.text('TWO'));
      await tester.pump();
      expect(index, 1);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Two')),
        matchesSemantics(
          label: 'Two',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });
  });

  group('CyberListTile', () {
    testWidgets('taps and reports selection', (WidgetTester tester) async {
      int taps = 0;
      await pumpCyber(
        tester,
        SizedBox(
          width: 300,
          child: CyberListTile(
            title: 'Vex',
            subtitle: 'Fixer',
            selected: true,
            onTap: () => taps++,
          ),
        ),
      );
      await tester.tap(find.text('Vex'));
      expect(taps, 1);
      expect(find.text('Fixer'), findsOneWidget);
    });
  });
}
