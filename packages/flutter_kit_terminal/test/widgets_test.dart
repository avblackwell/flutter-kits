import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_terminal/flutter_kit_terminal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_utils.dart';

void main() {
  group('TerminalThemeData', () {
    test('presets differ and copyWith/equality work', () {
      final TerminalThemeData green = TerminalThemeData.phosphor(
        TerminalPhosphor.green,
      );
      final TerminalThemeData amber = TerminalThemeData.phosphor(
        TerminalPhosphor.amber,
      );
      expect(green, isNot(amber));
      expect(green.copyWith(), green);
      expect(
        green.copyWith(glowRadius: 0).glowShadows(green.foreground),
        isEmpty,
      );
      expect(green.hashCode, green.copyWith().hashCode);
    });

    test('lerp hits both ends', () {
      final TerminalThemeData a = TerminalThemeData.phosphor(
        TerminalPhosphor.green,
      );
      final TerminalThemeData b = TerminalThemeData.phosphor(
        TerminalPhosphor.white,
      );
      expect(TerminalThemeData.lerp(a, b, 0).foreground, a.foreground);
      expect(TerminalThemeData.lerp(a, b, 1).foreground, b.foreground);
    });

    test('foreground and dim text meet WCAG AA contrast on background', () {
      double lum(Color c) {
        double lin(double v) => v <= 0.03928
            ? v / 12.92
            : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
        return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
      }

      double ratio(Color a, Color b) {
        final double la = lum(a), lb = lum(b);
        return (la > lb ? la + 0.05 : lb + 0.05) /
            (la > lb ? lb + 0.05 : la + 0.05);
      }

      for (final TerminalPhosphor p in TerminalPhosphor.values) {
        final TerminalThemeData t = TerminalThemeData.phosphor(p);
        expect(
          ratio(t.foreground, t.background),
          greaterThan(7),
          reason: '$p fg',
        );
        expect(ratio(t.dim, t.background), greaterThan(4.5), reason: '$p dim');
        expect(
          ratio(t.background, t.foreground),
          greaterThan(4.5),
          reason: '$p inverse',
        );
      }
    });

    testWidgets('TerminalTheme.of falls back and reads the nearest theme', (
      WidgetTester tester,
    ) async {
      late TerminalThemeData seen;
      final TerminalThemeData amber = TerminalThemeData.phosphor(
        TerminalPhosphor.amber,
      );
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (BuildContext context) {
              seen = TerminalTheme.of(context);
              return const SizedBox();
            },
          ),
          theme: amber,
        ),
      );
      expect(seen, amber);
    });
  });

  group('TerminalButton', () {
    testWidgets('taps, keyboard activation and semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      int presses = 0;
      await tester.pumpWidget(
        harness(
          TerminalButton(
            label: 'Run',
            autofocus: true,
            onPressed: () => presses++,
          ),
        ),
      );
      expect(find.text('[ RUN ]'), findsOneWidget);
      await tester.tap(find.text('[ RUN ]'));
      expect(presses, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(presses, 3);
      expect(
        tester.getSemantics(find.byType(TerminalButton)),
        matchesSemantics(
          label: 'Run',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('disabled button ignores input', (WidgetTester tester) async {
      await tester.pumpWidget(
        harness(const TerminalButton(label: 'No', onPressed: null)),
      );
      await tester.tap(find.text('[ NO ]'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('primary variant uses angle brackets', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        harness(
          TerminalButton(
            label: 'ok',
            variant: TerminalButtonVariant.primary,
            onPressed: () {},
          ),
        ),
      );
      expect(find.text('< OK >'), findsOneWidget);
    });
  });

  group('Toggles', () {
    testWidgets('checkbox toggles and cycles tristate', (
      WidgetTester tester,
    ) async {
      bool? value = false;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                TerminalCheckbox(
                  label: 'Echo',
                  tristate: true,
                  value: value,
                  onChanged: (bool? v) => setState(() => value = v),
                ),
          ),
        ),
      );
      expect(find.text('[ ] Echo'), findsOneWidget);
      await tester.tap(find.byType(TerminalCheckbox));
      await tester.pump();
      expect(find.text('[X] Echo'), findsOneWidget);
      await tester.tap(find.byType(TerminalCheckbox));
      await tester.pump();
      expect(value, isNull);
      expect(find.text('[-] Echo'), findsOneWidget);
    });

    testWidgets('radio group selects and moves with arrows', (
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
                      TerminalRadio<String>(
                        value: 'a',
                        label: 'Alpha',
                        autofocus: true,
                      ),
                      TerminalRadio<String>(value: 'b', label: 'Beta'),
                    ],
                  ),
                ),
          ),
        ),
      );
      expect(find.text('(*) Alpha'), findsOneWidget);
      // Arrow keys move focus and selection together, as in RadioGroup.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(group, 'b');
      expect(find.text('(*) Beta'), findsOneWidget);
      await tester.tap(find.text('( ) Alpha'));
      await tester.pump();
      expect(group, 'a');
    });

    testWidgets('switch toggles with tap and arrows', (
      WidgetTester tester,
    ) async {
      bool value = false;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                TerminalSwitch(
                  label: 'Bell',
                  value: value,
                  autofocus: true,
                  onChanged: (bool v) => setState(() => value = v),
                ),
          ),
        ),
      );
      await tester.tap(find.byType(TerminalSwitch));
      await tester.pump();
      expect(value, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(value, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(value, isTrue);
    });
  });

  group('Meters', () {
    testWidgets('slider responds to keys and exposes slider semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      double value = 2;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                TerminalSlider(
                  label: 'Speed',
                  value: value,
                  min: 0,
                  max: 10,
                  divisions: 10,
                  autofocus: true,
                  onChanged: (double v) => setState(() => value = v),
                ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(value, 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(value, 10);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(value, 0);
      final SemanticsNode node = tester.getSemantics(
        find.byType(TerminalSlider),
      );
      expect(node.flagsCollection.isSlider, isTrue);
      expect(node.label, 'Speed');
      handle.dispose();
    });

    testWidgets('slider tap sets value from position', (
      WidgetTester tester,
    ) async {
      double value = 0;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                TerminalSlider(
                  value: value,
                  onChanged: (double v) => setState(() => value = v),
                ),
          ),
        ),
      );
      final Finder bar = find.byType(CustomPaint).last;
      await tester.tapAt(tester.getCenter(bar));
      await tester.pump();
      expect(value, closeTo(0.5, 0.1));
    });

    testWidgets(
      'progress bar shows percent; indeterminate animates without errors',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          harness(
            const Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TerminalProgressBar(value: 0.57),
                TerminalProgressBar(value: null),
                TerminalSpinner(),
              ],
            ),
          ),
        );
        expect(find.text('  57%'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('reduced motion stops spinner', (WidgetTester tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: harness(const TerminalSpinner()),
        ),
      );
      expect(find.text('*'), findsOneWidget);
    });
  });

  group('Text field', () {
    testWidgets('accepts text and submits', (WidgetTester tester) async {
      String? submitted;
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 400,
            child: TerminalTextField(
              label: 'Command',
              hintText: 'type',
              onSubmitted: (String v) => submitted = v,
            ),
          ),
        ),
      );
      expect(find.text('type'), findsOneWidget);
      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'ls -la');
      await tester.pump();
      expect(find.text('type'), findsNothing);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(submitted, 'ls -la');
    });

    testWidgets('shows error text', (WidgetTester tester) async {
      await tester.pumpWidget(
        harness(
          const SizedBox(
            width: 300,
            child: TerminalTextField(errorText: 'bad'),
          ),
        ),
      );
      expect(find.text('! bad'), findsOneWidget);
    });
  });

  group('Tabs', () {
    testWidgets('switch by tap and number keys', (WidgetTester tester) async {
      await tester.pumpWidget(
        harness(
          const SizedBox(
            width: 500,
            child: TerminalTabs(
              tabs: <TerminalTab>[
                TerminalTab(label: 'One', child: Text('page one')),
                TerminalTab(label: 'Two', child: Text('page two')),
              ],
            ),
          ),
        ),
      );
      expect(find.text('page one'), findsOneWidget);
      await tester.tap(find.text(' 2:TWO '));
      await tester.pump();
      expect(find.text('page two'), findsOneWidget);
      // Focus the tab bar from the keyboard, then jump with a number key.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
      await tester.pump();
      expect(find.text('page one'), findsOneWidget);
    });
  });

  group('Menus', () {
    testWidgets('menu bar opens, selects and closes', (
      WidgetTester tester,
    ) async {
      String? picked;
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 500,
            height: 400,
            child: TerminalMenuBar(
              menus: <TerminalMenu>[
                TerminalMenu(
                  label: 'File',
                  items: <TerminalMenuItem>[
                    TerminalMenuItem(
                      label: 'Open',
                      onSelected: () => picked = 'open',
                    ),
                    const TerminalMenuItem.divider(),
                    TerminalMenuItem(
                      label: 'Save',
                      onSelected: () => picked = 'save',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Open'), findsNothing);
      await tester.tap(find.text(' FILE '));
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
      // First item is focused; move down to Save and activate.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(picked, 'save');
      expect(find.text('Open'), findsNothing);
    });

    testWidgets('Escape closes the menu', (WidgetTester tester) async {
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            height: 300,
            child: TerminalMenuBar(
              menus: <TerminalMenu>[
                TerminalMenu(
                  label: 'Edit',
                  items: <TerminalMenuItem>[
                    TerminalMenuItem(label: 'Cut', onSelected: () {}),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text(' EDIT '));
      await tester.pumpAndSettle();
      expect(find.text('Cut'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Cut'), findsNothing);
    });

    testWidgets('dropdown picks a value', (WidgetTester tester) async {
      int value = 1;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) => SizedBox(
              width: 400,
              height: 300,
              child: Align(
                alignment: Alignment.topLeft,
                child: TerminalDropdown<int>(
                  value: value,
                  onChanged: (int v) => setState(() => value = v),
                  items: const <TerminalDropdownItem<int>>[
                    TerminalDropdownItem<int>(value: 1, label: 'One'),
                    TerminalDropdownItem<int>(value: 2, label: 'Two'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(TerminalDropdown<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();
      expect(value, 2);
    });
  });

  group('Dialogs and boxes', () {
    testWidgets('dialog opens, returns a value and inherits theme', (
      WidgetTester tester,
    ) async {
      final TerminalThemeData amber = TerminalThemeData.phosphor(
        TerminalPhosphor.amber,
      );
      bool? result;
      TerminalThemeData? inside;
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (BuildContext context) => TerminalButton(
              label: 'Open',
              onPressed: () async {
                result = await showTerminalDialog<bool>(
                  context: context,
                  builder: (BuildContext context) {
                    inside = TerminalTheme.of(context);
                    return TerminalDialog(
                      title: 'Confirm',
                      content: const Text('Sure?'),
                      actions: <Widget>[
                        TerminalButton(
                          label: 'Yes',
                          autofocus: true,
                          onPressed: () => Navigator.of(context).pop(true),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          theme: amber,
        ),
      );
      await tester.tap(find.text('[ OPEN ]'));
      await tester.pumpAndSettle();
      expect(find.text('[ CONFIRM ]'), findsOneWidget);
      expect(inside, amber);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.text('Sure?'), findsNothing);
    });

    testWidgets('Escape dismisses a dialog', (WidgetTester tester) async {
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (BuildContext context) => TerminalButton(
              label: 'Open',
              onPressed: () => showTerminalDialog<void>(
                context: context,
                builder: (_) =>
                    const TerminalDialog(title: 'Hi', content: Text('body')),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('[ OPEN ]'));
      await tester.pumpAndSettle();
      expect(find.text('body'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('body'), findsNothing);
    });

    testWidgets('window close button works', (WidgetTester tester) async {
      bool closed = false;
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            child: TerminalWindow(
              title: 'sys',
              onClose: () => closed = true,
              child: const Text('content'),
            ),
          ),
        ),
      );
      expect(find.text('[ SYS ]'), findsOneWidget);
      await tester.tap(find.text('[X]'));
      expect(closed, isTrue);
    });

    testWidgets('every border style paints', (WidgetTester tester) async {
      await tester.pumpWidget(
        harness(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final TerminalBorderStyle s
                  in TerminalBorderStyle.values) ...<Widget>[
                SizedBox(
                  width: 200,
                  child: TerminalBox(borderStyle: s, child: Text(s.name)),
                ),
                SizedBox(
                  width: 200,
                  child: TerminalDivider(borderStyle: s, label: s.name),
                ),
              ],
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Display', () {
    testWidgets('list tile activates and marks selection', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            child: TerminalListTile(
              title: 'init',
              trailing: '1%',
              selected: true,
              onTap: () => taps++,
            ),
          ),
        ),
      );
      expect(find.text('> '), findsOneWidget);
      await tester.tap(find.text('init'));
      expect(taps, 1);
    });

    testWidgets('typewriter reveals text over time and exposes full label', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      bool done = false;
      await tester.pumpWidget(
        harness(
          TerminalTypewriter(
            text: 'READY',
            characterDelay: const Duration(milliseconds: 10),
            onComplete: () => done = true,
          ),
        ),
      );
      expect(find.bySemanticsLabel('READY'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      expect(done, isTrue);
      await tester.pumpWidget(const SizedBox());
      handle.dispose();
    });

    testWidgets('CrtScreen renders and respects reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: harness(
            const SizedBox(
              width: 200,
              height: 200,
              child: CrtScreen(child: Text('hi')),
            ),
          ),
        ),
      );
      // With reduced motion the overlay is static, so the tree settles.
      await tester.pumpAndSettle();
      expect(find.text('hi'), findsOneWidget);
    });

    testWidgets('scrollbar and table build', (WidgetTester tester) async {
      final ScrollController c = ScrollController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 400,
            height: 300,
            child: Column(
              children: <Widget>[
                const TerminalTable(
                  columns: <String>['a', 'b'],
                  rows: <List<String>>[
                    <String>['1', '2'],
                  ],
                ),
                Expanded(
                  child: TerminalScrollbar(
                    controller: c,
                    child: ListView(
                      controller: c,
                      children: <Widget>[
                        for (int i = 0; i < 50; i++) Text('row $i'),
                      ],
                    ),
                  ),
                ),
                const TerminalStatusBar(
                  hints: <TerminalKeyHint>[
                    TerminalKeyHint(keyLabel: 'F1', label: 'Help'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('A'), findsOneWidget);
      expect(find.text(' Help'), findsOneWidget);
    });
  });
}
