import 'package:flutter/widgets.dart';
import 'package:flutter_kit_skeuomorphic/flutter_kit_skeuomorphic.dart';

/// One scrolling page with a card per widget family.
class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.ebony,
    required this.onEbonyChanged,
  });

  final bool ebony;
  final ValueChanged<bool> onEbonyChanged;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SkeuoDesk(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _Header(ebony: widget.ebony, onEbonyChanged: widget.onEbonyChanged),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 8, 8),
                child: SkeuoScrollbar(
                  controller: _scroll,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: const Wrap(
                          spacing: 22,
                          runSpacing: 22,
                          alignment: WrapAlignment.center,
                          children: <Widget>[
                            _Section(title: 'Surfaces', child: _SurfacesDemo()),
                            _Section(title: 'Buttons', child: _ButtonsDemo()),
                            _Section(
                              title: 'Text fields',
                              child: _FieldsDemo(),
                            ),
                            _Section(
                              title: 'Checkboxes & radios',
                              child: _ChoiceDemo(),
                            ),
                            _Section(
                              title: 'Toggle switches & lamps',
                              child: _SwitchDemo(),
                            ),
                            _Section(
                              title: 'Faders & dials',
                              child: _FaderDemo(),
                            ),
                            _Section(
                              title: 'Progress & gauges',
                              child: _MeterDemo(),
                            ),
                            _Section(title: 'Tabs', child: _TabsDemo()),
                            _Section(
                              title: 'Menus & dropdowns',
                              child: _MenuDemo(),
                            ),
                            _Section(title: 'Dialogs', child: _DialogDemo()),
                            _Section(
                              title: 'Lists & scrollbars',
                              child: _ListDemo(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.ebony, required this.onEbonyChanged});

  final bool ebony;
  final ValueChanged<bool> onEbonyChanged;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: SkeuoLeather(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: SkeuoEngravedText(
                  'Skeuomorphic Kit',
                  style: theme.titleStyle.copyWith(
                    fontSize: 24,
                    color: theme.engraving,
                  ),
                ),
              ),
            ),
            SkeuoEngravedText(
              ebony ? 'EBONY' : 'SADDLE',
              style: theme.labelStyle.copyWith(color: theme.engraving),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 70,
              child: FittedBox(
                child: SkeuoToggleSwitch(
                  value: ebony,
                  onLabel: 'EBONY',
                  offLabel: 'SADDLE',
                  semanticLabel: 'Ebony theme',
                  onChanged: onEbonyChanged,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SkeuoThemeData theme = SkeuoTheme.of(context);
    return SizedBox(
      width: 360,
      child: SkeuoLeather(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Semantics(
              header: true,
              child: SkeuoEngravedText(
                title.toUpperCase(),
                style: theme.labelStyle.copyWith(color: theme.engraving),
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _SurfacesDemo extends StatelessWidget {
  const _SurfacesDemo();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SkeuoPaper(
          ruleSpacing: 22,
          ruleOffset: 4,
          marginLine: 28,
          padding: EdgeInsets.fromLTRB(40, 8, 12, 12),
          child: Text(
            'Ruled paper sheet with a margin line, fibers and aged edges.',
          ),
        ),
        SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: SkeuoMetalPlate(
                child: Text('STEEL', textAlign: TextAlign.center),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: SkeuoMetalPlate(
                brass: true,
                child: Text('BRASS', textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        SkeuoEngravedText('Stamped into the leather'),
        SizedBox(height: 6),
        SkeuoEngravedText(
          'Raised from the leather',
          engraveStyle: SkeuoEngraveStyle.embossed,
        ),
      ],
    );
  }
}

class _ButtonsDemo extends StatefulWidget {
  const _ButtonsDemo();

  @override
  State<_ButtonsDemo> createState() => _ButtonsDemoState();
}

class _ButtonsDemoState extends State<_ButtonsDemo> {
  int _presses = 0;

  void _press() => setState(() => _presses++);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            SkeuoButton(onPressed: _press, child: const Text('LEATHER')),
            SkeuoButton(
              onPressed: _press,
              variant: SkeuoButtonVariant.metal,
              child: const Text('STEEL'),
            ),
            SkeuoButton(
              onPressed: _press,
              variant: SkeuoButtonVariant.brass,
              leading: const SkeuoIcon(SkeuoGlyph.play),
              child: const Text('PLAY'),
            ),
            const SkeuoButton(onPressed: null, child: Text('DISABLED')),
            SkeuoButton(
              onPressed: _press,
              variant: SkeuoButtonVariant.metal,
              semanticLabel: 'Add',
              padding: const EdgeInsets.all(10),
              child: const SkeuoIcon(SkeuoGlyph.add),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text('Pressed $_presses times'),
      ],
    );
  }
}

class _FieldsDemo extends StatelessWidget {
  const _FieldsDemo();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SkeuoTextField(label: 'Name', placeholder: 'Your name'),
        SizedBox(height: 14),
        SkeuoTextField(
          label: 'Email',
          placeholder: 'name@example.com',
          leading: SkeuoIcon(SkeuoGlyph.mail),
          keyboardType: TextInputType.emailAddress,
        ),
        SizedBox(height: 14),
        SkeuoTextField(label: 'Password', obscureText: true),
        SizedBox(height: 14),
        SkeuoTextField(
          label: 'Notes',
          placeholder: 'Several lines…',
          maxLines: 4,
          minLines: 3,
        ),
        SizedBox(height: 14),
        SkeuoTextField(
          label: 'Disabled',
          placeholder: 'Read only',
          enabled: false,
        ),
      ],
    );
  }
}

enum _Speed { slow, medium, fast }

class _ChoiceDemo extends StatefulWidget {
  const _ChoiceDemo();

  @override
  State<_ChoiceDemo> createState() => _ChoiceDemoState();
}

class _ChoiceDemoState extends State<_ChoiceDemo> {
  bool _a = true;
  bool _b = false;
  _Speed _speed = _Speed.medium;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SkeuoCheckbox(
          value: _a,
          onChanged: (bool v) => setState(() => _a = v),
          label: const Text('Waxed thread'),
        ),
        const SizedBox(height: 10),
        SkeuoCheckbox(
          value: _b,
          onChanged: (bool v) => setState(() => _b = v),
          label: const Text('Saddle stitch'),
        ),
        const SizedBox(height: 10),
        const SkeuoCheckbox(
          value: true,
          onChanged: null,
          label: Text('Disabled'),
        ),
        const SizedBox(height: 18),
        RadioGroup<_Speed>(
          groupValue: _speed,
          onChanged: (_Speed? v) => setState(() => _speed = v ?? _speed),
          child: const Wrap(
            spacing: 18,
            runSpacing: 10,
            children: <Widget>[
              SkeuoRadio<_Speed>(value: _Speed.slow, label: Text('Slow')),
              SkeuoRadio<_Speed>(value: _Speed.medium, label: Text('Medium')),
              SkeuoRadio<_Speed>(value: _Speed.fast, label: Text('Fast')),
            ],
          ),
        ),
      ],
    );
  }
}

class _SwitchDemo extends StatefulWidget {
  const _SwitchDemo();

  @override
  State<_SwitchDemo> createState() => _SwitchDemoState();
}

class _SwitchDemoState extends State<_SwitchDemo> {
  bool _power = true;
  bool _aux = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: <Widget>[
        Column(
          children: <Widget>[
            SkeuoLamp(on: _power, size: 20, semanticLabel: 'Power lamp'),
            const SizedBox(height: 10),
            SkeuoToggleSwitch(
              value: _power,
              semanticLabel: 'Power',
              onChanged: (bool v) => setState(() => _power = v),
            ),
          ],
        ),
        Column(
          children: <Widget>[
            SkeuoLamp(
              on: _aux,
              size: 20,
              color: SkeuoTheme.of(context).liquid,
              semanticLabel: 'Aux lamp',
            ),
            const SizedBox(height: 10),
            SkeuoToggleSwitch(
              value: _aux,
              semanticLabel: 'Aux',
              onChanged: (bool v) => setState(() => _aux = v),
            ),
          ],
        ),
        const Column(
          children: <Widget>[
            SkeuoLamp(on: false, size: 20),
            SizedBox(height: 10),
            SkeuoToggleSwitch(value: false, onChanged: null),
          ],
        ),
      ],
    );
  }
}

