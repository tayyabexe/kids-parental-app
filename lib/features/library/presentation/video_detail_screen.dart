import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/format.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'video_status.dart';

/// Video detail and edit (CONT-04/05), Theme A.
class VideoDetailScreen extends ConsumerStatefulWidget {
  const VideoDetailScreen({super.key, required this.videoId});

  final String videoId;

  @override
  ConsumerState<VideoDetailScreen> createState() => _VideoDetailScreenState();
}

class _VideoDetailScreenState extends ConsumerState<VideoDetailScreen> {
  final _title = TextEditingController();
  bool _titleDirty = false;
  bool _busy = false;
  bool _deleted = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  ContentService get _content => ref.read(contentServiceProvider);

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted && done != null) showHubToast(context, done);
    } catch (e) {
      if (mounted) showHubToast(context, friendlyError(e), alert: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(VideoItem v) async {
    final ok = await showHubConfirm(
      context,
      title: 'Delete "${v.title}"?',
      message:
          'The video file and its picture are removed from this phone. This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _run(() async {
      await _content.deleteVideo(v.id);
      _deleted = true;
    });
    if (mounted && _deleted) {
      context.canPop() ? context.pop() : context.go(Routes.library);
    }
  }

  void _back() => context.canPop() ? context.pop() : context.go(Routes.library);

  @override
  Widget build(BuildContext context) {
    final video = ref.watch(videoProvider(widget.videoId));
    return HubThemeScope(
      variant: HubVariant.parent,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          return HubScaffold(
            header: HubHeader(
              title: video.valueOrNull?.title ?? 'Video',
              subtitle: video.valueOrNull == null
                  ? null
                  : 'Edit how this video appears to kids',
              onBack: _back,
            ),
            body: AsyncView<VideoItem?>(
              value: video,
              onRetry: () => ref.invalidate(videoProvider(widget.videoId)),
              data: (v) {
                if (v == null) {
                  return Center(
                    child: HubEmptyState(
                      icon: Icons.video_library_outlined,
                      title: 'This video is gone',
                      message: 'It may have been deleted.',
                      actionLabel: 'Back to library',
                      onAction: () => context.go(Routes.library),
                    ),
                  );
                }
                if (!_titleDirty && _title.text != v.title) {
                  _title.text = v.title;
                }
                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    hub.edge,
                    0,
                    hub.edge,
                    HubSpace.xl,
                  ),
                  children: [
                    _PictureCard(
                      video: v,
                      busy: _busy,
                      onPick: () => _run(
                        () => _content.pickThumbnail(v.id),
                        done: 'Picture updated',
                      ),
                      onRegenerate: () => _run(
                        () => _content.regenerateThumbnail(v.id),
                        done: 'New picture made',
                      ),
                    ),
                    SizedBox(height: hub.gap),
                    if (v.status != VideoStatus.ready) ...[
                      _StatusCard(video: v),
                      SizedBox(height: hub.gap),
                    ],
                    BentoCard(
                      icon: Icons.title_rounded,
                      title: 'Title',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          HubTextField(
                            controller: _title,
                            maxLength: 80,
                            onChanged: (_) =>
                                setState(() => _titleDirty = true),
                            textInputAction: TextInputAction.done,
                          ),
                          if (_titleDirty) ...[
                            const SizedBox(height: HubSpace.sm),
                            Align(
                              alignment: Alignment.centerRight,
                              child: PillButton(
                                label: 'Save title',
                                onPressed: _busy || _title.text.trim().isEmpty
                                    ? null
                                    : () => _run(() async {
                                        await _content.updateMetadata(
                                          v.id,
                                          VideoMetadataUpdate(
                                            title: _title.text.trim(),
                                          ),
                                        );
                                        _titleDirty = false;
                                      }, done: 'Title saved'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: hub.gap),
                    _CategoryCard(
                      video: v,
                      busy: _busy,
                      onPick: (id) => _run(
                        () => _content.updateMetadata(
                          v.id,
                          VideoMetadataUpdate(categoryId: id),
                        ),
                      ),
                    ),
                    SizedBox(height: hub.gap),
                    BentoCard(
                      child: Column(
                        children: [
                          HubToggleRow(
                            icon: Icons.favorite_border_rounded,
                            title: 'Favourite',
                            subtitle:
                                'Shown first and in the Favourites bubble',
                            value: v.isFavorite,
                            onChanged: _busy
                                ? null
                                : (x) => _run(
                                    () => _content.updateMetadata(
                                      v.id,
                                      VideoMetadataUpdate(isFavorite: x),
                                    ),
                                  ),
                          ),
                          HubToggleRow(
                            icon: Icons.visibility_outlined,
                            title: 'Show to kids',
                            subtitle:
                                'Only approved, downloaded videos appear in Kids Mode',
                            value: v.isApproved,
                            onChanged: _busy
                                ? null
                                : (x) => _run(
                                    () => _content.updateMetadata(
                                      v.id,
                                      VideoMetadataUpdate(isApproved: x),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: hub.gap),
                    _FactsCard(video: v),
                    SizedBox(height: hub.gap),
                    PillButton(
                      key: const Key('detail-delete'),
                      label: 'Delete video',
                      icon: Icons.delete_outline_rounded,
                      variant: PillVariant.alert,
                      expand: true,
                      onPressed: _busy ? null : () => _delete(v),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _PictureCard extends ConsumerWidget {
  const _PictureCard({
    required this.video,
    required this.busy,
    required this.onPick,
    required this.onRegenerate,
  });
  final VideoItem video;
  final bool busy;
  final VoidCallback onPick;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = HubTheme.of(context);
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final cat = cats.where((c) => c.id == video.categoryId).firstOrNull;
    return BentoCard(
      padding: const EdgeInsets.all(HubSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: VideoThumbnail(
              seed: video.id,
              path: video.thumbnailPath,
              icon: categoryIconFor(cat, video.categoryId),
              radius: hub.innerRadius,
            ),
          ),
          const SizedBox(height: HubSpace.sm),
          Row(
            children: [
              Expanded(
                child: PillButton(
                  label: 'Choose picture',
                  icon: Icons.image_outlined,
                  variant: PillVariant.secondary,
                  onPressed: busy ? null : onPick,
                ),
              ),
              const SizedBox(width: HubSpace.xs),
              Expanded(
                child: PillButton(
                  label: 'New from video',
                  icon: Icons.auto_awesome_outlined,
                  variant: PillVariant.secondary,
                  onPressed: busy || !video.isPlayable ? null : onRegenerate,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends ConsumerWidget {
  const _StatusCard({required this.video});
  final VideoItem video;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dl = ref.watch(downloadForVideoProvider(video.id)).valueOrNull;
    final failed =
        video.status == VideoStatus.failed ||
        video.status == VideoStatus.missing;
    return BentoCard(
      icon: failed ? Icons.error_outline_rounded : Icons.download_outlined,
      title: 'Download',
      chip: videoStatusChip(video),
      onArrow: () => context.go(Routes.downloads),
      arrowLabel: 'Open downloads',
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          if (failed) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.errorMessage ??
                      (video.status == VideoStatus.missing
                          ? 'The file is missing from the phone.'
                          : 'The download did not finish.'),
                  style: hub.text.label.copyWith(color: hub.alertInk),
                ),
                if (dl != null && dl.canRetry) ...[
                  const SizedBox(height: HubSpace.sm),
                  PillButton(
                    label: 'Retry download',
                    icon: Icons.refresh_rounded,
                    variant: PillVariant.alert,
                    onPressed: () =>
                        ref.read(downloadServiceProvider).retry(dl.taskId),
                  ),
                ],
              ],
            );
          }
          final p = dl?.progress;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LabelValue(
                label: 'Progress',
                value: p == null ? 'Waiting' : '${(p * 100).round()}%',
              ),
              const SizedBox(height: HubSpace.sm),
              ThinProgressBar(
                value: p ?? 0,
                semanticLabel: 'Download progress',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryCard extends ConsumerWidget {
  const _CategoryCard({
    required this.video,
    required this.busy,
    required this.onPick,
  });
  final VideoItem video;
  final bool busy;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats =
        (ref.watch(categoriesProvider).valueOrNull ?? const <CategoryInfo>[])
            .where((c) => !c.isFavorites)
            .toList();
    return BentoCard(
      icon: Icons.category_outlined,
      title: 'Category',
      child: FilterPills<String>(
        wrap: true,
        options: [
          for (final c in cats)
            PillOption(c.id, c.name, icon: categoryIconFor(c)),
        ],
        selected: video.categoryId,
        onSelected: busy ? (_) {} : onPick,
      ),
    );
  }
}

class _FactsCard extends StatelessWidget {
  const _FactsCard({required this.video});
  final VideoItem video;

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String)>[
      (
        video.sourceKind == VideoSourceKind.url
            ? Icons.link_rounded
            : Icons.phone_android_rounded,
        'Source',
        video.sourceKind == VideoSourceKind.url
            ? (Uri.tryParse(video.sourceUrl ?? '')?.host ?? 'Link')
            : 'From this phone',
      ),
      if (video.durationMs > 0)
        (Icons.schedule_rounded, 'Length', formatClock(video.durationMs)),
      if (video.sizeBytes > 0)
        (Icons.sd_storage_outlined, 'Size', formatBytes(video.sizeBytes)),
      (
        Icons.replay_rounded,
        'Watched',
        '${video.watchCount} ${video.watchCount == 1 ? 'time' : 'times'}',
      ),
      (
        Icons.event_outlined,
        'Added',
        '${video.createdAt.day}/${video.createdAt.month}/${video.createdAt.year}',
      ),
    ];
    return BentoCard(
      icon: Icons.info_outline_rounded,
      title: 'Details',
      child: Column(
        children: [
          for (final (icon, label, value) in rows)
            _FactStrip(icon: icon, label: label, value: value),
        ],
      ),
    );
  }
}

/// FleetX-style fact strip: soft grey pill with icon, label and value.
class _FactStrip extends StatelessWidget {
  const _FactStrip({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(
        horizontal: HubSpace.md,
        vertical: HubSpace.sm,
      ),
      decoration: BoxDecoration(
        color: hub.surfaceAlt.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: hub.inkMuted),
          const SizedBox(width: HubSpace.sm),
          Text(label, style: hub.text.label),
          const SizedBox(width: HubSpace.sm),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: hub.text.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
