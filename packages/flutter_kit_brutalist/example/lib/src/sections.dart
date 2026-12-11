import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_brutalist/flutter_kit_brutalist.dart';

/// Vertical spacing used between demo rows.
class _Gap extends StatelessWidget {
  const _Gap([this.factor = 2]);

  final double factor;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: BrutalistTheme.of(context).spacing * factor);
}

/// A small caption above a group of demos.
class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: theme.spacing),
      child: Text(text.toUpperCase(), style: theme.textStyles.caption),
    );
  }
}

/// Buttons in every tone and size, plus icon buttons.
class ButtonsSection extends StatefulWidget {
  /// Creates the section.
  const ButtonsSection({super.key});

  @override
  State<ButtonsSection> createState() => _ButtonsSectionState();
}

class _ButtonsSectionState extends State<ButtonsSection> {
  int _clicks = 0;
  bool _liked = false;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final double gap = theme.spacing * 1.5;
    void tap() => setState(() => _clicks++);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _Caption('Tones'),
        Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            BrutalButton(onPressed: tap, child: const Text('Primary')),
            BrutalButton(
              onPressed: tap,
              tone: BrutalTone.secondary,
              child: const Text('Secondary'),
            ),
            BrutalButton(
              onPressed: tap,
              tone: BrutalTone.accent,
              child: const Text('Accent'),
            ),
            BrutalButton(
              onPressed: tap,
              tone: BrutalTone.neutral,
              child: const Text('Neutral'),
            ),
            BrutalButton(
              onPressed: tap,
              tone: BrutalTone.danger,
              leading: BrutalIcons.close,
              child: const Text('Delete'),
            ),
            const BrutalButton(onPressed: null, child: Text('Disabled')),
          ],
        ),
        const _Gap(),
        const _Caption('Sizes'),
        Wrap(
          spacing: gap,
          runSpacing: gap,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            BrutalButton(
              onPressed: tap,
              size: BrutalButtonSize.small,
              child: const Text('Small'),
            ),
            BrutalButton(onPressed: tap, child: const Text('Medium')),
            BrutalButton(
              onPressed: tap,
              size: BrutalButtonSize.large,
              tone: BrutalTone.success,
              trailing: BrutalIcons.arrowRight,
              child: const Text('Large'),
            ),
          ],
        ),
        const _Gap(),
        const _Caption('Icon buttons'),
        Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            BrutalTooltip(
              message: 'Search',
              child: BrutalIconButton(
                icon: BrutalIcons.search,
                semanticLabel: 'Search',
                onPressed: tap,
              ),
            ),
            BrutalTooltip(
              message: _liked ? 'Unlike' : 'Like',
              child: BrutalIconButton(
                icon: BrutalIcons.heart,
                semanticLabel: 'Like',
                selected: _liked,
                onPressed: () => setState(() => _liked = !_liked),
              ),
            ),
            BrutalIconButton(
              icon: BrutalIcons.plus,
              semanticLabel: 'Add',
              tone: BrutalTone.primary,
              onPressed: tap,
            ),
            const BrutalIconButton(
              icon: BrutalIcons.minus,
              semanticLabel: 'Remove',
              onPressed: null,
            ),
          ],
        ),
        const _Gap(),
        BrutalButton(
          onPressed: tap,
          expand: true,
          tone: BrutalTone.warning,
          child: Text('Pressed $_clicks times'),
        ),
      ],
    );
  }
}

/// Text fields with labels, hints, errors, icons and counters.
class TextFieldsSection extends StatefulWidget {
  /// Creates the section.
  const TextFieldsSection({super.key});

  @override
  State<TextFieldsSection> createState() => _TextFieldsSectionState();
}

class _TextFieldsSectionState extends State<TextFieldsSection> {
  final TextEditingController _email = TextEditingController();
  bool _touched = false;
  bool _showPassword = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  String? get _emailError {
    if (!_touched) {
      return null;
    }
    final String v = _email.text.trim();
    if (v.isEmpty) {
      return 'Email is required.';
    }
    return v.contains('@') ? null : 'That does not look like an email.';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const BrutalTextField(
          label: 'Name',
          hintText: 'Ada Lovelace',
          helperText: 'As it should appear on your badge.',
          textCapitalization: TextCapitalization.words,
        ),
        const _Gap(3),
        BrutalTextField(
          controller: _email,
          label: 'Email',
          hintText: 'you@example.com',
          prefixIcon: BrutalIcons.search,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const <String>[AutofillHints.email],
          errorText: _emailError,
          onChanged: (_) => setState(() => _touched = true),
        ),
        const _Gap(3),
        BrutalTextField(
          label: 'Password',
          obscureText: !_showPassword,
          hintText: 'At least 12 characters',
          suffix: BrutalTooltip(
            message: _showPassword ? 'Hide password' : 'Show password',
            child: BrutalCheckbox(
              value: _showPassword,
              onChanged: (bool? v) => setState(() => _showPassword = v!),
              tone: BrutalTone.accent,
            ),
          ),
        ),
        const _Gap(3),
        const BrutalTextField(
          label: 'Bio',
          hintText: 'Say something loud.',
          maxLines: 4,
          minLines: 3,
          maxLength: 140,
        ),
        const _Gap(3),
        const BrutalTextField(
          label: 'Disabled',
          hintText: 'Cannot type here',
          enabled: false,
        ),
      ],
    );
  }
}

