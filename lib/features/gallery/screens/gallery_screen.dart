import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/gallery_image.dart';
import '../../../shared/ui/ui.dart';
import '../../../core/l10n/l10n.dart';

/// Hostel photo gallery: the cover photo up top, the rest in a grid, a
/// full-screen viewer (swipe + pinch-zoom), and upload / set cover / delete.
class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  bool _uploading = false;

  Future<void> _pickAndUpload() async {
    if (_uploading) return;
    final providers = context.providers;
    final picked = await ImagePicker().pickMultiImage(imageQuality: 85);
    if (picked.isEmpty || !mounted) return;
    setState(() => _uploading = true);
    final ok = await runGuarded(
      context,
      () => providers.read(galleryRepositoryProvider).upload(picked.map((f) => f.path).toList()),
      success: picked.length == 1 ? tr('Photo added') : tr('{0} photos added', [picked.length]),
    );
    if (ok) providers.invalidate(galleryImagesProvider);
    if (mounted) setState(() => _uploading = false);
  }

  void _open(List<GalleryImage> images, int index) {
    Navigator.of(context, rootNavigator: true).push(PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, _, _) => _PhotoViewer(images: images, initial: index),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(galleryImagesProvider);
    final images = [...?async.valueOrNull]..sort((a, b) {
        if (a.isCover != b.isCover) return a.isCover ? -1 : 1;
        return a.sortOrder.compareTo(b.sortOrder);
      });
    final cover = images.where((i) => i.isCover).firstOrNull;
    final rest = cover == null ? images : images.skip(1).toList();

    final List<Widget> body;
    if (async.isLoading && !async.hasValue) {
      body = [const _GridSkeleton()];
    } else if (async.hasError && !async.hasValue) {
      body = [ErrorCard(what: 'photos', onRetry: () => ref.invalidate(galleryImagesProvider))];
    } else if (images.isEmpty) {
      body = [
        EmptyCard(
          kind: 'image',
          title: tr('Show off your hostel'),
          message: tr('Add photos of rooms, the mess and common areas. The first photo becomes your cover.'),
          action: HmButton(label: tr('Add photos'), icon: 'camera', size: BtnSize.md, loading: _uploading, loadingLabel: tr('Uploading…'), onTap: _pickAndUpload),
        ),
      ];
    } else {
      body = [
        _UploadCard(uploading: _uploading, onTap: _pickAndUpload),
        if (cover != null) ...[
          SectionHeader(tr('Cover photo'), margin: EdgeInsets.fromLTRB(4, 22, 4, 10)),
          _PhotoTile(image: cover, aspect: 16 / 10, radius: 22, heroBadge: true, onTap: () => _open(images, 0), onMore: () => _actions(cover)),
        ],
        if (rest.isNotEmpty) ...[
          SectionHeader(cover == null ? tr('All photos') : tr('More photos'), trailing: Text('${rest.length}', style: T.small(context, color: context.c.text2, w: 600))),
          LayoutBuilder(builder: (context, box) {
            final cols = box.maxWidth >= 560 ? 4 : (box.maxWidth >= 400 ? 3 : 2);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 10, crossAxisSpacing: 10),
              itemCount: rest.length,
              itemBuilder: (_, i) => _PhotoTile(
                image: rest[i],
                onTap: () => _open(images, images.indexOf(rest[i])),
                onMore: () => _actions(rest[i]),
              ),
            );
          }),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: Text(tr('Tap a photo to view it. Use ••• to set the cover or delete.'), style: T.xs(context, color: context.c.text2)),
        ),
      ];
    }

    return HmScreen(
      title: tr('Gallery'),
      hideTabBar: true,
      subtitle: images.isEmpty ? null : Text(tr('{0} · shown to students on your listing', [plural(images.length, 'photo')])),
      right: [
        HmIconButton(
          icon: 'camera',
          onTap: _uploading ? null : _pickAndUpload,
          semanticLabel: tr('Add photos'),
          child: _uploading ? HmSpinner(size: 18, width: 2.2, color: context.c.primary) : null,
        ),
      ],
      onRefresh: () async {
        ref.invalidate(galleryImagesProvider);
        await ref.read(galleryImagesProvider.future);
      },
      children: body,
    );
  }

  Future<void> _actions(GalleryImage image) async {
    final action = await showHmSheet<String>(
      context,
      title: tr('Photo'),
      scrollable: false,
      builder: (ctx) => HmList(inSheet: true, children: [
        if (!image.isCover) HmListItem(leading: const HmTile(icon: 'image', tone: Tone.violet, size: 36), title: tr('Set as cover photo'), subtitle: tr('Shown first on your listing'), onTap: () => Navigator.pop(ctx, 'cover')),
        HmListItem(leading: const HmTile(icon: 'trash', tone: Tone.red, size: 36), title: tr('Delete photo'), titleColor: ctx.c.danger, onTap: () => Navigator.pop(ctx, 'delete')),
      ]),
    );
    if (action == null || !mounted) return;
    await _run(image, action);
  }

  Future<void> _run(GalleryImage image, String action) => runGalleryAction(context, image, action);
}

