import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/review.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';

class ReviewsScreen extends ConsumerStatefulWidget {
  const ReviewsScreen({super.key});

  @override
  ConsumerState<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends ConsumerState<ReviewsScreen> {
  String? _busyId;

  Future<void> _runAction(String id, Future<void> Function() action) async {
    setState(() => _busyId = id);
    try {
      await action();
      ref.invalidate(reviewsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reply(Review review) async {
    final controller = TextEditingController(text: review.adminReply);
    final reply = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reply to review'),
        content: TextField(controller: controller, maxLines: 3, decoration: const InputDecoration(labelText: 'Your reply')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Send')),
        ],
      ),
    );
    if (reply == null || reply.isEmpty) return;
    await _runAction(review.id, () => ref.read(reviewRepositoryProvider).reply(review.id, reply));
  }

  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(reviewsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(reviewsProvider.future),
        child: AsyncListView<Review>(
          asyncValue: reviewsAsync,
          emptyIcon: LucideIcons.star,
          emptyMessage: 'No reviews yet.',
          separator: false,
          itemBuilder: (context, review) {
            final isBusy = _busyId == review.id;
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(LucideIcons.star, color: context.colors.warning, size: 18),
                            Text(' ${review.rating.toStringAsFixed(1)} · ${review.tenantName}'),
                          ],
                        ),
                        StatusChip(label: review.status, color: statusColor(context, review.status)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(review.comment),
                    if (review.adminReply != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: context.colors.sunken, borderRadius: BorderRadius.circular(8)),
                        child: Text('Your reply: ${review.adminReply}', style: const TextStyle(fontStyle: FontStyle.italic)),
                      ),
                    ],
                    const SizedBox(height: 8),
                    if (isBusy)
                      const Center(child: CircularProgressIndicator())
                    else
                      Wrap(
                        spacing: 8,
                        children: [
                          if (review.status == 'pending') ...[
                            ElevatedButton(onPressed: () => _runAction(review.id, () => ref.read(reviewRepositoryProvider).approve(review.id)), child: const Text('Approve')),
                            OutlinedButton(onPressed: () => _runAction(review.id, () => ref.read(reviewRepositoryProvider).reject(review.id)), child: const Text('Reject')),
                          ],
                          TextButton(onPressed: () => _reply(review), child: Text(review.adminReply == null ? 'Reply' : 'Edit Reply')),
                        ],
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
