import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glass/flutter_kit_glass.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_utils.dart';

void main() {
  testWidgets('GlassMenu opens, runs an item and closes', (
    WidgetTester tester,
  ) async {
    String? chosen;
    await tester.pumpWidget(
      glassApp(
        GlassMenu(
          menuChildren: <Widget>[
            GlassMenuItem(
              onPressed: () => chosen = 'rename',
              child: const Text('Rename'),
            ),
            const GlassMenuDivider(),
            const GlassMenuItem(onPressed: null, child: Text('Disabled')),
          ],
          builder: (BuildContext context, MenuController controller, _) =>
              GlassButton(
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

    await tester.tap(find.text('Disabled'));
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget, reason: 'disabled is inert');

    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    expect(chosen, 'rename');
    expect(find.text('Rename'), findsNothing);
  });

  testWidgets('GlassMenu closes on an outside tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      glassApp(
        GlassMenu(
          menuChildren: <Widget>[
            GlassMenuItem(onPressed: () {}, child: const Text('Item')),
          ],
          builder: (BuildContext context, MenuController controller, _) =>
              GlassButton(
                onPressed: controller.open,
                child: const Text('Open'),
              ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Item'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Item'), findsNothing);
  });

  testWidgets('GlassSelect shows and changes the value', (
    WidgetTester tester,
  ) async {
    String? value;
    await tester.pumpWidget(
      glassApp(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              GlassSelect<String>(
                value: value,
                placeholder: 'Pick one',
                onChanged: (String v) => setState(() => value = v),
                options: const <GlassSelectOption<String>>[
                  GlassSelectOption<String>(value: 'a', label: 'Alpha'),
                  GlassSelectOption<String>(value: 'b', label: 'Beta'),
                ],
              ),
        ),
      ),
    );
    expect(find.text('Pick one'), findsOneWidget);
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(value, 'b');
    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);
  });

  testWidgets('showGlassDialog returns the popped value and keeps the theme', (
    WidgetTester tester,
  ) async {
    final GlassThemeData dark = GlassThemeData.dark();
    bool? result;
    late GlassThemeData themeInDialog;
    await tester.pumpWidget(
      glassApp(
        theme: dark,
        Builder(
          builder: (BuildContext context) => GlassButton(
            onPressed: () async {
              result = await showGlassDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  themeInDialog = GlassTheme.of(context);
                  return GlassDialog(
                    title: const Text('Sure?'),
                    content: const Text('Really.'),
                    actions: <Widget>[
                      GlassButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Yes'),
                      ),
                    ],
                  );
                },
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
    expect(themeInDialog, dark);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.text('Sure?'), findsNothing);
  });

  testWidgets('tapping the barrier dismisses the dialog with null', (
    WidgetTester tester,
  ) async {
    bool? result = false;
    await tester.pumpWidget(
      glassApp(
        Builder(
          builder: (BuildContext context) => GlassButton(
            onPressed: () async {
              result = await showGlassDialog<bool>(
                context: context,
                builder: (_) => const GlassDialog(title: Text('Hi')),
              );
            },
            child: const Text('Ask'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Hi'), findsNothing);
    expect(result, isNull);
  });

  testWidgets('showGlassToast appears and hides itself', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      glassApp(
        Builder(
          builder: (BuildContext context) => GlassButton(
            onPressed: () => showGlassToast(
              context,
              message: 'Saved',
              duration: const Duration(seconds: 1),
            ),
            child: const Text('Save'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('GlassListTile is a tappable, selectable row', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    int taps = 0;
    await tester.pumpWidget(
      glassApp(
        SizedBox(
          width: 320,
          child: GlassListTile(
            title: const Text('Account'),
            subtitle: const Text('Email, password'),
            selected: true,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Account'));
    expect(taps, 1);
    final SemanticsData data = tester
        .getSemantics(find.text('Account'))
        .getSemanticsData();
    expect(data.label, contains('Account'));
    expect(data.label, contains('Email, password'));
    expect(data.flagsCollection.isSelected, Tristate.isTrue);
    expect(data.flagsCollection.isButton, isTrue);
    handle.dispose();
  });

  testWidgets('GlassNavigationBar and chips report taps', (
    WidgetTester tester,
  ) async {
    int page = 0;
    bool chip = false;
    bool deleted = false;
    await tester.pumpWidget(
      glassApp(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            GlassNavigationBar(
              selectedIndex: page,
              onChanged: (int i) => page = i,
              items: const <GlassNavigationItem>[
                GlassNavigationItem(
                  icon: GlassIcon(GlassIcons.home),
                  label: 'Home',
                ),
                GlassNavigationItem(
                  icon: GlassIcon(GlassIcons.person),
                  label: 'Me',
                ),
              ],
            ),
            GlassChip(label: 'Photos', onSelected: (bool v) => chip = v),
            GlassChip(label: 'tag', onDeleted: () => deleted = true),
          ],
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Me'));
    await tester.tap(find.text('Photos'));
    await tester.tap(find.byType(GlassIcon).last);
    expect(page, 1);
    expect(chip, isTrue);
    expect(deleted, isTrue);
  });

  testWidgets('GlassScrollbar wraps a scrollable without errors', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      glassApp(
        SizedBox(
          height: 200,
          child: GlassScrollbar(
            controller: controller,
            thumbVisibility: true,
            child: ListView.builder(
              controller: controller,
              itemCount: 50,
              itemBuilder: (_, int i) =>
                  SizedBox(height: 40, child: Text('$i')),
            ),
          ),
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
  });

  testWidgets('every icon paints without errors', (WidgetTester tester) async {
    await tester.pumpWidget(
      glassApp(
        Wrap(
          children: <Widget>[
            for (final GlassIcons icon in GlassIcons.values) GlassIcon(icon),
          ],
        ),
      ),
    );
    expect(find.byType(GlassIcon), findsNWidgets(GlassIcons.values.length));
  });
}