/// Set-cover / delete with confirmation, shared by the grid and the viewer.
/// Returns true when the gallery changed.
Future<bool> runGalleryAction(BuildContext context, GalleryImage image, String action) async {
  final providers = context.providers;
  final repo = providers.read(galleryRepositoryProvider);
  if (action == 'delete') {
    final ok = await confirmDialog(context, title: tr('Delete this photo?'), message: tr('It will be removed from your gallery and listing.'), ok: tr('Delete'), icon: 'trash');
    if (!ok || !context.mounted) return false;
  }
  final done = await runGuarded(
    context,
    () => action == 'cover' ? repo.setCover(image.id) : repo.delete(image.id),
    success: action == 'cover' ? tr('Cover photo updated') : tr('Photo deleted'),
  );
  if (done) providers.invalidate(galleryImagesProvider);
  return done;
}

class _UploadCard extends StatelessWidget {
  const _UploadCard({required this.uploading, required this.onTap});
  final bool uploading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: uploading ? null : onTap,
      child: DashedBorder(
        color: c.primary.withValues(alpha: .45),
        radius: 22,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(15)),
              alignment: Alignment.center,
              child: uploading ? HmSpinner(size: 20, color: c.primary) : HmIcon('upload', size: 22, color: c.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(uploading ? tr('Uploading photos…') : tr('Add photos'), style: T.liTitle(context)),
                Text(uploading ? tr('This can take a few seconds') : tr('Pick one or more from your phone'), style: T.liSub(context)),
              ]),
            ),
            if (!uploading) HmIcon('plus', size: 22, sw: 2, color: c.primary),
          ]),
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.image, required this.onTap, required this.onMore, this.aspect = 1, this.radius = 18, this.heroBadge = false});
  final GalleryImage image;
  final VoidCallback onTap;
  final VoidCallback onMore;
  final double aspect;
  final double radius;
  final bool heroBadge;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tile = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(fit: StackFit.expand, children: [
        Hero(tag: 'gallery-${image.id}', child: _NetPhoto(url: image.imageUrl, fit: BoxFit.cover)),
        // Soft top shade keeps the badge and menu readable on bright photos.
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 56,
          child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x55000000), Color(0x00000000)]))),
        ),
        if (image.isCover && !heroBadge) Positioned(left: 8, top: 8, child: HmBadge(tr('Cover'), icon: 'check', bg: Color(0xE6FFFFFF), fg: Color(0xFF2B1D14), height: 22)),
        if (heroBadge) Positioned(left: 12, top: 12, child: HmBadge(tr('Shown first'), icon: 'eye', bg: Color(0xE6FFFFFF), fg: Color(0xFF2B1D14), height: 24)),
        if ((image.caption ?? '').isNotEmpty)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 18, 10, 8),
              decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Color(0x99000000), Color(0x00000000)])),
              child: Text(image.caption!, maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(12.5, w: 600, color: Colors.white)),
            ),
          ),
        Positioned(
          right: 4,
          top: 4,
          child: Semantics(
            button: true,
            label: tr('Photo options'),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onMore,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(color: Color(0x66000000), shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: const HmIcon('more', size: 18, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
    return Pressable(
      onTap: onTap,
      onLongPress: onMore,
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), color: c.sunken, boxShadow: c.sh1),
        child: aspect == 1 ? tile : AspectRatio(aspectRatio: aspect, child: tile),
      ),
    );
  }
}

/// Network photo with a shimmer while loading and a calm fallback on error.
class _NetPhoto extends StatelessWidget {
  const _NetPhoto({required this.url, this.fit = BoxFit.cover});
  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (url.isEmpty) return _broken(c);
    return Image.network(
      url,
      fit: fit,
      gaplessPlayback: true,
      loadingBuilder: (_, child, progress) => progress == null ? child : const Skeleton(height: double.infinity, radius: 0),
      errorBuilder: (_, _, _) => _broken(c),
    );
  }

  Widget _broken(HmPalette c) => ColoredBox(
        color: c.sunken,
        child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          HmIcon('image', size: 26, color: c.text3),
          const SizedBox(height: 4),
          Text(tr('Couldn’t load'), style: hmText(11.5, color: c.text3)),
        ])),
      );
}

