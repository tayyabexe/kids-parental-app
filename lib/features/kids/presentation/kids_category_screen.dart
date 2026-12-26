import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../library/presentation/video_status.dart';
import 'kids_frame.dart';

/// One category for kids (KIDS-03): big picture header and a grid.
class KidsCategoryScreen extends ConsumerWidget {
  const KidsCategoryScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videos = ref.watch(categoryVideosProvider(categoryId));
    final cats =
        ref.watch(categoriesProvider).valueOrNull ?? const <CategoryInfo>[];
    final cat = cats.where((c) => c.id == categoryId).firstOrNull;
    void home() => context.canPop() ? context.pop() : context.go(Routes.kids);
    return KidsFrame(
      leading: KidsRoundButton(
        icon: Icons.home_rounded,
        semanticLabel: 'Home',
        onPressed: home,
      ),
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  hub.edge,
                  HubSpace.sm,
                  hub.edge,
                  HubSpace.md,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: hub.accent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        categoryIconFor(cat, categoryId),
                        size: 40,
                        color: hub.onAccent,
                      ),
                    ),
                    const SizedBox(width: HubSpace.md),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(cat?.name ?? '', style: hub.text.display),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AsyncView<List<VideoItem>>(
                  value: videos,
                  onRetry: () =>
                      ref.invalidate(categoryVideosProvider(categoryId)),
                  data: (list) => list.isEmpty
                      ? Center(
                          child: HubEmptyState(
                            icon: categoryIconFor(cat, categoryId),
                            title: 'Nothing here yet',
                            actionLabel: 'Home',
                            actionIcon: Icons.home_rounded,
                            onAction: home,
                          ),
                        )
                      : GridView.builder(
                          padding: EdgeInsets.fromLTRB(
                            hub.edge,
                            0,
                            hub.edge,
                            HubSpace.xl,
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 240,
                                mainAxisSpacing: HubSpace.md,
                                crossAxisSpacing: HubSpace.md,
                                childAspectRatio: 0.92,
                              ),
                          itemCount: list.length,
                          itemBuilder: (context, i) {
                            final v = list[i];
                            return KidsVideoCard(
                              id: v.id,
                              title: v.title,
                              thumbnailPath: v.thumbnailPath,
                              categoryKey: v.categoryId,
                              favourite: v.isFavorite,
                              progress: v.progressFraction > 0.05
                                  ? v.progressFraction
                                  : null,
                              width: double.infinity,
                              onTap: () => context.push(Routes.play(v.id)),
                            );
                          },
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
