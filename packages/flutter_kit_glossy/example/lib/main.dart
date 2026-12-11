import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glossy/flutter_kit_glossy.dart';

void main() => runApp(const GlossyGalleryApp());

/// Root of the gallery: a plain [WidgetsApp] themed by [GlossyTheme].
class GlossyGalleryApp extends StatefulWidget {
  /// Creates the gallery app.
  const GlossyGalleryApp({super.key});

  @override
  State<GlossyGalleryApp> createState() => _GlossyGalleryAppState();
}

class _GlossyGalleryAppState extends State<GlossyGalleryApp> {
  // Optional build-time defaults, e.g.
  // flutter run --dart-define=GALLERY_DARK=true --dart-define=GALLERY_ACCENT=lime
  GlossyAccent _accent =
      GlossyAccent.values.asNameMap()[const String.fromEnvironment(
        'GALLERY_ACCENT',
        defaultValue: 'ocean',
      )] ??
      GlossyAccent.ocean;
  bool _dark = const bool.fromEnvironment('GALLERY_DARK');

  GlossyThemeData get _theme => _dark
      ? GlossyThemeData.dark(accent: _accent.color)
      : GlossyThemeData.light(accent: _accent.color);

  @override
  Widget build(BuildContext context) {
    final theme = _theme;
    return AnimatedGlossyTheme(
      data: theme,
      child: WidgetsApp(
        title: 'Glossy Kit Gallery',
        color: theme.accent,
        debugShowCheckedModeBanner: false,
        textStyle: theme.labelStyle,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
        home: GalleryPage(
          accent: _accent,
          dark: _dark,
          onAccentChanged: (a) => setState(() => _accent = a),
          onDarkChanged: (d) => setState(() => _dark = d),
        ),
      ),
    );
  }
}

/// The single gallery page with one card per widget family.
class GalleryPage extends StatefulWidget {
  /// Creates the gallery page.
  const GalleryPage({
    super.key,
    required this.accent,
    required this.dark,
    required this.onAccentChanged,
    required this.onDarkChanged,
  });

  /// Current accent palette.
  final GlossyAccent accent;

  /// Whether dark mode is on.
  final bool dark;

  /// Called to change the accent.
  final ValueChanged<GlossyAccent> onAccentChanged;

  /// Called to toggle dark mode.
  final ValueChanged<bool> onDarkChanged;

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