enum _Plan { free, pro, team }

/// Checkboxes (including tristate) and a radio group.
class ChecksSection extends StatefulWidget {
  /// Creates the section.
  const ChecksSection({super.key});

  @override
  State<ChecksSection> createState() => _ChecksSectionState();
}

class _ChecksSectionState extends State<ChecksSection> {
  final List<bool> _toppings = <bool>[true, false, false];
  _Plan? _plan = _Plan.pro;

  bool? get _all {
    if (_toppings.every((bool t) => t)) {
      return true;
    }
    return _toppings.any((bool t) => t) ? null : false;
  }

  @override
  Widget build(BuildContext context) {
    const List<String> names = <String>['Cheese', 'Pickles', 'Hot sauce'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _Caption('Checkboxes'),
        BrutalCheckbox(
          value: _all,
          tristate: true,
          tone: BrutalTone.primary,
          label: const Text('All toppings'),
          onChanged: (bool? v) =>
              setState(() => _toppings.fillRange(0, 3, v ?? false)),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < names.length; i++)
                BrutalCheckbox(
                  value: _toppings[i],
                  label: Text(names[i]),
                  onChanged: (bool? v) => setState(() => _toppings[i] = v!),
                ),
            ],
          ),
        ),
        const BrutalCheckbox(
          value: true,
          onChanged: null,
          label: Text('Disabled'),
        ),
        const _Gap(),
        const _Caption('Radio group'),
        RadioGroup<_Plan>(
          groupValue: _plan,
          onChanged: (_Plan? v) => setState(() => _plan = v),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              BrutalRadio<_Plan>(value: _Plan.free, label: Text('Free')),
              BrutalRadio<_Plan>(value: _Plan.pro, label: Text('Pro')),
              BrutalRadio<_Plan>(
                value: _Plan.team,
                label: Text('Team (sold out)'),
                enabled: false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Switches and sliders.
class SwitchesSection extends StatefulWidget {
  /// Creates the section.
  const SwitchesSection({super.key});

  @override
  State<SwitchesSection> createState() => _SwitchesSectionState();
}

class _SwitchesSectionState extends State<SwitchesSection> {
  bool _wifi = true;
  bool _alarm = false;
  double _volume = 0.6;
  double _stars = 3;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _Caption('Switches'),
        BrutalSwitch(
          value: _wifi,
          label: const Text('Wi-Fi'),
          onChanged: (bool v) => setState(() => _wifi = v),
        ),
        BrutalSwitch(
          value: _alarm,
          tone: BrutalTone.danger,
          label: const Text('Alarm'),
          onChanged: (bool v) => setState(() => _alarm = v),
        ),
        const BrutalSwitch(
          value: true,
          onChanged: null,
          label: Text('Disabled'),
        ),
        const _Gap(),
        _Caption('Volume  ${(_volume * 100).round()}%'),
        BrutalSlider(
          value: _volume,
          semanticLabel: 'Volume',
          onChanged: (double v) => setState(() => _volume = v),
        ),
        const _Gap(),
        _Caption('Rating  ${_stars.round()} of 5'),
        BrutalSlider(
          value: _stars,
          min: 1,
          max: 5,
          divisions: 4,
          tone: BrutalTone.secondary,
          semanticLabel: 'Rating',
          semanticFormatterCallback: (double v) => '${v.round()} stars',
          onChanged: (double v) => setState(() => _stars = v),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            for (int i = 1; i <= 5; i++)
              BrutalIcon(
                BrutalIcons.star,
                size: 18,
                color: i <= _stars ? theme.colors.ink : theme.colors.muted,
              ),
          ],
        ),
        const _Gap(),
        const _Caption('Disabled'),
        const BrutalSlider(value: 0.3, onChanged: null),
      ],
    );
  }
}

