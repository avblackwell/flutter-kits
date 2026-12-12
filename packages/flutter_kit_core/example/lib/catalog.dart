import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

/// A row of the demo data table.
@immutable
class Payment {
  /// Creates a payment.
  const Payment(this.id, this.email, this.status, this.amount);

  /// The payment's id.
  final String id;

  /// The customer's email.
  final String email;

  /// The payment's status.
  final String status;

  /// The amount in dollars.
  final double amount;
}

/// Demo payments for the data table.
const List<Payment> payments = <Payment>[
  Payment('m5gr84i9', 'ken99@example.com', 'Success', 316),
  Payment('3u1reuv4', 'abe45@example.com', 'Success', 242),
  Payment('derv1ws0', 'monserrat44@example.com', 'Processing', 837),
  Payment('5kma53ae', 'silas22@example.com', 'Success', 874),
  Payment('bhqecj4p', 'carmella@example.com', 'Failed', 721),
  Payment('p0r8k2la', 'noor@example.com', 'Pending', 129),
  Payment('z9x8c7v6', 'ines@example.com', 'Success', 560),
];

/// A row of the demo table view.
@immutable
class FileRow {
  /// Creates a file row.
  const FileRow(
    this.name,
    this.kind,
    this.sizeKb,
    this.modified, {
    this.locked = false,
  });

  /// The file name.
  final String name;

  /// The file type.
  final String kind;

  /// The size in kilobytes.
  final int sizeKb;

  /// When the file last changed.
  final String modified;

  /// Whether the file is locked, which disables its row.
  final bool locked;

  /// A copy with another [name].
  FileRow renamed(String to) =>
      FileRow(to, kind, sizeKb, modified, locked: locked);
}

/// Demo files for the table view.
const List<FileRow> files = <FileRow>[
  FileRow('budget.xlsx', 'Spreadsheet', 84, '2026-11-02'),
  FileRow('notes.md', 'Markdown', 3, '2026-12-01'),
  FileRow('logo.png', 'Image', 212, '2026-08-19'),
  FileRow('archive.zip', 'Archive', 10240, '2025-12-30', locked: true),
  FileRow('report.pdf', 'PDF', 1530, '2026-10-11'),
  FileRow('main.dart', 'Dart source', 12, '2026-12-10'),
  FileRow('README.md', 'Markdown', 6, '2026-09-04'),
  FileRow('theme.json', 'JSON', 2, '2026-12-09'),
  FileRow('demo.mov', 'Video', 48210, '2026-06-22'),
  FileRow('invoice-0042.pdf', 'PDF', 96, '2026-11-28'),
];

/// Demo folders for the tree view, by path.
const Map<String, List<String>> folders = <String, List<String>>{
  'lib': <String>['lib/src', 'lib/kits.dart'],
  'lib/src': <String>['lib/src/widgets', 'lib/src/theme', 'lib/src/app.dart'],
  'lib/src/widgets': <String>[
    'lib/src/widgets/table_view.dart',
    'lib/src/widgets/collections.dart',
  ],
  'lib/src/theme': <String>['lib/src/theme/kit_part.dart'],
  'test': <String>['test/widgets_test.dart', 'test/desktop_views_test.dart'],
  'example': <String>['example/lib', 'example/test'],
  'example/lib': <String>['example/lib/main.dart'],
};

/// Demo items for the list view.
const List<String> fontNames = <String>[
  'Atkinson Hyperlegible',
  'Courier Prime',
  'EB Garamond',
  'IBM Plex Sans',
  'Inter',
  'JetBrains Mono',
  'Lora',
  'Noto Sans',
  'Source Serif',
  'Space Grotesk',
  'Wingdings',
];

/// Months for the spinner demo.
const List<String> months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// The gallery's save command, shared by a toolbar button, a menu item and
/// Ctrl+S.
class SaveIntent extends Intent {
  /// Creates the intent.
  const SaveIntent();
}

class _SaveAction extends Action<SaveIntent> {
  _SaveAction({required this.enabled, required this.onSave});

  final bool enabled;
  final VoidCallback onSave;

  @override
  bool isEnabled(SaveIntent intent) => enabled;

