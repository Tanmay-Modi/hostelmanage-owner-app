import 'package:flutter/material.dart';

import '../ui/ui.dart';
import '../../core/l10n/l10n.dart';

/// Older full-screen form API, now the prototype's form screen: compact
/// top bar with back, scrolling fields and a sticky footer button.
class AppFormScaffold extends StatelessWidget {
  const AppFormScaffold({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.saveLabel,
    this.secondaryLabel,
    this.onSecondary,
    this.isSaving = false,
    this.error,
  });

  final String title;
  final List<Widget> children;
  final Future<void> Function()? onSave;
  final String? saveLabel;
  final String? secondaryLabel;
  final Future<void> Function()? onSecondary;
  final bool isSaving;

  /// Why saving was refused; stays above the buttons until the next try.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final save = HmButton(
      label: saveLabel ?? tr('Save'),
      block: true,
      loading: isSaving,
      loadingLabel: tr('Saving…'),
      onTap: isSaving || onSave == null ? null : () => onSave!(),
    );
    final buttons = secondaryLabel == null
        ? save
        : BtnRow(flex: const [1, 2], children: [
            HmButton(label: secondaryLabel!, kind: BtnKind.danger, block: true, disabled: isSaving, onTap: onSecondary == null ? null : () => onSecondary!()),
            save,
          ]);
    return HmScreen(
      title: title,
      large: false,
      hideTabBar: true,
      sticky: error == null
          ? buttons
          : Column(mainAxisSize: MainAxisSize.min, children: [
              FieldError(error!, top: 0),
              const SizedBox(height: 10),
              buttons,
            ]),
      children: [
        Material(type: MaterialType.transparency, child: Padding(padding: const EdgeInsets.only(top: 8), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children))),
      ],
    );
  }
}

/// Field-group heading used between sections of a long form (`.label`).
class FormSectionLabel extends StatelessWidget {
  const FormSectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
        child: Text(label.toUpperCase(), style: T.label(context)),
      );
}

/// Consistent vertical gap between stacked form fields.
const formFieldGap = SizedBox(height: 10);
