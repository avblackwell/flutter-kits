import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_kit_core/flutter_kit_core.dart';

import 'catalog.dart';
import 'kits.dart';

/// One page showing every shared widget.
///
/// Nothing here names a kit: the page is the same code under every theme.
class GalleryPage extends StatefulWidget {
  /// Creates the gallery page.
  const GalleryPage({
    super.key,
    required this.kit,
    required this.onKitChanged,
    required this.density,
    required this.onDensityChanged,
  });

  /// The kit currently shown.
  final GalleryKit kit;

  /// Called when the user picks another kit.
  final ValueChanged<GalleryKit> onKitChanged;

  /// The current density.
  final KitDensity density;

  /// Called when the user picks another density.
  final ValueChanged<KitDensity> onDensityChanged;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  bool _terms = true;
  bool? _all;
  bool _notifications = true;
  bool _airplane = false;
  String _plan = 'pro';
  String? _fruit = 'apple';
  double _volume = 0.4;
  String _tab = 'account';
  bool _bold = true;
  bool _italic = false;

  /// Width of one card in the grid. Fixed so every kit lays out the same.
  static const double cardWidth = 420;

  @override
  Widget build(BuildContext context) {
    final KitMetrics m = KitMetricsScope.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(m.space2xl),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: cardWidth * 2 + 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: m.spaceXl,
              children: <Widget>[
                _header(m),
                Wrap(
                  spacing: m.spaceXl,
                  runSpacing: m.spaceXl,
                  children: <Widget>[
                    _card(_buttons(m)),
                    _card(_form(m)),
                    _card(_choices(m)),
                    _card(_feedback(m)),
                    _card(_tabs(m)),
                    _card(_people(m)),
                  ],
                ),
                const CatalogCards(cardWidth: cardWidth),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(Widget child) => SizedBox(width: cardWidth, child: child);

  Widget _header(KitMetrics m) {
    return KitCard(
      title: 'Shared widgets, swappable kits',
      description:
          'Every widget below is the same code under every kit. Switch the '
          'kit and only the paint changes; sizes and spacing stay put.',
      child: Wrap(
        spacing: m.spaceLg,
        runSpacing: m.spaceMd,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: <Widget>[
          SizedBox(
            width: 260,
            child: KitLabel(
              'Kit',
              child: KitSelect<GalleryKit>(
                key: const ValueKey<String>('kit-select'),
                semanticLabel: 'Kit',
                value: widget.kit,
                options: <KitOption<GalleryKit>>[
                  for (final GalleryKit k in GalleryKit.values)
                    KitOption<GalleryKit>(value: k, label: k.label),
                ],
                onChanged: widget.onKitChanged,
              ),
            ),
          ),
          KitLabel(
            'Density (global, never per kit)',
            child: KitTabs<KitDensity>(
              value: widget.density,
              onChanged: widget.onDensityChanged,
              tabs: const <KitTab<KitDensity>>[
                KitTab<KitDensity>(value: KitDensity.compact, label: 'Compact'),
                KitTab<KitDensity>(
                  value: KitDensity.standard,
                  label: 'Standard',
                ),
                KitTab<KitDensity>(
                  value: KitDensity.comfortable,
                  label: 'Comfortable',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buttons(KitMetrics m) {
    return KitCard(
      title: 'Buttons',
      description: 'Five variants, three sizes, icon buttons and toggles.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: m.spaceMd,
        children: <Widget>[
          Wrap(
            spacing: m.spaceSm,
            runSpacing: m.spaceSm,
            children: <Widget>[
              KitButton(onPressed: () {}, label: 'Primary'),
              KitButton(
                onPressed: () {},
                label: 'Secondary',
                variant: KitButtonVariant.secondary,
              ),
              KitButton(
                onPressed: () {},
                label: 'Outline',
                variant: KitButtonVariant.outline,
              ),
              KitButton(
                onPressed: () {},
                label: 'Ghost',
                variant: KitButtonVariant.ghost,
              ),
              KitButton(
                onPressed: () {},
                label: 'Delete',
                variant: KitButtonVariant.destructive,
              ),
              const KitButton(onPressed: null, label: 'Disabled'),
            ],
          ),
          Wrap(
            spacing: m.spaceSm,
            runSpacing: m.spaceSm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              KitButton(
                onPressed: () {},
                label: 'Small',
                size: KitControlSize.sm,
                variant: KitButtonVariant.outline,
              ),
              KitButton(
                onPressed: () {},
                label: 'Large',
                size: KitControlSize.lg,
                leading: const KitIcon(KitGlyph.plus),
              ),
              KitTooltip(
                message: 'Add item',
                child: KitIconButton(
                  onPressed: () {},
                  icon: const KitIcon(KitGlyph.plus),
                  semanticLabel: 'Add item',
                  variant: KitButtonVariant.outline,
                ),
              ),
              KitToggle(
                value: _bold,
                onChanged: (bool v) => setState(() => _bold = v),
                semanticLabel: 'Bold',
                child: const KitText('B', weight: KitFontWeight.strong),
              ),
              KitToggle(
                value: _italic,
                onChanged: (bool v) => setState(() => _italic = v),
                semanticLabel: 'Italic',
                child: const KitText('I'),
              ),
            ],
          ),
          KitButton(
            onPressed: () => _openDialog(context),
            label: 'Open dialog',
            variant: KitButtonVariant.secondary,
          ),
        ],
      ),
    );
  }

  Widget _form(KitMetrics m) {
    return KitCard(
      title: 'Form',
      description: 'Inputs, a text area and a select.',
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: m.spaceSm,
        children: <Widget>[
          KitButton(
            onPressed: () {},
            label: 'Cancel',
            variant: KitButtonVariant.ghost,
          ),
          KitButton(onPressed: () {}, label: 'Save'),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: m.spaceLg,
        children: <Widget>[
          const KitLabel(
            'Email',
            helper: 'We never share it.',
            child: KitInput(placeholder: 'you@example.com'),
          ),
          const KitLabel(
            'Password',
            error: 'At least 8 characters.',
            child: KitInput(obscureText: true, error: true),
          ),
          KitLabel(
            'Favorite fruit',
            child: KitSelect<String>(
              value: _fruit,
              semanticLabel: 'Favorite fruit',
              options: const <KitOption<String>>[
                KitOption<String>(value: 'apple', label: 'Apple'),
                KitOption<String>(value: 'banana', label: 'Banana'),
                KitOption<String>(value: 'cherry', label: 'Cherry'),
              ],
              onChanged: (String v) => setState(() => _fruit = v),
            ),
          ),
          const KitLabel(
            'Bio',
            child: KitInput.multiline(
              placeholder: 'Tell us about yourself',
              lines: 3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _choices(KitMetrics m) {
    return KitCard(
      title: 'Choices',
      description: 'Checkboxes, radios, switches and a slider.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          KitCheckbox(
            value: _terms,
            label: 'Accept terms',
            onChanged: (bool? v) => setState(() => _terms = v ?? false),
          ),
          KitCheckbox(
            value: _all,
            tristate: true,
            label: 'Select all (tristate)',
            onChanged: (bool? v) => setState(() => _all = v),
          ),
          const KitCheckbox(value: true, label: 'Disabled', onChanged: null),
          const KitSeparator(),
          KitRadioGroup<String>(
            value: _plan,
            onChanged: (String? v) => setState(() => _plan = v ?? _plan),
            child: const Row(
              children: <Widget>[
                Expanded(
                  child: KitRadio<String>(value: 'free', label: 'Free'),
                ),
                Expanded(
                  child: KitRadio<String>(value: 'pro', label: 'Pro'),
                ),
                Expanded(
                  child: KitRadio<String>(value: 'team', label: 'Team'),
                ),
              ],
            ),
          ),
          const KitSeparator(),
          KitSwitch(
            value: _notifications,
            label: 'Notifications',
            onChanged: (bool v) => setState(() => _notifications = v),
          ),
          KitSwitch(
            value: _airplane,
            label: 'Airplane mode',
            onChanged: (bool v) => setState(() => _airplane = v),
          ),
          KitSlider(
            value: _volume,
            semanticLabel: 'Volume',
            onChanged: (double v) => setState(() => _volume = v),
          ),
        ],
      ),
    );
  }

  Widget _feedback(KitMetrics m) {
    return KitCard(
      title: 'Feedback',
      description: 'Alerts, badges, progress and loading placeholders.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: m.spaceMd,
        children: <Widget>[
          const KitAlert(
            title: 'Heads up',
            description: 'Kits change paint, never layout.',
          ),
          const KitAlert(
            title: 'Upload failed',
            description: 'The file is larger than 10 MB.',
            destructive: true,
          ),
          Wrap(
            spacing: m.spaceSm,
            runSpacing: m.spaceSm,
            children: const <Widget>[
              KitBadge('New'),
              KitBadge('Draft', variant: KitBadgeVariant.secondary),
              KitBadge('v0.1', variant: KitBadgeVariant.outline),
              KitBadge('Failing', variant: KitBadgeVariant.destructive),
            ],
          ),
          KitProgress(value: _volume, semanticLabel: 'Upload'),
          Row(
            spacing: m.spaceMd,
            children: <Widget>[
              SizedBox.square(
                dimension: m.avatarSize(KitControlSize.md),
                child: const KitSkeleton(),
              ),
              const Expanded(
                child: Column(
                  spacing: 8,
                  children: <Widget>[KitSkeleton(), KitSkeleton()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tabs(KitMetrics m) {
    return KitCard(
      title: 'Tabs',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: m.spaceLg,
        children: <Widget>[
          KitTabs<String>(
            value: _tab,
            expand: true,
            onChanged: (String v) => setState(() => _tab = v),
            tabs: const <KitTab<String>>[
              KitTab<String>(value: 'account', label: 'Account'),
              KitTab<String>(value: 'password', label: 'Password'),
              KitTab<String>(value: 'billing', label: 'Billing'),
            ],
          ),
          KitText(switch (_tab) {
            'account' => 'Make changes to your account here.',
            'password' => 'Change your password here.',
            _ => 'Manage your plan and invoices.',
          }, muted: true),
        ],
      ),
    );
  }

  Widget _people(KitMetrics m) {
    Widget person(String initials, String name, String role) => Row(
      spacing: m.spaceMd,
      children: <Widget>[
        KitAvatar(initials: initials, semanticLabel: name),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              KitText(name, weight: KitFontWeight.medium),
              KitText(role, size: KitTextSize.xs, muted: true),
            ],
          ),
        ),
        const KitBadge('Owner', variant: KitBadgeVariant.outline),
      ],
    );
    return KitCard(
      title: 'Team',
      description: 'Avatars, text styles and separators.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: m.spaceMd,
        children: <Widget>[
          person('AB', 'Ada Byron', 'ada@example.com'),
          const KitSeparator(),
          person('GH', 'Grace Hopper', 'grace@example.com'),
        ],
      ),
    );
  }

  void _openDialog(BuildContext context) {
    unawaited(
      showKitDialog<void>(
        context: context,
        builder: (BuildContext context) => KitDialog(
          title: 'Delete project?',
          description:
              'This removes the project and its files. You cannot undo this.',
          actions: <Widget>[
            KitButton(
              onPressed: () => Navigator.pop(context),
              label: 'Cancel',
              variant: KitButtonVariant.outline,
            ),
            KitButton(
              onPressed: () => Navigator.pop(context),
              label: 'Delete',
              variant: KitButtonVariant.destructive,
            ),
          ],
        ),
      ),
    );
  }
}
