import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_clay/flutter_kit_clay.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('ClayMenuAnchor', () {
    Widget menu(List<String> log) => clayHost(
      ClayMenuAnchor(
        builder: (BuildContext context, MenuController controller) =>
            ClayButton(
              onPressed: () =>
                  controller.isOpen ? controller.close() : controller.open(),
              child: const Text('Open'),
            ),
        menuChildren: <Widget>[
          ClayMenuItem(
            onPressed: () => log.add('star'),
            child: const Text('Star'),
          ),
          const ClayMenuItem(onPressed: null, child: Text('Gone')),
        ],
      ),
    );

    testWidgets('opens, runs an item and closes', (WidgetTester tester) async {
      final List<String> log = <String>[];
      await tester.pumpWidget(menu(log));
      expect(find.text('Star'), findsNothing);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Star'), findsOneWidget);
      await tester.tap(find.text('Star'));
      await tester.pumpAndSettle();
      expect(log, <String>['star']);
      expect(find.text('Star'), findsNothing);
    });

    testWidgets('closes on Escape and on an outside tap', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(menu(<String>[]));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Star'), findsNothing);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Star'), findsNothing);
    });

    testWidgets('moves focus into the menu when it opens', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(menu(<String>[]));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        Focus.of(tester.element(find.text('Star'))).hasPrimaryFocus,
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(
        Focus.of(tester.element(find.text('Gone'))).hasPrimaryFocus,
        isFalse,
      );
    });
  });

  group('showClayDialog', () {
    Widget host(void Function(bool?) onResult) => clayHost(
      Builder(
        builder: (BuildContext context) => ClayButton(
          onPressed: () async {
            onResult(
              await showClayDialog<bool>(
                context: context,
                builder: (BuildContext context) => ClayDialog(
                  title: 'Sure?',
                  content: const Text('Really.'),
                  actions: <Widget>[
                    ClayButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Yes'),
                    ),
                  ],
                ),
              ),
            );
          },
          child: const Text('Ask'),
        ),
      ),
    );

    testWidgets('returns the value it was popped with', (
      WidgetTester tester,
    ) async {
      bool? result;
      await tester.pumpWidget(host((bool? r) => result = r));
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      expect(find.text('Sure?'), findsOneWidget);
      expect(find.text('Really.'), findsOneWidget);
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.text('Sure?'), findsNothing);
    });

    testWidgets('names its route and dismisses from the barrier', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      bool? result = false;
      await tester.pumpWidget(host((bool? r) => result = r));
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(
          find
              .descendant(
                of: find.byType(ClayDialog),
                matching: find.byType(ClaySurface),
              )
              .first,
        ),
        isSemantics(scopesRoute: true, namesRoute: true, label: 'Sure?'),
      );
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(result, isNull);
      semantics.dispose();
    });

    testWidgets('carries the caller\'s ClayTheme into the dialog', (
      WidgetTester tester,
    ) async {
      final ClayThemeData dark = ClayThemeData.dark();
      ClayThemeData? seen;
      await tester.pumpWidget(
        clayHost(
          theme: dark,
          Builder(
            builder: (BuildContext context) => ClayButton(
              onPressed: () => showClayDialog<void>(
                context: context,
                builder: (BuildContext context) {
                  seen = ClayTheme.of(context);
                  return const ClayDialog(title: 'Hi');
                },
              ),
              child: const Text('Go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      expect(seen, dark);
    });
  });

  group('progress', () {
    testWidgets('determinate bar and ring announce a percentage', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        clayHost(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 200,
                child: ClayProgressBar(value: 0.25, semanticLabel: 'Upload'),
              ),
              ClayProgressRing(value: 0.8, semanticLabel: 'Sync'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byType(ClayProgressBar)),
        isSemantics(label: 'Upload', value: '25%'),
      );
      expect(
        tester.getSemantics(find.byType(ClayProgressRing)),
        isSemantics(label: 'Sync', value: '80%'),
      );
      semantics.dispose();
    });

    testWidgets('indeterminate indicators animate, then stop for '
        'reduced motion', (WidgetTester tester) async {
      Widget build({required bool reduce}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: clayHost(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(width: 200, child: ClayProgressBar()),
              ClayProgressRing(),
            ],
          ),
        ),
      );
      await tester.pumpWidget(build(reduce: false));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(build(reduce: true));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  testWidgets('ClayListTile is tappable and marks selection', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    int taps = 0;
    await tester.pumpWidget(
      clayHost(
        SizedBox(
          width: 320,
          child: ClayListTile(
            selected: true,
            leading: const ClayAvatar(initials: 'AD', semanticLabel: 'Ada'),
            title: const Text('Ada'),
            subtitle: const Text('Moulded a teapot'),
            trailing: const ClayBadge(label: '3'),
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Moulded a teapot'));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byType(ClayListTile)),
      isSemantics(isButton: true, isSelected: true),
    );
    semantics.dispose();
  });

  testWidgets('ClayScrollbar paints a groove and thumb', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      clayHost(
        SizedBox(
          height: 300,
          child: ClayScrollbar(
            controller: controller,
            child: SingleChildScrollView(
              controller: controller,
              child: const SizedBox(width: 400, height: 1200),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final ClayThemeData theme = ClayThemeData.light();
    expect(
      find.byType(RawScrollbar),
      paints
        ..rrect()
        ..rrect(color: theme.secondary),
    );
  });

  testWidgets('a screen of clay controls meets tap-target and labelling '
      'guidelines', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      clayHost(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              ClayButton(onPressed: () {}, child: const Text('Save')),
              ClayIconButton(
                semanticLabel: 'Like',
                icon: const ClayGlyph(ClayGlyphs.heart),
                onPressed: () {},
              ),
              ClayCheckbox(label: 'Glaze', value: true, onChanged: (_) {}),
              ClaySwitch(label: 'Sound', value: false, onChanged: (_) {}),
              ClayChip(label: 'Calm', selected: false, onSelected: (_) {}),
              SizedBox(
                width: 200,
                child: ClaySlider(
                  semanticLabel: 'Level',
                  value: 0.4,
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