class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Skeleton(height: 74, radius: 22),
        const SizedBox(height: 22),
        const AspectRatio(aspectRatio: 16 / 10, child: Skeleton(height: double.infinity, radius: 22)),
        const SizedBox(height: 22),
        Row(children: const [
          Expanded(child: AspectRatio(aspectRatio: 1, child: Skeleton(height: double.infinity, radius: 18))),
          SizedBox(width: 10),
          Expanded(child: AspectRatio(aspectRatio: 1, child: Skeleton(height: double.infinity, radius: 18))),
        ]),
      ]);
}

/// Full-screen viewer: swipe between photos, pinch or double-tap to zoom.
class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.images, required this.initial});
  final List<GalleryImage> images;
  final int initial;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final _pages = PageController(initialPage: widget.initial);
  late int _index = widget.initial;
  final _zoom = <int, TransformationController>{};
  bool _zoomed = false;

  TransformationController _ctl(int i) => _zoom.putIfAbsent(i, () {
        final t = TransformationController();
        t.addListener(() {
          final z = t.value.getMaxScaleOnAxis() > 1.01;
          if (i == _index && z != _zoomed) setState(() => _zoomed = z);
        });
        return t;
      });

  @override
  void dispose() {
    _pages.dispose();
    for (final t in _zoom.values) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> _act(String action) async {
    final image = widget.images[_index];
    final done = await runGalleryAction(context, image, action);
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.images[_index];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(children: [
          PageView.builder(
            controller: _pages,
            physics: _zoomed ? const NeverScrollableScrollPhysics() : const PageScrollPhysics(),
            itemCount: widget.images.length,
            onPageChanged: (i) {
              _zoom[_index]?.value = Matrix4.identity();
              setState(() {
                _index = i;
                _zoomed = false;
              });
            },
            itemBuilder: (_, i) {
              final ctl = _ctl(i);
              return GestureDetector(
                onDoubleTap: () => ctl.value = ctl.value.getMaxScaleOnAxis() > 1.01 ? Matrix4.identity() : (Matrix4.identity()..scaleByDouble(2.2, 2.2, 1, 1)),
                child: InteractiveViewer(
                  transformationController: ctl,
                  minScale: 1,
                  maxScale: 5,
                  child: Center(child: Hero(tag: 'gallery-${widget.images[i].id}', child: _NetPhoto(url: widget.images[i].imageUrl, fit: BoxFit.contain))),
                ),
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(children: [
                _RoundBtn(icon: 'x', label: tr('Close'), onTap: () => Navigator.pop(context)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: const Color(0x33FFFFFF), borderRadius: BorderRadius.circular(999)),
                  child: Text('${_index + 1} / ${widget.images.length}', style: hmText(13, w: 650, color: Colors.white, tabular: true)),
                ),
                const Spacer(),
                const SizedBox(width: 44),
              ]),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if ((image.caption ?? '').isNotEmpty)
                    Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(image.caption!, textAlign: TextAlign.center, style: hmText(14, color: Colors.white))),
                  Row(children: [
                    Expanded(
                      child: image.isCover
                          ? _ViewerChip(icon: 'check', label: tr('Cover photo'))
                          : _ViewerChip(icon: 'image', label: tr('Set as cover'), onTap: () => _act('cover')),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _ViewerChip(icon: 'trash', label: tr('Delete'), danger: true, onTap: () => _act('delete'))),
                  ]),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Pressable(
          onTap: onTap,
          child: Container(width: 44, height: 44, decoration: const BoxDecoration(color: Color(0x33FFFFFF), shape: BoxShape.circle), alignment: Alignment.center, child: HmIcon(icon, size: 22, sw: 2, color: Colors.white)),
        ),
      );
}

class _ViewerChip extends StatelessWidget {
  const _ViewerChip({required this.icon, required this.label, this.onTap, this.danger = false});
  final String icon, label;
  final VoidCallback? onTap;
  final bool danger;
  @override
  Widget build(BuildContext context) {
    final fg = danger ? const Color(0xFFFF8A80) : Colors.white;
    return Pressable(
      onTap: onTap,
      enabled: onTap != null,
      child: Container(
        height: 48,
        decoration: BoxDecoration(color: const Color(0x26FFFFFF), borderRadius: BorderRadius.circular(16)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          HmIcon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Text(label, style: hmText(14.5, w: 650, color: fg)),
        ]),
      ),
    );
  }
}
