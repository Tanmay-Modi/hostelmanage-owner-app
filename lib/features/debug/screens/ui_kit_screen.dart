import 'package:flutter/material.dart';

import '../../../core/icons/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_avatar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_icon_button.dart';
import '../../../shared/widgets/app_list.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/count_badge.dart';
import '../../../shared/widgets/overline_label.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/success_sheet.dart';
import '../../../shared/widgets/tone_tile.dart';
import 'ui_kit_demo_page.dart';

/// Debug-only showcase of every design token built in Phase C (spec §2-3):
/// every color, every named text style, and every ported icon, in both
/// light and dark. Not part of the shipped app surface — see `owner_shell.dart`
/// for how this is reached (a debug-only FAB, `kDebugMode`-gated).
class UiKitScreen extends StatefulWidget {
  const UiKitScreen({super.key});

  @override
  State<UiKitScreen> createState() => _UiKitScreenState();
}

class _UiKitScreenState extends State<UiKitScreen> {
  Brightness _preview = Brightness.light;

  @override
  Widget build(BuildContext context) {
    final theme = _preview == Brightness.dark ? AppTheme.darkTheme : AppTheme.lightTheme;
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final colors = context.colors;
          return Scaffold(
            backgroundColor: colors.background,
            appBar: AppBar(
              title: const Text('UI Kit (debug)'),
              actions: [
                IconButton(
                  tooltip: 'Toggle light/dark preview',
                  icon: Icon(_preview == Brightness.dark ? Icons.light_mode : Icons.dark_mode),
                  onPressed: () => setState(() {
                    _preview = _preview == Brightness.dark ? Brightness.light : Brightness.dark;
                  }),
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                _Section('Colors — AppThemeColors (${_preview.name})'),
                _colorGrid(colors),
                _Section('Fixed colors (theme-independent)'),
                _fixedColorGrid(),
                _Section('Tones — AppTone (bg/fg pairs)'),
                _toneGrid(context),
                _Section('Typography — AppText'),
                _textSamples(context),
                _Section('Font-weight check (variable font axis)'),
                _weightCheck(),
                _Section('Icons — AppIcon (${AppIcon.values.length})'),
                _iconGrid(context, colors),
                _Section('Logo — AppLogo'),
                const Row(children: [AppLogo(size: 48), SizedBox(width: 16), AppLogo(size: 76)]),
                _Section('Components — Phase D (a)'),
                _componentsDemo(context),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _colorGrid(AppThemeColors c) {
    final entries = <String, Color>{
      'primary': c.primary,
      'primaryDark': c.primaryDark,
      'primarySoft': c.primarySoft,
      'primaryBtn': c.primaryBtn,
      'primaryInk': c.primaryInk,
      'background': c.background,
      'surface': c.surface,
      'surface2': c.surface2,
      'sunken': c.sunken,
      'border': c.border,
      'hairline': c.hairline,
      'textPrimary': c.textPrimary,
      'textSecondary': c.textSecondary,
      'textTertiary': c.textTertiary,
      'success': c.success,
      'successFill': c.successFill,
      'successSoft': c.successSoft,
      'warning': c.warning,
      'warningFill': c.warningFill,
      'warningSoft': c.warningSoft,
      'danger': c.danger,
      'dangerFill': c.dangerFill,
      'dangerSoft': c.dangerSoft,
      'info': c.info,
      'infoSoft': c.infoSoft,
      'peach': c.peach,
      'peach2': c.peach2,
      'butter': c.butter,
      'mint': c.mint,
      'sky': c.sky,
      'blush': c.blush,
      'lilac': c.lilac,
      'violet': c.violet,
      'violetSoft': c.violetSoft,
      'teal': c.teal,
      'tealSoft': c.tealSoft,
      'navy': c.navy,
      'tabbarBg': c.tabbarBg,
      'overlay': c.overlay,
      'segPill': c.segPill,
      'searchBg': c.searchBg,
      'toggleOff': c.toggleOff,
      'heroStat': c.heroStat,
      'heroCircle': c.heroCircle,
      'toastBg': c.toastBg,
      'toastFg': c.toastFg,
    };
    return _swatchWrap(entries);
  }

  Widget _fixedColorGrid() {
    return _swatchWrap({
      'dangerSolid': AppFixedColors.dangerSolid,
      'successSolid': AppFixedColors.successSolid,
      'toggleOn': AppFixedColors.toggleOn,
      'logoGradientStart': AppFixedColors.logoGradientStart,
      'logoGradientEnd': AppFixedColors.logoGradientEnd,
      'logoAccent': AppFixedColors.logoAccent,
      'toastSuccess': AppFixedColors.toastSuccess,
      'toastInfo': AppFixedColors.toastInfo,
      'toastError': AppFixedColors.toastError,
      'toastWarn': AppFixedColors.toastWarn,
      'chartLine': AppFixedColors.chartLine,
      'rentCollected': AppFixedColors.rentCollected,
      'rentDue': AppFixedColors.rentDue,
      'rentOverdue': AppFixedColors.rentOverdue,
      'swipe.blue': AppSwipeColors.blue,
      'swipe.amber': AppSwipeColors.amber,
      'swipe.green': AppSwipeColors.green,
      'swipe.red': AppSwipeColors.red,
      'swipe.slate': AppSwipeColors.slate,
      for (var i = 0; i < AppFixedColors.expensePalette.length; i++) 'expense[$i]': AppFixedColors.expensePalette[i],
    });
  }

  Widget _swatchWrap(Map<String, Color> entries) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: entries.entries.map((e) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 48,
              decoration: BoxDecoration(
                color: e.value,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(width: 72, child: Text(e.key, style: const TextStyle(fontSize: 10), textAlign: TextAlign.center)),
          ],
        );
      }).toList(),
    );
  }

  Widget _weightCheck() {
    const weights = [400, 500, 600, 700, 800, 900];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: weights
          .map((w) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  'w$w — Hostel Manage 6500',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.values[(w ~/ 100) - 1]),
                ),
              ))
          .toList(),
    );
  }

  Widget _componentsDemo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const OverlineLabel('AppButton — all variants'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AppButton(label: 'Primary', onPressed: () {}),
            AppButton(label: 'Dark', variant: AppButtonVariant.dark, onPressed: () {}),
            AppButton(label: 'Soft', variant: AppButtonVariant.soft, onPressed: () {}),
            AppButton(label: 'Ghost', variant: AppButtonVariant.ghost, onPressed: () {}),
            AppButton(label: 'Danger', variant: AppButtonVariant.danger, onPressed: () {}),
            AppButton(label: 'Danger solid', variant: AppButtonVariant.dangerSolid, onPressed: () {}),
            AppButton(label: 'Success', variant: AppButtonVariant.success, onPressed: () {}),
            AppButton(label: 'Plain', variant: AppButtonVariant.plain, onPressed: () {}),
            AppButton(label: 'Disabled', onPressed: null),
            const _LoadingButtonDemo(),
          ],
        ),
        const SizedBox(height: 12),
        const OverlineLabel('AppButton sizes + ButtonRow'),
        AppButtonRow(children: [
          AppButton(label: 'md', size: AppButtonSize.md, onPressed: () {}),
          AppButton(label: 'sm', size: AppButtonSize.sm, onPressed: () {}),
          AppButton(label: 'With icon', icon: const AppIconView(AppIcon.plus, size: 18), onPressed: () {}),
        ]),
        const SizedBox(height: 16),
        const OverlineLabel('AppIconButton + CountBadge'),
        Row(
          children: [
            AppIconButton(icon: const AppIconView(AppIcon.search, size: 20), onPressed: () {}),
            const SizedBox(width: 12),
            AppIconButton(icon: const AppIconView(AppIcon.bell, size: 20), filled: true, badgeCount: 5, onPressed: () {}),
          ],
        ),
        const SizedBox(height: 16),
        const OverlineLabel('AppCard'),
        AppCard(
          onTap: () {},
          child: Text('Tappable AppCard (press to feel the 0.975 scale)', style: AppText.body(context)),
        ),
        const SizedBox(height: 16),
        const OverlineLabel('ToneTile (all 8 tones)'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: AppTone.values
              .map((t) => ToneTile(icon: const AppIconView(AppIcon.home, size: 19), tone: t))
              .toList(),
        ),
        const SizedBox(height: 16),
        const OverlineLabel('AppAvatar sizes'),
        const Row(children: [
          AppAvatar.sm(name: 'Aarav Shah'),
          SizedBox(width: 10),
          AppAvatar(name: 'Priya Mehta'),
          SizedBox(width: 10),
          AppAvatar(name: 'Home Header', size: 46),
          SizedBox(width: 10),
          AppAvatar(name: 'More Card', size: 54, fontSize: 18),
          SizedBox(width: 10),
          AppAvatar.lg(name: 'Ramesh Bhai'),
        ]),
        const SizedBox(height: 16),
        const OverlineLabel('StatusBadge + SoonBadge'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusBadge(label: 'Paid', tone: AppTone.green, icon: Icons.check),
            StatusBadge(label: 'Due', tone: AppTone.amber),
            StatusBadge(label: 'Overdue', tone: AppTone.red),
            StatusBadge(label: 'Mini', tone: AppTone.blue, mini: true),
            const SoonBadge(),
          ],
        ),
        const SizedBox(height: 16),
        const OverlineLabel('SectionHeader + AppList/AppListRow'),
        SectionHeader(title: 'Recent activity', linkLabel: 'See all', onLinkTap: () {}),
        AppList(children: [
          AppListRow(
            leading: ToneTile(icon: const AppIconView(AppIcon.rupee, size: 19), tone: AppTone.green),
            title: 'Aarav Shah paid ₹6,500',
            subtitle: 'Just now',
            showChevron: true,
            onTap: () {},
          ),
          AppListRow(
            leading: ToneTile(icon: const AppIconView(AppIcon.wrench, size: 19), tone: AppTone.blue),
            title: 'New complaint raised',
            subtitle: 'Room 204 · 2h ago',
            showChevron: true,
            onTap: () {},
            showSeparator: false,
          ),
        ]),
        const SizedBox(height: 16),
        const OverlineLabel('AppScaffold + BackButtonLabel + StickyFooter'),
        AppButtonRow(children: [
          AppButton(
            label: 'Push demo page',
            variant: AppButtonVariant.soft,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const UiKitDemoPage())),
          ),
          AppButton(
            label: 'Push demo modal',
            variant: AppButtonVariant.soft,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const UiKitDemoPage(isModal: true), fullscreenDialog: true)),
          ),
        ]),
        const SizedBox(height: 16),
        const OverlineLabel('AppSheet + SuccessSheet'),
        AppButtonRow(children: [
          AppButton(
            label: 'Open sheet',
            variant: AppButtonVariant.soft,
            onPressed: () => AppSheet.show<void>(
              context,
              title: 'Example sheet',
              bodyBuilder: (context) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Drag the handle down, or tap the scrim, to dismiss.', style: AppText.body(context)),
                  const SizedBox(height: 16),
                  AppButton(label: 'Close', block: true, onPressed: () => Navigator.of(context).pop()),
                ],
              ),
            ),
          ),
          AppButton(
            label: 'Success sheet',
            variant: AppButtonVariant.soft,
            onPressed: () => SuccessSheet.show(
              context,
              title: 'Tenant added',
              message: 'Aarav Shah is checked in to Room 204 · Bed B.',
              primaryLabel: 'View profile',
              secondaryLabel: 'Add another tenant',
            ),
          ),
        ]),
        const SizedBox(height: 12),
        const OverlineLabel('AppDialog.confirm()'),
        AppButton(
          label: 'Open confirm dialog',
          variant: AppButtonVariant.soft,
          onPressed: () async {
            final ok = await AppDialog.confirm(
              context,
              title: 'Delete this room?',
              message: 'Room 109 and its 4 beds will be removed. This can’t be undone.',
              okLabel: 'Delete room',
            );
            if (context.mounted) AppToast.show(context, ok ? 'Confirmed' : 'Cancelled', kind: ok ? ToastKind.success : ToastKind.info);
          },
        ),
        const SizedBox(height: 16),
        const OverlineLabel('AppToast — all 4 kinds'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AppButton(label: 'Success', size: AppButtonSize.sm, variant: AppButtonVariant.success, onPressed: () => AppToast.show(context, 'Payment recorded', kind: ToastKind.success)),
            AppButton(label: 'Info', size: AppButtonSize.sm, variant: AppButtonVariant.ghost, onPressed: () => AppToast.show(context, 'Opening WhatsApp…', kind: ToastKind.info)),
            AppButton(label: 'Error', size: AppButtonSize.sm, variant: AppButtonVariant.danger, onPressed: () => AppToast.show(context, 'Something went wrong. Please try again.', kind: ToastKind.error)),
            AppButton(label: 'Warn', size: AppButtonSize.sm, variant: AppButtonVariant.soft, onPressed: () => AppToast.show(context, 'That looks too high — check the amount', kind: ToastKind.warn)),
          ],
        ),
      ],
    );
  }

  Widget _toneGrid(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: AppTone.values.map((tone) {
        final (bg, fg) = appToneColors(context, tone);
        return Container(
          width: 96,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
          child: Text(tone.name, style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
        );
      }).toList(),
    );
  }

  Widget _textSamples(BuildContext context) {
    final styles = <String, TextStyle>{
      'largeTitle': AppText.largeTitle(context),
      'subtitle': AppText.subtitle(context),
      'topbarTitle': AppText.topbarTitle(context),
      'greet': AppText.greet(context),
      'dashName': AppText.dashName(context),
      'heroAmount': AppText.heroAmount(context),
      'bigCount': AppText.bigCount(context),
      'moneyXl': AppText.moneyXl(context),
      'moneyL': AppText.moneyL(context),
      'sectionTitle': AppText.sectionTitle(context),
      'sectionLink': AppText.sectionLink(context),
      'sheetTitle': AppText.sheetTitle(context),
      'dialogTitle': AppText.dialogTitle(context),
      'successTitle': AppText.successTitle(context),
      'listTitle': AppText.listTitle(context),
      'listSub': AppText.listSub(context),
      'label (OVERLINE)': AppText.label(context),
      'body': AppText.body(context),
      'small': AppText.small(context),
      'xs': AppText.xs(context),
      'button': AppText.button(context),
      'tabLabel': AppText.tabLabel(context),
      'fieldLabel': AppText.fieldLabel(context),
      'fieldInput': AppText.fieldInput(context),
      'authH1': AppText.authH1(context),
      'authLead': AppText.authLead(context),
      'brandName': AppText.brandName(context),
      'brandTag': AppText.brandTag(context),
      'phoneInput': AppText.phoneInput(context),
      'otpDigit': AppText.otpDigit(context),
      'amountInput': AppText.amountInput(context),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: styles.entries
          .map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text('${e.key}: Hostel Manage 6,500', style: e.value),
              ))
          .toList(),
    );
  }

  Widget _iconGrid(BuildContext context, AppThemeColors colors) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: AppIcon.values.map((icon) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIconView(icon, size: 24, stroke: 1.8, color: colors.textPrimary),
            const SizedBox(height: 2),
            SizedBox(width: 56, child: Text(icon.name, style: const TextStyle(fontSize: 9), textAlign: TextAlign.center)),
          ],
        );
      }).toList(),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Text(title, style: AppText.sectionTitle(context)),
    );
  }
}

class _LoadingButtonDemo extends StatefulWidget {
  const _LoadingButtonDemo();

  @override
  State<_LoadingButtonDemo> createState() => _LoadingButtonDemoState();
}

class _LoadingButtonDemoState extends State<_LoadingButtonDemo> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: 'Tap for loading',
      loading: _loading,
      onPressed: () {
        setState(() => _loading = true);
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) setState(() => _loading = false);
        });
      },
    );
  }
}