/// Determinate and indeterminate progress.
class ProgressSection extends StatefulWidget {
  /// Creates the section.
  const ProgressSection({super.key});

  @override
  State<ProgressSection> createState() => _ProgressSectionState();
}

class _ProgressSectionState extends State<ProgressSection> {
  double _value = 0.35;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _Caption('Determinate'),
        BrutalProgressBar(
          value: _value,
          showPercentage: true,
          semanticLabel: 'Upload',
        ),
        const _Gap(),
        Row(
          children: <Widget>[
            BrutalButton(
              size: BrutalButtonSize.small,
              tone: BrutalTone.neutral,
              leading: BrutalIcons.minus,
              onPressed: _value <= 0
                  ? null
                  : () => setState(() => _value = (_value - 0.1).clamp(0, 1)),
              child: const Text('Less'),
            ),
            SizedBox(width: theme.spacing * 1.5),
            BrutalButton(
              size: BrutalButtonSize.small,
              tone: BrutalTone.neutral,
              leading: BrutalIcons.plus,
              onPressed: _value >= 1
                  ? null
                  : () => setState(() => _value = (_value + 0.1).clamp(0, 1)),
              child: const Text('More'),
            ),
          ],
        ),
        const _Gap(3),
        const _Caption('Indeterminate'),
        const BrutalProgressBar(
          tone: BrutalTone.primary,
          semanticLabel: 'Syncing',
        ),
        const _Gap(3),
        Row(
          children: <Widget>[
            const BrutalSpinner(),
            SizedBox(width: theme.spacing * 2),
            const BrutalSpinner(size: 28, tone: BrutalTone.accent),
            SizedBox(width: theme.spacing * 2),
            const Text('Crunching numbers…'),
          ],
        ),
      ],
    );
  }
}

/// A tab bar over a panel.
class TabsSection extends StatefulWidget {
  /// Creates the section.
  const TabsSection({super.key});

  @override
  State<TabsSection> createState() => _TabsSectionState();
}

class _TabsSectionState extends State<TabsSection> {
  int _index = 0;

  static const List<String> _bodies = <String>[
    'Everything that happened today, in one loud list.',
    'Things you starred. Nothing subtle about it.',
    'Old stuff. Still bold, just older.',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BrutalTabBar(
          tabs: const <String>['Inbox', 'Starred', 'Archive'],
          selectedIndex: _index,
          onChanged: (int i) => setState(() => _index = i),
        ),
        BrutalTabPanel(
          child: SizedBox(height: 80, child: Text(_bodies[_index])),
        ),
      ],
    );
  }
}

/// A pop-up menu and a dropdown.
class MenusSection extends StatefulWidget {
  /// Creates the section.
  const MenusSection({super.key});

  @override
  State<MenusSection> createState() => _MenusSectionState();
}

class _MenusSectionState extends State<MenusSection> {
  String _last = 'Nothing yet';
  bool _pinned = false;
  String? _font = 'grotesk';

  @override
  Widget build(BuildContext context) {
    void pick(String what) => setState(() => _last = what);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _Caption('Menu'),
        Row(
          children: <Widget>[
            BrutalMenuAnchor(
              semanticLabel: 'File actions',
              menuChildren: <Widget>[
                BrutalMenuItem(
                  label: 'New file',
                  leading: BrutalIcons.plus,
                  shortcutLabel: 'Ctrl+N',
                  onPressed: () => pick('New file'),
                ),
                BrutalMenuItem(
                  label: 'Search',
                  leading: BrutalIcons.search,
                  shortcutLabel: 'Ctrl+F',
                  onPressed: () => pick('Search'),
                ),
                BrutalMenuItem(
                  label: 'Pinned',
                  checked: _pinned,
                  onPressed: () => setState(() => _pinned = !_pinned),
                ),
                const BrutalMenuItem(label: 'Share (soon)', onPressed: null),
                const BrutalMenuDivider(),
                BrutalMenuItem(
                  label: 'Delete',
                  leading: BrutalIcons.close,
                  tone: BrutalTone.danger,
                  onPressed: () => pick('Delete'),
                ),
              ],
              builder: (BuildContext context, MenuController controller) =>
                  BrutalButton(
                    tone: BrutalTone.neutral,
                    trailing: BrutalIcons.chevronDown,
                    onPressed: () => controller.isOpen
                        ? controller.close()
                        : controller.open(),
                    child: const Text('File'),
                  ),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text('Last action: $_last')),
          ],
        ),
        const _Gap(3),
        const _Caption('Dropdown'),
        BrutalDropdown<String>(
          semanticLabel: 'Font',
          value: _font,
          items: const <BrutalDropdownItem<String>>[
            BrutalDropdownItem<String>(value: 'grotesk', label: 'Grotesk'),
            BrutalDropdownItem<String>(value: 'mono', label: 'Monospace'),
            BrutalDropdownItem<String>(value: 'serif', label: 'Slab serif'),
          ],
          onChanged: (String v) => setState(() => _font = v),
        ),
      ],
    );
  }
}

