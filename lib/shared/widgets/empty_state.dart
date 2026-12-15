import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import 'fade_in_item.dart';
import '../utils/error_message.dart';

/// Standard "nothing here" state for every list screen — icon + message +
/// optional action, instead of a bare "No data" text.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: context.colors.textSecondary),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.colors.textSecondary),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Wraps a list screen's async state (loading/error/empty/data) so every
/// screen handles the same four states the same way instead of re-deriving
/// loading spinners and error text ad hoc.
class AsyncListView<T> extends StatelessWidget {
  const AsyncListView({
    super.key,
    required this.asyncValue,
    required this.itemBuilder,
    required this.emptyIcon,
    required this.emptyMessage,
    this.separator = true,
  });

  final AsyncValue<List<T>> asyncValue;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final IconData emptyIcon;
  final String emptyMessage;
  final bool separator;

  @override
  Widget build(BuildContext context) {
    return asyncValue.when(
      data: (items) {
        if (items.isEmpty) {
          return ListView(children: [EmptyState(icon: emptyIcon, message: emptyMessage)]);
        }
        return separator
            ? ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) => FadeInItem(index: index, child: itemBuilder(context, items[index])),
              )
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) => FadeInItem(index: index, child: itemBuilder(context, items[index])),
              );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(icon: Icons.error_outline, message: friendlyErrorMessage(error, 'Could not load.')),
    );
  }
}
