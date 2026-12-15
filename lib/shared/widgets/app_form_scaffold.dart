import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Full-screen replacement for the old `AlertDialog` add/edit popups — a
/// dedicated page with a back arrow, a scrollable field list, and a sticky
/// bottom "Save" bar. The calling screen keeps owning its own form state
/// (`TextEditingController`s, dropdown selections) and just builds the field
/// widgets as `children`; this scaffold only owns the page chrome.
///
/// Typical usage, replacing `showDialog(builder: (ctx) => AlertDialog(...))`:
/// ```dart
/// final saved = await Navigator.push<bool>(
///   context,
///   MaterialPageRoute(builder: (_) => AppFormScaffold(
///     title: 'Add Room',
///     onSave: () async { ...; Navigator.pop(context, true); },
///     children: [ ... TextField(...), ... ],
///   )),
/// );
/// ```
class AppFormScaffold extends StatelessWidget {
  const AppFormScaffold({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.saveLabel = 'Save',
    this.secondaryLabel,
    this.onSecondary,
    this.isSaving = false,
  });

  final String title;
  final List<Widget> children;
  final Future<void> Function()? onSave;
  final String saveLabel;
  final String? secondaryLabel;
  final Future<void> Function()? onSecondary;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: children,
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            if (secondaryLabel != null) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: isSaving ? null : onSecondary,
                  style: OutlinedButton.styleFrom(foregroundColor: context.colors.danger, side: BorderSide(color: context.colors.danger)),
                  child: Text(secondaryLabel!),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: isSaving ? null : onSave,
                child: isSaving
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                    : Text(saveLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Field-group heading used between sections of a long form.
class FormSectionLabel extends StatelessWidget {
  const FormSectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm, top: AppSpacing.sm),
      child: Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: context.colors.textSecondary)),
    );
  }
}

/// Consistent vertical gap between stacked form fields.
const formFieldGap = SizedBox(height: AppSpacing.md);
