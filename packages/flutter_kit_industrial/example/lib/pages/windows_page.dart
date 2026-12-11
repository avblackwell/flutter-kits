import 'package:flutter/widgets.dart';
import 'package:flutter_kit_industrial/flutter_kit_industrial.dart';

import '../gallery.dart';

class WindowsPage extends StatefulWidget {
  const WindowsPage({super.key});

  @override
  State<WindowsPage> createState() => _WindowsPageState();
}

class _WindowsPageState extends State<WindowsPage> {
  String _status = 'Ready';
  int _selected = 1;
  int _tab = 0;
  final ScrollController _listScroll = ScrollController();

  static const List<(String, String, bool)> _equipment =
      <(String, String, bool)>[
        ('P-101', 'Feed pump', true),
        ('P-102', 'Feed pump (standby)', false),
        ('K-201', 'Air compressor', true),
        ('M-301', 'Agitator', true),
        ('V-410', 'Inlet valve', false),
        ('V-411', 'Outlet valve', true),
        ('F-501', 'Cooling fan', true),
        ('H-601', 'Trace heater', false),
        ('C-701', 'Conveyor', true),
        ('B-801', 'Blower', false),
      ];

  @override
  void dispose() {
    _listScroll.dispose();
    super.dispose();
  }

  Future<void> _confirmStart() async {
    final bool ok = await showIndustrialConfirm(
      context: context,
      title: 'Start P-101',
      message: 'Start feed pump P-101? Check that the suction valve is open.',
      confirmLabel: 'Start pump',
      severity: AlarmSeverity.warning,
    );
    if (!mounted) return;
    setState(
      () => _status = ok ? 'P-101 start confirmed' : 'P-101 start cancelled',
    );
  }

  Future<void> _showInfo() => showIndustrialDialog<void>(
    context: context,
    builder: (BuildContext ctx) => IndustrialWindow(
      title: 'P-101 faceplate',
      width: 380,
      onClose: () => Navigator.of(ctx).pop(),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: <Widget>[
          ProcessValueReadout(
            tag: 'PT-101',
            description: 'Discharge',
            value: 7.84,
            unit: 'bar',
            width: 320,
          ),
          ProcessValueReadout(
            tag: 'FT-115',
            description: 'Flow',
            value: 152,
            unit: 'm³/h',
            fractionDigits: 0,
            width: 320,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final IndustrialThemeData t = IndustrialTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Specimen(
          title: 'Menus and dialogs',
          note: 'Status: $_status',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              IndustrialMenuButton(
                label: 'Mode',
                items: <IndustrialMenuItem>[
                  IndustrialMenuItem(
                    label: 'Manual',
                    indicatorColor: t.lampOff,
                    onSelected: () => setState(() => _status = 'Mode: manual'),
                  ),
                  IndustrialMenuItem(
                    label: 'Automatic',
                    indicatorColor: t.running,
                    onSelected: () =>
                        setState(() => _status = 'Mode: automatic'),
                  ),
                  IndustrialMenuItem(
                    label: 'Cascade',
                    indicatorColor: t.advisory,
                    onSelected: () => setState(() => _status = 'Mode: cascade'),
                  ),
                  const IndustrialMenuItem(label: 'Maintenance (locked)'),
                ],
              ),
              IndustrialMenuButton(
                label: 'File',
                items: <IndustrialMenuItem>[
                  IndustrialMenuItem(
                    label: 'Export trend',
                    trailingText: 'Ctrl+E',
                    onSelected: () =>
                        setState(() => _status = 'Exported trend'),
                  ),
                  IndustrialMenuItem(
                    label: 'Print report',
                    trailingText: 'Ctrl+P',
                    onSelected: () =>
                        setState(() => _status = 'Printed report'),
                  ),
                ],
              ),
              IndustrialButton(
                onPressed: _confirmStart,
                label: 'Confirm dialog',
                variant: IndustrialButtonVariant.primary,
              ),
              IndustrialButton(onPressed: _showInfo, label: 'Faceplate window'),
              IndustrialButton(
                onPressed: () => showIndustrialConfirm(
                  context: context,
                  title: 'Override interlock',
                  message: 'Bypassing the low-flow interlock removes pump protection. Supervisor approval is required.',
                  confirmLabel: 'Override',
                  severity: AlarmSeverity.critical,
                ),
                label: 'Critical dialog',
                variant: IndustrialButtonVariant.stop,
              ),
            ],
          ),
        ),
        Specimen(
          title: 'Inline window',
          child: Align(
            alignment: Alignment.centerLeft,
            child: IndustrialWindow(
              title: 'Shift notes',
              width: 460,
              actions: <Widget>[
                IndustrialButton(onPressed: () {}, label: 'Discard'),
                IndustrialButton(
                  onPressed: () {},
                  label: 'Save',
                  variant: IndustrialButtonVariant.primary,
                ),
              ],
              child: const IndustrialTextField(
                label: 'Note',
                hint: 'Handover notes',
              ),
            ),
          ),
        ),
        Specimen(
          title: 'Tabs',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              IndustrialTabBar(
                tabs: const <String>['Overview', 'Interlocks', 'Maintenance'],
                selectedIndex: _tab,
                expand: true,
                onSelected: (int i) => setState(() => _tab = i),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(switch (_tab) {
                  0 => 'Overview: P-101 running in automatic.',
                  1 => 'Interlocks: 3 healthy, 0 bypassed.',
                  _ => 'Maintenance: 412 run hours since last service.',
                }),
              ),
            ],
          ),
        ),
        Specimen(
          title: 'List items and scrollbar',
          child: SizedBox(
            height: 260,
            child: IndustrialPanel(
              raised: false,
              screws: false,
              padding: EdgeInsets.zero,
              child: IndustrialScrollbar(
                controller: _listScroll,
                child: ListView.builder(
                  controller: _listScroll,
                  padding: const EdgeInsets.only(right: 14),
                  itemCount: _equipment.length,
                  itemBuilder: (BuildContext context, int i) {
                    final (String tag, String name, bool on) = _equipment[i];
                    return IndustrialListTile(
                      title: tag,
                      subtitle: name,
                      selected: i == _selected,
                      onTap: () => setState(() => _selected = i),
                      leading: IndicatorLamp(
                        on: on,
                        label: on ? 'Running' : 'Stopped',
                        showLabel: false,
                        size: 18,
                      ),
                      trailing: Text(on ? 'RUN' : 'STOP', style: t.labelStyle),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