  @override
  Object? invoke(SaveIntent intent) {
    onSave();
    return null;
  }
}

/// The rest of the catalog: overlays, navigation, data and layout widgets.
///
/// Like the rest of the gallery, nothing here names a kit.
class CatalogCards extends StatefulWidget {
  /// Creates the catalog cards, each [cardWidth] wide (or twice that plus a
  /// gap for wide cards).
  const CatalogCards({super.key, required this.cardWidth});

  /// The width of one card.
  final double cardWidth;

  @override
  State<CatalogCards> createState() => _CatalogCardsState();
}

class _CatalogCardsState extends State<CatalogCards> {
  bool _showGrid = true;
  bool _wrap = false;
  String? _framework = 'flutter';
  Set<String> _align = <String>{'left'};
  Set<String> _styles = <String>{'bold'};
  int _page = 3;
  bool _details = false;
  DateTime? _date = DateTime(2026, 3, 14);
  KitDateRange? _range = KitDateRange(
    start: DateTime(2026, 3, 9),
    end: DateTime(2026, 3, 13),
  );
  String _nav = 'inbox';
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  String _log = 'Nothing yet.';
  List<FileRow> _files = List<FileRow>.of(files);
  String _desktopLog = 'Double-click a row, or select one and press Enter.';
  String _month = 'March';
  double _zoom = 100;
  double _port = 8080;
  bool _boldTool = true;
  bool _gridTool = false;
  bool _dirty = true;
  String _toolLog = 'Ctrl+S saves; the Save button and menu item follow it.';
  final GlobalKey<FormState> _settings = GlobalKey<FormState>();

  void _say(String what) => setState(() => _log = what);

  @override
  Widget build(BuildContext context) {
    final KitMetrics m = KitMetricsScope.of(context);
    final double wide = widget.cardWidth * 2 + m.spaceXl;
    return Wrap(
      spacing: m.spaceXl,
      runSpacing: m.spaceXl,
      children: <Widget>[
        SizedBox(width: wide, child: _menus(m)),
        SizedBox(width: widget.cardWidth, child: _overlays(m)),
        SizedBox(width: widget.cardWidth, child: _pickers(m)),
        SizedBox(width: wide, child: _navigation(m)),
        SizedBox(width: widget.cardWidth, child: _calendar(m)),
        SizedBox(width: widget.cardWidth, child: _disclosure(m)),
        SizedBox(width: widget.cardWidth, child: _formCard(m)),
        SizedBox(width: wide, child: _table(m)),
        SizedBox(width: wide, child: _layout(m)),
        SizedBox(width: wide, child: _desktop(m)),
        SizedBox(width: wide, child: _desktopControls(m)),
      ],
    );
  }

