import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_cyberpunk/flutter_kit_cyberpunk.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('showCyberDialog', () {
    testWidgets('opens, returns a result and closes', (
      WidgetTester tester,
    ) async {
      bool? result;
      await pumpCyber(
        tester,
        Builder(
          builder: (BuildContext context) => CyberButton(
            label: 'Open',
            onPressed: () async {
              result = await showCyberDialog<bool>(
                context: context,
                builder: (BuildContext context) => CyberDialog(
                  title: 'Uplink',
                  content: const Text('Body'),
                  onClose: () => Navigator.of(context).pop(false),
                  actions: <Widget>[
                    CyberButton(
                      label: 'Ok',
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();
      expect(find.text('UPLINK'), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.text('UPLINK'), findsNothing);
    });

    testWidgets('names the route for screen readers', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpCyber(
        tester,
        const CyberDialog(title: 'Alert', content: Text('x')),
      );
      expect(
        tester.getSemantics(find.byType(CyberDialog)),
        matchesSemantics(label: 'Alert', scopesRoute: true, namesRoute: true),
      );
      handle.dispose();
    });

    testWidgets('appears instantly with reduced motion', (
      WidgetTester tester,
    ) async {
      await pumpCyber(
        tester,
        disableAnimations: true,
        Builder(
          builder: (BuildContext context) => CyberButton(
            label: 'Open',
            onPressed: () => showCyberDialog<void>(
              context: context,
              builder: (_) =>
                  const CyberDialog(title: 'Now', content: Text('x')),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN'));
      await tester.pump();
      await tester.pump();
      expect(find.text('NOW'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('CyberMenu', () {
    Widget menu(List<String> log) => CyberMenu(
      items: <CyberMenuItem>[
        CyberMenuItem(label: 'Open', onSelected: () => log.add('open')),
        const CyberMenuItem(label: 'Locked'),
        CyberMenuItem(label: 'Trace', onSelected: () => log.add('trace')),
      ],
      builder: (BuildContext context, MenuController c) =>
          CyberButton(label: 'Menu', onPressed: c.isOpen ? c.close : c.open),
    );

    testWidgets('opens, selects an item and closes', (
      WidgetTester tester,
    ) async {
      final List<String> log = <String>[];
      await pumpCyber(tester, menu(log));
      expect(find.text('TRACE'), findsNothing);
      await tester.tap(find.text('MENU'));
      await tester.pumpAndSettle();
      expect(find.text('TRACE'), findsOneWidget);
      await tester.tap(find.text('TRACE'));
      await tester.pumpAndSettle();
      expect(log, <String>['trace']);
      expect(find.text('TRACE'), findsNothing);
    });

    testWidgets('disabled items do nothing; Escape closes', (
      WidgetTester tester,
    ) async {
      final List<String> log = <String>[];
      await pumpCyber(tester, menu(log));
      await tester.tap(find.text('MENU'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('LOCKED'));
      await tester.pumpAndSettle();
      expect(log, isEmpty);
      expect(find.text('LOCKED'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('LOCKED'), findsNothing);
    });

    testWidgets('keyboard: first item focused, arrows move, Enter selects', (
      WidgetTester tester,
    ) async {
      final List<String> log = <String>[];
      await pumpCyber(tester, menu(log));
      await tester.tap(find.text('MENU'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(log, <String>['open']);

      await tester.tap(find.text('MENU'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(log, <String>['open', 'trace']);
    });
  });

  group('animations respect reduced motion', () {
    for (final (String name, Widget widget) in <(String, Widget)>[
      ('CyberGlitchText', const CyberGlitchText('X')),
      (
        'CyberProgressBar indeterminate',
        const SizedBox(width: 200, child: CyberProgressBar()),
      ),
      ('CyberRing indeterminate', const CyberRing()),
      (
        'CyberScanlines',
        const SizedBox(
          width: 100,
          height: 100,
          child: CyberScanlines(child: SizedBox.expand()),
        ),
      ),
    ]) {
      testWidgets('$name animates normally', (WidgetTester tester) async {
        await pumpCyber(tester, widget);
        expect(tester.hasRunningAnimations, isTrue);
      });

      testWidgets('$name is still when motion is reduced', (
        WidgetTester tester,
      ) async {
        await pumpCyber(tester, widget, disableAnimations: true);
        expect(tester.hasRunningAnimations, isFalse);
      });
    }
  });

  group('display widgets', () {
    testWidgets('progress bar reports percentage', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpCyber(
        tester,
        const SizedBox(
          width: 200,
          child: CyberProgressBar(value: 0.42, label: 'Download'),
        ),
      );
      expect(find.text('42%'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(CyberProgressBar)),
        matchesSemantics(label: 'Download', value: '42%'),
      );
      handle.dispose();
    });

    testWidgets('glitch text is announced once', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpCyber(tester, const CyberGlitchText('BREACH', animate: false));
      expect(find.bySemanticsLabel('BREACH'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('panel, tags, readout, divider, glyphs and scrollbar build', (
      WidgetTester tester,
    ) async {
      final ScrollController c = ScrollController();
      addTearDown(c.dispose);
      await pumpCyber(
        tester,
        SizedBox(
          width: 400,
          height: 600,
          child: CyberPanel(
            title: 'Status',
            child: Column(
              children: <Widget>[
                const CyberTag('online'),
                const CyberReadout(label: 'Rate', value: '92', unit: 'bpm'),
                const CyberDivider(label: 'Break'),
                Wrap(
                  children: <Widget>[
                    for (final CyberGlyphKind k in CyberGlyphKind.values)
                      CyberGlyph(k),
                  ],
                ),
                Expanded(
                  child: CyberScrollbar(
                    controller: c,
                    child: ListView(
                      controller: c,
                      children: <Widget>[
                        for (int i = 0; i < 50; i++) Text('row $i'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('STATUS'), findsOneWidget);
      expect(find.text('ONLINE'), findsOneWidget);
      expect(find.text('92'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders in right-to-left layouts', (
      WidgetTester tester,
    ) async {
      await pumpCyber(
        tester,
        textDirection: TextDirection.rtl,
        SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const CyberPanel(title: 'RTL', child: Text('x')),
              CyberSlider(value: 0.2, onChanged: (_) {}),
              const CyberProgressBar(value: 0.5),
              const CyberGlyph(CyberGlyphKind.chevronRight),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