/// A modal dialog, an alert dialog and an inline window.
class DialogsSection extends StatefulWidget {
  /// Creates the section.
  const DialogsSection({super.key});

  @override
  State<DialogsSection> createState() => _DialogsSectionState();
}

class _DialogsSectionState extends State<DialogsSection> {
  String _result = 'No answer yet';

  Future<void> _confirm() async {
    final bool? ok = await showBrutalDialog<bool>(
      context: context,
      builder: (BuildContext context) => BrutalDialog(
        title: 'Delete everything?',
        titleTone: BrutalTone.danger,
        isAlert: true,
        content: const Text(
          'This removes all 42 files. There is no undo, '
          'and no soft pastel warning either.',
        ),
        actions: <Widget>[
          BrutalButton(
            tone: BrutalTone.neutral,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          BrutalButton(
            tone: BrutalTone.danger,
            autofocus: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted) {
      return;
    }
    setState(
      () => _result = switch (ok) {
        true => 'Deleted (pretend)',
        false => 'Kept',
        null => 'Dismissed',
      },
    );
  }

  Future<void> _info() {
    return showBrutalDialog<void>(
      context: context,
      builder: (BuildContext context) => BrutalDialog(
        title: 'Hello',
        content: const Text(
          'Dialogs close with the X, Escape, or a tap '
          'outside.',
        ),
        actions: <Widget>[
          BrutalButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: theme.spacing * 1.5,
          runSpacing: theme.spacing * 1.5,
          children: <Widget>[
            BrutalButton(
              tone: BrutalTone.accent,
              onPressed: _info,
              child: const Text('Open dialog'),
            ),
            BrutalButton(
              tone: BrutalTone.danger,
              onPressed: _confirm,
              child: const Text('Confirm delete'),
            ),
          ],
        ),
        const _Gap(),
        Text('Result: $_result'),
        const _Gap(3),
        const _Caption('Inline window'),
        BrutalWindow(
          title: 'notes.txt',
          titleTone: BrutalTone.success,
          onClose: () {},
          child: const Text(
            'Windows are plain panels with a title bar. '
            'Use them for side panels, or inside dialogs.',
          ),
        ),
      ],
    );
  }
}

/// Tappable, selected and static list tiles.
class ListSection extends StatefulWidget {
  /// Creates the section.
  const ListSection({super.key});

  @override
  State<ListSection> createState() => _ListSectionState();
}

class _ListSectionState extends State<ListSection> {
  int _selected = 1;
  bool _notify = true;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    const List<(BrutalIcons, String, String)> rows =
        <(BrutalIcons, String, String)>[
          (BrutalIcons.star, 'Favorites', '12 items'),
          (BrutalIcons.bolt, 'Quick actions', '3 shortcuts'),
          (BrutalIcons.heart, 'Liked', '128 posts'),
        ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < rows.length; i++) ...<Widget>[
          BrutalListTile(
            leading: BrutalIcon(rows[i].$1),
            title: Text(rows[i].$2),
            subtitle: Text(rows[i].$3),
            trailing: const BrutalIcon(BrutalIcons.chevronRight),
            selected: _selected == i,
            onTap: () => setState(() => _selected = i),
          ),
          SizedBox(height: theme.spacing * 1.5),
        ],
        BrutalListTile(
          title: const Text('Notifications'),
          subtitle: const Text('A tile with a switch'),
          trailing: BrutalSwitch(
            value: _notify,
            onChanged: (bool v) => setState(() => _notify = v),
          ),
        ),
        SizedBox(height: theme.spacing * 1.5),
        const BrutalListTile(
          title: Text('Disabled'),
          subtitle: Text('Not available'),
          enabled: false,
        ),
      ],
    );
  }
}

/// Filter chips and badges.
class ChipsSection extends StatefulWidget {
  /// Creates the section.
  const ChipsSection({super.key});

