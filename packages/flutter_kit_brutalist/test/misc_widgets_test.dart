import 'dart:ui' show SemanticsRole, Tristate;

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('BrutalTabBar reports taps and marks the selected tab', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    var index = 0;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              BrutalTabBar(
                tabs: const <String>['One', 'Two'],
                selectedIndex: index,
                onChanged: (int i) => setState(() => index = i),
              ),
              BrutalTabPanel(child: Text('Panel $index')),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Two'));
    await tester.pump();
    expect(index, 1);
    expect(find.text('Panel 1'), findsOneWidget);
    final SemanticsNode two = tester.getSemantics(find.text('Two'));
    expect(two.role, SemanticsRole.tab);
    expect(two.flagsCollection.isSelected, Tristate.isTrue);
    handle.dispose();
  });

  testWidgets('BrutalListTile taps and shows selection', (
    WidgetTester tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          child: BrutalListTile(
            title: const Text('Row'),
            subtitle: const Text('Sub'),
            leading: const BrutalIcon(BrutalIcons.star),
            selected: true,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Row'));
    expect(taps, 1);
  });

  testWidgets('BrutalChip toggles and deletes', (WidgetTester tester) async {
    var selected = false;
    var deleted = false;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => BrutalChip(
            label: 'Tag',
            selected: selected,
            onSelected: (bool v) => setState(() => selected = v),
            onDeleted: () => deleted = true,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Tag'));
    await tester.pump();
    expect(selected, isTrue);
    await tester.tap(find.bySemanticsLabel('Remove Tag'));
    expect(deleted, isTrue);
  });

  testWidgets('BrutalAlert can be dismissed', (WidgetTester tester) async {
    var dismissed = false;
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 320,
          child: BrutalAlert(
            title: 'Oops',
            message: 'Bad',
            tone: BrutalTone.danger,
            onDismissed: () => dismissed = true,
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Dismiss'));
    expect(dismissed, isTrue);
  });

  testWidgets('BrutalScrollbar wraps a scroll view', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      harness(
        SizedBox(
          height: 200,
          width: 200,
          child: BrutalScrollbar(
            controller: controller,
            child: ListView.builder(
              controller: controller,
              itemCount: 50,
              itemBuilder: (_, int i) =>
                  SizedBox(height: 30, child: Text('$i')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(RawScrollbar), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    expect(controller.offset, greaterThan(0));
  });

  testWidgets('surfaces build in light and dark themes', (
    WidgetTester tester,
  ) async {
    for (final BrutalistThemeData theme in <BrutalistThemeData>[
      BrutalistThemeData.light(),
      BrutalistThemeData.dark(radius: 10),
    ]) {
      await tester.pumpWidget(
        harness(
          theme: theme,
          SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const BrutalTopBar(title: 'Top'),
                const BrutalMarquee(text: 'Ticker'),
                const BrutalCard(title: 'Card', child: Text('Body')),
                const BrutalBadge(label: 'new', rotation: -5),
                const BrutalDivider(),
                BrutalWindow(
                  title: 'Win',
                  onClose: () {},
                  child: const Text('x'),
                ),
                Wrap(
                  children: <Widget>[
                    for (final BrutalIcons i in BrutalIcons.values)
                      BrutalIcon(i),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.text('NEW'), findsOneWidget);
    }
  });
}