class _FaderDemo extends StatefulWidget {
  const _FaderDemo();

  @override
  State<_FaderDemo> createState() => _FaderDemoState();
}

class _FaderDemoState extends State<_FaderDemo> {
  double _volume = 0.6;
  double _steps = 3;
  double _gain = 0.35;
  double _tone = 5;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Volume ${(_volume * 100).round()}%'),
        SkeuoSlider(
          value: _volume,
          semanticLabel: 'Volume',
          onChanged: (double v) => setState(() => _volume = v),
        ),
        const SizedBox(height: 8),
        Text('Detents: ${_steps.round()} of 5'),
        SkeuoSlider(
          value: _steps,
          max: 5,
          divisions: 5,
          semanticLabel: 'Detents',
          semanticFormatter: (double v) => '${v.round()} of 5',
          onChanged: (double v) => setState(() => _steps = v),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            SkeuoDial(
              value: _gain,
              label: 'Gain',
              onChanged: (double v) => setState(() => _gain = v),
            ),
            SkeuoDial(
              value: _tone,
              max: 10,
              divisions: 10,
              label: 'Tone ${_tone.round()}',
              semanticLabel: 'Tone',
              semanticFormatter: (double v) => v.round().toString(),
              onChanged: (double v) => setState(() => _tone = v),
            ),
          ],
        ),
      ],
    );
  }
}