  @override
  State<ChipsSection> createState() => _ChipsSectionState();
}

class _ChipsSectionState extends State<ChipsSection> {
  final Set<String> _on = <String>{'Design'};
  final List<String> _tags = <String>['flutter', 'dart', 'brutalism'];

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final double gap = theme.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _Caption('Filter chips'),
        Wrap(
          spacing: gap,
          children: <Widget>[
            for (final String f in <String>['Design', 'Code', 'Music', 'Food'])
              BrutalChip(
                label: f,
                selected: _on.contains(f),
                onSelected: (bool v) =>
                    setState(() => v ? _on.add(f) : _on.remove(f)),
              ),
          ],
        ),
        const _Gap(),
        const _Caption('Removable'),
        Wrap(
          spacing: gap,
          children: <Widget>[
            for (final String t in _tags)
              BrutalChip(
                label: '#$t',
                tone: BrutalTone.accent,
                selected: true,
                onDeleted: () => setState(() => _tags.remove(t)),
              ),
            if (_tags.isEmpty)
              BrutalButton(
                size: BrutalButtonSize.small,
                tone: BrutalTone.neutral,
                onPressed: () => setState(
                  () => _tags.addAll(<String>['flutter', 'dart', 'brutalism']),
                ),
                child: const Text('Restore tags'),
              ),
          ],
        ),
        const _Gap(3),
        const _Caption('Badges'),
        const Wrap(
          spacing: 16,
          runSpacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            BrutalBadge(label: 'New', rotation: -6),
            BrutalBadge(label: 'Beta', tone: BrutalTone.accent),
            BrutalBadge(label: '99+', tone: BrutalTone.primary),
            BrutalBadge(label: 'Sale', tone: BrutalTone.success, rotation: 4),
          ],
        ),
      ],
    );
  }
}

/// Alerts in each tone.
class AlertsSection extends StatefulWidget {
  /// Creates the section.
  const AlertsSection({super.key});

  @override
  State<AlertsSection> createState() => _AlertsSectionState();
}

class _AlertsSectionState extends State<AlertsSection> {
  bool _showDismissable = true;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    final SizedBox gap = SizedBox(height: theme.spacing * 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const BrutalAlert(message: 'Heads up: this is an info alert.'),
        gap,
        const BrutalAlert(
          title: 'Saved',
          message: 'Your changes are live.',
          tone: BrutalTone.success,
        ),
        gap,
        const BrutalAlert(
          title: 'Careful',
          message: 'Your trial ends in 3 days.',
          tone: BrutalTone.warning,
        ),
        gap,
        if (_showDismissable)
          BrutalAlert(
            title: 'Upload failed',
            message: 'The server said no. Try again?',
            tone: BrutalTone.danger,
            onDismissed: () => setState(() => _showDismissable = false),
          )
        else
          BrutalButton(
            tone: BrutalTone.neutral,
            onPressed: () => setState(() => _showDismissable = true),
            child: const Text('Bring the error back'),
          ),
      ],
    );
  }
}

/// A scrollable list framed with the brutalist scrollbar.
class ScrollbarSection extends StatefulWidget {
  /// Creates the section.
  const ScrollbarSection({super.key});

  @override
  State<ScrollbarSection> createState() => _ScrollbarSectionState();
}

class _ScrollbarSectionState extends State<ScrollbarSection> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return BrutalBox(
      depth: BrutalDepth.flat,
      clip: Clip.antiAlias,
      constraints: const BoxConstraints.tightFor(height: 220),
      child: BrutalScrollbar(
        controller: _controller,
        child: ListView.builder(
          controller: _controller,
          itemCount: 40,
          padding: const EdgeInsets.only(right: 20),
          itemBuilder: (BuildContext context, int i) => Container(
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing * 1.5,
              vertical: theme.spacing,
            ),
            decoration: BoxDecoration(
              color: i.isEven ? null : theme.colors.muted,
            ),
            child: Text('Row ${i + 1}', style: theme.textStyles.label),
          ),
        ),
      ),
    );
  }
}

/// Every built-in icon.
class IconsSection extends StatelessWidget {
  /// Creates the section.
  const IconsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = BrutalistTheme.of(context);
    return Wrap(
      spacing: theme.spacing * 1.5,
      runSpacing: theme.spacing * 1.5,
      children: <Widget>[
        for (final BrutalIcons icon in BrutalIcons.values)
          BrutalTooltip(
            message: icon.name,
            child: BrutalBox(
              shadowScale: 0.5,
              constraints: BoxConstraints.tight(const Size.square(48)),
              alignment: Alignment.center,
              child: BrutalIcon(icon, semanticLabel: icon.name),
            ),
          ),
      ],
    );
  }
}