  String _name(GlossyAccent a) => a.name[0].toUpperCase() + a.name.substring(1);

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return DefaultTextStyle(
      style: theme.labelStyle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color.lerp(theme.background, theme.accent, 0.12)!,
              theme.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GlossyWindow(
              title: 'Glossy Kit Gallery',
              onClose: () {},
              onMinimize: () {},
              expandBody: true,
              padding: const EdgeInsets.all(12),
              toolbar: Center(
                child: GlossyToolbar(
                  spacing: 20,
                  children: <Widget>[
                    GlossyDropdown<GlossyAccent>(
                      semanticLabel: 'Accent color',
                      value: widget.accent,
                      items: <GlossyDropdownItem<GlossyAccent>>[
                        for (final a in GlossyAccent.values)
                          GlossyDropdownItem(value: a, label: _name(a)),
                      ],
                      onChanged: widget.onAccentChanged,
                    ),
                    GlossySwitch(
                      label: 'Dark mode',
                      value: widget.dark,
                      onChanged: widget.onDarkChanged,
                    ),
                  ],
                ),
              ),
              child: GlossyScrollbar(
                controller: _scroll,
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.all(8),
                  child: const Center(
                    child: Wrap(
                      spacing: 20,
                      runSpacing: 20,
                      children: <Widget>[
                        _ButtonsSection(),
                        _TogglesSection(),
                        _SlidersSection(),
                        _FieldsSection(),
                        _TabsSection(),
                        _MenusSection(),
                        _ListSection(),
                        _DialogSection(),
                        _ExtrasSection(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A titled card that holds one widget family.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return SizedBox(
      width: 340,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(theme.radius),
          border: Border.all(color: theme.border.withValues(alpha: 0.5)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: theme.shadow.withValues(alpha: 0.18),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.labelStyle.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final (i, child) in children.indexed) ...<Widget>[
                if (i > 0) const SizedBox(height: 12),
                child,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ButtonsSection extends StatefulWidget {
  const _ButtonsSection();

  @override
  State<_ButtonsSection> createState() => _ButtonsSectionState();
}

class _ButtonsSectionState extends State<_ButtonsSection> {
  int _clicks = 0;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return _Section(
      title: 'Buttons',
      children: <Widget>[
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            GlossyButton(
              label: 'Clicked $_clicks',
              onPressed: () => setState(() => _clicks++),
            ),
            GlossyButton(
              label: 'Secondary',
              variant: GlossyButtonVariant.secondary,
              onPressed: () {},
            ),
            const GlossyButton(label: 'Disabled', onPressed: null),
          ],
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            GlossyButton(
              label: 'Favorite',
              icon: const GlossyGlyph(GlossyGlyphs.heart),
              color: GlossyAccent.bubblegum.color,
              onPressed: () {},
            ),
            GlossyButton(
              label: 'Go',
              icon: const GlossyGlyph(GlossyGlyphs.play),
              color: GlossyAccent.lime.color,
              onPressed: () {},
            ),
          ],
        ),
        GlossyToolbar(
          children: <Widget>[
            for (final (glyph, label) in const <(GlossyGlyphs, String)>[
              (GlossyGlyphs.chevronLeft, 'Back'),
              (GlossyGlyphs.chevronRight, 'Forward'),
              (GlossyGlyphs.search, 'Search'),
              (GlossyGlyphs.star, 'Star'),
              (GlossyGlyphs.settings, 'Settings'),
            ])
              GlossyOrbButton(
                semanticLabel: label,
                onPressed: () {},
                child: GlossyGlyph(glyph),
              ),
            GlossyOrbButton(
              semanticLabel: 'Folder',
              color: theme.neutral,
              onPressed: () {},
              child: GlossyGlyph(GlossyGlyphs.folder, color: theme.text),
            ),
          ],
        ),
      ],
    );
  }
}

class _TogglesSection extends StatefulWidget {
  const _TogglesSection();

  @override
  State<_TogglesSection> createState() => _TogglesSectionState();
}

enum _Size { small, medium, large }

class _TogglesSectionState extends State<_TogglesSection> {
  bool _a = true;
  bool _b = false;
  bool? _mixed;
  _Size _size = _Size.medium;
  bool _wifi = true;
  bool _sound = false;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Check boxes, radios and switches',
      children: <Widget>[
        GlossyCheckbox(
          label: 'Remember me',
          value: _a,
          onChanged: (v) => setState(() => _a = v!),
        ),
        GlossyCheckbox(
          label: 'Send newsletter',
          value: _b,
          onChanged: (v) => setState(() => _b = v!),
        ),
        GlossyCheckbox(
          label: 'Tristate (tap to cycle)',
          tristate: true,
          value: _mixed,
          onChanged: (v) => setState(() => _mixed = v),
        ),
        const GlossyCheckbox(label: 'Disabled', value: true, onChanged: null),
        GlossyRadioGroup<_Size>(
          groupValue: _size,
          onChanged: (v) => setState(() => _size = v),
          child: const Wrap(
            spacing: 16,
            children: <Widget>[
              GlossyRadio(value: _Size.small, label: 'Small'),
              GlossyRadio(value: _Size.medium, label: 'Medium'),
              GlossyRadio(value: _Size.large, label: 'Large'),
            ],
          ),
        ),
        Wrap(
          spacing: 20,
          runSpacing: 10,
          children: <Widget>[
            GlossySwitch(
              label: 'Wi-Fi',
              value: _wifi,
              onChanged: (v) => setState(() => _wifi = v),
            ),
            GlossySwitch(
              label: 'Sound',
              value: _sound,
              onChanged: (v) => setState(() => _sound = v),
            ),
          ],
        ),
      ],
    );
  }
}

class _SlidersSection extends StatefulWidget {
  const _SlidersSection();

  @override
  State<_SlidersSection> createState() => _SlidersSectionState();
}

class _SlidersSectionState extends State<_SlidersSection> {
  double _volume = 0.6;
  double _steps = 3;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return _Section(
      title: 'Sliders and progress',
      children: <Widget>[
        Text('Volume ${(_volume * 100).round()}%', style: theme.labelStyle),
        GlossySlider(
          semanticLabel: 'Volume',
          value: _volume,
          onChanged: (v) => setState(() => _volume = v),
        ),
        Text('Quality ${_steps.round()} of 5', style: theme.labelStyle),
        GlossySlider(
          semanticLabel: 'Quality',
          value: _steps,
          min: 1,
          max: 5,
          divisions: 4,
          semanticFormatterCallback: (v) => '${v.round()} of 5',
          onChanged: (v) => setState(() => _steps = v),
        ),
        GlossyProgressBar(value: _volume, semanticLabel: 'Copying files'),
        const GlossyProgressBar(semanticLabel: 'Connecting'),
        Row(
          children: <Widget>[
            const GlossySpinner(semanticLabel: 'Loading'),
            const SizedBox(width: 10),
            Text('Loading…', style: theme.labelStyle),
          ],
        ),
      ],
    );
  }
}

class _FieldsSection extends StatelessWidget {
  const _FieldsSection();

  @override
  Widget build(BuildContext context) {
    return const _Section(
      title: 'Text fields',
      children: <Widget>[
        GlossyTextField(label: 'Name', placeholder: 'Your name'),
        GlossyTextField(placeholder: 'Search', leading: GlossyGlyphs.search),
        GlossyTextField(
          label: 'Password',
          placeholder: 'At least 8 characters',
          obscureText: true,
        ),
        GlossyTextField(
          label: 'Notes',
          placeholder: 'Multi-line notes',
          maxLines: 3,
        ),
        GlossyTextField(
          label: 'Disabled',
          placeholder: 'Read only',
          enabled: false,
        ),
      ],
    );
  }
}

class _TabsSection extends StatefulWidget {
  const _TabsSection();

  @override
  State<_TabsSection> createState() => _TabsSectionState();
}

class _TabsSectionState extends State<_TabsSection> {
  int _view = 1;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return _Section(
      title: 'Tabs and segmented control',
      children: <Widget>[
        GlossySegmentedTabs(
          labels: const <String>['Icons', 'List', 'Columns'],
          selectedIndex: _view,
          onChanged: (i) => setState(() => _view = i),
        ),
        GlossyTabView(
          labels: const <String>['General', 'Sharing', 'Advanced'],
          children: <Widget>[
            Text('General settings live here.', style: theme.labelStyle),
            Text('Share with friends nearby.', style: theme.labelStyle),
            Text('Only for the brave.', style: theme.labelStyle),
          ],
        ),
      ],
    );
  }
}

class _MenusSection extends StatefulWidget {
  const _MenusSection();

  @override
  State<_MenusSection> createState() => _MenusSectionState();
}

class _MenusSectionState extends State<_MenusSection> {
  String _last = 'nothing yet';
  String? _font = 'Sans';
  bool _grid = true;

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return _Section(
      title: 'Menus and drop-downs',
      children: <Widget>[
        GlossyMenuAnchor(
          builder: (context, isOpen, toggle) => GlossyButton(
            label: isOpen ? 'Close menu' : 'File menu',
            variant: GlossyButtonVariant.secondary,
            icon: const GlossyGlyph(GlossyGlyphs.chevronDown),
            onPressed: toggle,
          ),
          menuChildren: <Widget>[
            GlossyMenuItem(
              label: 'New',
              glyph: GlossyGlyphs.plus,
              shortcutLabel: 'Ctrl+N',
              onSelected: () => setState(() => _last = 'New'),
            ),
            GlossyMenuItem(
              label: 'Open…',
              glyph: GlossyGlyphs.folder,
              shortcutLabel: 'Ctrl+O',
              onSelected: () => setState(() => _last = 'Open'),
            ),
            const GlossyMenuItem(label: 'Save (disabled)', onSelected: null),
            const GlossyMenuDivider(),
            GlossyMenuItem(
              label: 'Show grid',
              checked: _grid,
              onSelected: () => setState(() => _grid = !_grid),
            ),
          ],
        ),
        Text('Last chosen: $_last', style: theme.labelStyle),
        GlossyDropdown<String>(
          semanticLabel: 'Font',
          value: _font,
          items: const <GlossyDropdownItem<String>>[
            GlossyDropdownItem(value: 'Sans', label: 'Sans'),
            GlossyDropdownItem(value: 'Serif', label: 'Serif'),
            GlossyDropdownItem(value: 'Mono', label: 'Monospace'),
          ],
          onChanged: (v) => setState(() => _font = v),
        ),
      ],
    );
  }
}

class _ListSection extends StatefulWidget {
  const _ListSection();

