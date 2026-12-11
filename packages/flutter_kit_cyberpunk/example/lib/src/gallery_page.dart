import 'package:flutter/widgets.dart';
import 'package:flutter_kit_cyberpunk/flutter_kit_cyberpunk.dart';

enum _Mode { stealth, balanced, assault }

/// One scrolling page that shows every widget in the kit, grouped in panels.
class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.acid,
    required this.onAcidChanged,
    required this.reducedMotion,
    required this.onReducedMotionChanged,
  });

  final bool acid;
  final ValueChanged<bool> onAcidChanged;
  final bool reducedMotion;
  final ValueChanged<bool> onReducedMotionChanged;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final ScrollController _scroll = ScrollController();
  final ScrollController _logScroll = ScrollController();
  final TextEditingController _handle = TextEditingController(
    text: 'n1ghtcrawl3r',
  );
  final TextEditingController _code = TextEditingController();

  int _tab = 0;
  bool _encrypt = true;
  bool _cloak = false;
  bool _overclock = true;
  bool _stealthy = false;
  double _signal = 0.62;
  double _volume = 4;
  _Mode _mode = _Mode.balanced;
  int _selectedContact = 1;
  String _lastMenu = 'NONE';

  @override
  void dispose() {
    _scroll.dispose();
    _logScroll.dispose();
    _handle.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _openDialog({bool danger = false}) async {
    final bool? confirmed = await showCyberDialog<bool>(
      context: context,
      builder: (BuildContext context) => CyberDialog(
        title: danger ? 'Purge local cache' : 'Uplink established',
        tone: danger ? CyberTone.danger : CyberTone.primary,
        onClose: () => Navigator.of(context).pop(false),
        content: Text(
          danger
              ? 'This wipes every cached shard on this deck. '
                    'The operation cannot be reversed.'
              : 'Secure channel open to relay node 7. '
                    'Latency 14 ms. Packets are end-to-end encrypted.',
        ),
        actions: <Widget>[
          CyberButton(
            label: 'Cancel',
            variant: CyberButtonVariant.ghost,
            tone: danger ? CyberTone.danger : CyberTone.primary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          CyberButton(
            label: danger ? 'Purge' : 'Proceed',
            tone: danger ? CyberTone.danger : CyberTone.primary,
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (mounted && confirmed != null) {
      setState(() => _lastMenu = confirmed ? 'CONFIRMED' : 'CANCELLED');
    }
  }

  @override
  Widget build(BuildContext context) {
    final CyberThemeData theme = CyberTheme.of(context);
    return CyberGridBackground(
      child: CyberScanlines(
        opacity: 0.08,
        child: SafeArea(
          child: CyberScrollbar(
            controller: _scroll,
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _header(theme),
                      const SizedBox(height: 20),
                      CyberTabBar(
                        tabs: const <String>['Controls', 'Data', 'Overlays'],
                        selectedIndex: _tab,
                        onChanged: (int i) => setState(() => _tab = i),
                      ),
                      const SizedBox(height: 28),
                      switch (_tab) {
                        0 => _controls(theme),
                        1 => _data(theme),
                        _ => _overlays(theme),
                      },
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(CyberThemeData theme) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 16,
      spacing: 24,
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Semantics(
              header: true,
              child: const CyberGlitchText('NEON//HUD KIT'),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                const CyberTag('v0.1.0', filled: true),
                const CyberTag('online', tone: CyberTone.success),
                Text(
                  'flutter_kit_cyberpunk // widget gallery',
                  style: theme.labelStyle(
                    size: 11,
                    weight: FontWeight.w400,
                    color: theme.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
        Wrap(
          spacing: 24,
          runSpacing: 8,
          children: <Widget>[
            CyberSwitch(
              value: widget.acid,
              onChanged: widget.onAcidChanged,
              label: 'Acid palette',
              tone: CyberTone.secondary,
            ),
            CyberSwitch(
              value: widget.reducedMotion,
              onChanged: widget.onReducedMotionChanged,
              label: 'Reduce motion',
              tone: CyberTone.accent,
            ),
          ],
        ),
      ],
    );
  }

  Widget _grid(List<Widget> children) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final int cols = c.maxWidth > 1000 ? 3 : (c.maxWidth > 640 ? 2 : 1);
        const double gap = 28;
        final double w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap + 8,
          children: <Widget>[
            for (final Widget child in children)
              SizedBox(width: w, child: child),
          ],
        );
      },
    );
  }

  Widget _controls(CyberThemeData theme) {
    return _grid(<Widget>[
      CyberPanel(
        title: 'Buttons',
        child: Wrap(
          spacing: 14,
          runSpacing: 14,
          children: <Widget>[
            CyberButton(
              label: 'Jack in',
              glyph: CyberGlyphKind.power,
              onPressed: () {},
            ),
            CyberButton(
              label: 'Scan',
              variant: CyberButtonVariant.outline,
              glyph: CyberGlyphKind.target,
              onPressed: () {},
            ),
            CyberButton(
              label: 'Ghost',
              variant: CyberButtonVariant.ghost,
              onPressed: () {},
            ),
            CyberButton(
              label: 'Hack',
              tone: CyberTone.secondary,
              onPressed: () {},
            ),
            CyberButton(
              label: 'Abort',
              tone: CyberTone.danger,
              variant: CyberButtonVariant.outline,
              onPressed: () {},
            ),
            const CyberButton(
              label: 'Locked',
              glyph: CyberGlyphKind.lock,
              onPressed: null,
            ),
          ],
        ),
      ),
      CyberPanel(
        title: 'Text fields',
        tone: CyberTone.secondary,
        child: Column(
          children: <Widget>[
            CyberTextField(
              controller: _handle,
              label: 'Handle',
              hint: 'Enter your alias',
            ),
            const SizedBox(height: 16),
            CyberTextField(
              controller: _code,
              label: 'Access code',
              hint: '••••••',
              obscureText: true,
              prefixGlyph: CyberGlyphKind.lock,
              errorText: 'Checksum mismatch. Try again.',
            ),
            const SizedBox(height: 16),
            const CyberTextField(
              label: 'Node (read only)',
              hint: 'relay-07.grid',
              enabled: false,
            ),
          ],
        ),
      ),
      CyberPanel(
        title: 'Checkboxes',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CyberCheckbox(
              value: _encrypt,
              onChanged: (bool v) => setState(() => _encrypt = v),
              label: 'Encrypt traffic',
            ),
            const SizedBox(height: 8),
            CyberCheckbox(
              value: _cloak,
              onChanged: (bool v) => setState(() => _cloak = v),
              label: 'Cloak MAC address',
              tone: CyberTone.secondary,
            ),
            const SizedBox(height: 8),
            const CyberCheckbox(
              value: true,
              onChanged: null,
              label: 'Firmware signed (locked)',
            ),
          ],
        ),
      ),
      CyberPanel(
        title: 'Radio buttons',
        tone: CyberTone.accent,
        child: RadioGroup<_Mode>(
          groupValue: _mode,
          onChanged: (_Mode? m) => setState(() => _mode = m ?? _mode),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CyberRadio<_Mode>(
                value: _Mode.stealth,
                label: 'Stealth',
                tone: CyberTone.accent,
              ),
              SizedBox(height: 8),
              CyberRadio<_Mode>(
                value: _Mode.balanced,
                label: 'Balanced',
                tone: CyberTone.accent,
              ),
              SizedBox(height: 8),
              CyberRadio<_Mode>(
                value: _Mode.assault,
                label: 'Assault',
                tone: CyberTone.accent,
              ),
            ],
          ),
        ),
      ),
      CyberPanel(
        title: 'Switches',
        tone: CyberTone.secondary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CyberSwitch(
              value: _overclock,
              onChanged: (bool v) => setState(() => _overclock = v),
              label: 'Overclock cores',
            ),
            const SizedBox(height: 12),
            CyberSwitch(
              value: _stealthy,
              onChanged: (bool v) => setState(() => _stealthy = v),
              label: 'Silent running',
              tone: CyberTone.secondary,
            ),
            const SizedBox(height: 12),
            const CyberSwitch(
              value: false,
              onChanged: null,
              label: 'Kill switch (locked)',
            ),
          ],
        ),
      ),
      CyberPanel(
        title: 'Sliders',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _caption(theme, 'Signal gain', '${(_signal * 100).round()}%'),
            CyberSlider(
              value: _signal,
              label: 'Signal gain',
              onChanged: (double v) => setState(() => _signal = v),
            ),
            const SizedBox(height: 12),
            _caption(theme, 'Volume', _volume.round().toString()),
            CyberSlider(
              value: _volume,
              min: 0,
              max: 10,
              divisions: 10,
              label: 'Volume',
              tone: CyberTone.secondary,
              valueLabel: (double v) => v.round().toString(),
              onChanged: (double v) => setState(() => _volume = v),
            ),
            const SizedBox(height: 12),
            _caption(theme, 'Disabled', '30%'),
            const CyberSlider(value: 0.3, onChanged: null, label: 'Disabled'),
          ],
        ),
      ),
    ]);
  }

  Widget _caption(CyberThemeData theme, String label, String value) {
    return ExcludeSemantics(
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label.toUpperCase(),
              style: theme.labelStyle(size: 11, color: theme.onSurfaceMuted),
            ),
          ),
          Text(value, style: theme.labelStyle(size: 11, color: theme.primary)),
        ],
      ),
    );
  }

  Widget _data(CyberThemeData theme) {
    const List<(String, String, CyberGlyphKind)> contacts =
        <(String, String, CyberGlyphKind)>[
          ('Vex', 'Fixer // Sector 4', CyberGlyphKind.signal),
          ('Kira-9', 'Netrunner // online', CyberGlyphKind.power),
          ('Halcyon', 'Medtech // away', CyberGlyphKind.target),
          ('Dusk', 'Courier // offline', CyberGlyphKind.lock),
        ];
    return _grid(<Widget>[
      CyberPanel(
        title: 'Progress',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            CyberProgressBar(value: _signal, label: 'Decrypting payload'),
            const SizedBox(height: 18),
            const CyberProgressBar(
              value: 0.9,
              label: 'Heat',
              tone: CyberTone.danger,
              segments: 16,
            ),
            const SizedBox(height: 18),
            const CyberProgressBar(
              label: 'Searching nodes',
              tone: CyberTone.secondary,
            ),
          ],
        ),
      ),
      CyberPanel(
        title: 'Rings & readouts',
        tone: CyberTone.secondary,
        child: Wrap(
          spacing: 24,
          runSpacing: 20,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            CyberRing(value: _signal, label: 'Sync'),
            const CyberRing(label: 'Link', tone: CyberTone.secondary),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CyberReadout(
                  label: 'Heart rate',
                  value: '92',
                  unit: 'bpm',
                  caption: '+4 since last scan',
                ),
                SizedBox(height: 12),
                CyberReadout(
                  label: 'Credits',
                  value: '12,480',
                  tone: CyberTone.accent,
                ),
              ],
            ),
          ],
        ),
      ),
      CyberPanel(
        title: 'List',
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
        child: Column(
          children: <Widget>[
            for (int i = 0; i < contacts.length; i++)
              CyberListTile(
                title: contacts[i].$1,
                subtitle: contacts[i].$2,
                leading: CyberGlyph(contacts[i].$3, size: 20),
                trailing: i == 1
                    ? const CyberTag(
                        '2 new',
                        tone: CyberTone.secondary,
                        filled: true,
                      )
                    : const CyberGlyph(CyberGlyphKind.chevronRight, size: 14),
                selected: i == _selectedContact,
                onTap: () => setState(() => _selectedContact = i),
              ),
          ],
        ),
      ),
      CyberPanel(
        title: 'Scrollbar',
        tone: CyberTone.accent,
        child: SizedBox(
          height: 200,
          child: CyberScrollbar(
            controller: _logScroll,
            tone: CyberTone.accent,
            child: ListView.builder(
              controller: _logScroll,
              padding: const EdgeInsetsDirectional.only(end: 16),
              itemCount: 40,
              itemBuilder: (BuildContext context, int i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  '[${(i * 37 % 60).toString().padLeft(2, '0')}:${(i * 13 % 60).toString().padLeft(2, '0')}] '
                  '${i.isEven ? 'PKT' : 'ACK'} 0x${(i * 2654435761 % 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()} '
                  '${i % 7 == 0 ? 'WARN retry' : 'ok'}',
                  style: theme.labelStyle(
                    size: 11,
                    weight: FontWeight.w400,
                    color: i % 7 == 0 ? theme.accent : theme.onSurfaceMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      const CyberPanel(
        title: 'Dividers & tags',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                CyberTag('Primary'),
                CyberTag('Secondary', tone: CyberTone.secondary),
                CyberTag('Accent', tone: CyberTone.accent),
                CyberTag('Danger', tone: CyberTone.danger, filled: true),
                CyberTag('Success', tone: CyberTone.success),
              ],
            ),
            CyberDivider(label: 'Section break'),
            CyberDivider(tone: CyberTone.secondary),
          ],
        ),
      ),
      CyberPanel(
        title: 'Glyphs',
        tone: CyberTone.secondary,
        child: Wrap(
          spacing: 18,
          runSpacing: 18,
          children: <Widget>[
            for (final CyberGlyphKind k in CyberGlyphKind.values)
              CyberGlyph(k, size: 26),
          ],
        ),
      ),
    ]);
  }

  Widget _overlays(CyberThemeData theme) {
    return _grid(<Widget>[
      CyberPanel(
        title: 'Dialogs',
        child: Wrap(
          spacing: 14,
          runSpacing: 14,
          children: <Widget>[
            CyberButton(label: 'Open dialog', onPressed: _openDialog),
            CyberButton(
              label: 'Danger dialog',
              tone: CyberTone.danger,
              variant: CyberButtonVariant.outline,
              onPressed: () => _openDialog(danger: true),
            ),
          ],
        ),
      ),
      CyberPanel(
        title: 'Menu',
        tone: CyberTone.secondary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CyberMenu(
              items: <CyberMenuItem>[
                CyberMenuItem(
                  label: 'Open deck',
                  glyph: CyberGlyphKind.power,
                  shortcutLabel: 'CTRL+O',
                  onSelected: () => setState(() => _lastMenu = 'OPEN DECK'),
                ),
                CyberMenuItem(
                  label: 'Trace route',
                  glyph: CyberGlyphKind.target,
                  onSelected: () => setState(() => _lastMenu = 'TRACE ROUTE'),
                ),
                const CyberMenuItem(
                  label: 'Export logs (locked)',
                  glyph: CyberGlyphKind.lock,
                ),
                CyberMenuItem(
                  label: 'Self-destruct',
                  glyph: CyberGlyphKind.warning,
                  tone: CyberTone.danger,
                  onSelected: () => setState(() => _lastMenu = 'SELF-DESTRUCT'),
                ),
              ],
              builder: (BuildContext context, MenuController controller) =>
                  CyberButton(
                    label: 'Actions',
                    glyph: CyberGlyphKind.menu,
                    variant: CyberButtonVariant.outline,
                    tone: CyberTone.secondary,
                    onPressed: controller.isOpen
                        ? controller.close
                        : controller.open,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'LAST: $_lastMenu',
              style: theme.labelStyle(size: 11, color: theme.onSurfaceMuted),
            ),
          ],
        ),
      ),
      const CyberPanel(
        title: 'Glitch text',
        tone: CyberTone.accent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CyberGlitchText('SYSTEM BREACH'),
            SizedBox(height: 8),
            CyberGlitchText(
              'signal lost',
              style: TextStyle(fontSize: 18),
              intensity: 0.6,
            ),
          ],
        ),
      ),
    ]);
  }
}
