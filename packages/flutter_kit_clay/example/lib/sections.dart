import 'package:flutter/widgets.dart';
import 'package:flutter_kit_clay/flutter_kit_clay.dart';

/// A titled clay card that holds one gallery section.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return ClayCard(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(header: true, child: Text(title, style: theme.titleStyle)),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class ButtonsSection extends StatefulWidget {
  const ButtonsSection({super.key});

  @override
  State<ButtonsSection> createState() => _ButtonsSectionState();
}

class _ButtonsSectionState extends State<ButtonsSection> {
  int _likes = 3;
  final Set<String> _chips = <String>{'Cozy'};

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Buttons',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 14,
            runSpacing: 16,
            children: <Widget>[
              ClayButton(
                tone: ClayTone.primary,
                onPressed: () {},
                child: const Text('Primary'),
              ),
              ClayButton(
                tone: ClayTone.secondary,
                onPressed: () {},
                child: const Text('Secondary'),
              ),
              ClayButton(onPressed: () {}, child: const Text('Neutral')),
              ClayButton(
                tone: ClayTone.danger,
                leading: const ClayGlyph(ClayGlyphs.close),
                onPressed: () {},
                child: const Text('Delete'),
              ),
              const ClayButton(onPressed: null, child: Text('Disabled')),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              ClayIconButton(
                semanticLabel: 'Like, $_likes likes',
                tone: ClayTone.primary,
                icon: const ClayGlyph(ClayGlyphs.heart),
                onPressed: () => setState(() => _likes++),
              ),
              ClayIconButton(
                semanticLabel: 'Add',
                icon: const ClayGlyph(ClayGlyphs.plus),
                onPressed: () {},
              ),
              ClayIconButton(
                semanticLabel: 'Send',
                tone: ClayTone.secondary,
                icon: const ClayGlyph(ClayGlyphs.send),
                onPressed: () {},
              ),
              ClayIconButton(
                semanticLabel: 'Search',
                size: 44,
                icon: const ClayGlyph(ClayGlyphs.search),
                onPressed: () {},
              ),
              ExcludeSemantics(child: Text('$_likes likes')),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: <Widget>[
              for (final String c in <String>['Cozy', 'Bright', 'Calm', 'Bold'])
                ClayChip(
                  label: c,
                  selected: _chips.contains(c),
                  leading: _chips.contains(c)
                      ? const ClayGlyph(ClayGlyphs.check)
                      : null,
                  onSelected: (bool on) =>
                      setState(() => on ? _chips.add(c) : _chips.remove(c)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _Size { small, medium, large }

class SelectionSection extends StatefulWidget {
  const SelectionSection({super.key});

  @override
  State<SelectionSection> createState() => _SelectionSectionState();
}

class _SelectionSectionState extends State<SelectionSection> {
  bool _sprinkles = true;
  bool _glaze = false;
  _Size _size = _Size.medium;
  bool _wifi = true;
  bool _sound = false;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return SectionCard(
      title: 'Checkboxes, radios, switches',
      child: Wrap(
        spacing: 28,
        runSpacing: 16,
        children: <Widget>[
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClayCheckbox(
                label: 'Sprinkles',
                value: _sprinkles,
                onChanged: (bool v) => setState(() => _sprinkles = v),
              ),
              ClayCheckbox(
                label: 'Glaze',
                value: _glaze,
                onChanged: (bool v) => setState(() => _glaze = v),
              ),
              const ClayCheckbox(
                label: 'Unavailable',
                value: true,
                onChanged: null,
              ),
            ],
          ),
          RadioGroup<_Size>(
            groupValue: _size,
            onChanged: (_Size? v) => setState(() => _size = v ?? _size),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ClayRadio<_Size>(value: _Size.small, label: 'Small'),
                ClayRadio<_Size>(value: _Size.medium, label: 'Medium'),
                ClayRadio<_Size>(value: _Size.large, label: 'Large'),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              ClaySwitch(
                label: 'Wi-Fi',
                value: _wifi,
                onChanged: (bool v) => setState(() => _wifi = v),
              ),
              const SizedBox(height: 6),
              ClaySwitch(
                label: 'Sound',
                value: _sound,
                onChanged: (bool v) => setState(() => _sound = v),
              ),
              const SizedBox(height: 6),
              const ClaySwitch(label: 'Locked', value: false, onChanged: null),
            ],
          ),
          Text(
            'Order: ${_size.name}${_sprinkles ? ', sprinkles' : ''}'
            '${_glaze ? ', glaze' : ''}',
            style: theme.captionStyle,
          ),
        ],
      ),
    );
  }
}

class TextFieldsSection extends StatefulWidget {
  const TextFieldsSection({super.key});

