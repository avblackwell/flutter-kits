import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

import 'pages/alarms_page.dart';
import 'pages/controls_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/gauges_page.dart';
import 'pages/indicators_page.dart';
import 'pages/inputs_page.dart';
import 'pages/windows_page.dart';
import 'simulation.dart';

class Gallery extends StatefulWidget {
  const Gallery({
    super.key,
    required this.plant,
    required this.lightPanel,
    required this.onLightPanelChanged,
  });

  final PlantSimulation plant;
  final bool lightPanel;
  final ValueChanged<bool> onLightPanelChanged;

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  static const List<String> _titles = <String>[
    'Dashboard',
    'Indicators',
    'Controls',
    'Data entry',
    'Gauges & trends',
    'Alarms',
    'Windows & lists',
  ];
  int _page = 0;
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _body() => switch (_page) {
    0 => DashboardPage(plant: widget.plant),
    1 => const IndicatorsPage(),
    2 => ControlsPage(plant: widget.plant),
    3 => const InputsPage(),
    4 => GaugesPage(plant: widget.plant),
    5 => AlarmsPage(plant: widget.plant),
    _ => const WindowsPage(),
  };

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return ColoredBox(
      color: t.panel,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const HazardStripe(height: 6),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const IndicatorLamp(
                        on: true,
                        label: 'Gallery online',
                        showLabel: false,
                      ),
                      const SizedBox(width: 10),
                      Semantics(
                        header: true,
                        child: Text(
                          'FLUTTER KIT · INDUSTRIAL',
                          style: t.titleStyle.copyWith(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text('LIGHT PANEL', style: t.labelStyle),
                      const SizedBox(width: 10),
                      RockerSwitch(
                        value: widget.lightPanel,
                        onChanged: widget.onLightPanelChanged,
                        width: 30,
                        height: 44,
                        litColor: const Color(0x00000000),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: IndustrialTabBar(
                tabs: _titles,
                selectedIndex: _page,
                onSelected: (int i) => setState(() => _page = i),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: IndustrialScrollbar(
                controller: _scroll,
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 4, 28, 32),
                  child: _body(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A labelled sample on a gallery page.
class Specimen extends StatelessWidget {
  const Specimen({
    super.key,
    required this.title,
    required this.child,
    this.note,
  });

  final String title;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: IndustrialPanel(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: PanelSection(
          title: title,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (note != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    note!,
                    style: t.bodyStyle.copyWith(
                      color: t.inkMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
