import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/gallery_image.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/app_toast.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  bool _uploading = false;

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 85);
    if (picked.isEmpty) return;

    setState(() => _uploading = true);
    try {
      await ref.read(galleryRepositoryProvider).upload(picked.map((f) => f.path).toList());
      ref.invalidate(galleryImagesProvider);
    } on ApiException catch (e) {
      if (mounted) AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final imagesAsync = ref.watch(galleryImagesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gallery')),
      floatingActionButton: FloatingActionButton(
        onPressed: _uploading ? null : _pickAndUpload,
        child: _uploading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Icon(LucideIcons.camera),
      ),
      body: imagesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(friendlyErrorMessage(err, 'Failed to load gallery.'))),
        data: (images) {
          if (images.isEmpty) {
            return const EmptyState(icon: LucideIcons.image, message: 'No photos yet. Tap the camera button to upload.');
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(galleryImagesProvider.future),
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 8, crossAxisSpacing: 8),
              itemCount: images.length,
              itemBuilder: (context, index) {
                final image = images[index];
                return _GalleryTile(image: image);
              },
            ),
          );
        },
      ),
    );
  }
}

class _GalleryTile extends ConsumerWidget {
  const _GalleryTile({required this.image});

  final GalleryImage image;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(image.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.black12, child: Icon(LucideIcons.image_off))),
          if (image.isCover)
            const Positioned(
              top: 6,
              left: 6,
              child: Chip(label: Text('Cover', style: TextStyle(fontSize: 10)), visualDensity: VisualDensity.compact, padding: EdgeInsets.zero),
            ),
          Positioned(
            top: 2,
            right: 2,
            child: PopupMenuButton<String>(
              icon: const Icon(LucideIcons.ellipsis_vertical, color: Colors.white),
              onSelected: (action) async {
                if (action == 'cover') {
                  await ref.read(galleryRepositoryProvider).setCover(image.id);
                } else if (action == 'delete') {
                  final confirmed = await confirmDelete(context, title: 'Delete this photo?');
                  if (!confirmed) return;
                  await ref.read(galleryRepositoryProvider).delete(image.id);
                }
                ref.invalidate(galleryImagesProvider);
              },
              itemBuilder: (context) => [
                if (!image.isCover) const PopupMenuItem(value: 'cover', child: Text('Set as cover')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
