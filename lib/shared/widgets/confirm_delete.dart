import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Standard "are you sure?" prompt before any destructive delete action.
/// Returns `true` only if the user tapped the destructive confirm button.
Future<bool> confirmDelete(
  BuildContext context, {
  String title = 'Delete this item?',
  String message = 'This cannot be undone.',
  String confirmLabel = 'Delete',
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: context.colors.danger),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
