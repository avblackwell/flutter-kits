import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Widget _controls() => SizedBox(
  width: 900,
  child: Wrap(
    spacing: 24,
    runSpacing: 24,
    children: <Widget>[
      IndustrialButton(onPressed: () {}, label: 'Apply'),
      IndustrialButton(
        onPressed: () {},
        label: 'Stop',
        variant: IndustrialButtonVariant.stop,
      ),
      RockerSwitch(value: true, label: 'Power', onChanged: (_) {}),
      IndustrialCheckbox(value: true, label: 'Horn', onChanged: (_) {}),
      SelectorSwitch<int>(
        label: 'Mode',
        value: 0,
        onChanged: (_) {},
        positions: const <SelectorPosition<int>>[
          SelectorPosition<int>(value: 0, label: 'Off'),
          SelectorPosition<int>(value: 1, label: 'On'),
        ],
      ),
      PilotButton(label: 'Start', onPressed: () {}),
      EmergencyStopButton(engaged: false, onChanged: (_) {}),
      SizedBox(
        width: 300,
        child: IndustrialSlider(label: 'Speed', value: 20, onChanged: (_) {}),
      ),
      IndustrialTabBar(
        tabs: const <String>['One', 'Two'],
        selectedIndex: 0,
        onSelected: (_) {},
      ),
      const ProcessValueReadout(tag: 'PT-1', value: 3, unit: 'bar'),
      const AlarmBanner(
        severity: AlarmSeverity.warning,
        message: 'Pressure high',
        acknowledged: true,
      ),
    ],
  ),
);

void main() {
  for (final (String name, IndustrialThemeData theme)
      in <(String, IndustrialThemeData)>[
        ('dark', IndustrialThemeData.dark()),
        ('light', IndustrialThemeData.light()),
      ]) {
    testWidgets(
      'controls meet tap-target, labelling and contrast guidelines ($name)',
      (WidgetTester tester) async {
        final SemanticsHandle handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(_controls(), theme: theme, disableAnimations: true),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      },
    );
  }
}
