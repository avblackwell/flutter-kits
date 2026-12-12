import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child) => KitApp(
  theme: PlainKit.light(),
  home: Center(child: SizedBox(width: 400, height: 300, child: child)),
);

const List<String> fruits = <String>[
  'Apple',
  'Apricot',
  'Banana',
  'Blueberry',
  'Cherry',
  'Date',
  'Elderberry',
  'Fig',
];

@immutable
class Person {
  const Person(this.name, this.age);
  final String name;
  final int age;
}

const List<Person> people = <Person>[
  Person('Carol', 41),
  Person('Alice', 33),
  Person('Bob', 27),
  Person('Dave', 33),
];

Future<void> key(WidgetTester tester, LogicalKeyboardKey k) async {
  await tester.sendKeyEvent(k);
  await tester.pump();
}

Future<void> withKey(
  WidgetTester tester,
  LogicalKeyboardKey modifier,
  Future<void> Function() body,
) async {
  await tester.sendKeyDownEvent(modifier);
  await body();
  await tester.sendKeyUpEvent(modifier);
  await tester.pump();
}

void main() {
  group('KitSelectionController', () {
    test('select, toggle, range and retain', () {
      final KitSelectionController<int> s = KitSelectionController<int>();
      final List<int> order = <int>[0, 1, 2, 3, 4, 5];
      s.select(1);
      expect(s.selected, <int>{1});
      expect(s.anchor, 1);
      s.selectRange(order, 4);
      expect(s.selected, <int>{1, 2, 3, 4});
      expect(s.lead, 4);
      expect(s.anchor, 1);
      s.selectRange(order, 0, skip: (int i) => i == 0);
      expect(s.selected, <int>{1});
      s.toggle(5);
      expect(s.selected, <int>{1, 5});
      s.toggle(1);
      expect(s.selected, <int>{5});
      s.retainWhere((int i) => i != 5);
      expect(s.selected, isEmpty);
      expect(s.lead, 1);
      s.retainWhere((int i) => i != 1);
      expect(s.lead, isNull);
      expect(s.anchor, isNull);
    });
  });

  group('KitListView', () {
    testWidgets('click, shift-click and ctrl-click select', (
      WidgetTester tester,
    ) async {
      Set<String> last = <String>{};
      await tester.pumpWidget(
        host(
          KitListView<String>(
            items: fruits,
            label: (String s) => s,
            selectionMode: KitSelectionMode.multi,
            onSelectionChanged: (Set<String> s) => last = s,
          ),
        ),
      );
      await tester.tap(find.text('Apricot'));
      await tester.pump();
      expect(last, <String>{'Apricot'});

      await withKey(tester, LogicalKeyboardKey.shiftLeft, () async {
        await tester.tap(find.text('Cherry'));
        await tester.pump();
      });
      expect(last, <String>{'Apricot', 'Banana', 'Blueberry', 'Cherry'});

      await withKey(tester, LogicalKeyboardKey.controlLeft, () async {
        await tester.tap(find.text('Banana'));
        await tester.pump();
      });
      expect(last, <String>{'Apricot', 'Blueberry', 'Cherry'});
    });

    testWidgets('arrow keys, shift, home, end and select all', (
      WidgetTester tester,
    ) async {
      final KitSelectionController<String> s = KitSelectionController<String>();
      await tester.pumpWidget(
        host(
          KitListView<String>(
            items: fruits,
            label: (String s) => s,
            selectionMode: KitSelectionMode.multi,
            controller: s,
            autofocus: true,
          ),
        ),
      );
      await tester.pump();
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(s.selected, <String>{'Apple'});
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(s.selected, <String>{'Apricot'});
      await withKey(tester, LogicalKeyboardKey.shiftLeft, () async {
        await key(tester, LogicalKeyboardKey.arrowDown);
        await key(tester, LogicalKeyboardKey.arrowDown);
      });
      expect(s.selected, <String>{'Apricot', 'Banana', 'Blueberry'});
      await key(tester, LogicalKeyboardKey.end);
      expect(s.selected, <String>{'Fig'});
      await key(tester, LogicalKeyboardKey.home);
      expect(s.selected, <String>{'Apple'});
      await withKey(tester, LogicalKeyboardKey.controlLeft, () async {
        await key(tester, LogicalKeyboardKey.keyA);
      });
      expect(s.selected.length, fruits.length);
    });

    testWidgets('typing jumps to a match and repeats cycle', (
      WidgetTester tester,
    ) async {
      final KitSelectionController<String> s = KitSelectionController<String>();
      await tester.pumpWidget(
        host(
          KitListView<String>(
            items: fruits,
            label: (String s) => s,
            controller: s,
            autofocus: true,
          ),
        ),
      );
      await tester.pump();
      await key(tester, LogicalKeyboardKey.keyB);
      expect(s.selected, <String>{'Banana'});
      await key(tester, LogicalKeyboardKey.keyB);
      expect(s.selected, <String>{'Blueberry'});
      await tester.pump(const Duration(seconds: 2));
      await key(tester, LogicalKeyboardKey.keyE);
      expect(s.selected, <String>{'Elderberry'});
    });

    testWidgets('disabled items are skipped and Enter activates', (
      WidgetTester tester,
    ) async {
      final KitSelectionController<String> s = KitSelectionController<String>();
      String? activated;
      await tester.pumpWidget(
        host(
          KitListView<String>(
            items: fruits,
            label: (String s) => s,
            controller: s,
            autofocus: true,
            isDisabled: (String f) => f == 'Apricot',
            onActivate: (String f) => activated = f,
          ),
        ),
      );
      await tester.pump();
      await key(tester, LogicalKeyboardKey.arrowDown);
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(s.selected, <String>{'Banana'});
      await key(tester, LogicalKeyboardKey.enter);
      expect(activated, 'Banana');
      await tester.tap(find.text('Apricot'));
      await tester.pump();
      expect(s.selected, <String>{'Banana'});
    });

    testWidgets('builds only the rows on screen', (WidgetTester tester) async {
      await tester.pumpWidget(
        host(
          KitListView<int>(
            items: List<int>.generate(100000, (int i) => i),
            label: (int i) => 'Row $i',
          ),
        ),
      );
      expect(find.text('Row 0'), findsOneWidget);
      expect(find.text('Row 500'), findsNothing);
    });
  });

  group('KitTreeView', () {
    final Map<String, List<String>> tree = <String, List<String>>{
      'src': <String>['main.dart', 'widgets'],
      'widgets': <String>['button.dart', 'list.dart'],
      'test': <String>['all_test.dart'],
    };
    List<String> childrenOf(String n) => tree[n] ?? const <String>[];

    testWidgets('arrow keys expand, collapse and move to parent', (
      WidgetTester tester,
    ) async {
      final KitSelectionController<String> s = KitSelectionController<String>();
      await tester.pumpWidget(
        host(
          KitTreeView<String>(
            roots: const <String>['src', 'test', 'README.md'],
            childrenOf: childrenOf,
            label: (String n) => n,
            controller: s,
            autofocus: true,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('main.dart'), findsNothing);
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(s.selected, <String>{'src'});
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('main.dart'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(s.selected, <String>{'main.dart'});
      await key(tester, LogicalKeyboardKey.arrowLeft);
      expect(s.selected, <String>{'src'});
      await key(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('main.dart'), findsNothing);
    });

    testWidgets('the disclosure arrow and double-click toggle a node', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          KitTreeView<String>(
            roots: const <String>['src', 'test'],
            childrenOf: childrenOf,
            label: (String n) => n,
          ),
        ),
      );
      await tester.tap(find.byType(KitIcon).first);
      await tester.pump();
      expect(find.text('widgets'), findsOneWidget);
      final Offset at = tester.getCenter(find.text('widgets'));
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('button.dart'), findsOneWidget);
    });
  });

  group('KitTableView', () {
    List<KitTableViewColumn<Person>> columns({bool editable = false}) =>
        <KitTableViewColumn<Person>>[
          KitTableViewColumn<Person>(
            id: 'name',
            label: 'Name',
            text: (Person p) => p.name,
            sortBy: (Person p) => p.name,
            editable: editable,
          ),
          KitTableViewColumn<Person>(
            id: 'age',
            label: 'Age',
            width: 80,
            numeric: true,
            text: (Person p) => '${p.age}',
            sortBy: (Person p) => p.age,
            editable: editable,
          ),
        ];

    List<String> names(WidgetTester tester) {
      final List<Offset> at = <Offset>[
        for (final Person p in people) tester.getCenter(find.text(p.name)),
      ];
      final List<int> order = List<int>.generate(people.length, (int i) => i)
        ..sort((int a, int b) => at[a].dy.compareTo(at[b].dy));
      return <String>[for (final int i in order) people[i].name];
    }

    testWidgets('header clicks sort, stable, and shift adds a key', (
      WidgetTester tester,
    ) async {
      List<KitColumnSort> sort = <KitColumnSort>[];
      await tester.pumpWidget(
        host(
          KitTableView<Person>(
            columns: columns(),
            rows: people,
            sortMode: KitSortMode.multi,
            onSortChanged: (List<KitColumnSort> s) => sort = s,
          ),
        ),
      );
      expect(names(tester), <String>['Carol', 'Alice', 'Bob', 'Dave']);
      await tester.tap(find.text('Age'));
      await tester.pump();
      expect(names(tester), <String>['Bob', 'Alice', 'Dave', 'Carol']);
      await tester.tap(find.text('Age'));
      await tester.pump();
      expect(names(tester), <String>['Carol', 'Alice', 'Dave', 'Bob']);
      await withKey(tester, LogicalKeyboardKey.shiftLeft, () async {
        await tester.tap(find.text('Name'));
        await tester.pump();
      });
      expect(sort, const <KitColumnSort>[
        KitColumnSort('age', ascending: false),
        KitColumnSort('name'),
      ]);
      expect(names(tester), <String>['Carol', 'Alice', 'Dave', 'Bob']);
    });

    testWidgets('dragging a header divider resizes the column', (
      WidgetTester tester,
    ) async {
      double? resized;
      await tester.pumpWidget(
        host(
          KitTableView<Person>(
            columns: columns(),
            rows: people,
            onColumnResized: (String id, double w) => resized = w,
          ),
        ),
      );
      final Rect name = tester.getRect(
        find
            .ancestor(of: find.text('Name'), matching: find.byType(SizedBox))
            .first,
      );
      final TestGesture drag = await tester.startGesture(
        Offset(name.right, name.center.dy),
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveBy(const Offset(40, 0));
      await drag.moveBy(const Offset(10, 0));
      await drag.up();
      await tester.pump();
      expect(resized, isNotNull);
      expect(resized, greaterThan(160));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('F2 edits, Enter saves and Escape cancels', (
      WidgetTester tester,
    ) async {
      final List<String> edits = <String>[];
      final KitSelectionController<Person> s = KitSelectionController<Person>();
      await tester.pumpWidget(
        host(
          KitTableView<Person>(
            columns: columns(editable: true),
            rows: people,
            controller: s,
            autofocus: true,
            onCellEdited: (Person p, String id, String v) =>
                edits.add('${p.name}.$id=$v'),
          ),
        ),
      );
      await tester.pump();
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(s.selected, <Person>{people.first});
      await key(tester, LogicalKeyboardKey.f2);
      expect(find.byType(EditableText), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Caroline');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(edits, <String>['Carol.name=Caroline']);
      expect(find.byType(EditableText), findsNothing);

      await key(tester, LogicalKeyboardKey.f2);
      await tester.enterText(find.byType(EditableText), 'Nope');
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.byType(EditableText), findsNothing);
      expect(edits.length, 1);
      // The table has the keyboard again.
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(s.selected, <Person>{people[1]});
    });

    testWidgets('Tab saves and moves to the next editable cell', (
      WidgetTester tester,
    ) async {
      final List<String> edits = <String>[];
      await tester.pumpWidget(
        host(
          KitTableView<Person>(
            columns: columns(editable: true),
            rows: people,
            autofocus: true,
            onCellEdited: (Person p, String id, String v) =>
                edits.add('${p.name}.$id=$v'),
          ),
        ),
      );
      await tester.pump();
      await key(tester, LogicalKeyboardKey.arrowDown);
      await key(tester, LogicalKeyboardKey.f2);
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'Cara');
      await key(tester, LogicalKeyboardKey.tab);
      await tester.pump();
      expect(edits, <String>['Carol.name=Cara']);
      final EditableText editor = tester.widget(find.byType(EditableText));
      expect(editor.controller.text, '41');
      expect(editor.focusNode.hasFocus, isTrue);
      await tester.enterText(find.byType(EditableText), '42');
      await key(tester, LogicalKeyboardKey.escape);
      expect(edits.length, 1);
    });

    testWidgets('typing while editing does not move the selection', (
      WidgetTester tester,
    ) async {
      final KitSelectionController<Person> s = KitSelectionController<Person>();
      await tester.pumpWidget(
        host(
          KitTableView<Person>(
            columns: columns(editable: true),
            rows: people,
            controller: s,
            autofocus: true,
            onCellEdited: (_, _, _) {},
          ),
        ),
      );
      await tester.pump();
      await key(tester, LogicalKeyboardKey.arrowDown);
      await key(tester, LogicalKeyboardKey.f2);
      await tester.pump();
      await key(tester, LogicalKeyboardKey.keyB);
      expect(s.selected, <Person>{people.first});
    });
  });
}
