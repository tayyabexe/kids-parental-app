import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../library/presentation/video_status.dart';
import '../../settings/presentation/profiles_screen.dart' show avatarIcon;
import 'kids_frame.dart';

/// Kids Dashboard (Theme C, KIDS-01..05, RECO-02). One focal poster, then
/// Continue Watching, category bubbles and favourites, ordered by Core's
/// recommendation engine. No settings, links, downloads or prices.
class KidsHomeScreen extends ConsumerWidget {
  const KidsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(kidsCatalogProvider);
    return KidsFrame(
      isRoot: true,
      child: AsyncView<KidsCatalog>(
        value: catalog,
        onRetry: () => ref.invalidate(kidsCatalogProvider),
        loadingLabel: 'Getting cartoons',
        loadingBlocks: 3,
        data: (c) => c.isEmpty ? const _Empty() : _Catalog(catalog: c),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: HubEmptyState(
        icon: Icons.tv_rounded,
        title: 'No cartoons yet',
        message: 'Ask a grown-up to add some.',
      ),
    );
  }
}

class _Catalog extends ConsumerWidget {
  const _Catalog({required this.catalog});
  final KidsCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = HubTheme.of(context);
    final profile = ref.watch(activeProfileProvider).valueOrNull;
    final hero = catalog.featured.isNotEmpty
        ? catalog.featured.first
        : catalog.all.first;
    final cats =
        ref.watch(categoriesProvider).valueOrNull ?? const <CategoryInfo>[];
    final byId = {for (final x in cats) x.id: x};
    final bubbles = [
      for (final s in catalog.shelves)
        if (s.videos.isNotEmpty) s.category,
      if (catalog.favorites.isNotEmpty &&
          !catalog.shelves.any((s) => s.category.isFavorites))
        byId[CategoryInfo.favoritesCategoryId] ??
            const CategoryInfo(
              id: CategoryInfo.favoritesCategoryId,
              name: 'Favorites',
              iconName: 'favorite_rounded',
              sortOrder: 99,
              isDefault: true,
            ),
    ];
    final more = catalog.all.where((v) => v.id != hero.id).toList();
    void play(VideoItem v) => context.push(Routes.play(v.id));

    return ListView(
      padding: const EdgeInsets.only(bottom: HubSpace.xl),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            hub.edge,
            HubSpace.xs,
            hub.edge,
            HubSpace.md,
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: hub.accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  avatarIcon(profile?.avatarKey ?? 'fox'),
                  color: hub.onAccent,
                  size: 32,
                ),
              ),
              const SizedBox(width: HubSpace.sm),
              Expanded(
                child: AccentHeadline(
                  lead: 'Hi, ',
                  accent:
                      profile == null ||
                          profile.isDefault && profile.name == 'My child'
                      ? 'friend!'
                      : '${profile.name}!',
                  style: hub.text.display,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: hub.edge),
          child: KidsHeroPoster(
            key: const Key('kids-hero'),
            id: hero.id,
            title: hero.title,
            thumbnailPath: hero.thumbnailPath,
            categoryKey: hero.categoryId,
            progress: hero.progressFraction > 0.05
                ? hero.progressFraction
                : null,
            onPlay: () => play(hero),
          ),
        ),
        if (bubbles.isNotEmpty) ...[
          const SizedBox(height: HubSpace.lg),
          SizedBox(
            height: kidsBubbleRowHeight(context),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: hub.edge),
              itemCount: bubbles.length,
              separatorBuilder: (_, _) => const SizedBox(width: HubSpace.xs),
              itemBuilder: (context, i) => KidsCategoryBubble(
                label: bubbles[i].name,
                icon: categoryIconFor(bubbles[i]),
                onTap: () => context.push(Routes.kidsCategory(bubbles[i].id)),
              ),
            ),
          ),
        ],
        if (catalog.continueWatching.isNotEmpty)
          _Row(
            icon: Icons.replay_rounded,
            title: 'Keep watching',
            videos: catalog.continueWatching,
            showProgress: true,
            onPlay: play,
          ),
        if (catalog.favorites.isNotEmpty)
          _Row(
            icon: Icons.favorite_rounded,
            title: 'Favourites',
            videos: catalog.favorites,
            onPlay: play,
          ),
        if (more.isNotEmpty)
          _Row(
            icon: Icons.auto_awesome_rounded,
            title: 'More cartoons',
            videos: more,
            onPlay: play,
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.videos,
    required this.onPlay,
    this.showProgress = false,
  });

  final IconData icon;
  final String title;
  final List<VideoItem> videos;
  final ValueChanged<VideoItem> onPlay;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            hub.edge,
            HubSpace.lg,
            hub.edge,
            HubSpace.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: hub.surfaceAlt,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 22, color: hub.accent),
              ),
              const SizedBox(width: HubSpace.sm),
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: hub.text.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: kidsCardRowHeight(context),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: hub.edge),
            itemCount: videos.length,
            separatorBuilder: (_, _) => const SizedBox(width: HubSpace.md),
            itemBuilder: (context, i) {
              final v = videos[i];
              return KidsVideoCard(
                id: v.id,
                title: v.title,
                thumbnailPath: v.thumbnailPath,
                categoryKey: v.categoryId,
                favourite: v.isFavorite,
                progress: showProgress ? v.progressFraction : null,
                onTap: () => onPlay(v),
              );
            },
          ),
        ),
      ],
    );
  }
}
