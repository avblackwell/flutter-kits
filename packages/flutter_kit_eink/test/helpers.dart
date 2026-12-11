import 'package:flutter/widgets.dart';
import 'package:flutter_kit_eink/flutter_kit_eink.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [child] inside an [EinkApp] with the day theme.
Future<void> pumpEink(
  WidgetTester tester,
  Widget child, {
  EinkThemeData? theme,
}) {
  return tester.pumpWidget(
    EinkApp(
      theme: theme ?? EinkThemeData.day(),
      debugShowCheckedModeBanner: false,
      home: EinkPage(
        body: Center(
          child: Padding(padding: const EdgeInsets.all(24), child: child),
        ),
      ),
    ),
  );
}

/// Pumps a [StatefulBuilder] so tests can hold state between taps.
Future<void> pumpStateful(WidgetTester tester, StatefulWidgetBuilder builder) {
  return pumpEink(tester, StatefulBuilder(builder: builder));
}