class _MeterDemo extends StatefulWidget {
  const _MeterDemo();

  @override
  State<_MeterDemo> createState() => _MeterDemoState();
}

class _MeterDemoState extends State<_MeterDemo> {
  double _value = 0.42;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SkeuoProgressBar(value: _value, semanticLabel: 'Fill level'),
        const SizedBox(height: 12),
        const SkeuoProgressBar(semanticLabel: 'Working'),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            SkeuoGauge(
              value: _value * 100,
              size: 150,
              label: 'PSI',
              redline: 80,
            ),
            Column(
              children: <Widget>[
                SkeuoButton(
                  onPressed: () =>
                      setState(() => _value = (_value + 0.15).clamp(0, 1)),
                  variant: SkeuoButtonVariant.metal,
                  semanticLabel: 'Increase',
                  padding: const EdgeInsets.all(10),
                  child: const SkeuoIcon(SkeuoGlyph.add),
                ),
                const SizedBox(height: 10),
                SkeuoButton(
                  onPressed: () =>
                      setState(() => _value = (_value - 0.15).clamp(0, 1)),
                  variant: SkeuoButtonVariant.metal,
                  semanticLabel: 'Decrease',
                  padding: const EdgeInsets.all(10),
                  child: const SkeuoIcon(SkeuoGlyph.remove),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _TabsDemo extends StatefulWidget {
  const _TabsDemo();

  @override
  State<_TabsDemo> createState() => _TabsDemoState();
}

class _TabsDemoState extends State<_TabsDemo> {
  int _tab = 0;

  static const List<String> _bodies = <String>[
    'Monday: oil the hinges, wind the clock.',
    'Tuesday: restitch the satchel strap.',
    'Wednesday: polish the brass fittings.',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SkeuoTabBar(
          tabs: const <String>['Mon', 'Tue', 'Wed'],
          selectedIndex: _tab,
          onChanged: (int i) => setState(() => _tab = i),
        ),
        SkeuoTabPanel(
          child: SkeuoPaper(
            ruleSpacing: 22,
            ruleOffset: 2,
            child: SizedBox(
              height: 66,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(_bodies[_tab], key: ValueKey<int>(_tab)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuDemo extends StatefulWidget {
  const _MenuDemo();

  @override
  State<_MenuDemo> createState() => _MenuDemoState();
}

class _MenuDemoState extends State<_MenuDemo> {
  String _last = 'Nothing chosen yet';
  String? _material = 'calf';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SkeuoMenuAnchor(
          semanticLabel: 'File menu',
          menuChildren: <Widget>[
            SkeuoMenuItem(
              autofocus: true,
              leading: const SkeuoIcon(SkeuoGlyph.add),
              trailing: const Text('Ctrl+N'),
              onPressed: () => setState(() => _last = 'New'),
              child: const Text('New'),
            ),
            SkeuoMenuItem(
              leading: const SkeuoIcon(SkeuoGlyph.star),
              onPressed: () => setState(() => _last = 'Favourite'),
              child: const Text('Favourite'),
            ),
            const SkeuoMenuItem(onPressed: null, child: Text('Disabled')),
            const SkeuoMenuDivider(),
            SkeuoMenuItem(
              leading: const SkeuoIcon(SkeuoGlyph.close),
              onPressed: () => setState(() => _last = 'Close'),
              child: const Text('Close'),
            ),
          ],
          builder: (BuildContext context, MenuController controller, _) =>
              SkeuoButton(
                onPressed: () =>
                    controller.isOpen ? controller.close() : controller.open(),
                leading: const SkeuoIcon(SkeuoGlyph.menu),
                child: const Text('FILE'),
              ),
        ),
        const SizedBox(height: 10),
        Text('Last action: $_last'),
        const SizedBox(height: 18),
        SkeuoDropdown<String>(
          value: _material,
          semanticLabel: 'Material',
          items: const <SkeuoDropdownItem<String>>[
            SkeuoDropdownItem<String>(value: 'calf', label: 'Calfskin'),
            SkeuoDropdownItem<String>(value: 'suede', label: 'Suede'),
            SkeuoDropdownItem<String>(value: 'canvas', label: 'Waxed canvas'),
          ],
          onChanged: (String v) => setState(() => _material = v),
        ),
      ],
    );
  }
}

class _DialogDemo extends StatefulWidget {
  const _DialogDemo();

  @override
  State<_DialogDemo> createState() => _DialogDemoState();
}

class _DialogDemoState extends State<_DialogDemo> {
  String _result = 'No answer yet';

  Future<void> _open() async {
    final bool? ok = await showSkeuoDialog<bool>(
      context: context,
      builder: (BuildContext context) => SkeuoDialog(
        title: 'Seal the letter?',
        content: const Text(
          'Once the wax is pressed the envelope cannot be reopened without '
          'breaking the seal.',
        ),
        actions: <Widget>[
          SkeuoButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('NOT YET'),
          ),
          SkeuoButton(
            autofocus: true,
            variant: SkeuoButtonVariant.brass,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('SEAL IT'),
          ),
        ],
      ),
    );
    if (mounted) {
      setState(
        () => _result = switch (ok) {
          true => 'Sealed',
          false => 'Not yet',
          null => 'Dismissed',
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SkeuoButton(
          onPressed: _open,
          variant: SkeuoButtonVariant.brass,
          child: const Text('OPEN DIALOG'),
        ),
        const SizedBox(height: 10),
        Text('Result: $_result'),
      ],
    );
  }
}

class _ListDemo extends StatefulWidget {
  const _ListDemo();

  @override
  State<_ListDemo> createState() => _ListDemoState();
}

class _ListDemoState extends State<_ListDemo> {
  final ScrollController _controller = ScrollController();
  int _selected = 1;

  static const List<(String, String)> _entries = <(String, String)>[
    ('Brass compass', 'Instruments'),
    ('Fountain pen', 'Stationery'),
    ('Pocket watch', 'Instruments'),
    ('Leather journal', 'Stationery'),
    ('Wax seal', 'Stationery'),
    ('Magnifying glass', 'Instruments'),
    ('Ink well', 'Stationery'),
    ('Sextant', 'Instruments'),
    ('Blotting paper', 'Stationery'),
    ('Barometer', 'Instruments'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: SkeuoPaper(
        padding: const EdgeInsets.fromLTRB(4, 6, 6, 6),
        child: SkeuoScrollbar(
          controller: _controller,
          child: ListView.builder(
            controller: _controller,
            itemCount: _entries.length,
            itemBuilder: (BuildContext context, int i) => SkeuoListTile(
              selected: i == _selected,
              leading: SkeuoLamp(on: i == _selected, size: 14),
              title: Text(_entries[i].$1),
              subtitle: Text(_entries[i].$2),
              trailing: const SkeuoIcon(SkeuoGlyph.chevronRight, size: 16),
              onTap: () => setState(() => _selected = i),
            ),
          ),
        ),
      ),
    );
  }
}
