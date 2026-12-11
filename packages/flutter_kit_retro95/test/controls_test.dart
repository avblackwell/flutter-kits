import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_retro95/flutter_kit_retro95.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('Retro95Button', () {
    testWidgets('calls onPressed on tap', (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        host(Retro95Button(onPressed: () => taps++, child: const Text('OK'))),
      );
      await tester.tap(find.text('OK'));
      expect(taps, 1);
    });

    testWidgets('is at least the classic minimum size', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(Retro95Button(onPressed: () {}, child: const Text('OK'))),
      );
      final Size size = tester.getSize(find.byType(Retro95Button));
      expect(size.width, greaterThanOrEqualTo(75));
      expect(size.height, greaterThanOrEqualTo(23));
    });

    testWidgets('activates with the keyboard when focused', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        host(
          Retro95Button(
            autofocus: true,
            onPressed: () => taps++,
            child: const Text('OK'),
          ),
        ),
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
      await tester.pumpWidget(
        host(const Retro95Button(onPressed: null, child: Text('Nope'))),
      );
      expect(
        tester.getSemantics(find.byType(Retro95Button)),
        matchesSemantics(
          label: 'Nope',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          isFocusable: false,
        ),
      );
      handle.dispose();
    });
  });

  group('Retro95Checkbox', () {
    testWidgets('toggles via box or label', (WidgetTester tester) async {
      bool? value = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                Retro95Checkbox(
                  value: value,
                  onChanged: (bool? v) => setState(() => value = v),
                  label: const Text('Sound'),
                ),
          ),
        ),
      );
      await tester.tap(find.text('Sound'));
      await tester.pump();
      expect(value, isTrue);
      await tester.tap(find.byType(Retro95Checkbox));
      await tester.pump();
      expect(value, isFalse);
    });

    testWidgets('tristate cycles false -> true -> null -> false', (
      WidgetTester tester,
    ) async {
      final List<bool?> seen = <bool?>[];
      bool? value = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                Retro95Checkbox(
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
        await tester.tap(find.byType(Retro95Checkbox));
        await tester.pump();
      }
      expect(seen, <bool?>[true, null, false]);
    });

    testWidgets('merges label into checked semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          Retro95Checkbox(
            value: true,
            onChanged: (_) {},
            label: const Text('Autosave'),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(Retro95Checkbox)),
        matchesSemantics(
          label: 'Autosave',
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
  });

  testWidgets('Retro95Radio selects through RadioGroup', (
    WidgetTester tester,
  ) async {
    String group = 'a';
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              RadioGroup<String>(
                groupValue: group,
                onChanged: (String? v) => setState(() => group = v!),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Retro95Radio<String>(value: 'a', label: Text('A')),
                    Retro95Radio<String>(value: 'b', label: Text('B')),
                    Retro95Radio<String>(
                      value: 'c',
                      label: Text('C'),
                      enabled: false,
                    ),
                  ],
                ),
              ),
        ),
      ),
    );
    await tester.tap(find.text('B'));
    await tester.pump();
    expect(group, 'b');
    await tester.tap(find.text('C'));
    await tester.pump();
    expect(group, 'b', reason: 'disabled radios ignore taps');
  });

  group('Retro95TextField', () {
    testWidgets('edits text and hides placeholder', (
      WidgetTester tester,
    ) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 200,
            child: Retro95TextField(
              placeholder: 'Type here',
              onChanged: changes.add,
            ),
          ),
        ),
      );
      expect(find.text('Type here'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'hello');
      await tester.pump();
      expect(changes.last, 'hello');
      expect(find.text('Type here'), findsNothing);
    });

    testWidgets('disabled field is read-only', (WidgetTester tester) async {
      final TextEditingController c = TextEditingController(text: 'x');
      addTearDown(c.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 200,
            child: Retro95TextField(controller: c, enabled: false),
          ),
        ),
      );
      final EditableText editable = tester.widget(find.byType(EditableText));
      expect(editable.readOnly, isTrue);
    });
  });

  testWidgets('Retro95ProgressBar reports its value to semantics', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 200,
          child: Retro95ProgressBar(value: 0.42, semanticLabel: 'Copying'),
        ),
      ),
    );
    final SemanticsNode node = tester.getSemantics(
      find.byType(Retro95ProgressBar),
    );
    expect(node.label, 'Copying');
    expect(node.value, '42');
    handle.dispose();
  });
}
