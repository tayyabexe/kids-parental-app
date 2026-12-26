import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/format.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../parent/presentation/parent_shell.dart';

/// Download queue (DOWN-02/03), Theme A. Failed items use the soft orange.
class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = HubTheme.of(context);
    final downloads = ref.watch(downloadsProvider);
    return HubScaffold(
      header: HubHeader(
        title: 'Downloads',
        subtitle: downloads.whenOrNull(
          data: (d) {
            final active = d.where((x) => x.status.isActive).length;
            return active == 0
                ? 'Nothing downloading right now'
                : '$active in progress, keeps going in the background';
          },
        ),
      ),
      body: AsyncView<List<DownloadItem>>(
        value: downloads,
        onRetry: () => ref.invalidate(downloadsProvider),
        loadingLabel: 'Loading downloads',
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: HubEmptyState(
                icon: Icons.download_done_rounded,
                title: 'No downloads',
                message:
                    'Videos you add from a link download here, even when the app is closed.',
                actionLabel: 'Add a video',
                actionIcon: Icons.add_rounded,
                onAction: () => context.push(Routes.addVideo),
              ),
            );
          }
          final failed = items
              .where((d) => d.status == DownloadStatus.failed)
              .toList();
          final active = items.where((d) => d.status.isActive).toList();
          final done = items
              .where(
                (d) =>
                    d.status == DownloadStatus.completed ||
                    d.status == DownloadStatus.cancelled,
              )
              .toList();
          Widget section(String title, List<DownloadItem> list) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: title,
                padding: const EdgeInsets.fromLTRB(
                  4,
                  HubSpace.md,
                  4,
                  HubSpace.sm,
                ),
              ),
              for (final d in list) ...[
                _DownloadCard(item: d),
                SizedBox(height: hub.gap),
              ],
            ],
          );
          return ListView(
            padding: EdgeInsets.fromLTRB(
              hub.edge,
              0,
              hub.edge,
              kParentBarClearance,
            ),
            children: [
              if (failed.isNotEmpty) section('Needs attention', failed),
              if (active.isNotEmpty) section('In progress', active),
              if (done.isNotEmpty) section('Finished', done),
            ],
          );
        },
      ),
    );
  }
}

class _DownloadCard extends ConsumerWidget {
  const _DownloadCard({required this.item});
  final DownloadItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = HubTheme.of(context);
    final svc = ref.read(downloadServiceProvider);
    final (label, tone) = switch (item.status) {
      DownloadStatus.queued => ('Queued', ChipTone.neutral),
      DownloadStatus.downloading => ('Downloading', ChipTone.info),
      DownloadStatus.paused => ('Paused', ChipTone.neutral),
      DownloadStatus.completed => ('Ready', ChipTone.ok),
      DownloadStatus.failed => ('Failed', ChipTone.alert),
      DownloadStatus.cancelled => ('Cancelled', ChipTone.neutral),
    };
    final p = item.progress;
    final sizeText = item.totalBytes == null
        ? formatBytes(item.bytesReceived)
        : '${formatBytes(item.bytesReceived)} of ${formatBytes(item.totalBytes)}';
    final speed =
        item.bytesPerSecond != null && item.status == DownloadStatus.downloading
        ? ' · ${formatBytes(item.bytesPerSecond!.round())}/s'
        : '';
    final failed = item.status == DownloadStatus.failed;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: hub.text.cardTitle,
              ),
            ),
            const SizedBox(width: HubSpace.xs),
            StatusChip(label: label, tone: tone),
          ],
        ),
        const SizedBox(height: 2),
        Text(Uri.tryParse(item.url)?.host ?? item.url, style: hub.text.micro),
        if (item.status.isActive) ...[
          const SizedBox(height: HubSpace.sm),
          ThinProgressBar(
            value: p ?? 0,
            dotted: p != null,
            semanticLabel: 'Progress for ${item.title}',
          ),
          const SizedBox(height: HubSpace.xxs),
          Text(
            p == null
                ? 'Starting · $sizeText'
                : '${(p * 100).round()}% · $sizeText$speed',
            style: hub.text.micro,
          ),
        ],
        if (failed) ...[
          const SizedBox(height: HubSpace.xs),
          Text(
            item.errorMessage ?? 'The download stopped.',
            style: hub.text.label.copyWith(color: hub.alertInk),
          ),
          if (item.attempts > 1)
            Text(
              'Tried ${item.attempts} times',
              style: hub.text.micro.copyWith(color: hub.alertInk),
            ),
        ],
        if (item.canPause ||
            item.canResume ||
            item.canRetry ||
            item.canCancel ||
            item.status == DownloadStatus.completed) ...[
          const SizedBox(height: HubSpace.sm),
          Wrap(
            spacing: HubSpace.xs,
            runSpacing: HubSpace.xs,
            children: [
              if (item.canPause)
                PillButton(
                  label: 'Pause',
                  icon: Icons.pause_rounded,
                  variant: PillVariant.secondary,
                  onPressed: () => svc.pause(item.taskId),
                ),
              if (item.canResume)
                PillButton(
                  label: 'Resume',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => svc.resume(item.taskId),
                ),
              if (item.canRetry)
                PillButton(
                  label: 'Retry',
                  icon: Icons.refresh_rounded,
                  variant: PillVariant.alert,
                  onPressed: () => svc.retry(item.taskId),
                ),
              if (item.canCancel)
                PillButton(
                  label: 'Cancel',
                  variant: PillVariant.ghost,
                  onPressed: () async {
                    final ok = await showHubConfirm(
                      context,
                      title: 'Cancel this download?',
                      message: 'You can retry it later from here.',
                      confirmLabel: 'Cancel download',
                      cancelLabel: 'Keep going',
                    );
                    if (ok) await svc.cancel(item.taskId);
                  },
                ),
              if (item.status == DownloadStatus.completed)
                PillButton(
                  label: 'Edit video',
                  variant: PillVariant.secondary,
                  onPressed: () => context.push(Routes.video(item.videoId)),
                ),
            ],
          ),
        ],
      ],
    );

    if (failed) {
      return Semantics(
        container: true,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: hub.alertSoft,
            borderRadius: hub.cardBorderRadius,
          ),
          child: body,
        ),
      );
    }
    return BentoCard(child: body);
  }
}
