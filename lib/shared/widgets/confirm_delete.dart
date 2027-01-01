import 'package:flutter/material.dart';

import '../ui/ui.dart';
import '../../core/l10n/l10n.dart';

/// Standard "are you sure?" prompt before any destructive delete action —
/// now the prototype's `confirmDlg`. Returns `true` only on confirm.
Future<bool> confirmDelete(
  BuildContext context, {
  String? title,
  String? message,
  String? confirmLabel,
}) {
  return confirmDialog(context, title: title ?? tr('Delete this item?'), message: message ?? tr('This cannot be undone.'), ok: confirmLabel ?? tr('Delete'), icon: 'trash', danger: true);
}
