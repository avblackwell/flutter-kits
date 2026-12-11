import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_glass/flutter_kit_glass.dart';

/// A small caption above a group of demos inside a card.
class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.caption.copyWith(
          color: theme.secondaryForegroundColor,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

/// Buttons in every variant and state.
class ButtonsSection extends StatelessWidget {
  /// Creates the section.
  const ButtonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    void tapped(String what) => showGlassToast(
      context,
      message: '$what pressed',
      icon: const GlassIcon(GlassIcons.check),
    );
    return GlassCard(
      title: 'Buttons',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _Caption('Variants'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              GlassButton(
                onPressed: () => tapped('Glass'),
                child: const Text('Glass'),
              ),
              GlassButton(
                onPressed: () => tapped('Tinted'),
                variant: GlassButtonVariant.tinted,
                icon: const GlassIcon(GlassIcons.send),
                child: const Text('Send'),
              ),
              GlassButton(
                onPressed: () => tapped('Plain'),
                variant: GlassButtonVariant.plain,
                child: const Text('Plain'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _Caption('Destructive and disabled'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              GlassButton(
                onPressed: () => tapped('Delete'),
                destructive: true,
                icon: const GlassIcon(GlassIcons.trash),
                child: const Text('Delete'),
              ),
              GlassButton(
                onPressed: () => tapped('Delete forever'),
                variant: GlassButtonVariant.tinted,
                destructive: true,
                child: const Text('Delete forever'),
              ),
              const GlassButton(onPressed: null, child: Text('Disabled')),
            ],
          ),
          const SizedBox(height: 12),
          const _Caption('Icon buttons'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (final (GlassIcons icon, String label)
                  in <(GlassIcons, String)>[
                    (GlassIcons.heart, 'Like'),
                    (GlassIcons.star, 'Favorite'),
                    (GlassIcons.bell, 'Notifications'),
                    (GlassIcons.edit, 'Edit'),
                  ])
                GlassTooltip(
                  message: label,
                  child: GlassIconButton(
                    semanticLabel: label,
                    icon: GlassIcon(icon),
                    onPressed: () => tapped(label),
                  ),
                ),
              GlassIconButton(
                semanticLabel: 'Add',
                variant: GlassButtonVariant.tinted,
                icon: const GlassIcon(GlassIcons.plus),
                onPressed: () => tapped('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Text fields with labels, icons, errors and multiple lines.
class TextFieldsSection extends StatefulWidget {
  /// Creates the section.
  const TextFieldsSection({super.key});

  @override
  State<TextFieldsSection> createState() => _TextFieldsSectionState();
}

class _TextFieldsSectionState extends State<TextFieldsSection> {
  final TextEditingController _search = TextEditingController();
  final TextEditingController _emailController = TextEditingController(
    text: 'not-an-email',
  );
  String _email = 'not-an-email';
  bool _showPassword = false;

  @override
  void dispose() {
    _search.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool emailValid = _email.contains('@') && _email.contains('.');
    return GlassCard(
      title: 'Text fields',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GlassTextField(
            label: 'Full name',
            placeholder: 'Ada Lovelace',
            autofillHints: <String>[AutofillHints.name],
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          GlassTextField(
            controller: _search,
            placeholder: 'Search',
            prefix: const GlassIcon(GlassIcons.search),
            suffix: ListenableBuilder(
              listenable: _search,
              builder: (BuildContext context, _) => _search.text.isEmpty
                  ? const SizedBox.shrink()
                  : GlassIconButton(
                      size: 28,
                      variant: GlassButtonVariant.plain,
                      semanticLabel: 'Clear search',
                      icon: const GlassIcon(GlassIcons.close),
                      onPressed: _search.clear,
                    ),
            ),
          ),
          const SizedBox(height: 14),
          GlassTextField(
            label: 'Password',
            placeholder: 'At least 8 characters',
            obscureText: !_showPassword,
            helperText: 'Use a mix of letters, numbers and symbols.',
            suffix: GlassIconButton(
              size: 28,
              variant: GlassButtonVariant.plain,
              semanticLabel: _showPassword ? 'Hide password' : 'Show password',
              icon: const GlassIcon(GlassIcons.eye),
              onPressed: () => setState(() => _showPassword = !_showPassword),
            ),
          ),
          const SizedBox(height: 14),
          GlassTextField(
            label: 'Email',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            onChanged: (String v) => setState(() => _email = v),
            errorText: emailValid ? null : 'Enter a valid email address.',
          ),
          const SizedBox(height: 14),
          const GlassTextField(
            label: 'Notes',
            placeholder: 'Write something…',
            minLines: 3,
            maxLines: 5,
          ),
          const SizedBox(height: 14),
          const GlassTextField(
            label: 'Disabled',
            placeholder: 'Not editable',
            enabled: false,
          ),
        ],
      ),
    );
  }
}

enum _Plan { starter, pro, team }

/// Checkboxes, radio buttons and switches.
class SelectionSection extends StatefulWidget {
  /// Creates the section.
  const SelectionSection({super.key});

  @override
  State<SelectionSection> createState() => _SelectionSectionState();
}

class _SelectionSectionState extends State<SelectionSection> {
  final List<bool> _toppings = <bool>[true, false, true];
  _Plan _plan = _Plan.pro;
  bool _wifi = true;
  bool _bluetooth = false;

  bool? get _allToppings {
    if (_toppings.every((bool t) => t)) {
      return true;
    }
    if (_toppings.every((bool t) => !t)) {
      return false;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    const List<String> names = <String>['Basil', 'Olives', 'Mushrooms'];
    return GlassCard(
      title: 'Selection',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _Caption('Checkboxes'),
          GlassCheckbox(
            value: _allToppings,
            tristate: true,
            label: const Text('All toppings'),
            onChanged: (bool? v) => setState(() {
              final bool next = v ?? false;
              for (int i = 0; i < _toppings.length; i++) {
                _toppings[i] = next;
              }
            }),
          ),
          for (int i = 0; i < names.length; i++)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 24, top: 10),
              child: GlassCheckbox(
                value: _toppings[i],
                label: Text(names[i]),
                onChanged: (bool? v) => setState(() => _toppings[i] = v!),
              ),
            ),
          const SizedBox(height: 10),
          const GlassCheckbox(
            value: true,
            onChanged: null,
            label: Text('Disabled'),
          ),
          const SizedBox(height: 16),
          const _Caption('Radio buttons'),
          RadioGroup<_Plan>(
            groupValue: _plan,
            onChanged: (_Plan? p) => setState(() => _plan = p!),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final _Plan plan in _Plan.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassRadio<_Plan>(
                      value: plan,
                      label: Text(
                        '${plan.name[0].toUpperCase()}${plan.name.substring(1)}',
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const _Caption('Switches'),
          GlassSwitch(
            value: _wifi,
            label: const Text('Wi-Fi'),
            onChanged: (bool v) => setState(() => _wifi = v),
          ),
          const SizedBox(height: 10),
          GlassSwitch(
            value: _bluetooth,
            label: const Text('Bluetooth'),
            onChanged: (bool v) => setState(() => _bluetooth = v),
          ),
          const SizedBox(height: 10),
          const GlassSwitch(
            value: true,
            onChanged: null,
            label: Text('Disabled'),
          ),
        ],
      ),
    );
  }
}

/// Sliders and progress indicators.
class SliderProgressSection extends StatefulWidget {
  /// Creates the section.
  const SliderProgressSection({super.key});

  @override
  State<SliderProgressSection> createState() => _SliderProgressSectionState();
}

class _SliderProgressSectionState extends State<SliderProgressSection> {
  double _volume = 0.6;
  double _rating = 3;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    return GlassCard(
      title: 'Sliders and progress',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Caption('Volume · ${(_volume * 100).round()}%'),
          GlassSlider(
            value: _volume,
            semanticLabel: 'Volume',
            onChanged: (double v) => setState(() => _volume = v),
          ),
          _Caption('Rating · ${_rating.round()} of 5'),
          GlassSlider(
            value: _rating,
            min: 1,
            max: 5,
            divisions: 4,
            semanticLabel: 'Rating',
            semanticFormatter: (double v) => '${v.round()} stars',
            onChanged: (double v) => setState(() => _rating = v),
          ),
          const SizedBox(height: 8),
          const _Caption('Progress bar (follows volume)'),
          GlassProgressBar(value: _volume, semanticLabel: 'Upload'),
          const SizedBox(height: 16),
          const _Caption('Indeterminate'),
          const GlassProgressBar(semanticLabel: 'Loading'),
          const SizedBox(height: 18),
          const _Caption('Rings'),
          Row(
            children: <Widget>[
              GlassProgressRing(
                value: _volume,
                size: 56,
                semanticLabel: 'Storage used',
                child: Text(
                  '${(_volume * 100).round()}',
                  style: theme.textTheme.caption.copyWith(
                    color: theme.foregroundColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              const GlassProgressRing(semanticLabel: 'Syncing'),
            ],
          ),
        ],
      ),
    );
  }
}

/// A tab bar switching between three panels.
class TabsSection extends StatefulWidget {
  /// Creates the section.
  const TabsSection({super.key});

  @override
  State<TabsSection> createState() => _TabsSectionState();
}

class _TabsSectionState extends State<TabsSection> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    const List<(String, String)> panels = <(String, String)>[
      (
        'Overview',
        'Three ideas behind the kit: blur what is behind, tint it, and outline it with light.',
      ),
      (
        'Activity',
        'You changed the accent color and toggled Wi-Fi. Glass remembers nothing; it only reflects.',
      ),
      (
        'Settings',
        'Use GlassThemeData.copyWith to change blur, radii, colors and motion in one place.',
      ),
    ];
    return GlassCard(
      title: 'Tabs',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GlassTabBar(
            selectedIndex: _tab,
            onChanged: (int i) => setState(() => _tab = i),
            tabs: const <GlassTab>[
              GlassTab(label: 'Overview', icon: GlassIcon(GlassIcons.home)),
              GlassTab(label: 'Activity', icon: GlassIcon(GlassIcons.bell)),
              GlassTab(label: 'Settings', icon: GlassIcon(GlassIcons.settings)),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: GlassTheme.motionOf(context),
            child: Semantics(
              key: ValueKey<int>(_tab),
              container: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    panels[_tab].$1,
                    style: theme.textTheme.label.copyWith(
                      color: theme.foregroundColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    panels[_tab].$2,
                    style: theme.textTheme.body.copyWith(
                      color: theme.secondaryForegroundColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dropdown menus and a select field.
class MenusSection extends StatefulWidget {
  /// Creates the section.
  const MenusSection({super.key});

  @override
  State<MenusSection> createState() => _MenusSectionState();
}

class _MenusSectionState extends State<MenusSection> {
  String? _city = 'lisbon';
  String _last = 'Nothing chosen yet';

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    void choose(String what) => setState(() => _last = 'You chose “$what”');
    return GlassCard(
      title: 'Menus',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _Caption('Dropdown menu'),
          Row(
            children: <Widget>[
              GlassMenu(
                menuChildren: <Widget>[
                  GlassMenuItem(
                    leading: const GlassIcon(GlassIcons.edit),
                    trailing: const Text('Ctrl R'),
                    onPressed: () => choose('Rename'),
                    child: const Text('Rename'),
                  ),
                  GlassMenuItem(
                    leading: const GlassIcon(GlassIcons.star),
                    onPressed: () => choose('Add to favorites'),
                    child: const Text('Add to favorites'),
                  ),
                  const GlassMenuItem(
                    leading: GlassIcon(GlassIcons.send),
                    onPressed: null,
                    child: Text('Share (unavailable)'),
                  ),
                  const GlassMenuDivider(),
                  GlassMenuItem(
                    leading: const GlassIcon(GlassIcons.trash),
                    destructive: true,
                    onPressed: () => choose('Delete'),
                    child: const Text('Delete'),
                  ),
                ],
                builder: (BuildContext context, MenuController controller, _) =>
                    GlassButton(
                      icon: const GlassIcon(GlassIcons.more),
                      onPressed: () => controller.isOpen
                          ? controller.close()
                          : controller.open(),
                      child: const Text('Actions'),
                    ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _last,
                  style: theme.textTheme.caption.copyWith(
                    color: theme.secondaryForegroundColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const _Caption('Select'),
          GlassSelect<String>(
            semanticLabel: 'City',
            placeholder: 'Choose a city',
            value: _city,
            onChanged: (String v) => setState(() => _city = v),
            options: const <GlassSelectOption<String>>[
              GlassSelectOption<String>(value: 'lisbon', label: 'Lisbon'),
              GlassSelectOption<String>(value: 'kyoto', label: 'Kyoto'),
              GlassSelectOption<String>(value: 'oaxaca', label: 'Oaxaca'),
              GlassSelectOption<String>(value: 'reykjavik', label: 'Reykjavík'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Modal dialogs and toasts.
class DialogsSection extends StatelessWidget {
  /// Creates the section.
  const DialogsSection({super.key});

  Future<void> _confirm(BuildContext context) async {
    final bool? deleted = await showGlassDialog<bool>(
      context: context,
      builder: (BuildContext context) => GlassDialog(
        icon: const GlassIcon(GlassIcons.trash),
        title: const Text('Delete 3 photos?'),
        content: const Text(
          'They will be removed from all your devices. This cannot be undone.',
        ),
        actions: <Widget>[
          GlassButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          GlassButton(
            variant: GlassButtonVariant.tinted,
            destructive: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (context.mounted && deleted != null) {
      showGlassToast(
        context,
        message: deleted ? 'Photos deleted' : 'Kept your photos',
        icon: GlassIcon(deleted ? GlassIcons.trash : GlassIcons.check),
      );
    }
  }

  Future<void> _form(BuildContext context) {
    return showGlassDialog<void>(
      context: context,
      builder: (BuildContext context) => GlassDialog(
        alert: false,
        title: const Text('Invite a teammate'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('They will get an email with a link to join.'),
            SizedBox(height: 16),
            GlassTextField(
              label: 'Email',
              placeholder: 'name@example.com',
              autofocus: true,
            ),
          ],
        ),
        actions: <Widget>[
          GlassButton(
            variant: GlassButtonVariant.plain,
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          GlassButton(
            variant: GlassButtonVariant.tinted,
            icon: const GlassIcon(GlassIcons.send),
            onPressed: () => Navigator.pop(context),
            child: const Text('Send invite'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      title: 'Dialogs and toasts',
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: <Widget>[
          GlassButton(
            onPressed: () => _confirm(context),
            child: const Text('Confirm dialog'),
          ),
          GlassButton(
            onPressed: () => _form(context),
            child: const Text('Form dialog'),
          ),
          GlassButton(
            onPressed: () => showGlassToast(
              context,
              message: 'Saved to your library',
              icon: const GlassIcon(GlassIcons.cloud),
            ),
            child: const Text('Show toast'),
          ),
        ],
      ),
    );
  }
}

/// A non-modal glass window.
class WindowSection extends StatefulWidget {
  /// Creates the section.
  const WindowSection({super.key});

  @override
  State<WindowSection> createState() => _WindowSectionState();
}

class _WindowSectionState extends State<WindowSection> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    if (!_open) {
      return GlassCard(
        title: 'Window',
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: GlassButton(
            onPressed: () => setState(() => _open = true),
            child: const Text('Reopen window'),
          ),
        ),
      );
    }
    return GlassWindow(
      title: 'Weather · Now',
      onClose: () => setState(() => _open = false),
      actions: <Widget>[
        GlassIconButton(
          size: 32,
          variant: GlassButtonVariant.plain,
          semanticLabel: 'Refresh',
          icon: const GlassIcon(GlassIcons.sun),
          onPressed: () {},
        ),
      ],
      child: Row(
        children: <Widget>[
          GlassIcon(GlassIcons.cloud, size: 48, color: theme.accentColor),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '18°',
                  style: theme.textTheme.display.copyWith(
                    color: theme.foregroundColor,
                  ),
                ),
                Text(
                  'Mostly cloudy, light breeze',
                  style: theme.textTheme.caption.copyWith(
                    color: theme.secondaryForegroundColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Chips, badges, avatars and tooltips.
class ChipsSection extends StatefulWidget {
  /// Creates the section.
  const ChipsSection({super.key});

  @override
  State<ChipsSection> createState() => _ChipsSectionState();
}

class _ChipsSectionState extends State<ChipsSection> {
  final Set<String> _filters = <String>{'Photos'};
  final List<String> _tags = <String>['design', 'flutter', 'glass'];

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      title: 'Chips, badges and avatars',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _Caption('Filter chips'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String f in <String>['Photos', 'Videos', 'Documents'])
                GlassChip(
                  label: f,
                  selected: _filters.contains(f),
                  leading: _filters.contains(f)
                      ? const GlassIcon(GlassIcons.check)
                      : null,
                  onSelected: (bool on) =>
                      setState(() => on ? _filters.add(f) : _filters.remove(f)),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const _Caption('Removable tags'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String t in _tags)
                GlassChip(
                  label: '#$t',
                  onDeleted: () => setState(() => _tags.remove(t)),
                ),
              if (_tags.isEmpty)
                GlassButton(
                  variant: GlassButtonVariant.plain,
                  onPressed: () => setState(
                    () => _tags.addAll(<String>['design', 'flutter', 'glass']),
                  ),
                  child: const Text('Restore tags'),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const _Caption('Avatars and badges'),
          const Row(
            children: <Widget>[
              GlassTooltip(
                message: 'Avery Kim',
                child: GlassAvatar(initials: 'AK', semanticLabel: 'Avery Kim'),
              ),
              SizedBox(width: 8),
              GlassTooltip(
                message: 'Jordan Reyes',
                child: GlassAvatar(
                  initials: 'JR',
                  color: Color(0xFF0E9F8E),
                  semanticLabel: 'Jordan Reyes',
                ),
              ),
              SizedBox(width: 8),
              GlassTooltip(
                message: 'Sam Patel',
                child: GlassAvatar(
                  initials: 'SP',
                  color: Color(0xFFF0545C),
                  semanticLabel: 'Sam Patel',
                ),
              ),
              SizedBox(width: 16),
              GlassBadge(label: 'New'),
              SizedBox(width: 8),
              GlassBadge(label: '12', color: Color(0xFFF0545C)),
            ],
          ),
        ],
      ),
    );
  }
}

/// The three glass elevations and the icon set.
class ElevationSection extends StatelessWidget {
  /// Creates the section.
  const ElevationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final GlassThemeData theme = GlassTheme.of(context);
    return GlassCard(
      title: 'Surfaces and icons',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const _Caption('Elevation'),
          Row(
            children: <Widget>[
              for (final GlassElevation e in GlassElevation.values) ...<Widget>[
                Expanded(
                  child: SizedBox(
                    height: 72,
                    child: GlassSurface(
                      elevation: e,
                      // Force a blur so each tile shows its own frosting.
                      blur: true,
                      borderRadius: BorderRadius.circular(theme.radiusMedium),
                      child: Center(
                        child: Text(
                          e.name,
                          style: theme.textTheme.label.copyWith(
                            color: theme.foregroundColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (e != GlassElevation.floating) const SizedBox(width: 10),
              ],
            ],
          ),
          const SizedBox(height: 16),
          const _Caption('Icons (drawn in code)'),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: <Widget>[
              for (final GlassIcons icon in GlassIcons.values)
                GlassTooltip(
                  message: icon.name,
                  child: GlassIcon(icon, semanticLabel: icon.name),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A settings list with switches, values and navigation rows.
class SettingsListSection extends StatefulWidget {
  /// Creates the section.
  const SettingsListSection({super.key});

  @override
  State<SettingsListSection> createState() => _SettingsListSectionState();
}

class _SettingsListSectionState extends State<SettingsListSection> {
  bool _notifications = true;
  bool _sync = false;
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      title: 'List items',
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
      child: Column(
        children: <Widget>[
          GlassListTile(
            leading: const GlassAvatar(initials: 'AK', size: 36),
            title: const Text('Avery Kim'),
            subtitle: const Text('avery@example.com · Owner'),
            trailing: const GlassIcon(GlassIcons.chevronRight),
            selected: _selected == 0,
            onTap: () => setState(() => _selected = 0),
          ),
          GlassListTile(
            leading: const GlassIcon(GlassIcons.person),
            title: const Text('Account'),
            subtitle: const Text('Name, email, password'),
            trailing: const GlassIcon(GlassIcons.chevronRight),
            selected: _selected == 1,
            onTap: () => setState(() => _selected = 1),
          ),
          const GlassMenuDivider(),
          GlassListTile(
            leading: const GlassIcon(GlassIcons.bell),
            title: const Text('Notifications'),
            trailing: GlassSwitch(
              value: _notifications,
              onChanged: (bool v) => setState(() => _notifications = v),
            ),
          ),
          GlassListTile(
            leading: const GlassIcon(GlassIcons.cloud),
            title: const Text('Cloud sync'),
            subtitle: Text(_sync ? 'Up to date' : 'Paused'),
            trailing: GlassSwitch(
              value: _sync,
              onChanged: (bool v) => setState(() => _sync = v),
            ),
          ),
          const GlassListTile(
            leading: GlassIcon(GlassIcons.info),
            title: Text('Version'),
            trailing: Text('0.1.0'),
          ),
        ],
      ),
    );
  }
}

/// A long, scrollable list with an always-visible glass scrollbar.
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
    const List<String> senders = <String>[
      'Avery',
      'Jordan',
      'Sam',
      'Riley',
      'Morgan',
      'Quinn',
      'Casey',
      'Drew',
    ];
    return GlassCard(
      title: 'Scrollbar',
      trailing: const GlassBadge(label: '40'),
      padding: const EdgeInsets.fromLTRB(12, 20, 6, 12),
      child: SizedBox(
        height: 340,
        child: GlassScrollbar(
          controller: _controller,
          thumbVisibility: true,
          trackVisibility: true,
          child: ScrollConfiguration(
            // This list draws its own scrollbar.
            behavior: const GlassScrollBehavior().copyWith(scrollbars: false),
            child: ListView.builder(
              controller: _controller,
              padding: const EdgeInsetsDirectional.only(end: 16),
              itemCount: 40,
              itemBuilder: (BuildContext context, int i) => GlassListTile(
                leading: GlassAvatar(
                  initials: senders[i % senders.length][0],
                  size: 32,
                ),
                title: Text(
                  'Message ${i + 1} from ${senders[i % senders.length]}',
                ),
                subtitle: const Text('Tap to open the conversation'),
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
  }
}