  Widget _menus(KitMetrics m) {
    return KitCard(
      title: 'Menus',
      description: 'Menubar, dropdown with a submenu, and a context menu.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: m.spaceLg,
        children: <Widget>[
          KitMenubar(
            menus: <KitMenubarMenu>[
              KitMenubarMenu(
                label: 'File',
                children: <Widget>[
                  KitMenuItem(
                    label: 'New tab',
                    shortcut: 'Ctrl+T',
                    onSelected: () => _say('File › New tab'),
                  ),
                  KitMenuItem(
                    label: 'New window',
                    shortcut: 'Ctrl+N',
                    onSelected: () => _say('File › New window'),
                  ),
                  const KitMenuSeparator(),
                  KitSubmenu(
                    label: 'Share',
                    children: <Widget>[
                      KitMenuItem(
                        label: 'Email link',
                        onSelected: () => _say('Share › Email'),
                      ),
                      KitMenuItem(
                        label: 'Copy link',
                        onSelected: () => _say('Share › Copy'),
                      ),
                    ],
                  ),
                  const KitMenuSeparator(),
                  KitMenuItem(
                    label: 'Print…',
                    shortcut: 'Ctrl+P',
                    onSelected: () => _say('File › Print'),
                  ),
                ],
              ),
              KitMenubarMenu(
                label: 'Edit',
                children: <Widget>[
                  KitMenuItem(
                    label: 'Undo',
                    shortcut: 'Ctrl+Z',
                    onSelected: () => _say('Edit › Undo'),
                  ),
                  const KitMenuItem(label: 'Redo', shortcut: 'Ctrl+Y'),
                ],
              ),
              KitMenubarMenu(
                label: 'View',
                children: <Widget>[
                  KitMenuCheckboxItem(
                    label: 'Show grid',
                    value: _showGrid,
                    onChanged: (bool v) => setState(() => _showGrid = v),
                  ),
                  KitMenuCheckboxItem(
                    label: 'Word wrap',
                    value: _wrap,
                    onChanged: (bool v) => setState(() => _wrap = v),
                  ),
                ],
              ),
            ],
          ),
          Wrap(
            spacing: m.spaceSm,
            runSpacing: m.spaceSm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              KitDropdownMenu(
                builder: (BuildContext context, MenuController c) => KitButton(
                  key: const ValueKey<String>('dropdown'),
                  onPressed: c.open,
                  label: 'Account',
                  variant: KitButtonVariant.outline,
                  trailing: const KitIcon(KitGlyph.chevronDown),
                ),
                children: <Widget>[
                  const KitMenuLabel('My account'),
                  KitMenuItem(
                    label: 'Profile',
                    shortcut: '⇧⌘P',
                    onSelected: () => _say('Profile'),
                  ),
                  KitMenuItem(
                    label: 'Settings',
                    onSelected: () => _say('Settings'),
                  ),
                  KitSubmenu(
                    label: 'Invite users',
                    children: <Widget>[
                      KitMenuItem(
                        label: 'Email',
                        onSelected: () => _say('Invite by email'),
                      ),
                      KitMenuItem(
                        label: 'Message',
                        onSelected: () => _say('Invite by message'),
                      ),
                    ],
                  ),
                  const KitMenuSeparator(),
                  KitMenuItem(
                    label: 'Log out',
                    destructive: true,
                    onSelected: () => _say('Log out'),
                  ),
                ],
              ),
              KitContextMenu(
                children: <Widget>[
                  KitMenuItem(label: 'Back', onSelected: () => _say('Back')),
                  KitMenuItem(
                    label: 'Reload',
                    shortcut: 'Ctrl+R',
                    onSelected: () => _say('Reload'),
                  ),
                  const KitMenuSeparator(),
                  KitMenuItem(
                    label: 'Inspect',
                    onSelected: () => _say('Inspect'),
                  ),
                ],
                child: SizedBox(
                  width: 300,
                  height: m.controlHeight(KitControlSize.md),
                  child: const KitSurface(
                    part: KitPart.input,
                    child: Center(
                      child: KitText(
                        'Right-click or long-press here',
                        muted: true,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          KitText('Last action: $_log', muted: true),
        ],
      ),
    );
  }

  Widget _overlays(KitMetrics m) {
    return KitCard(
      title: 'Overlays',
      description:
          'Popover, hover card, sheets, drawer, alert, toasts, '
          'command palette.',
      child: Wrap(
        spacing: m.spaceSm,
        runSpacing: m.spaceSm,
        children: <Widget>[
          KitPopover(
            builder: (BuildContext context, MenuController c) => KitButton(
              key: const ValueKey<String>('popover'),
              onPressed: c.open,
              label: 'Popover',
              variant: KitButtonVariant.outline,
            ),
            contentBuilder: (BuildContext context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: m.spaceMd,
              children: const <Widget>[
                KitText('Dimensions', weight: KitFontWeight.medium),
                KitLabel('Width', child: KitInput(placeholder: '100%')),
                KitLabel('Height', child: KitInput(placeholder: '25px')),
              ],
            ),
          ),
          KitHoverCard(
            contentBuilder: (BuildContext context) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: m.spaceMd,
              children: const <Widget>[
                KitAvatar(initials: 'FK'),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      KitText('@flutterkits', weight: KitFontWeight.medium),
                      KitText('Swappable widget kits.', muted: true),
                    ],
                  ),
                ),
              ],
            ),
            child: KitButton(
              onPressed: () {},
              label: '@flutterkits',
              variant: KitButtonVariant.link,
            ),
          ),
          KitButton(
            onPressed: () => showKitSheet<void>(
              context: context,
              builder: (BuildContext context) => KitSheet(
                title: 'Edit profile',
                description: 'Make changes and save when you are done.',
                actions: <Widget>[
                  KitButton(
                    onPressed: () => Navigator.pop(context),
                    label: 'Save changes',
                  ),
                ],
                child: const Column(
                  spacing: 16,
                  children: <Widget>[
                    KitLabel('Name', child: KitInput(placeholder: 'Ada')),
                    KitLabel('Username', child: KitInput(placeholder: '@ada')),
                  ],
                ),
              ),
            ),
            label: 'Sheet',
            variant: KitButtonVariant.outline,
          ),
          KitButton(
            onPressed: () => showKitDrawer<void>(
              context: context,
              builder: (BuildContext context) => KitDrawer(
                title: 'Move goal',
                description: 'Set your daily activity goal.',
                actions: <Widget>[
                  KitButton(
                    onPressed: () => Navigator.pop(context),
                    label: 'Submit',
                  ),
                  KitButton(
                    onPressed: () => Navigator.pop(context),
                    label: 'Cancel',
                    variant: KitButtonVariant.outline,
                  ),
                ],
                child: const Center(
                  child: KitText('350 kcal/day', size: KitTextSize.xl),
                ),
              ),
            ),
            label: 'Drawer',
            variant: KitButtonVariant.outline,
          ),
          KitButton(
            onPressed: () async {
              final bool ok = await showKitAlertDialog(
                context: context,
                title: 'Are you absolutely sure?',
                description: 'This cannot be undone.',
                confirmLabel: 'Delete',
                destructive: true,
              );
              _say(ok ? 'Confirmed' : 'Cancelled');
            },
            label: 'Alert dialog',
            variant: KitButtonVariant.outline,
          ),
          KitButton(
            onPressed: () => KitToaster.show(
              context,
              title: 'Event created',
              description: 'Sunday, March 15 at 9:00 AM',
              action: KitToastAction(label: 'Undo', onPressed: () {}),
            ),
            label: 'Toast',
            variant: KitButtonVariant.outline,
          ),
          KitButton(
            onPressed: () => KitToaster.show(
              context,
              title: 'Upload failed',
              description: 'Check your connection.',
              destructive: true,
            ),
            label: 'Error toast',
            variant: KitButtonVariant.outline,
          ),
          KitButton(
            onPressed: () => showKitCommandPalette(
              context: context,
              groups: <KitCommandGroup>[
                KitCommandGroup(
                  heading: 'Suggestions',
                  items: <KitCommandItem>[
                    KitCommandItem(
                      label: 'Calendar',
                      leading: const KitIcon(KitGlyph.calendar),
                      onSelected: () => _say('Calendar'),
                    ),
                    KitCommandItem(
                      label: 'Search',
                      leading: const KitIcon(KitGlyph.search),
                      onSelected: () => _say('Search'),
                    ),
                  ],
                ),
                KitCommandGroup(
                  heading: 'Settings',
                  items: <KitCommandItem>[
                    KitCommandItem(
                      label: 'Profile',
                      shortcut: '⌘P',
                      onSelected: () => _say('Profile'),
                    ),
                    KitCommandItem(
                      label: 'Billing',
                      shortcut: '⌘B',
                      onSelected: () => _say('Billing'),
                    ),
                  ],
                ),
              ],
            ),
            label: 'Command palette',
            variant: KitButtonVariant.outline,
            trailing: const KitKbd('⌘K'),
          ),
        ],
      ),
    );
  }

  Widget _navigation(KitMetrics m) {
    return KitCard(
      title: 'Navigation',
      description: 'Breadcrumb, navigation menu and pagination.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: m.spaceLg,
        children: <Widget>[
          KitBreadcrumb(
            items: <KitBreadcrumbItem>[
              KitBreadcrumbItem(label: 'Home', onPressed: () {}),
              KitBreadcrumbItem(label: 'Components', onPressed: () {}),
              const KitBreadcrumbItem(label: 'Breadcrumb'),
            ],
          ),
          KitNavigationMenu(
            entries: <KitNavigationEntry>[
              KitNavigationEntry.panel(
                label: 'Getting started',
                contentBuilder: (BuildContext context) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: m.spaceSm,
                  children: <Widget>[
                    KitLink(label: 'Introduction', onPressed: () {}),
                    KitLink(label: 'Installation', onPressed: () {}),
                    KitLink(label: 'Theming', onPressed: () {}),
                  ],
                ),
              ),
              KitNavigationEntry.link(label: 'Docs', onPressed: () {}),
            ],
          ),
          KitPagination(
            page: _page,
            pageCount: 10,
            onChanged: (int p) => setState(() => _page = p),
          ),
        ],
      ),
    );
  }

  Widget _pickers(KitMetrics m) {
    return KitCard(
      title: 'Pickers',
      description: 'Combobox, date picker, toggle groups and a code input.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: m.spaceLg,
        children: <Widget>[
          KitLabel(
            'Framework',
            child: KitCombobox<String>(
              value: _framework,
              semanticLabel: 'Framework',
              options: const <KitOption<String>>[
                KitOption<String>(value: 'flutter', label: 'Flutter'),
                KitOption<String>(value: 'react', label: 'React'),
                KitOption<String>(value: 'svelte', label: 'Svelte'),
                KitOption<String>(value: 'vue', label: 'Vue'),
              ],
              onChanged: (String v) => setState(() => _framework = v),
            ),
          ),
          KitLabel(
            'Due date',
            child: KitDatePicker(
              value: _date,
              semanticLabel: 'Due date',
              onChanged: (DateTime d) => setState(() => _date = d),
            ),
          ),
          Row(
            spacing: m.spaceLg,
            children: <Widget>[
              KitToggleGroup<String>(
                values: _align,
                onChanged: (Set<String> v) => setState(() => _align = v),
                items: const <KitToggleGroupItem<String>>[
                  KitToggleGroupItem<String>(
                    value: 'left',
                    semanticLabel: 'Align left',
                    child: KitText('L'),
                  ),
                  KitToggleGroupItem<String>(
                    value: 'center',
                    semanticLabel: 'Align center',
                    child: KitText('C'),
                  ),
                  KitToggleGroupItem<String>(
                    value: 'right',
                    semanticLabel: 'Align right',
                    child: KitText('R'),
                  ),
                ],
              ),
              KitToggleGroup<String>(
                multiple: true,
                values: _styles,
                onChanged: (Set<String> v) => setState(() => _styles = v),
                items: const <KitToggleGroupItem<String>>[
                  KitToggleGroupItem<String>(
                    value: 'bold',
                    semanticLabel: 'Bold',
                    child: KitText('B', weight: KitFontWeight.strong),
                  ),
                  KitToggleGroupItem<String>(
                    value: 'italic',
                    semanticLabel: 'Italic',
                    child: KitText('I'),
                  ),
                ],
              ),
            ],
          ),
          const KitLabel('Verification code', child: KitOtpInput()),
        ],
      ),
    );
  }

  Widget _calendar(KitMetrics m) {
    return KitCard(
      title: 'Calendar',
      description: 'Range selection. Six weeks always, so it never jumps.',
      child: Center(
        child: KitCalendar.range(
          range: _range,
          today: DateTime(2026, 3, 11),
          initialMonth: DateTime(2026, 3),
          onRangeChanged: (KitDateRange r) => setState(() => _range = r),
        ),
      ),
    );
  }

  Widget _disclosure(KitMetrics m) {
    return KitCard(
      title: 'Disclosure',
      description: 'Accordion, collapsible and a carousel.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: m.spaceLg,
        children: <Widget>[
          const KitAccordion(
            initiallyExpanded: <int>{0},
            items: <KitAccordionItem>[
              KitAccordionItem(
                title: 'Is it accessible?',
                content: KitText(
                  'Yes. Every widget has semantics and keyboard support.',
                  muted: true,
                ),
              ),
              KitAccordionItem(
                title: 'Is it styled?',
                content: KitText('By whichever kit you pick.', muted: true),
              ),
              KitAccordionItem(
                title: 'Is it animated?',
                content: KitText('If the kit wants it to be.', muted: true),
              ),
            ],
          ),
          KitCollapsible(
            open: _details,
            trigger: Row(
              children: <Widget>[
                const Expanded(
                  child: KitText(
                    '3 repositories',
                    weight: KitFontWeight.medium,
                  ),
                ),
                KitButton(
                  onPressed: () => setState(() => _details = !_details),
                  label: _details ? 'Hide' : 'Show',
                  size: KitControlSize.sm,
                  variant: KitButtonVariant.ghost,
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                KitText('flutter/flutter'),
                KitText('dart-lang/sdk'),
              ],
            ),
          ),
          KitCarousel(
            height: 120,
            items: <Widget>[
              for (int i = 1; i <= 5; i++)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: m.spaceXs),
                  child: KitCard(
                    child: Center(child: KitText('$i', size: KitTextSize.xl)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _formCard(KitMetrics m) {
    return KitCard(
      title: 'Form',
      description: 'Validation with Flutter\'s Form and KitTextFormField.',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: m.spaceLg,
          children: <Widget>[
            KitTextFormField(
              label: 'Username',
              helper: 'This is your public display name.',
              placeholder: 'ada',
              validator: (String? v) => (v ?? '').length < 2
                  ? 'Username must be at least 2 characters.'
                  : null,
            ),
            KitTextFormField(
              label: 'Email',
              placeholder: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              validator: (String? v) =>
                  (v ?? '').contains('@') ? null : 'Enter a valid email.',
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: KitButton(
                onPressed: () => _say(
                  _form.currentState!.validate()
                      ? 'Form valid'
                      : 'Form invalid',
                ),
                label: 'Submit',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _table(KitMetrics m) {
    return KitCard(
      title: 'Data table',
      description: 'Sorting, filtering, selection and pages.',
      child: KitDataTable<Payment>(
        rows: payments,
        selectable: true,
        pageSize: 5,
        filter: (Payment p, String q) => p.email.contains(q.toLowerCase()),
        filterPlaceholder: 'Filter emails…',
        columns: <KitDataColumn<Payment>>[
          KitDataColumn<Payment>(
            label: 'Status',
            width: 140,
            cell: (Payment p) => KitBadge(
              p.status,
              variant: switch (p.status) {
                'Success' => KitBadgeVariant.secondary,
                'Failed' => KitBadgeVariant.destructive,
                _ => KitBadgeVariant.outline,
              },
            ),
            sortBy: (Payment p) => p.status,
          ),
          KitDataColumn<Payment>(
            label: 'Email',
            flex: 2,
            cell: (Payment p) =>
                KitText(p.email, maxLines: 1, overflow: TextOverflow.ellipsis),
            sortBy: (Payment p) => p.email,
          ),
          KitDataColumn<Payment>(
            label: 'Amount',
            numeric: true,
            width: 140,
            cell: (Payment p) => KitText('\$${p.amount.toStringAsFixed(2)}'),
            sortBy: (Payment p) => p.amount,
          ),
        ],
      ),
    );
  }

  Widget _layout(KitMetrics m) {
    return KitCard(
      title: 'Layout',
      description: 'Sidebar, resizable panels and a scroll area.',
      child: SizedBox(
        height: 320,
        child: Row(
          spacing: m.spaceLg,
          children: <Widget>[
            KitSidebar(
              header: const KitText('Acme Inc', weight: KitFontWeight.strong),
              footer: const Row(
                spacing: 8,
                children: <Widget>[
                  KitAvatar(initials: 'AB', size: KitControlSize.sm),
                  KitText('Ada Byron'),
                ],
              ),
              groups: <KitSidebarGroup>[
                KitSidebarGroup(
                  label: 'Mail',
                  items: <KitSidebarItem>[
                    for (final (String id, String label, String? badge)
                        in const <(String, String, String?)>[
                          ('inbox', 'Inbox', '128'),
                          ('drafts', 'Drafts', '9'),
                          ('sent', 'Sent', null),
                        ])
                      KitSidebarItem(
                        label: label,
                        badge: badge,
                        selected: _nav == id,
                        onPressed: () => setState(() => _nav = id),
                      ),
                  ],
                ),
              ],
            ),
            Expanded(
              child: KitResizablePanels(
                withHandle: true,
                initialFractions: const <double>[0.4, 0.6],
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.all(m.spaceSm),
                    child: KitScrollArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int i = 1; i <= 30; i++)
                            KitText('v1.2.0-beta.$i', muted: i.isEven),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: KitText(
                      'Drag the divider. Selected: $_nav',
                      muted: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _desktop(KitMetrics m) {
    return KitCard(
      title: 'Desktop views',
      description:
          'Mouse and keyboard first. Click, Shift+click and Ctrl+click to '
          'select; arrow keys, Home, End and typing to move. Drag a header '
          'divider to resize, click a header to sort, F2 or double-click a '
          'name to rename.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: m.spaceLg,
        children: <Widget>[
          SizedBox(
            height: 232,
            child: KitTableView<FileRow>(
              semanticLabel: 'Files',
              rows: _files,
              initialSort: const <KitColumnSort>[KitColumnSort('name')],
              sortMode: KitSortMode.multi,
              isDisabled: (FileRow f) => f.locked,
              onActivate: (FileRow f) =>
                  setState(() => _desktopLog = 'Opened ${f.name}'),
              onCellEdited: (FileRow f, String column, String value) =>
                  setState(() {
                    _files = <FileRow>[
                      for (final FileRow r in _files)
                        r == f ? r.renamed(value) : r,
                    ];
                    _desktopLog = 'Renamed ${f.name} to $value';
                  }),
              columns: <KitTableViewColumn<FileRow>>[
                KitTableViewColumn<FileRow>(
                  id: 'name',
                  label: 'Name',
                  width: 240,
                  text: (FileRow f) => f.name,
                  sortBy: (FileRow f) => f.name.toLowerCase(),
                  editable: true,
                ),
                KitTableViewColumn<FileRow>(
                  id: 'kind',
                  label: 'Kind',
                  width: 140,
                  text: (FileRow f) => f.kind,
                  sortBy: (FileRow f) => f.kind,
                ),
                KitTableViewColumn<FileRow>(
                  id: 'size',
                  label: 'Size',
                  width: 100,
                  numeric: true,
                  text: (FileRow f) => '${f.sizeKb} KB',
                  sortBy: (FileRow f) => f.sizeKb,
                ),
                KitTableViewColumn<FileRow>(
                  id: 'modified',
                  label: 'Modified',
                  width: 140,
                  text: (FileRow f) => f.modified,
                  sortBy: (FileRow f) => f.modified,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 200,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: m.spaceLg,
              children: <Widget>[
                Expanded(
                  child: KitTreeView<String>(
                    semanticLabel: 'Folders',
                    roots: const <String>['lib', 'test', 'example'],
                    childrenOf: (String n) => folders[n] ?? const <String>[],
                    initiallyExpanded: const <String>{'lib'},
                    label: (String n) => n.split('/').last,
                  ),
                ),
                Expanded(
                  child: KitListView<String>(
                    semanticLabel: 'Fonts',
                    items: fontNames,
                    label: (String s) => s,
                    selectionMode: KitSelectionMode.multi,
                    isDisabled: (String s) => s == 'Wingdings',
                    onActivate: (String s) =>
                        setState(() => _desktopLog = 'Picked $s'),
                  ),
                ),
              ],
            ),
          ),
          KitText(_desktopLog, muted: true),
        ],
      ),
    );
  }

  Widget _desktopControls(KitMetrics m) {
    return Actions(
      actions: <Type, Action<Intent>>{
        SaveIntent: _SaveAction(
          enabled: _dirty,
          onSave: () => setState(() {
            _dirty = false;
            _toolLog = 'Saved. Edit something to enable Save again.';
          }),
        ),
      },
      child: Shortcuts(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.keyS, control: true): SaveIntent(),
        },
        child: KitCard(
          title: 'Desktop controls',
          description:
              'Toolbar, menu buttons, spinners, an aligned form, a status bar '
              'and a scroll area with arrow buttons. Save is one command '
              'shared by its button, menu item and Ctrl+S.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: m.spaceLg,
            children: <Widget>[
              KitToolbar(
                semanticLabel: 'Editing tools',
                children: <Widget>[
                  const KitToolbarButton(
                    icon: KitIcon(KitGlyph.check),
                    label: 'Save',
                    intent: SaveIntent(),
                  ),
                  KitToolbarButton(
                    icon: const KitIcon(KitGlyph.plus),
                    label: 'New',
                    onPressed: () => setState(() {
                      _dirty = true;
                      _toolLog = 'New document. Save is enabled.';
                    }),
                  ),
                  const KitToolbarSeparator(),
                  KitToolbarButton(
                    icon: const KitIcon(KitGlyph.dot),
                    label: 'Bold',
                    selected: _boldTool,
                    onPressed: () => setState(() => _boldTool = !_boldTool),
                  ),
                  KitToolbarButton(
                    icon: const KitIcon(KitGlyph.grip),
                    label: 'Grid',
                    selected: _gridTool,
                    onPressed: () => setState(() => _gridTool = !_gridTool),
                  ),
                  const KitToolbarSeparator(),
                  KitMenuButton(
                    label: 'Export',
                    children: <Widget>[
                      KitMenuItem(
                        label: 'PDF',
                        onSelected: () => setState(() => _toolLog = 'PDF'),
                      ),
                      KitMenuItem(
                        label: 'PNG',
                        onSelected: () => setState(() => _toolLog = 'PNG'),
                      ),
                    ],
                  ),
                  const Spacer(),
                  KitMenuButton(
                    label: 'Save',
                    onPressed: () =>
                        Actions.maybeInvoke(context, const SaveIntent()),
                    children: const <Widget>[
                      KitMenuItem(
                        label: 'Save',
                        intent: SaveIntent(),
                        shortcutActivator: SingleActivator(
                          LogicalKeyboardKey.keyS,
                          control: true,
                        ),
                      ),
                      KitMenuItem(label: 'Save as…'),
                    ],
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: m.spaceXl,
                children: <Widget>[
                  Expanded(
                    child: Form(
                      key: _settings,
                      child: KitFormLayout(
                        children: <Widget>[
                          KitFormRow(
                            label: 'Month',
                            child: KitSpinner<String>(
                              semanticLabel: 'Month',
                              items: months,
                              value: _month,
                              wrap: true,
                              onChanged: (String v) =>
                                  setState(() => _month = v),
                            ),
                          ),
                          KitFormRow(
                            label: 'Zoom',
                            message: 'Percent, from 25 to 400.',
                            child: KitNumberField(
                              semanticLabel: 'Zoom',
                              value: _zoom,
                              min: 25,
                              max: 400,
                              step: 25,
                              onChanged: (double v) =>
                                  setState(() => _zoom = v),
                            ),
                          ),
                          KitFormRow(
                            label: 'Port',
                            required: true,
                            message: _port < 1024
                                ? 'Ports below 1024 need admin rights.'
                                : null,
                            messageKind: KitFieldMessageKind.warning,
                            child: KitNumberField(
                              semanticLabel: 'Port',
                              value: _port,
                              min: 1,
                              max: 65535,
                              onChanged: (double v) =>
                                  setState(() => _port = v),
                            ),
                          ),
                          KitFormTextRow(
                            label: 'Host',
                            required: true,
                            placeholder: 'example.com',
                            help: 'Press Check to validate.',
                            validator: (String? v) =>
                                v == null || v.trim().isEmpty
                                ? 'Enter a host name.'
                                : null,
                          ),
                          KitFormRow(
                            label: '',
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: KitButton(
                                label: 'Check',
                                variant: KitButtonVariant.secondary,
                                onPressed: () =>
                                    _settings.currentState?.validate(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    height: 248,
                    child: KitSurface(
                      part: KitPart.table,
                      child: KitScrollArea(
                        showArrows: true,
                        padding: EdgeInsets.all(m.spaceSm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (int i = 1; i <= 40; i++)
                              KitText('Log line $i', muted: i.isEven),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              KitStatusBar(
                children: <Widget>[
                  Expanded(child: KitStatusField(text: _toolLog)),
                  KitStatusField(
                    width: 120,
                    text: _dirty ? 'Unsaved' : 'Saved',
                  ),
                  const KitStatusField(
                    width: 96,
                    child: Row(
                      spacing: 6,
                      children: <Widget>[
                        KitBusyIndicator(
                          size: KitControlSize.sm,
                          semanticLabel: 'Syncing',
                        ),
                        Flexible(
                          child: Text(
                            'Syncing',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
