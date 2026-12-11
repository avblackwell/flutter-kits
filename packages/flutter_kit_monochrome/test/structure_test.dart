import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_monochrome/flutter_kit_monochrome.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('MonoTabView switches pages by tap and by arrow key', (
    WidgetTester tester,
  ) async {
    await pumpMono(
      tester,
      const SizedBox(
        width: 300,
        child: MonoTabView(
          tabs: <String>['One', 'Two'],
          children: <Widget>[Text('page 1'), Text('page 2')],
        ),
      ),
    );
    bool visible(String text) =>
        tester.widget<IndexedStack>(find.byType(IndexedStack)).index ==
        (text == 'page 1' ? 0 : 1);
    expect(visible('page 1'), isTrue);
    await tester.tap(find.text('Two'));
    await tester.pump();
    expect(visible('page 2'), isTrue);

    Focus.of(tester.element(find.text('One'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(visible('page 1'), isTrue, reason: 'wraps around from the last tab');
  });

  group('MonoMenuBar', () {
    testWidgets('opens a menu, runs an item and closes', (
      WidgetTester tester,
    ) async {
      int saved = 0;
      await pumpMono(
        tester,
        SizedBox(
          width: 600,
          child: MonoMenuBar(
            menus: <MonoMenu>[
              MonoMenu(
                label: 'File',
                entries: <MonoMenuEntry>[
                  MonoMenuItem(
                    label: 'Save',
                    shortcutLabel: 'Ctrl+S',
                    onSelected: () => saved++,
                  ),
                  const MonoMenuDivider(),
                  const MonoMenuItem(label: 'Print', onSelected: null),
                ],
              ),
              const MonoMenu(
                label: 'Edit',
                entries: <MonoMenuEntry>[
                  MonoMenuItem(label: 'Undo', onSelected: null),
                ],
              ),
            ],
          ),
        ),
      );
      expect(find.text('Save'), findsNothing);
      await tester.tap(find.text('File'));
      await tester.pump();
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Ctrl+S'), findsOneWidget);

      await tester.tap(find.text('Print'));
      await tester.pump();
      expect(
        find.text('Save'),
        findsOneWidget,
        reason: 'disabled items do nothing',
      );

      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(saved, 1);
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('Escape closes an open menu', (WidgetTester tester) async {
      await pumpMono(
        tester,
        SizedBox(
          width: 600,
          child: MonoMenuBar(
            menus: <MonoMenu>[
              MonoMenu(
                label: 'File',
                entries: <MonoMenuEntry>[
                  MonoMenuItem(label: 'Open', onSelected: () {}),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('File'));
      await tester.pump();
      expect(find.text('Open'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.text('Open'), findsNothing);
    });
  });

  testWidgets('MonoPopUpButton picks a value', (WidgetTester tester) async {
    String value = 'a';
    await pumpMono(
      tester,
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) =>
            MonoPopUpButton<String>(
              value: value,
              onChanged: (String v) => setState(() => value = v),
              items: const <MonoPopUpItem<String>>[
                MonoPopUpItem<String>(value: 'a', label: 'Alpha'),
                MonoPopUpItem<String>(value: 'b', label: 'Beta'),
              ],
            ),
      ),
    );
    await tester.tap(find.text('Alpha'));
    await tester.pump();
    await tester.tap(find.text('Beta').last);
    await tester.pump();
    expect(value, 'b');
    expect(find.text('Alpha'), findsNothing);
  });

  group('dialogs', () {
    testWidgets('showMonoAlert returns the chosen value', (
      WidgetTester tester,
    ) async {
      Future<bool?>? result;
      await pumpMono(
        tester,
        Builder(
          builder: (BuildContext context) => MonoButton.text(
            'Ask',
            onPressed: () => result = showMonoAlert<bool>(
              context: context,
              title: 'Sure?',
              message: 'Really do it?',
              actions: const <MonoAlertAction<bool>>[
                MonoAlertAction<bool>(label: 'No', value: false),
                MonoAlertAction<bool>(
                  label: 'Yes',
                  value: true,
                  isDefault: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ask'));
      await tester.pump();
      expect(find.text('Really do it?'), findsOneWidget);
      await tester.tap(find.text('Yes'));
      await tester.pump();
      expect(await result, isTrue);
      expect(find.text('Really do it?'), findsNothing);
    });

    testWidgets('Escape dismisses an alert with null', (
      WidgetTester tester,
    ) async {
      Future<bool?>? result;
      await pumpMono(
        tester,
        Builder(
          builder: (BuildContext context) => MonoButton.text(
            'Ask',
            onPressed: () => result = showMonoAlert<bool>(
              context: context,
              message: 'Hello',
              actions: const <MonoAlertAction<bool>>[
                MonoAlertAction<bool>(
                  label: 'OK',
                  value: true,
                  isDefault: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ask'));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(await result, isNull);
    });

    testWidgets('dialogs inherit a MonoTheme placed below the navigator', (
      WidgetTester tester,
    ) async {
      MonoThemeData? seen;
      await pumpMono(
        tester,
        MonoTheme(
          data: const MonoThemeData(pixel: 3),
          child: Builder(
            builder: (BuildContext context) => MonoButton.text(
              'Open',
              onPressed: () => showMonoDialog<void>(
                context: context,
                builder: (BuildContext c) {
                  seen = MonoTheme.of(c);
                  return const MonoDialog(child: Text('hi'));
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      expect(seen?.pixel, 3);
    });
  });

  group('MonoListBox', () {
    testWidgets('tap selects, arrows move, Enter activates', (
      WidgetTester tester,
    ) async {
      String? selected;
      String? opened;
      final FocusNode node = FocusNode();
      addTearDown(node.dispose);
      await pumpMono(
        tester,
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => SizedBox(
            width: 200,
            child: MonoListBox<String>(
              focusNode: node,
              items: <String>[for (int i = 0; i < 30; i++) 'Item $i'],
              labelOf: (String s) => s,
              selected: selected,
              onSelected: (String s) => setState(() => selected = s),
              onActivate: (String s) => opened = s,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Item 2'));
      await tester.pump();
      expect(selected, 'Item 2');
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(selected, 'Item 3');
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(selected, 'Item 29');
      expect(
        find.text('Item 29'),
        findsOneWidget,
        reason: 'selection is scrolled into view',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(opened, 'Item 29');
    });
  });

  testWidgets('MonoScrollbar arrow buttons scroll the content', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpMono(
      tester,
      SizedBox(
        width: 200,
        height: 120,
        child: MonoScrollbar(
          controller: controller,
          child: ListView(
            controller: controller,
            children: <Widget>[for (int i = 0; i < 40; i++) Text('Line $i')],
          ),
        ),
      ),
    );
    await tester.pump();
    final Rect bar = tester.getRect(find.byType(MonoScrollbar));
    // The down arrow sits in the bottom-right corner.
    await tester.tapAt(Offset(bar.right - 8, bar.bottom - 8));
    await tester.pump();
    expect(controller.offset, greaterThan(0));
    // Clicking the track below the thumb pages down.
    final double before = controller.offset;
    await tester.tapAt(Offset(bar.right - 8, bar.bottom - 30));
    await tester.pump();
    expect(controller.offset, greaterThan(before));
  });

  group('MonoDesktop', () {
    testWidgets('drags windows by the title bar and closes them', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      bool closed = false;
      await pumpMono(
        tester,
        SizedBox(
          width: 800,
          height: 600,
          child: MonoDesktop(
            windows: <MonoDesktopWindow>[
              MonoDesktopWindow(
                id: 'a',
                title: 'Alpha',
                initialPosition: const Offset(10, 10),
                onClose: () => closed = true,
                child: const Text('alpha body'),
              ),
              const MonoDesktopWindow(
                id: 'b',
                title: 'Beta',
                initialPosition: Offset(400, 10),
                child: Text('beta body'),
              ),
            ],
          ),
        ),
      );
      // Beta was added last, so it is active; Alpha shows no close box yet.
      expect(find.bySemanticsLabel('Close'), findsNothing);

      final Offset start = tester.getTopLeft(find.text('Alpha'));
      await tester.drag(find.text('Alpha'), const Offset(50, 30));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('Alpha')),
        start + const Offset(50, 30),
      );

      // Pressing Alpha raised it, so its close box is now there.
      await tester.tap(find.bySemanticsLabel('Close'));
      expect(closed, isTrue);
      handle.dispose();
    });

    testWidgets('desktop icons select on tap and open on double tap', (
      WidgetTester tester,
    ) async {
      int opens = 0;
      bool selected = false;
      await pumpMono(
        tester,
        SizedBox(
          width: 400,
          height: 300,
          child: MonoDesktop(
            windows: const <MonoDesktopWindow>[],
            icons: <Widget>[
              MonoDesktopIcon(
                icon: MonoIcons.trash,
                label: 'Bin',
                onSelect: () => selected = true,
                onOpen: () => opens++,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Bin'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(selected, isTrue);
      await tester.tap(find.text('Bin'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Bin'));
      await tester.pump();
      expect(opens, 1);
    });
  });
}
