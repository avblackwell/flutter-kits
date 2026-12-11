import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('IndustrialMenuButton opens, selects and closes', (
    WidgetTester tester,
  ) async {
    String? chosen;
    await tester.pumpWidget(
      host(
        IndustrialMenuButton(
          label: 'Mode',
          items: <IndustrialMenuItem>[
            IndustrialMenuItem(
              label: 'Manual',
              onSelected: () => chosen = 'manual',
            ),
            IndustrialMenuItem(
              label: 'Automatic',
              onSelected: () => chosen = 'auto',
            ),
            const IndustrialMenuItem(label: 'Locked'),
          ],
        ),
      ),
    );
    expect(find.text('Automatic'), findsNothing);
    await tester.tap(find.text('MODE'));
    await tester.pumpAndSettle();
    expect(find.text('Automatic'), findsOneWidget);
    await tester.tap(find.text('Locked'));
    await tester.pumpAndSettle();
    expect(chosen, isNull);
    expect(
      find.text('Automatic'),
      findsOneWidget,
      reason: 'disabled item keeps menu open',
    );
    await tester.tap(find.text('Automatic'));
    await tester.pumpAndSettle();
    expect(chosen, 'auto');
    expect(find.text('Automatic'), findsNothing);
  });

  testWidgets('Escape closes an open menu', (WidgetTester tester) async {
    await tester.pumpWidget(
      host(
        IndustrialMenuButton(
          label: 'File',
          items: <IndustrialMenuItem>[
            IndustrialMenuItem(label: 'Export', onSelected: () {}),
          ],
        ),
      ),
    );
    await tester.tap(find.text('FILE'));
    await tester.pumpAndSettle();
    expect(find.text('Export'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Export'), findsNothing);
  });

  testWidgets(
    'showIndustrialConfirm resolves true on confirm, false on cancel',
    (WidgetTester tester) async {
      final List<bool> results = <bool>[];
      await tester.pumpWidget(
        host(
          Builder(
            builder: (BuildContext context) => IndustrialButton(
              label: 'Open',
              onPressed: () async => results.add(
                await showIndustrialConfirm(
                  context: context,
                  title: 'Start pump',
                  message: 'Start P-101?',
                  confirmLabel: 'Start',
                  severity: AlarmSeverity.critical,
                ),
              ),
            ),
          ),
          theme: IndustrialThemeData.light(),
        ),
      );
      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();
      expect(find.text('START PUMP'), findsOneWidget);
      expect(find.byType(HazardStripe), findsOneWidget);
      await tester.tap(find.text('START'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CANCEL'));
      await tester.pumpAndSettle();
      expect(results, <bool>[true, false]);
    },
  );

  testWidgets('dialog inherits the caller theme', (WidgetTester tester) async {
    final IndustrialThemeData light = IndustrialThemeData.light();
    late IndustrialThemeData inside;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (BuildContext context) => IndustrialButton(
            label: 'Open',
            onPressed: () => showIndustrialDialog<void>(
              context: context,
              builder: (BuildContext ctx) {
                inside = IndustrialTheme.of(ctx);
                return const SizedBox();
              },
            ),
          ),
        ),
        theme: light,
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    expect(inside, light);
  });
}
