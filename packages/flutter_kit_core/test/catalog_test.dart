import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child, {double width = 400}) => KitApp(
  theme: PlainKit.light(),
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: width, child: child),
  ),
);

void main() {
  group('menus', () {
    testWidgets('dropdown opens, selects and closes', (
      WidgetTester tester,
    ) async {
      String? picked;
      await tester.pumpWidget(
        host(
          KitDropdownMenu(
            builder: (BuildContext context, MenuController c) =>
                KitButton(onPressed: c.open, label: 'Open'),
            children: <Widget>[
              const KitMenuLabel('Account'),
              KitMenuItem(label: 'Profile', onSelected: () => picked = 'p'),
              const KitMenuSeparator(),
              KitMenuItem(
                label: 'Delete',
                destructive: true,
                onSelected: () => picked = 'd',
              ),
            ],
          ),
        ),
      );
      expect(find.text('Profile'), findsNothing);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(picked, 'd');
      expect(find.text('Profile'), findsNothing);
    });

    testWidgets('checkbox items stay open and toggle', (
      WidgetTester tester,
    ) async {
      bool value = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                KitDropdownMenu(
                  builder: (BuildContext c, MenuController m) =>
                      KitButton(onPressed: m.open, label: 'View'),
                  children: <Widget>[
                    KitMenuCheckboxItem(
                      label: 'Status bar',
                      value: value,
                      onChanged: (bool v) => setState(() => value = v),
                    ),
                  ],
                ),
          ),
        ),
      );
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Status bar'));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      expect(find.text('Status bar'), findsOneWidget);
    });

    testWidgets('submenu opens on hover', (WidgetTester tester) async {
      await tester.pumpWidget(
        host(
          KitDropdownMenu(
            builder: (BuildContext c, MenuController m) =>
                KitButton(onPressed: m.open, label: 'More'),
            children: <Widget>[
              KitSubmenu(
                label: 'Share',
                children: <Widget>[
                  KitMenuItem(label: 'Email', onSelected: () {}),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Share')));
      await tester.pumpAndSettle();
      expect(find.text('Email'), findsOneWidget);
    });

    testWidgets('context menu opens on secondary tap', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          KitContextMenu(
            children: <Widget>[KitMenuItem(label: 'Copy', onSelected: () {})],
            child: const SizedBox(height: 100, child: KitText('Area')),
          ),
        ),
      );
      await tester.tap(find.text('Area'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
    });

    testWidgets('menubar opens a menu', (WidgetTester tester) async {
      await tester.pumpWidget(
        host(
          KitMenubar(
            menus: <KitMenubarMenu>[
              KitMenubarMenu(
                label: 'File',
                children: <Widget>[
                  KitMenuItem(label: 'New', onSelected: () {}),
                ],
              ),
              KitMenubarMenu(
                label: 'Edit',
                children: <Widget>[
                  KitMenuItem(label: 'Undo', onSelected: () {}),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('File'));
      await tester.pumpAndSettle();
      expect(find.text('New'), findsOneWidget);
      expect(find.text('Undo'), findsNothing);
    });
  });

  group('command', () {
    List<KitCommandGroup> groups(List<String> log) => <KitCommandGroup>[
      KitCommandGroup(
        heading: 'Suggestions',
        items: <KitCommandItem>[
          KitCommandItem(label: 'Calendar', onSelected: () => log.add('cal')),
          KitCommandItem(
            label: 'Calculator',
            keywords: const <String>['math'],
            onSelected: () => log.add('calc'),
          ),
          KitCommandItem(label: 'Settings', onSelected: () => log.add('set')),
        ],
      ),
    ];

    testWidgets('filters, moves the highlight and runs with Enter', (
      WidgetTester tester,
    ) async {
      final List<String> log = <String>[];
      await tester.pumpWidget(host(KitCommand(groups: groups(log))));
      await tester.enterText(find.byType(EditableText), 'cal');
      await tester.pump();
      expect(find.text('Settings'), findsNothing);
      expect(find.text('Calendar'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(log, <String>['calc']);
    });

    testWidgets('matches keywords and shows the empty text', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(host(KitCommand(groups: groups(<String>[]))));
      await tester.enterText(find.byType(EditableText), 'math');
      await tester.pump();
      expect(find.text('Calculator'), findsOneWidget);
      expect(find.text('Calendar'), findsNothing);
      await tester.enterText(find.byType(EditableText), 'zzz');
      await tester.pump();
      expect(find.text('No results found.'), findsOneWidget);
    });

    testWidgets('palette closes before running the command', (
      WidgetTester tester,
    ) async {
      final List<String> log = <String>[];
      await tester.pumpWidget(
        host(
          Builder(
            builder: (BuildContext context) => KitButton(
              label: 'Palette',
              onPressed: () =>
                  showKitCommandPalette(context: context, groups: groups(log)),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Palette'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(log, <String>['set']);
      expect(find.text('Calendar'), findsNothing);
    });

    testWidgets('combobox picks an option', (WidgetTester tester) async {
      String? value;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                KitCombobox<String>(
                  value: value,
                  semanticLabel: 'Framework',
                  options: const <KitOption<String>>[
                    KitOption<String>(value: 'next', label: 'Next.js'),
                    KitOption<String>(value: 'astro', label: 'Astro'),
                  ],
                  onChanged: (String v) => setState(() => value = v),
                ),
          ),
        ),
      );
      await tester.tap(find.text('Select…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Astro'));
      await tester.pumpAndSettle();
      expect(value, 'astro');
      expect(find.text('Astro'), findsOneWidget);
    });
  });

  group('panels', () {
    testWidgets('alert dialog returns the choice', (WidgetTester tester) async {
      bool? result;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (BuildContext context) => KitButton(
              label: 'Delete',
              onPressed: () async => result = await showKitAlertDialog(
                context: context,
                title: 'Are you sure?',
                destructive: true,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure?'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('sheet opens on the chosen side and closes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (BuildContext context) => KitButton(
              label: 'Open',
              onPressed: () => showKitSheet<void>(
                context: context,
                side: KitSheetSide.end,
                builder: (BuildContext context) =>
                    const KitSheet(title: 'Edit profile', child: SizedBox()),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final Rect sheet = tester.getRect(find.byType(KitSheet));
      expect(sheet.right, 800);
      expect(sheet.width, KitMetrics.standard.sheetWidth);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Edit profile'), findsNothing);
    });

    testWidgets('toasts show and expire', (WidgetTester tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (BuildContext context) => KitButton(
              label: 'Toast',
              onPressed: () => KitToaster.show(
                context,
                title: 'Saved',
                duration: const Duration(seconds: 1),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Toast'));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('accordion opens one section at a time', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          const KitAccordion(
            items: <KitAccordionItem>[
              KitAccordionItem(title: 'One', content: KitText('First body')),
              KitAccordionItem(title: 'Two', content: KitText('Second body')),
            ],
          ),
        ),
      );
      expect(find.text('First body'), findsNothing);
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      expect(find.text('First body'), findsOneWidget);
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();
      expect(find.text('First body'), findsNothing);
      expect(find.text('Second body'), findsOneWidget);
    });
  });

  group('navigation', () {
    test('pagination collapses distant pages', () {
      List<int?> pages(int page, int count) => KitPagination(
        page: page,
        pageCount: count,
        onChanged: (_) {},
      ).visiblePages;
      expect(pages(1, 3), <int?>[1, 2, 3]);
      expect(pages(5, 10), <int?>[1, null, 4, 5, 6, null, 10]);
      expect(pages(3, 10), <int?>[1, 2, 3, 4, null, 10]);
    });

    testWidgets('breadcrumb links are tappable', (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        host(
          KitBreadcrumb(
            items: <KitBreadcrumbItem>[
              KitBreadcrumbItem(label: 'Home', onPressed: () => taps++),
              const KitBreadcrumbItem(label: 'Here'),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Home'));
      expect(taps, 1);
    });
  });

  group('data', () {
    testWidgets('data table filters, sorts, selects and pages', (
      WidgetTester tester,
    ) async {
      Set<int> selected = <int>{};
      await tester.pumpWidget(
        host(
          KitDataTable<int>(
            rows: List<int>.generate(12, (int i) => i + 1),
            pageSize: 5,
            selectable: true,
            onSelectionChanged: (Set<int> s) => selected = s,
            filter: (int row, String q) => '$row'.contains(q),
            columns: <KitDataColumn<int>>[
              KitDataColumn<int>(
                label: 'Number',
                sortBy: (int row) => row,
                cell: (int row) => KitText('n$row'),
              ),
            ],
          ),
          width: 600,
        ),
      );
      expect(find.text('n1'), findsOneWidget);
      expect(find.text('n6'), findsNothing);
      await tester.tap(find.text('2').last);
      await tester.pump();
      expect(find.text('n6'), findsOneWidget);
      await tester.tap(find.text('Number'));
      await tester.pump();
      await tester.tap(find.text('Number'));
      await tester.pump();
      expect(find.text('n12'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Select all on this page'));
      await tester.pump();
      expect(selected.length, 5);
      await tester.enterText(find.byType(EditableText), '11');
      await tester.pump();
      expect(find.text('n11'), findsOneWidget);
      expect(find.text('n12'), findsNothing);
    });

    testWidgets('calendar picks a range in two taps', (
      WidgetTester tester,
    ) async {
      KitDateRange? range;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                KitCalendar.range(
                  range: range,
                  initialMonth: DateTime(2026, 3),
                  today: DateTime(2026, 3, 1),
                  onRangeChanged: (KitDateRange r) => setState(() => range = r),
                ),
          ),
        ),
      );
      expect(find.text('March 2026'), findsOneWidget);
      await tester.tap(find.text('10').first);
      await tester.pump();
      expect(range, KitDateRange(start: DateTime(2026, 3, 10)));
      await tester.tap(find.text('14').first);
      await tester.pump();
      expect(
        range,
        KitDateRange(start: DateTime(2026, 3, 10), end: DateTime(2026, 3, 14)),
      );
    });

    testWidgets('calendar is the same height every month', (
      WidgetTester tester,
    ) async {
      Future<double> heightOf(DateTime month) async {
        await tester.pumpWidget(
          host(
            KitCalendar(
              key: ValueKey<DateTime>(month),
              selected: null,
              initialMonth: month,
              onSelected: (_) {},
            ),
          ),
        );
        return tester.getSize(find.byType(KitCalendar)).height;
      }

      final double feb = await heightOf(DateTime(2026, 2));
      final double aug = await heightOf(DateTime(2026, 8));
      expect(feb, aug);
    });

    testWidgets('date picker opens a calendar and closes on pick', (
      WidgetTester tester,
    ) async {
      DateTime? value;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                KitDatePicker(
                  value: value ?? DateTime(2026, 5, 3),
                  onChanged: (DateTime d) => setState(() => value = d),
                ),
          ),
        ),
      );
      await tester.tap(find.byType(KitDatePicker));
      await tester.pumpAndSettle();
      expect(find.byType(KitCalendar), findsOneWidget);
      await tester.tap(find.text('20').first);
      await tester.pumpAndSettle();
      expect(value, DateTime(2026, 5, 20));
      expect(find.byType(KitCalendar), findsNothing);
    });

    testWidgets('carousel moves with its buttons', (WidgetTester tester) async {
      int page = 0;
      await tester.pumpWidget(
        host(
          KitCarousel(
            height: 120,
            onPageChanged: (int p) => page = p,
            items: const <Widget>[KitText('A'), KitText('B'), KitText('C')],
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Next slide'));
      await tester.pumpAndSettle();
      expect(page, 1);
    });
  });

  group('inputs', () {
    testWidgets('OTP input fills slots and completes', (
      WidgetTester tester,
    ) async {
      String? done;
      await tester.pumpWidget(
        host(
          KitOtpInput(
            length: 4,
            groupSize: 2,
            onCompleted: (String v) => done = v,
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), '12a34');
      await tester.pump();
      expect(find.text('1'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(done, '1234');
    });

    testWidgets('toggle group is single choice by default', (
      WidgetTester tester,
    ) async {
      Set<String> values = <String>{'b'};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                KitToggleGroup<String>(
                  values: values,
                  onChanged: (Set<String> v) => setState(() => values = v),
                  items: const <KitToggleGroupItem<String>>[
                    KitToggleGroupItem<String>(value: 'b', child: KitText('B')),
                    KitToggleGroupItem<String>(value: 'i', child: KitText('I')),
                  ],
                ),
          ),
        ),
      );
      await tester.tap(find.text('I'));
      await tester.pump();
      expect(values, <String>{'i'});
    });

    testWidgets('form field validates', (WidgetTester tester) async {
      final GlobalKey<FormState> form = GlobalKey<FormState>();
      await tester.pumpWidget(
        host(
          Form(
            key: form,
            child: KitTextFormField(
              label: 'Name',
              validator: (String? v) =>
                  (v == null || v.isEmpty) ? 'Required' : null,
            ),
          ),
        ),
      );
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Ada');
      expect(form.currentState!.validate(), isTrue);
    });

    testWidgets('resizable panels move with the keyboard', (
      WidgetTester tester,
    ) async {
      List<double>? fractions;
      await tester.pumpWidget(
        host(
          SizedBox(
            height: 200,
            child: KitResizablePanels(
              onChanged: (List<double> f) => fractions = f,
              children: const <Widget>[KitText('Left'), KitText('Right')],
            ),
          ),
        ),
      );
      final double before = tester.getSize(find.text('Left')).width;
      expect(before, greaterThan(0));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(fractions, isNotNull);
      expect(fractions!.first, greaterThan(0.5));
    });

    testWidgets('scroll area keeps its gutter when content fits', (
      WidgetTester tester,
    ) async {
      Future<double> contentWidth(double height) async {
        await tester.pumpWidget(
          host(
            SizedBox(
              height: 200,
              child: KitScrollArea(
                child: SizedBox(
                  height: height,
                  child: const KitText('Body', key: ValueKey<String>('b')),
                ),
              ),
            ),
          ),
        );
        return tester.getSize(find.byKey(const ValueKey<String>('b'))).width;
      }

      expect(await contentWidth(100), await contentWidth(1000));
    });
  });

  testWidgets('kbd and link render', (WidgetTester tester) async {
    int taps = 0;
    await tester.pumpWidget(
      host(
        Row(
          children: <Widget>[
            const KitKbd('⌘K'),
            KitLink(label: 'Docs', onPressed: () => taps++),
          ],
        ),
      ),
    );
    expect(find.text('⌘K'), findsOneWidget);
    await tester.tap(find.text('Docs'));
    expect(taps, 1);
  });
}
