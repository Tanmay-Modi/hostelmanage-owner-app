import 'package:flutter/material.dart';

import '../../core/icons/app_icons.dart';
import '../../core/theme/app_theme.dart';
import 'app_button.dart';
import 'tone_tile.dart';

/// Centered confirm dialog (spec section 4) — min(320, 86%) wide, radius
/// 30, sh3, a tone-colored icon circle, title/message, and a cancel+confirm
/// `AppButtonRow`. Scale(0.96→1)+fade in over 240ms. Returns `true` only if
/// the confirm button was tapped; back/scrim tap resolves `false`.
class AppDialog {
  const AppDialog._();

  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String okLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    AppTone tone = AppTone.red,
    AppIcon icon = AppIcon.alert,
    bool danger = true,
  }) async {
    final result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: title,
      barrierColor: context.colors.overlay,
      transitionDuration: AppMotion.dialog,
      pageBuilder: (context, animation, secondaryAnimation) => const SizedBox.shrink(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: AppMotion.spring);
        return Opacity(
          opacity: curved.value,
          child: Transform.scale(
            scale: 0.96 + 0.04 * curved.value,
            child: Center(
              child: _AppDialogContent(
                title: title,
                message: message,
                okLabel: okLabel,
                cancelLabel: cancelLabel,
                tone: tone,
                icon: icon,
                danger: danger,
              ),
            ),
          ),
        );
      },
    );
    return result ?? false;
  }
}

class _AppDialogContent extends StatelessWidget {
  const _AppDialogContent({
    required this.title,
    required this.message,
    required this.okLabel,
    required this.cancelLabel,
    required this.tone,
    required this.icon,
    required this.danger,
  });

  final String title;
  final String message;
  final String okLabel;
  final String cancelLabel;
  final AppTone tone;
  final AppIcon icon;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 320,
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.86),
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(AppRadius.dialog), boxShadow: AppShadows.modal),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ToneTile(icon: AppIconView(icon, size: 24, stroke: 1.8), tone: tone, size: ToneTileSize.lg),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
              child: Text(title, textAlign: TextAlign.center, style: AppText.dialogTitle(context)),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Text(message, textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: colors.textSecondary)),
            ),
            AppButtonRow(children: [
              AppButton(label: cancelLabel, variant: AppButtonVariant.ghost, size: AppButtonSize.md, onPressed: () => Navigator.of(context).pop(false)),
              AppButton(
                label: okLabel,
                variant: danger ? AppButtonVariant.dangerSolid : AppButtonVariant.primary,
                size: AppButtonSize.md,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
