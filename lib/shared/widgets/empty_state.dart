import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/ui.dart' as ui;
import '../ui/ui.dart' show AppSpacing, BtnKind, BtnSize, ErrorCard, FadeInUp, HmButton, SkeletonList, staggerDelay;
import 'legacy_icons.dart';

/// Older "nothing here" API, now the prototype's `.empty` state.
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
    final split = message.indexOf('. ');
    final title = split > 0 ? message.substring(0, split) : message.replaceAll(RegExp(r'\.$'), '');
    final rest = split > 0 ? message.substring(split + 2) : '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: ui.EmptyCard(
        kind: lucideOf(icon),
        title: title,
        message: rest,
        action: actionLabel != null && onAction != null ? HmButton(label: actionLabel!, kind: BtnKind.soft, size: BtnSize.sm, onTap: onAction) : null,
      ),
    );
  }
}

/// Loading / error / empty / data wrapper for older list screens, drawn with
/// the prototype's skeletons, error card and empty card.
class AsyncListView<T> extends StatelessWidget {
  const AsyncListView({
    super.key,
    required this.asyncValue,
    required this.itemBuilder,
    required this.emptyIcon,
    required this.emptyMessage,
    this.separator = true,
    this.padding,
  });

  final AsyncValue<List<T>> asyncValue;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final IconData emptyIcon;
  final String emptyMessage;
  final bool separator;
  final EdgeInsetsGeometry? padding;

  static const _defaultPadding = EdgeInsets.fromLTRB(16, 8, 16, 120);

  @override
  Widget build(BuildContext context) {
    final pad = padding ?? _defaultPadding;
    return asyncValue.when(
      skipLoadingOnRefresh: true,
      data: (items) {
        if (items.isEmpty) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: pad,
            children: [EmptyState(icon: emptyIcon, message: emptyMessage)],
          );
        }
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: pad,
          itemCount: items.length,
          itemBuilder: (context, index) => FadeInUp(delay: staggerDelay(index), child: itemBuilder(context, items[index])),
        );
      },
      loading: () => ListView(padding: pad, children: const [SkeletonList(rows: 6, header: false)]),
      error: (error, _) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: pad,
        children: [ErrorCard(what: 'this list', message: ui.friendlyError(error))],
      ),
    );
  }
}
