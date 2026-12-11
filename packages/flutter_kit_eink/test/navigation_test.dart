import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('EinkTabs shows only the selected page', (tester) async {
    await pumpEink(
      tester,
      const EinkTabs(
        tabs: <String>['Contents', 'Notes'],
        children: <Widget>[Text('Chapter one'), Text('No notes')],
      ),
    );
    expect(find.text('Chapter one'), findsOneWidget);
    await tester.tap(find.text('Notes'));
    await tester.pump();
    expect(find.text('No notes'), findsOneWidget);
    expect(find.text('Chapter one'), findsNothing);
  });

  testWidgets('EinkMenuAnchor opens, selects and closes', (tester) async {
    String? chosen;
    await pumpEink(
      tester,
      EinkMenuAnchor(
        menuChildren: <Widget>[
          EinkMenuItem(label: 'Copy', onPressed: () => chosen = 'copy'),
          const EinkMenuDivider(),
          EinkMenuItem(label: 'Delete', onPressed: () => chosen = 'delete'),
        ],
        builder: (context, controller) =>
            EinkButton(label: 'Edit', onPressed: controller.open),
      ),
    );
    expect(find.text('Copy'), findsNothing);
    await tester.tap(find.text('Edit'));
    await tester.pump();
    expect(find.text('Copy'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pump();
    expect(chosen, 'delete');
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('EinkMenuAnchor closes on Escape', (tester) async {
    await pumpEink(
      tester,
      EinkMenuAnchor(
        menuChildren: <Widget>[EinkMenuItem(label: 'Copy', onPressed: () {})],
        builder: (context, controller) =>
            EinkButton(label: 'Edit', onPressed: controller.open),
      ),
    );
    await tester.tap(find.text('Edit'));
    await tester.pump();
    expect(find.text('Copy'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('EinkMenuAnchor supports arrow keys and Enter', (tester) async {
    String? chosen;
    await pumpEink(
      tester,
      EinkMenuAnchor(
        menuChildren: <Widget>[
          EinkMenuItem(label: 'Copy', onPressed: () => chosen = 'copy'),
          EinkMenuItem(label: 'Paste', onPressed: () => chosen = 'paste'),
        ],
        builder: (context, controller) =>
            EinkButton(label: 'Edit', onPressed: controller.open),
      ),
    );
    await tester.tap(find.text('Edit'));
    await tester.pump();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(chosen, 'paste');
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('EinkSelect picks an option', (tester) async {
    String? value;
    await pumpStateful(
      tester,
      (context, setState) => SizedBox(
        width: 260,
        child: EinkSelect<String>(
          label: 'Font',
          value: value,
          options: const <EinkSelectOption<String>>[
            EinkSelectOption(value: 'serif', label: 'Serif'),
            EinkSelectOption(value: 'mono', label: 'Mono'),
          ],
          onChanged: (v) => setState(() => value = v),
        ),
      ),
    );
    expect(find.text('Choose…'), findsOneWidget);
    await tester.tap(find.text('Choose…'));
    await tester.pump();
    await tester.tap(find.text('Mono'));
    await tester.pump();
    expect(value, 'mono');
    expect(find.text('Mono'), findsOneWidget);
  });

  testWidgets('showEinkConfirm returns the choice with no transition', (
    tester,
  ) async {
    bool? result;
    await pumpEink(
      tester,
      Builder(
        builder: (context) => EinkButton(
          label: 'Delete',
          onPressed: () async {
            result = await showEinkConfirm(
              context: context,
              title: 'Delete note?',
              message: 'This cannot be undone.',
              confirmLabel: 'Delete note',
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Delete'));
    await tester.pump();
    expect(find.text('Delete note?'), findsOneWidget);
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);
    await tester.tap(find.text('Delete note'));
    await tester.pump();
    expect(result, isTrue);
    expect(find.text('Delete note?'), findsNothing);
  });

  testWidgets('EinkListTile tap and selected semantics', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpEink(
      tester,
      EinkListTile(
        title: 'Chapter 1',
        subtitle: 'Loomings',
        selected: true,
        onTap: () => taps++,
      ),
    );
    await tester.tap(find.text('Chapter 1'));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byType(EinkListTile)),
      matchesSemantics(
        label: 'Chapter 1\nLoomings',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('EinkPager turns pages with buttons and keys', (tester) async {
    final pages = <int>[];
    await tester.pumpWidget(
      EinkApp(
        theme: EinkThemeData.day(),
        home: EinkPage(
          body: EinkPager(
            pageCount: 3,
            onPageChanged: pages.add,
            itemBuilder: (context, i) => Center(child: Text('Page body $i')),
          ),
        ),
      ),
    );
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Next page'));
    await tester.pumpAndSettle();
    expect(find.text('Page body 1'), findsOneWidget);
    expect(find.text('2 / 3'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Previous page'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    expect(pages, <int>[1, 0]);
  });

  testWidgets('EinkScrollbar wraps a scrollable', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpEink(
      tester,
      SizedBox(
        height: 200,
        child: EinkScrollbar(
          controller: controller,
          child: ListView.builder(
            controller: controller,
            itemCount: 50,
            itemBuilder: (context, i) => EinkListTile(title: 'Row $i'),
          ),
        ),
      ),
    );
    expect(find.byType(RawScrollbar), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    expect(controller.offset, greaterThan(0));
  });

  testWidgets('extras render', (tester) async {
    await pumpEink(
      tester,
      SingleChildScrollView(
        child: Column(
          children: <Widget>[
            const EinkSectionHeader('Extras'),
            const EinkDivider(doubled: true),
            const EinkPanel(title: 'Panel', raised: true, child: Text('Body')),
            EinkChip(label: 'Fiction', selected: true, onSelected: (_) {}),
            const EinkBadge('3', semanticLabel: '3 unread'),
            const EinkNotice(message: 'Saved.', tone: EinkNoticeTone.warning),
            const SizedBox(
              width: 300,
              child: EinkDropCapParagraph(
                'Call it a quiet morning. The page waits, the ink is dry, and nothing moves until you turn it.',
              ),
            ),
            for (final g in EinkGlyphs.values) EinkGlyph(g),
          ],
        ),
      ),
    );
    expect(find.text('Panel'), findsOneWidget);
    expect(find.text('EXTRAS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
