import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_sketch/flutter_kit_sketch.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_utils.dart';

void main() {
  group('SketchButton', () {
    testWidgets('taps, exposes button semantics and meets tap target', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(SketchButton(onPressed: () => taps++, child: const Text('Go'))),
      );
      await tester.tap(find.text('Go'));
      expect(taps, 1);
      expect(
        tester.getSemantics(find.byType(SketchButton)),
        matchesSemantics(
          label: 'Go',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('disabled button ignores taps', (WidgetTester tester) async {
      await tester.pumpWidget(
        harness(const SketchButton(onPressed: null, child: Text('No'))),
      );
      await tester.tap(find.text('No'), warnIfMissed: false);
      expect(tester.takeException(), isNull);
    });

    testWidgets('activates from keyboard', (WidgetTester tester) async {
      int taps = 0;
      final FocusNode node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        harness(
          SketchButton(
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
      expect(taps, 2);
    });

    testWidgets('icon button uses tooltip as label', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          SketchIconButton(
            onPressed: () {},
            tooltip: 'Close',
            icon: const SketchIcon(SketchIcons.close),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      handle.dispose();
    });
  });

  group('SketchCheckbox', () {
    testWidgets('toggles and reports checked state', (
      WidgetTester tester,
    ) async {
      bool value = false;
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                SketchCheckbox(
                  value: value,
                  onChanged: (bool? v) => setState(() => value = v!),
                  label: const Text('Agree'),
                ),
          ),
        ),
      );
      await tester.tap(find.text('Agree'));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      final SemanticsNode node = tester.getSemantics(
        find.byType(SketchCheckbox),
      );
      expect(node.label, 'Agree');
      expect(node.flagsCollection.isChecked, CheckedState.isTrue);
      handle.dispose();
    });

    testWidgets('tristate cycles through null', (WidgetTester tester) async {
      bool? value = true;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                SketchCheckbox(
                  value: value,
                  tristate: true,
                  onChanged: (bool? v) => setState(() => value = v),
                ),
          ),
        ),
      );
      await tester.tap(find.byType(SketchCheckbox));
      await tester.pumpAndSettle();
      expect(value, isNull);
    });
  });

  testWidgets('SketchRadio selects within a RadioGroup', (
    WidgetTester tester,
  ) async {
    String? group = 'a';
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              RadioGroup<String>(
                groupValue: group,
                onChanged: (String? v) => setState(() => group = v),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SketchRadio<String>(value: 'a', label: Text('A')),
                    SketchRadio<String>(value: 'b', label: Text('B')),
                  ],
                ),
              ),
        ),
      ),
    );
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(group, 'b');
  });

  testWidgets('SketchSwitch toggles and reports toggled state', (
    WidgetTester tester,
  ) async {
    bool value = false;
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => SketchSwitch(
            value: value,
            onChanged: (bool v) => setState(() => value = v),
            label: const Text('Wi-Fi'),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(SketchSwitch));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    expect(
      tester.getSemantics(find.byType(SketchSwitch)).flagsCollection.isToggled,
      Tristate.isTrue,
    );
    handle.dispose();
  });

  group('SketchSlider', () {
    testWidgets('responds to arrow keys and snaps to divisions', (
      WidgetTester tester,
    ) async {
      double value = 2;
      final FocusNode node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) =>
                  SketchSlider(
                    focusNode: node,
                    value: value,
                    min: 0,
                    max: 4,
                    divisions: 4,
                    onChanged: (double v) => setState(() => value = v),
                  ),
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(value, 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(value, 1);
    });

    testWidgets('drags to the end', (WidgetTester tester) async {
      double value = 0;
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) =>
                  SketchSlider(
                    value: value,
                    onChanged: (double v) => setState(() => value = v),
                  ),
            ),
          ),
        ),
      );
      await tester.drag(find.byType(SketchSlider), const Offset(400, 0));
      await tester.pump();
      expect(value, 1);
    });

    testWidgets('exposes slider semantics', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            child: SketchSlider(value: 0.5, onChanged: (_) {}),
          ),
        ),
      );
      final SemanticsNode node = tester.getSemantics(find.byType(SketchSlider));
      expect(node.value, '50%');
      expect(node.flagsCollection.isSlider, isTrue);
      handle.dispose();
    });
  });

  testWidgets('SketchTextField accepts input and shows errors', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    String? changed;
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          child: SketchTextField(
            controller: controller,
            label: 'Email',
            hintText: 'you@example.com',
            errorText: 'Required',
            onChanged: (String v) => changed = v,
          ),
        ),
      ),
    );
    expect(find.text('you@example.com'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'hi@there');
    await tester.pump();
    expect(controller.text, 'hi@there');
    expect(changed, 'hi@there');
    expect(find.text('you@example.com'), findsNothing);
  });

  testWidgets('SketchTabs switches pages', (WidgetTester tester) async {
    await tester.pumpWidget(
      harness(
        const SizedBox(
          width: 400,
          child: SketchTabs(
            tabs: <Widget>[Text('One'), Text('Two')],
            children: <Widget>[Text('Page 1'), Text('Page 2')],
          ),
        ),
      ),
    );
    final IndexedStack stack = tester.widget(find.byType(IndexedStack));
    expect(stack.index, 0);
    await tester.tap(find.text('Two'));
    await tester.pump();
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 1);
  });

  testWidgets('SketchMenuAnchor opens, selects and closes', (
    WidgetTester tester,
  ) async {
    String? picked;
    await tester.pumpWidget(
      harness(
        SketchMenuAnchor(
          items: <SketchMenuItem?>[
            SketchMenuItem(
              label: 'Rename',
              onSelected: () => picked = 'Rename',
            ),
            null,
            const SketchMenuItem(label: 'Disabled', onSelected: null),
          ],
          builder: (BuildContext context, MenuController controller) =>
              SketchButton(
                onPressed: controller.open,
                child: const Text('Open'),
              ),
        ),
      ),
    );
    expect(find.text('Rename'), findsNothing);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    expect(picked, 'Rename');
    expect(find.text('Rename'), findsNothing);
  });

  testWidgets('SketchDropdown picks an option', (WidgetTester tester) async {
    String value = 'Apple';
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              SketchDropdown<String>(
                value: value,
                options: const <String>['Apple', 'Pear'],
                labelOf: (String s) => s,
                onChanged: (String v) => setState(() => value = v),
              ),
        ),
      ),
    );
    await tester.tap(find.text('Apple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pear'));
    await tester.pumpAndSettle();
    expect(value, 'Pear');
  });

  testWidgets('showSketchDialog returns the popped value', (
    WidgetTester tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (BuildContext context) => SketchButton(
            onPressed: () async {
              result = await showSketchDialog<bool>(
                context: context,
                builder: (BuildContext context) => SketchDialog(
                  title: 'Sure?',
                  content: const Text('Really'),
                  actions: SketchDialogActions.confirm(context),
                ),
              );
            },
            child: const Text('Ask'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.text('Sure?'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.text('Sure?'), findsNothing);
  });

  testWidgets('SketchListTile is selectable and tappable', (
    WidgetTester tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          child: SketchListTile(
            title: const Text('Row'),
            subtitle: const Text('Sub'),
            selected: true,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Row'));
    expect(taps, 1);
  });

  testWidgets('SketchScrollbar drags its scrollable', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          height: 300,
          child: SketchScrollbar(
            controller: controller,
            child: ListView.builder(
              controller: controller,
              itemCount: 100,
              itemBuilder: (BuildContext context, int i) =>
                  SizedBox(height: 40, child: Text('Item $i')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(controller.offset, 0);
    final Finder bar = find.byType(CustomPaint).last;
    await tester.drag(bar, const Offset(0, 100));
    await tester.pump();
    expect(controller.offset, greaterThan(0));
  });

  testWidgets('progress, spinner and decorations render', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      harness(
        const SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SketchProgressBar(value: 0.5, semanticLabel: 'Upload'),
              SketchProgressBar(),
              SketchSpinner(),
              SketchCard(child: Text('Card')),
              SketchChip(label: 'Tag', selected: true),
              SketchBadge(label: '3'),
              SketchAvatar(initials: 'AB'),
              SketchImagePlaceholder(height: 40),
              SketchHighlight('Look'),
              SketchArrow(),
              SketchStickyNote(child: Text('Note')),
              SketchDivider(),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('Upload'), findsOneWidget);
  });

  testWidgets('all icons render', (WidgetTester tester) async {
    await tester.pumpWidget(
      harness(
        Wrap(
          children: <Widget>[
            for (final SketchIcons icon in SketchIcons.values)
              SketchIcon(icon, semanticLabel: icon.name),
          ],
        ),
      ),
    );
    expect(find.byType(SketchIcon), findsNWidgets(SketchIcons.values.length));
  });

  testWidgets('SketchWindow close button works', (WidgetTester tester) async {
    bool closed = false;
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          child: SketchWindow(
            title: 'Palette',
            onClose: () => closed = true,
            child: const Text('Body'),
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Close Palette'));
    expect(closed, isTrue);
  });
}
