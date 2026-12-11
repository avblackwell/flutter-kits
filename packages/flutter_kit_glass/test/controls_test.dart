import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glass/flutter_kit_glass.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_utils.dart';

enum _Fruit { apple, pear }

void main() {
  group('GlassButton', () {
    testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        glassApp(GlassButton(onPressed: () => taps++, child: const Text('Go'))),
      );
      await tester.tap(find.text('Go'));
      expect(taps, 1);
    });

    testWidgets('is a disabled button in semantics when onPressed is null', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        glassApp(const GlassButton(onPressed: null, child: Text('Nope'))),
      );
      expect(
        tester.getSemantics(find.text('Nope')),
        matchesSemantics(label: 'Nope', isButton: true, hasEnabledState: true),
      );
      handle.dispose();
    });

    testWidgets('activates from the keyboard when focused', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        glassApp(
          GlassButton(
            autofocus: true,
            onPressed: () => taps++,
            child: const Text('Go'),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(taps, 2);
    });

    testWidgets('icon button exposes its semantic label', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        glassApp(
          GlassIconButton(
            semanticLabel: 'Like',
            icon: const GlassIcon(GlassIcons.heart),
            onPressed: () {},
          ),
        ),
      );
      expect(find.bySemanticsLabel('Like'), findsOneWidget);
      handle.dispose();
    });
  });

  group('GlassCheckbox', () {
    testWidgets('toggles and reports checked state', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      bool? value = false;
      await tester.pumpWidget(
        glassApp(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                GlassCheckbox(
                  value: value,
                  label: const Text('Agree'),
                  onChanged: (bool? v) => setState(() => value = v),
                ),
          ),
        ),
      );
      // Tapping the label toggles the box too.
      await tester.tap(find.text('Agree'));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      expect(
        tester.getSemantics(find.text('Agree')),
        matchesSemantics(
          label: 'Agree',
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('tristate cycles false → true → null → false', (
      WidgetTester tester,
    ) async {
      final List<bool?> seen = <bool?>[];
      bool? value = false;
      await tester.pumpWidget(
        glassApp(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                GlassCheckbox(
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
      for (int i = 0; i < 3; i++) {
        await tester.tap(find.byType(GlassCheckbox));
        await tester.pumpAndSettle();
      }
      expect(seen, <bool?>[true, null, false]);
    });
  });

  testWidgets('GlassRadio selects through its RadioGroup', (
    WidgetTester tester,
  ) async {
    _Fruit? picked = _Fruit.apple;
    await tester.pumpWidget(
      glassApp(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              RadioGroup<_Fruit>(
                groupValue: picked,
                onChanged: (_Fruit? f) => setState(() => picked = f),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    GlassRadio<_Fruit>(
                      value: _Fruit.apple,
                      label: Text('Apple'),
                    ),
                    GlassRadio<_Fruit>(value: _Fruit.pear, label: Text('Pear')),
                  ],
                ),
              ),
        ),
      ),
    );
    await tester.tap(find.text('Pear'));
    await tester.pumpAndSettle();
    expect(picked, _Fruit.pear);
  });

  group('GlassSwitch', () {
    testWidgets('toggles on tap and drag', (WidgetTester tester) async {
      bool value = false;
      await tester.pumpWidget(
        glassApp(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                GlassSwitch(
                  value: value,
                  onChanged: (bool v) => setState(() => value = v),
                ),
          ),
        ),
      );
      await tester.tap(find.byType(GlassSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      await tester.drag(find.byType(GlassSwitch), const Offset(-60, 0));
      await tester.pumpAndSettle();
      expect(value, isFalse);
    });

    testWidgets('reports toggled semantics', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        glassApp(
          GlassSwitch(
            value: true,
            label: const Text('Wi-Fi'),
            onChanged: (_) {},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Wi-Fi')),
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
  });

  group('GlassSlider', () {
    testWidgets('arrow keys step the value', (WidgetTester tester) async {
      double value = 0.5;
      await tester.pumpWidget(
        glassApp(
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) =>
                  GlassSlider(
                    autofocus: true,
                    value: value,
                    divisions: 10,
                    onChanged: (double v) => setState(() => value = v),
                  ),
            ),
          ),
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

    testWidgets('dragging to the end reaches max', (WidgetTester tester) async {
      double value = 0;
      await tester.pumpWidget(
        glassApp(
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) =>
                  GlassSlider(
                    value: value,
                    min: 0,
                    max: 10,
                    onChanged: (double v) => setState(() => value = v),
                  ),
            ),
          ),
        ),
      );
      await tester.drag(find.byType(GlassSlider), const Offset(400, 0));
      await tester.pump();
      expect(value, 10);
    });

    testWidgets('exposes slider semantics with a formatted value', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        glassApp(
          SizedBox(
            width: 300,
            child: GlassSlider(
              value: 0.25,
              semanticLabel: 'Volume',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      final SemanticsNode node = tester.getSemantics(find.byType(GlassSlider));
      expect(node.label, 'Volume');
      expect(node.value, '25%');
      handle.dispose();
    });
  });

  group('GlassTextField', () {
    testWidgets('reports typed text and shows errors', (
      WidgetTester tester,
    ) async {
      String typed = '';
      await tester.pumpWidget(
        glassApp(
          SizedBox(
            width: 300,
            child: GlassTextField(
              label: 'Email',
              placeholder: 'you@example.com',
              errorText: 'Required',
              onChanged: (String v) => typed = v,
            ),
          ),
        ),
      );
      expect(find.text('you@example.com'), findsOneWidget);
      expect(find.text('Required'), findsOneWidget);
      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'a@b.co');
      await tester.pump();
      expect(typed, 'a@b.co');
      // The placeholder hides once there is text.
      expect(find.text('you@example.com'), findsNothing);
    });

    testWidgets('the field is labelled for screen readers', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        glassApp(
          const SizedBox(width: 300, child: GlassTextField(label: 'Name')),
        ),
      );
      final SemanticsNode node = tester.getSemantics(find.byType(EditableText));
      expect(node.getSemanticsData().flagsCollection.isTextField, isTrue);
      expect(find.bySemanticsLabel('Name'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a disabled field cannot be focused', (
      WidgetTester tester,
    ) async {
      final FocusNode node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        glassApp(
          SizedBox(
            width: 300,
            child: GlassTextField(focusNode: node, enabled: false),
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      expect(node.hasFocus, isFalse);
    });
  });

  testWidgets('GlassTabBar reports taps and marks the selected tab', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    int index = 0;
    await tester.pumpWidget(
      glassApp(
        SizedBox(
          width: 360,
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                GlassTabBar(
                  selectedIndex: index,
                  onChanged: (int i) => setState(() => index = i),
                  tabs: const <GlassTab>[
                    GlassTab(label: 'One'),
                    GlassTab(label: 'Two'),
                  ],
                ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(index, 1);
    expect(
      tester
          .getSemantics(find.text('Two'))
          .getSemanticsData()
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    handle.dispose();
  });

  testWidgets('progress indicators report their value', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      glassApp(
        const SizedBox(
          width: 200,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              GlassProgressBar(value: 0.4, semanticLabel: 'Upload'),
              GlassProgressRing(value: 0.9, semanticLabel: 'Storage'),
              // Indeterminate: must not crash and must keep animating.
              GlassProgressBar(semanticLabel: 'Loading'),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.getSemantics(find.bySemanticsLabel('Upload')).value, '40%');
    expect(tester.getSemantics(find.bySemanticsLabel('Storage')).value, '90%');
    handle.dispose();
  });
}
