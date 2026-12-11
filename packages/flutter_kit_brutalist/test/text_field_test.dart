import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('BrutalTextField reports edits and hides the hint', (
    WidgetTester tester,
  ) async {
    String? changed;
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          child: BrutalTextField(
            label: 'Name',
            hintText: 'Your name',
            onChanged: (String v) => changed = v,
          ),
        ),
      ),
    );
    expect(find.text('Your name'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Ada');
    await tester.pump();
    expect(changed, 'Ada');
    expect(find.text('Your name'), findsNothing);
  });

  testWidgets('tapping the box focuses the field', (WidgetTester tester) async {
    await tester.pumpWidget(
      harness(const SizedBox(width: 300, child: BrutalTextField(label: 'X'))),
    );
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    final EditableTextState state = tester.state(find.byType(EditableText));
    expect(state.widget.focusNode.hasFocus, isTrue);
  });

  testWidgets('errorText replaces helperText', (WidgetTester tester) async {
    Widget build(String? error) => harness(
      SizedBox(
        width: 300,
        child: BrutalTextField(
          label: 'Email',
          helperText: 'We never share it.',
          errorText: error,
        ),
      ),
    );
    await tester.pumpWidget(build(null));
    expect(find.text('We never share it.'), findsOneWidget);
    await tester.pumpWidget(build('Required'));
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('We never share it.'), findsNothing);
  });

  testWidgets('maxLength limits input and shows a counter', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      harness(const SizedBox(width: 300, child: BrutalTextField(maxLength: 3))),
    );
    await tester.enterText(find.byType(EditableText), 'abcdef');
    await tester.pump();
    final EditableTextState state = tester.state(find.byType(EditableText));
    expect(state.textEditingValue.text, 'abc');
    expect(find.text('3/3'), findsOneWidget);
  });

  testWidgets('the label names the text field for screen readers', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        const SizedBox(width: 300, child: BrutalTextField(label: 'City')),
      ),
    );
    final SemanticsNode node = tester.getSemantics(find.byType(EditableText));
    expect(node.label, contains('City'));
    expect(node.flagsCollection.isTextField, isTrue);
    handle.dispose();
  });

  testWidgets('a disabled field cannot be edited', (WidgetTester tester) async {
    await tester.pumpWidget(
      harness(
        const SizedBox(width: 300, child: BrutalTextField(enabled: false)),
      ),
    );
    final EditableText editable = tester.widget(find.byType(EditableText));
    expect(editable.readOnly, isTrue);
  });
}
