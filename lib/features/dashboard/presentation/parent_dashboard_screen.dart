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

/// Parent Dashboard (Theme A bento). One cobalt card (Kids Mode, the main
/// action) and one black card (Premium). Orange only for failures and low
/// storage.
class ParentDashboardScreen extends ConsumerWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider);
    final hub = HubTheme.of(context);
    return HubScaffold(
      header: HubHeader(
        title: 'Dashboard',
        subtitle: library.whenOrNull(
          data: (v) {
            final ready = v.where((x) => x.isPlayable).length;
            return '$ready ${ready == 1 ? 'video' : 'videos'} ready to watch, all offline';
          },
        ),
        actions: [
          IconCircleButton(
            icon: Icons.insights_outlined,
            semanticLabel: 'Reports',
            variant: CircleVariant.light,
            onPressed: () => context.push(Routes.reports),
          ),
          IconCircleButton(
            icon: Icons.lock_outline_rounded,
            semanticLabel: 'Lock parent area',
            variant: CircleVariant.light,
            onPressed: () {
              ref.read(parentSessionProvider.notifier).lock();
              context.go(Routes.home);
            },
          ),
        ],
      ),
      body: AsyncView<List<VideoItem>>(
        value: library,
        onRetry: () => ref.invalidate(libraryProvider),
        loadingLabel: 'Loading dashboard',
        data: (videos) => ListView(
          padding: EdgeInsets.fromLTRB(
            hub.edge,
            0,
            hub.edge,
            kParentBarClearance,
          ),
          children: [
            const _FailedDownloadsBanner(),
            const _KidsModeCard(),
            SizedBox(height: hub.gap),
            BentoRow(
              children: [
                StatTile(
                  icon: Icons.play_circle_outline_rounded,
                  label: 'Ready',
                  value: '${videos.where((v) => v.isPlayable).length}',
                  unit: 'videos',
                  onTap: () => context.go(Routes.library),
                ),
                const _DownloadsTile(),
              ],
            ),
            SizedBox(height: hub.gap),
            const _WatchedTodayCard(),
            SizedBox(height: hub.gap),
            const _StorageCard(),
            SizedBox(height: hub.gap),
            const BentoRow(children: [_QuotaCard(), _PremiumCard()]),
            SizedBox(height: hub.gap),
            BentoCard(
              icon: Icons.category_outlined,
              title: 'Categories',
              onTap: () => context.push(Routes.categories),
              onArrow: () => context.push(Routes.categories),
              child: Consumer(
                builder: (context, ref, _) {
                  final cats =
                      ref.watch(categoriesProvider).valueOrNull ?? const [];
                  final c = BentoToneScope.of(context);
                  return Text(
                    cats.isEmpty
                        ? 'Sort videos so kids can find them by picture.'
                        : cats.map((e) => e.name).join(' · '),
                    style: hub.text.label.copyWith(color: c.fgMuted),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FailedDownloadsBanner extends ConsumerWidget {
  const _FailedDownloadsBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failed = (ref.watch(downloadsProvider).valueOrNull ?? const [])
        .where((d) => d.status == DownloadStatus.failed)
        .length;
    if (failed == 0) return const SizedBox.shrink();
    final hub = HubTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: hub.gap),
      child: HubBanner(
        alert: true,
        icon: Icons.error_outline_rounded,
        title: failed == 1 ? '1 download failed' : '$failed downloads failed',
        message: 'Check the link or your connection, then retry.',
        action: PillButton(
          label: 'Open downloads',
          variant: PillVariant.alert,
          onPressed: () => context.go(Routes.downloads),
        ),
      ),
    );
  }
}

class _KidsModeCard extends ConsumerWidget {
  const _KidsModeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = HubTheme.of(context);
    final settings = ref.watch(parentSettingsProvider).valueOrNull;
    final minutes = settings?.defaultSessionMinutes ?? 30;
    final volume = settings?.maxVolumePercent ?? 50;
    return BentoCard(
      tone: BentoTone.accent,
      icon: Icons.child_care_rounded,
      title: 'Kids Mode',
      chip: const StatusChip(label: 'Off'),
      onArrow: () => context.push(Routes.session),
      arrowLabel: 'Session settings',
      child: Builder(
        builder: (context) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: LabelValue(
                      label: 'Session',
                      value: formatDuration(Duration(minutes: minutes)),
                    ),
                  ),
                  Expanded(
                    child: LabelValue(
                      label: 'Max volume',
                      value: '$volume',
                      unit: '%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HubSpace.md),
              PillButton(
                key: const Key('dashboard-start-kids'),
                label: 'Set up and start',
                icon: Icons.play_arrow_rounded,
                expand: true,
                onPressed: () => context.push(Routes.session),
              ),
              const SizedBox(height: HubSpace.xxs),
              Text(
                'Your PIN ends the session at any time.',
                style: hub.text.micro.copyWith(
                  color: BentoToneScope.of(context).fgMuted,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DownloadsTile extends ConsumerWidget {
  const _DownloadsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeDownloadsProvider).valueOrNull ?? const [];
    final withTotals = active.where((d) => d.progress != null).toList();
    final progress = withTotals.isEmpty
        ? null
        : withTotals.fold<double>(0, (a, d) => a + d.progress!) /
              withTotals.length;
    return StatTile(
      icon: Icons.download_outlined,
      label: 'Downloading',
      value: '${active.length}',
      unit: active.length == 1 ? 'video' : 'videos',
      onTap: () => context.go(Routes.downloads),
      footer: progress == null
          ? null
          : ThinProgressBar(
              value: progress,
              semanticLabel: 'Overall download progress',
            ),
    );
  }
}

class _WatchedTodayCard extends ConsumerWidget {
  const _WatchedTodayCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayWatchTimeProvider);
    final limit =
        ref.watch(parentSettingsProvider).valueOrNull?.defaultSessionMinutes ??
        30;
    final watched = today.valueOrNull ?? Duration.zero;
    final fraction = limit <= 0 ? 0.0 : watched.inMinutes / limit;
    final over = fraction > 1;
    return BentoCard(
      icon: Icons.today_outlined,
      title: 'Watched today',
      chip: today.hasValue
          ? StatusChip(
              label: over ? 'Past the usual session' : 'On track',
              tone: over ? ChipTone.alert : ChipTone.info,
            )
          : null,
      child: today.isLoading && !today.hasValue
          ? const SizedBox(height: 110)
          : Center(
              child: HalfGauge(
                value: fraction.clamp(0, 1),
                centerValue: '${watched.inMinutes}',
                centerUnit: ' min',
                caption: 'of a $limit min session',
                semanticLabel: 'Watched today',
                size: 220,
              ),
            ),
    );
  }
}

class _StorageCard extends ConsumerWidget {
  const _StorageCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = HubTheme.of(context);
    final stats = ref.watch(storageStatsProvider).valueOrNull;
    if (stats == null) {
      return const BentoCard(
        icon: Icons.sd_storage_outlined,
        title: 'Storage',
        child: SizedBox(height: 60),
      );
    }
    final otherUsed = (stats.totalBytes - stats.freeBytes - stats.usedBytes)
        .clamp(0, stats.totalBytes);
    return BentoCard(
      icon: Icons.sd_storage_outlined,
      title: 'Storage',
      chip: StatusChip(
        label: stats.isLow ? 'Almost full' : 'Healthy',
        tone: stats.isLow ? ChipTone.alert : ChipTone.ok,
      ),
      child: Builder(
        builder: (context) {
          final c = BentoToneScope.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: LabelValue(
                      label: 'Videos use',
                      value: formatBytes(stats.usedBytes),
                    ),
                  ),
                  Expanded(
                    child: LabelValue(
                      label: 'Free on phone',
                      value: formatBytes(stats.freeBytes),
                      valueColor: stats.isLow ? hub.alertInk : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HubSpace.md),
              StackedBar(
                total: stats.totalBytes.toDouble(),
                semanticLabel:
                    'Videos ${formatBytes(stats.usedBytes)}, free ${formatBytes(stats.freeBytes)}',
                parts: [
                  BarPart(
                    stats.usedBytes.toDouble(),
                    stats.isLow ? hub.alert : hub.accent,
                  ),
                  BarPart(otherUsed.toDouble(), hub.data),
                ],
              ),
              const SizedBox(height: HubSpace.xs),
              Row(
                children: [
                  _Legend(
                    color: stats.isLow ? hub.alert : hub.accent,
                    label: 'Cartoons',
                  ),
                  const SizedBox(width: HubSpace.md),
                  _Legend(color: hub.data, label: 'Other apps'),
                  const SizedBox(width: HubSpace.md),
                  _Legend(color: c.track, label: 'Free'),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: hub.text.micro),
      ],
    );
  }
}

class _QuotaCard extends ConsumerWidget {
  const _QuotaCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(videoQuotaProvider).valueOrNull;
    if (q == null || q.limit == null) {
      final count = ref.watch(libraryProvider).valueOrNull?.length ?? 0;
      return BentoCard(
        icon: Icons.video_library_outlined,
        child: LabelValue(label: 'Saved videos', value: '$count'),
      );
    }
    return ProgressCard(
      icon: Icons.video_library_outlined,
      title: 'Free videos',
      value: q.used / q.limit!,
      label: q.canAdd ? 'Saved' : 'Free limit reached',
      done: q.used,
      total: q.limit,
    );
  }
}

class _PremiumCard extends ConsumerWidget {
  const _PremiumCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final premium = ref.watch(isPremiumProvider);
    return BentoCard(
      tone: BentoTone.dark,
      icon: Icons.workspace_premium_outlined,
      title: 'Premium',
      onTap: () => context.push(Routes.paywall),
      chip: StatusChip(label: premium ? 'Active' : 'Free plan'),
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          final c = BentoToneScope.of(context);
          return Text(
            premium
                ? 'Unlimited videos, profiles, schedules and reports.'
                : 'Unlimited videos, profiles, bedtime and reports.',
            style: hub.text.label.copyWith(color: c.fgMuted),
          );
        },
      ),
    );
  }
}