  @override
  State<TextFieldsSection> createState() => _TextFieldsSectionState();
}

class _TextFieldsSectionState extends State<TextFieldsSection> {
  final TextEditingController _email = TextEditingController(
    text: 'clay@studio',
  );

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String email = _email.text;
    final bool valid =
        email.isEmpty || RegExp(r'^\S+@\S+\.\S+$').hasMatch(email);
    return SectionCard(
      title: 'Text fields',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const ClayTextField(
            label: 'Name',
            placeholder: 'What should we call you?',
            prefix: ClayGlyph(ClayGlyphs.person),
            autofillHints: <String>[AutofillHints.name],
          ),
          const SizedBox(height: 18),
          ClayTextField(
            label: 'Email',
            controller: _email,
            placeholder: 'you@example.com',
            keyboardType: TextInputType.emailAddress,
            autofillHints: const <String>[AutofillHints.email],
            errorText: valid ? null : 'That address needs a dot after the @.',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 18),
          const ClayTextField(
            label: 'Password',
            placeholder: 'At least 8 characters',
            obscureText: true,
          ),
          const SizedBox(height: 18),
          const ClayTextField(placeholder: 'Leave a note…', maxLines: 3),
        ],
      ),
    );
  }
}

class SlidersSection extends StatefulWidget {
  const SlidersSection({super.key});

  @override
  State<SlidersSection> createState() => _SlidersSectionState();
}

class _SlidersSectionState extends State<SlidersSection> {
  double _volume = 0.6;
  double _rating = 3;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return SectionCard(
      title: 'Sliders',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Softness ${(_volume * 100).round()}%',
            style: theme.captionStyle,
          ),
          ClaySlider(
            semanticLabel: 'Softness',
            value: _volume,
            onChanged: (double v) => setState(() => _volume = v),
          ),
          const SizedBox(height: 12),
          Text('Stars ${_rating.round()} of 5', style: theme.captionStyle),
          ClaySlider(
            semanticLabel: 'Stars',
            value: _rating,
            min: 1,
            max: 5,
            divisions: 4,
            semanticFormatterCallback: (double v) => '${v.round()} stars',
            onChanged: (double v) => setState(() => _rating = v),
          ),
          const SizedBox(height: 12),
          Text('Disabled', style: theme.captionStyle),
          const ClaySlider(value: 0.3, onChanged: null),
        ],
      ),
    );
  }
}

class ProgressSection extends StatefulWidget {
  const ProgressSection({super.key});

  @override
  State<ProgressSection> createState() => _ProgressSectionState();
}

class _ProgressSectionState extends State<ProgressSection> {
  double _progress = 0.45;

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return SectionCard(
      title: 'Progress',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ClayProgressBar(value: _progress, semanticLabel: 'Upload'),
          const SizedBox(height: 18),
          const ClayProgressBar(semanticLabel: 'Loading'),
          const SizedBox(height: 22),
          Row(
            children: <Widget>[
              ClayProgressRing(
                value: _progress,
                semanticLabel: 'Upload',
                child: Text('${(_progress * 100).round()}%'),
              ),
              const SizedBox(width: 22),
              const ClayProgressRing(size: 56, semanticLabel: 'Loading'),
              const Spacer(),
              ClayIconButton(
                semanticLabel: 'Less progress',
                icon: const ClayGlyph(ClayGlyphs.minus),
                onPressed: () => setState(
                  () => _progress = (_progress - 0.15).clamp(0.0, 1.0),
                ),
              ),
              const SizedBox(width: 12),
              ClayIconButton(
                semanticLabel: 'More progress',
                tone: ClayTone.primary,
                icon: const ClayGlyph(ClayGlyphs.plus),
                onPressed: () => setState(
                  () => _progress = (_progress + 0.15).clamp(0.0, 1.0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Spinners pause when the system asks for reduced motion.',
            style: theme.captionStyle,
          ),
        ],
      ),
    );
  }
}

class TabsSection extends StatefulWidget {
  const TabsSection({super.key});

  @override
  State<TabsSection> createState() => _TabsSectionState();
}

class _TabsSectionState extends State<TabsSection> {
  int _tab = 0;

