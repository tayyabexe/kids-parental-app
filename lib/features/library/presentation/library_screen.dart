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
import 'video_status.dart';

/// Parent library (Theme A): search, category filter pills, list or grid.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _search = TextEditingController();
  String _category = 'all';
  bool _grid = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final library = ref.watch(libraryProvider);
    final cats =
        ref.watch(categoriesProvider).valueOrNull ?? const <CategoryInfo>[];
    final byId = {for (final c in cats) c.id: c};
    return HubScaffold(
      header: HubHeader(
        title: 'Library',
        subtitle: library.whenOrNull(
          data: (v) =>
              '${v.length} ${v.length == 1 ? 'video' : 'videos'} on this phone',
        ),
        actions: [
          IconCircleButton(
            icon: _grid ? Icons.view_agenda_outlined : Icons.grid_view_rounded,
            semanticLabel: _grid ? 'Show as list' : 'Show as grid',
            variant: CircleVariant.light,
            onPressed: () => setState(() => _grid = !_grid),
          ),
          IconCircleButton(
            icon: Icons.category_outlined,
            semanticLabel: 'Categories',
            variant: CircleVariant.light,
            onPressed: () => context.push(Routes.categories),
          ),
        ],
      ),
      body: AsyncView<List<VideoItem>>(
        value: library,
        onRetry: () => ref.invalidate(libraryProvider),
        loadingLabel: 'Loading library',
        data: (all) {
          if (all.isEmpty) {
            return Center(
              child: HubEmptyState(
                icon: Icons.video_library_outlined,
                title: 'No videos yet',
                message:
                    'Add a direct video link or pick videos already on your phone.',
                actionLabel: 'Add a video',
                actionIcon: Icons.add_rounded,
                onAction: () => context.push(Routes.addVideo),
              ),
            );
          }
          final q = _search.text.trim().toLowerCase();
          final shown = all.where((v) {
            final inCat =
                _category == 'all' ||
                (_category == CategoryInfo.favoritesCategoryId
                    ? v.isFavorite
                    : v.categoryId == _category);
            return inCat && (q.isEmpty || v.title.toLowerCase().contains(q));
          }).toList();
          int countFor(String id) => id == CategoryInfo.favoritesCategoryId
              ? all.where((v) => v.isFavorite).length
              : all.where((v) => v.categoryId == id).length;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    hub.edge,
                    0,
                    hub.edge,
                    HubSpace.sm,
                  ),
                  child: HubTextField(
                    controller: _search,
                    hint: 'Search titles',
                    leadingIcon: Icons.search_rounded,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: FilterPills<String>(
                  options: [
                    PillOption('all', 'All', count: all.length),
                    for (final c in cats)
                      PillOption(c.id, c.name, count: countFor(c.id)),
                  ],
                  selected: _category,
                  onSelected: (v) => setState(() => _category = v),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: HubSpace.md)),
              if (shown.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: HubEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Nothing matches',
                    message: 'Try another word or category.',
                    compact: true,
                  ),
                )
              else if (_grid)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    hub.edge,
                    0,
                    hub.edge,
                    kParentBarClearance,
                  ),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisSpacing: hub.gap,
                      crossAxisSpacing: hub.gap,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: shown.length,
                    itemBuilder: (context, i) => _VideoTile(
                      video: shown[i],
                      category: byId[shown[i].categoryId],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    hub.edge,
                    0,
                    hub.edge,
                    kParentBarClearance,
                  ),
                  sliver: SliverList.separated(
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => SizedBox(height: hub.gap),
                    itemBuilder: (context, i) => _VideoRow(
                      video: shown[i],
                      category: byId[shown[i].categoryId],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _VideoRow extends StatelessWidget {
  const _VideoRow({required this.video, this.category});
  final VideoItem video;
  final CategoryInfo? category;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final facts = [
      category?.name ?? 'Uncategorised',
      if (video.durationMs > 0) formatClock(video.durationMs),
      if (video.sizeBytes > 0) formatBytes(video.sizeBytes),
    ].join(' · ');
    return BentoCard(
      padding: const EdgeInsets.all(HubSpace.sm),
      onTap: () => context.push(Routes.video(video.id)),
      semanticLabel: video.title,
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 68,
            child: VideoThumbnail(
              seed: video.id,
              path: video.thumbnailPath,
              icon: categoryIconFor(category, video.categoryId),
              radius: hub.innerRadius,
            ),
          ),
          const SizedBox(width: HubSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        video.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: hub.text.cardTitle,
                      ),
                    ),
                    if (video.isFavorite)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.favorite_rounded,
                          size: 16,
                          color: hub.accent,
                          semanticLabel: 'Favourite',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(facts, style: hub.text.micro),
                const SizedBox(height: 6),
                videoStatusChip(video),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: hub.inkMuted),
        ],
      ),
    );
  }
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.video, this.category});
  final VideoItem video;
  final CategoryInfo? category;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return BentoCard(
      padding: const EdgeInsets.all(HubSpace.sm),
      onTap: () => context.push(Routes.video(video.id)),
      semanticLabel: video.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 11,
            child: VideoThumbnail(
              seed: video.id,
              path: video.thumbnailPath,
              icon: categoryIconFor(category, video.categoryId),
              radius: hub.innerRadius,
            ),
          ),
          const SizedBox(height: HubSpace.xs),
          Text(
            video.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: hub.text.cardTitle,
          ),
          const SizedBox(height: 6),
          videoStatusChip(video),
        ],
      ),
    );
  }
}
