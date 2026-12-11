import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_retro95/flutter_kit_retro95.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('Retro95Window', () {
    testWidgets('shows title and wires caption buttons', (
      WidgetTester tester,
    ) async {
      final List<String> calls = <String>[];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            height: 200,
            child: Retro95Window(
              title: 'My Window',
              onMinimize: () => calls.add('min'),
              onMaximize: () => calls.add('max'),
              onClose: () => calls.add('close'),
              child: const Text('body'),
            ),
          ),
        ),
      );
      expect(find.text('My Window'), findsOneWidget);
      expect(find.text('body'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Minimize'));
      await tester.tap(find.bySemanticsLabel('Maximize'));
      await tester.tap(find.bySemanticsLabel('Close'));
      expect(calls, <String>['min', 'max', 'close']);
    });

    testWidgets('sizes to content when height is unbounded', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 200,
            child: Retro95Window(
              title: 'Auto',
              expandBody: false,
              child: SizedBox(height: 50),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(Retro95Window)).height, lessThan(100));
    });

    testWidgets('title bar drag reports deltas', (WidgetTester tester) async {
      Offset moved = Offset.zero;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            height: 200,
            child: Retro95Window(
              title: 'Drag me',
              onTitleBarDragUpdate: (DragUpdateDetails d) => moved += d.delta,
              child: const SizedBox(),
            ),
          ),
        ),
      );
      await tester.drag(find.text('Drag me'), const Offset(40, 30));
      expect(moved.dx, greaterThan(0));
      expect(moved.dy, greaterThan(0));
    });
  });

  group('Retro95TabView', () {
    Widget tabs(ValueNotifier<int> index) => ValueListenableBuilder<int>(
      valueListenable: index,
      builder: (BuildContext context, int i, _) => SizedBox(
        width: 300,
        height: 200,
        child: Retro95TabView(
          selectedIndex: i,
          onChanged: (int v) => index.value = v,
          tabs: const <Retro95Tab>[
            Retro95Tab(label: 'One', content: Text('first page')),
            Retro95Tab(label: 'Two', content: Text('second page')),
          ],
        ),
      ),
    );

    testWidgets('tapping a tab switches page', (WidgetTester tester) async {
      final ValueNotifier<int> index = ValueNotifier<int>(0);
      addTearDown(index.dispose);
      await tester.pumpWidget(host(tabs(index)));
      expect(find.text('first page'), findsOneWidget);
      await tester.tap(find.text('Two'));
      await tester.pump();
      expect(find.text('second page'), findsOneWidget);
      expect(find.text('first page'), findsNothing);
    });

    testWidgets('arrow keys move between tabs', (WidgetTester tester) async {
      final ValueNotifier<int> index = ValueNotifier<int>(0);
      addTearDown(index.dispose);
      await tester.pumpWidget(host(tabs(index)));
      // Focus the first tab with Tab, then move right.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(index.value, 1);
    });

    testWidgets('tabs expose selected state', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final ValueNotifier<int> index = ValueNotifier<int>(1);
      addTearDown(index.dispose);
      await tester.pumpWidget(host(tabs(index)));
      expect(
        tester.getSemantics(find.text('Two')),
        isSemantics(label: 'Two', isSelected: true),
      );
      handle.dispose();
    });
  });

  group('Retro95MenuBar', () {
    testWidgets('opens a menu and runs an item', (WidgetTester tester) async {
      int opened = 0;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: Retro95MenuBar(
              children: <Widget>[
                Retro95Menu(
                  label: 'File',
                  children: <Widget>[
                    Retro95MenuItem(
                      label: 'Open',
                      shortcutLabel: 'Ctrl+O',
                      onPressed: () => opened++,
                    ),
                    const Retro95MenuDivider(),
                    const Retro95MenuItem(label: 'Disabled', onPressed: null),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Open'), findsNothing);
      await tester.tap(find.text('File'));
      await tester.pump();
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Ctrl+O'), findsOneWidget);

      await tester.tap(find.text('Disabled'));
      await tester.pump();
      expect(find.text('Open'), findsOneWidget, reason: 'still open');

      await tester.tap(find.text('Open'));
      await tester.pump();
      expect(opened, 1);
      expect(find.text('Open'), findsNothing, reason: 'menu closed');
    });

    testWidgets('Escape closes an open menu', (WidgetTester tester) async {
      await tester.pumpWidget(
        host(
          Retro95MenuBar(
            children: <Widget>[
              Retro95Menu(
                label: 'Edit',
                children: <Widget>[
                  Retro95MenuItem(label: 'Copy', onPressed: () {}),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Edit'));
      await tester.pump();
      expect(find.text('Copy'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.text('Copy'), findsNothing);
    });
  });

  group('Retro95ListBox', () {
    testWidgets('tap and arrow keys change selection', (
      WidgetTester tester,
    ) async {
      int? selected;
      final List<String> items = List<String>.generate(
        30,
        (int i) => 'Item $i',
      );
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) => SizedBox(
              width: 200,
              child: Retro95ListBox(
                items: items,
                selectedIndex: selected,
                onChanged: (int i) => setState(() => selected = i),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Item 2'));
      await tester.pump();
      expect(selected, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(selected, 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(selected, 29);
      expect(
        find.text('Item 29'),
        findsOneWidget,
        reason: 'scrolled into view',
      );
    });
  });

  testWidgets('Retro95Scrollbar arrow button scrolls its view', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 200,
          height: 150,
          child: Retro95Scrollbar(
            controller: controller,
            child: ListView(
              controller: controller,
              children: <Widget>[
                for (int i = 0; i < 50; i++)
                  SizedBox(height: 20, child: Text('$i')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final Finder down = find.byWidgetPredicate(
      (Widget w) => w is Retro95GlyphIcon && w.glyph == Retro95Glyph.arrowDown,
    );
    expect(down, findsOneWidget);
    await tester.tap(down);
    await tester.pump();
    expect(controller.offset, 16);
  });

  testWidgets('showRetro95MessageBox returns the chosen button', (
    WidgetTester tester,
  ) async {
    Retro95MessageBoxButton? result;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (BuildContext context) => Retro95Button(
            onPressed: () async {
              result = await showRetro95MessageBox(
                context: context,
                title: 'Question',
                message: 'Proceed?',
                icon: Retro95IconKind.question,
                buttons: const <Retro95MessageBoxButton>[
                  Retro95MessageBoxButton.yes,
                  Retro95MessageBoxButton.no,
                ],
              );
            },
            child: const Text('Ask'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.text('Proceed?'), findsOneWidget);
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(result, Retro95MessageBoxButton.no);
    expect(find.text('Proceed?'), findsNothing);
  });

  testWidgets('message box closes with Escape', (WidgetTester tester) async {
    Retro95MessageBoxButton? result = Retro95MessageBoxButton.ok;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (BuildContext context) => Retro95Button(
            onPressed: () async {
              result = await showRetro95MessageBox(
                context: context,
                title: 'Info',
                message: 'Hello',
              );
            },
            child: const Text('Show'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Hello'), findsNothing);
    expect(result, isNull);
  });
}
