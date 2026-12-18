import 'package:flutter/material.dart';

import '../ui/ui.dart';

/// Standard "are you sure?" prompt before any destructive delete action —
/// now the prototype's `confirmDlg`. Returns `true` only on confirm.
Future<bool> confirmDelete(
  BuildContext context, {
  String title = 'Delete this item?',
  String message = 'This cannot be undone.',
  String confirmLabel = 'Delete',
}) {
  return confirmDialog(context, title: title, message: message, ok: confirmLabel, icon: 'trash', danger: true);
}