  @override
  State<_ListSection> createState() => _ListSectionState();
}

class _ListSectionState extends State<_ListSection> {
  final ScrollController _controller = ScrollController();
  int _selected = 1;

  static const List<(String, String)> _songs = <(String, String)>[
    ('Bubble Pop Sunrise', 'The Gel Caps · 3:12'),
    ('Chrome Horizon', 'Brushed Steel · 4:05'),
    ('Aquarium Lounge', 'Translucent · 5:40'),
    ('Lime Soda Drive', 'The Gel Caps · 2:58'),
    ('Pixel Rain', 'Low Poly · 3:33'),
    ('Orbital Smile', 'Candy Coat · 4:21'),
    ('Glass Elevator', 'Brushed Steel · 3:47'),
    ('Satellite Mixtape', 'Translucent · 6:02'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return _Section(
      title: 'List and scrollbar',
      children: <Widget>[
        SizedBox(
          height: 220,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.surfaceSunken,
              border: Border.all(color: theme.border.withValues(alpha: 0.6)),
              borderRadius: BorderRadius.circular(theme.radius * 0.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: GlossyScrollbar(
                controller: _controller,
                child: ListView.builder(
                  controller: _controller,
                  itemCount: _songs.length,
                  itemBuilder: (context, i) => GlossyListTile(
                    leading: const GlossyGlyph(GlossyGlyphs.note),
                    title: _songs[i].$1,
                    subtitle: _songs[i].$2,
                    striped: i.isOdd,
                    selected: i == _selected,
                    trailing: i == 0 ? const GlossyBadge(label: 'NEW') : null,
                    onTap: () => setState(() => _selected = i),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DialogSection extends StatefulWidget {
  const _DialogSection();

  @override
  State<_DialogSection> createState() => _DialogSectionState();
}

class _DialogSectionState extends State<_DialogSection> {
  String _answer = 'No answer yet';

  Future<void> _ask() async {
    final result = await showGlossyDialog<bool>(
      context: context,
      builder: (context) => GlossyDialog(
        title: 'Save changes?',
        glyph: GlossyGlyphs.star,
        content: const Text(
          'Your playlist has unsaved changes. Save them before closing?',
        ),
        actions: <Widget>[
          GlossyButton(
            label: 'Don’t save',
            variant: GlossyButtonVariant.secondary,
            onPressed: () => Navigator.pop(context, false),
          ),
          GlossyButton(
            label: 'Save',
            autofocus: true,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() {
      _answer = switch (result) {
        true => 'Saved',
        false => 'Not saved',
        null => 'Dismissed',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return _Section(
      title: 'Dialogs and windows',
      children: <Widget>[
        GlossyButton(label: 'Show dialog', onPressed: _ask),
        Text('Result: $_answer', style: theme.labelStyle),
        GlossyWindow(
          title: 'Inspector',
          onClose: () {},
          padding: const EdgeInsets.all(12),
          child: Text(
            'A window frame you can nest anywhere.',
            style: theme.labelStyle,
          ),
        ),
      ],
    );
  }
}

class _ExtrasSection extends StatelessWidget {
  const _ExtrasSection();

  @override
  Widget build(BuildContext context) {
    final theme = GlossyTheme.of(context);
    return _Section(
      title: 'Metal, reflections and badges',
      children: <Widget>[
        GlossyMetalPanel(
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Brushed metal panel',
                  style: theme.labelStyle.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const GlossyBadge(label: '3'),
            ],
          ),
        ),
        Center(
          child: GlossyReflection(
            child: SizedBox.square(
              dimension: 72,
              child: GelSurface(
                color: theme.accent,
                borderRadius: BorderRadius.circular(18),
                glossStrength: theme.glossStrength,
                shadowColor: theme.shadow,
                child: Center(
                  child: GlossyGlyph(
                    GlossyGlyphs.note,
                    size: 38,
                    color: theme.onAccent,
                  ),
                ),
              ),
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final a in GlossyAccent.values)
              GlossyBadge(label: a.name.toUpperCase(), color: a.color),
          ],
        ),
      ],
    );
  }
}
