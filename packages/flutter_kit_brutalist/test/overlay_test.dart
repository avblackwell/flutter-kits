import 'dart:ui' show SemanticsRole;

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  Widget menu(List<String> log) => BrutalMenuAnchor(
    menuChildren: <Widget>[
      BrutalMenuItem(label: 'Copy', onPressed: () => log.add('copy')),
      const BrutalMenuDivider(),
      const BrutalMenuItem(label: 'Disabled', onPressed: null),
    ],
    builder: (BuildContext context, MenuController c) => BrutalButton(
      onPressed: () => c.isOpen ? c.close() : c.open(),
      child: const Text('Open'),
    ),
  );

  testWidgets('BrutalMenuAnchor opens, runs an item and closes', (
    WidgetTester tester,
  ) async {
    final List<String> log = <String>[];
    await tester.pumpWidget(harness(menu(log)));
    expect(find.text('Copy'), findsNothing);
    await tester.tap(find.text('Open'));
    await tester.pump();
    expect(find.text('Copy'), findsOneWidget);
    await tester.tap(find.text('Disabled'));
    await tester.pump();
    expect(find.text('Copy'), findsOneWidget);
    await tester.tap(find.text('Copy'));
    await tester.pump();
    expect(log, <String>['copy']);
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('Escape and outside taps close the menu', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(harness(menu(<String>[])));
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text('Copy'), findsNothing);

    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.tapAt(const Offset(700, 500));
    await tester.pump();
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('menu items carry the menu item role inside a menu', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(harness(menu(<String>[])));
    await tester.tap(find.text('Open'));
    await tester.pump();
    final SemanticsNode item = tester.getSemantics(find.text('Copy'));
    expect(item.role, SemanticsRole.menuItem);
    handle.dispose();
  });

  testWidgets('BrutalDropdown shows the value and picks a new one', (
    WidgetTester tester,
  ) async {
    String? value = 'a';
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 260,
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                BrutalDropdown<String>(
                  value: value,
                  semanticLabel: 'Letter',
                  items: const <BrutalDropdownItem<String>>[
                    BrutalDropdownItem<String>(value: 'a', label: 'Alpha'),
                    BrutalDropdownItem<String>(value: 'b', label: 'Bravo'),
                  ],
                  onChanged: (String v) => setState(() => value = v),
                ),
          ),
        ),
      ),
    );
    expect(find.text('Alpha'), findsOneWidget);
    await tester.tap(find.text('Alpha'));
    await tester.pump();
    expect(find.text('Bravo'), findsOneWidget);
    await tester.tap(find.text('Bravo'));
    await tester.pump();
    expect(value, 'b');
    expect(find.text('Bravo'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);
  });

  testWidgets('showBrutalDialog returns the popped value', (
    WidgetTester tester,
  ) async {
    Future<bool?>? result;
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (BuildContext context) => BrutalButton(
            onPressed: () => result = showBrutalDialog<bool>(
              context: context,
              builder: (BuildContext context) => BrutalDialog(
                title: 'Sure?',
                content: const Text('Really.'),
                actions: <Widget>[
                  BrutalButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Yes'),
                  ),
                ],
              ),
            ),
            child: const Text('Ask'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.text('Sure?'), findsOneWidget);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
    expect(find.text('Sure?'), findsNothing);
  });

  testWidgets('the dialog close button and Escape dismiss with null', (
    WidgetTester tester,
  ) async {
    Future<void>? result;
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (BuildContext context) => BrutalButton(
            onPressed: () => result = showBrutalDialog<void>(
              context: context,
              builder: (_) => const BrutalDialog(title: 'Hi'),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Hi'), findsNothing);
    await result;

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Hi'), findsNothing);
  });

  testWidgets('dialogs keep the caller theme', (WidgetTester tester) async {
    late BrutalistThemeData inside;
    await tester.pumpWidget(
      harness(
        theme: BrutalistThemeData.dark(),
        Builder(
          builder: (BuildContext context) => BrutalButton(
            onPressed: () => showBrutalDialog<void>(
              context: context,
              builder: (BuildContext context) {
                inside = BrutalistTheme.of(context);
                return const BrutalDialog(title: 'T');
              },
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(inside, BrutalistThemeData.dark());
  });

  testWidgets('BrutalTooltip shows on long press', (WidgetTester tester) async {
    await tester.pumpWidget(
      harness(
        const BrutalTooltip(
          message: 'Hello there',
          child: ColoredBox(
            key: Key('target'),
            color: Color(0xFF000000),
            child: SizedBox.square(dimension: 48),
          ),
        ),
      ),
    );
    await tester.longPress(find.byKey(const Key('target')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Hello there'), findsOneWidget);
  });
}
