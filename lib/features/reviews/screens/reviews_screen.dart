import 'package:flutter/material.dart';
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/review.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../core/l10n/l10n.dart';

class ReviewsScreen extends ConsumerStatefulWidget {
  const ReviewsScreen({super.key});

  @override
  ConsumerState<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends ConsumerState<ReviewsScreen> {
  String? _busyId;

  Future<void> _runAction(String id, Future<void> Function() action) async {
    final providers = context.providers;
    setState(() => _busyId = id);
    try {
      await action();
      providers.invalidate(reviewsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reply(Review review) async {
    final controller = TextEditingController(text: review.adminReply);
    final reply = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Reply to review')),
        content: TextField(controller: controller, maxLines: 3, decoration: InputDecoration(labelText: tr('Your reply'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: Text(tr('Send'))),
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
      appBar: AppBar(title: Text(tr('Reviews'))),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(reviewsProvider.future),
        child: AsyncListView<Review>(
          asyncValue: reviewsAsync,
          emptyIcon: Icons.star_outline,
          emptyMessage: tr('No reviews yet.'),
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
                            const HmIcon('sparkle', color: Colors.amber, size: 18),
                            Text(' ${review.rating.toStringAsFixed(1)} · ${review.tenantName}'),
                          ],
                        ),
                        StatusChip(label: review.status, color: statusColor(review.status)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(review.comment),
                    if (review.adminReply != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                        child: Text(tr('Your reply: {0}', [review.adminReply]), style: const TextStyle(fontStyle: FontStyle.italic)),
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
                            ElevatedButton(onPressed: () => _runAction(review.id, () => ref.read(reviewRepositoryProvider).approve(review.id)), child: Text(tr('Approve'))),
                            OutlinedButton(onPressed: () => _runAction(review.id, () => ref.read(reviewRepositoryProvider).reject(review.id)), child: Text(tr('Reject'))),
                          ],
                          TextButton(onPressed: () => _reply(review), child: Text(review.adminReply == null ? tr('Reply') : tr('Edit Reply'))),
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