  static const List<(String, String)> _pages = <(String, String)>[
    ('Today', 'Three pots on the wheel, one in the kiln.'),
    ('Week', 'Glaze day on Thursday, market on Saturday.'),
    ('Month', 'Restock pastel slips and order more clay.'),
  ];

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return SectionCard(
      title: 'Tabs',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ClayTabBar(
            tabs: <ClayTab>[
              for (final (String, String) p in _pages) ClayTab(label: p.$1),
            ],
            selectedIndex: _tab,
            onChanged: (int i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 18),
          ClaySurface(
            depth: -0.5,
            padding: const EdgeInsets.all(18),
            child: IndexedStack(
              index: _tab,
              children: <Widget>[
                for (final (String, String) p in _pages)
                  Text(p.$2, style: theme.bodyStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MenusDialogsSection extends StatefulWidget {
  const MenusDialogsSection({super.key});

  @override
  State<MenusDialogsSection> createState() => _MenusDialogsSectionState();
}

class _MenusDialogsSectionState extends State<MenusDialogsSection> {
  String _last = 'Nothing chosen yet';

  Future<void> _confirm() async {
    final bool? ok = await showClayDialog<bool>(
      context: context,
      builder: (BuildContext context) => ClayDialog(
        icon: const ClayGlyph(ClayGlyphs.bell),
        title: 'Fire the kiln?',
        content: const Text(
          'Everything on the shelf will be baked. Pieces that are still '
          'wet may crack.',
        ),
        actions: <Widget>[
          ClayButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not yet'),
          ),
          ClayButton(
            tone: ClayTone.primary,
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Fire it'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(
      () => _last = switch (ok) {
        true => 'Kiln fired',
        false => 'Kiln left cold',
        null => 'Dialog dismissed',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    void pick(String s) => setState(() => _last = s);
    return SectionCard(
      title: 'Menus and dialogs',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: <Widget>[
              ClayMenuAnchor(
                builder: (BuildContext context, MenuController controller) =>
                    ClayButton(
                      leading: const ClayGlyph(ClayGlyphs.menu),
                      onPressed: () => controller.isOpen
                          ? controller.close()
                          : controller.open(),
                      child: const Text('Shape'),
                    ),
                menuChildren: <Widget>[
                  ClayMenuItem(
                    leading: const ClayGlyph(ClayGlyphs.star),
                    trailing: const Text('S'),
                    onPressed: () => pick('Star shape'),
                    child: const Text('Star'),
                  ),
                  ClayMenuItem(
                    leading: const ClayGlyph(ClayGlyphs.heart),
                    trailing: const Text('H'),
                    onPressed: () => pick('Heart shape'),
                    child: const Text('Heart'),
                  ),
                  ClayMenuItem(
                    leading: const ClayGlyph(ClayGlyphs.home),
                    onPressed: () => pick('House shape'),
                    child: const Text('House'),
                  ),
                  const ClayDivider(
                    thickness: 5,
                    margin: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  ),
                  const ClayMenuItem(onPressed: null, child: Text('Archived')),
                ],
              ),
              ClayButton(
                tone: ClayTone.secondary,
                onPressed: _confirm,
                child: const Text('Open dialog'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(_last, style: theme.captionStyle),
          ),
        ],
      ),
    );
  }
}

class ListSection extends StatefulWidget {
  const ListSection({super.key});

  @override
  State<ListSection> createState() => _ListSectionState();
}

class _ListSectionState extends State<ListSection> {
  final ScrollController _scroll = ScrollController();
  int _selected = 1;
  final Set<int> _muted = <int>{2};

  static const List<(String, String, String)> _people =
      <(String, String, String)>[
        ('Ada', 'Moulded a teapot', 'AD'),
        ('Bea', 'Shared a glaze recipe', 'BE'),
        ('Cy', 'Left a comment', 'CY'),
        ('Dot', 'Started following you', 'DO'),
        ('Eli', 'Liked your bowl', 'EL'),
        ('Fen', 'Joined the studio', 'FE'),
      ];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    final List<Color> tints = <Color>[
      theme.primary,
      theme.secondary,
      theme.success,
    ];
    return SectionCard(
      title: 'List and scrollbar',
      child: ClaySurface(
        depth: -0.5,
        height: 300,
        padding: const EdgeInsets.fromLTRB(4, 4, 0, 4),
        child: ClayScrollbar(
          controller: _scroll,
          child: ListView.separated(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(12, 12, 22, 12),
            itemCount: _people.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (BuildContext context, int i) {
              final (String name, String what, String initials) = _people[i];
              return ClayListTile(
                selected: i == _selected,
                onTap: () => setState(() => _selected = i),
                leading: ClayAvatar(
                  initials: initials,
                  color: tints[i % tints.length],
                  semanticLabel: name,
                ),
                title: Text(name),
                subtitle: Text(what),
                trailing: i == 0
                    ? const ClayBadge(label: '3')
                    : i == 2
                    ? ClaySwitch(
                        value: !_muted.contains(i),
                        onChanged: (bool on) => setState(
                          () => on ? _muted.remove(i) : _muted.add(i),
                        ),
                      )
                    : const ClayGlyph(ClayGlyphs.chevronRight),
              );
            },
          ),
        ),
      ),
    );
  }
}

class SurfacesSection extends StatelessWidget {
  const SurfacesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ClayThemeData theme = ClayTheme.of(context);
    return SectionCard(
      title: 'Clay depth and glyphs',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              for (final double d in <double>[-1, -0.5, 0, 0.5, 1, 1.5])
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ClaySurface(width: 56, height: 56, depth: d),
                    const SizedBox(height: 8),
                    Text(d > 0 ? '+$d' : '$d', style: theme.captionStyle),
                  ],
                ),
            ],
          ),
          const ClayDivider(margin: EdgeInsets.symmetric(vertical: 18)),
          Wrap(
            spacing: 18,
            runSpacing: 18,
            children: <Widget>[
              for (final ClayGlyphs g in ClayGlyphs.values)
                ClayGlyph(g, semanticLabel: g.name),
            ],
          ),
        ],
      ),
    );
  }
}
