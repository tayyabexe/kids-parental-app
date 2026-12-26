import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../library/presentation/video_status.dart';

/// Categories (Theme A). Default ones are fixed; custom ones are Premium.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, {
    CategoryInfo? existing,
  }) async {
    final name = TextEditingController(text: existing?.name ?? '');
    var icon = existing?.iconName ?? categoryIconChoices.first;
    final saved = await showHubSheet<bool>(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final hub = HubTheme.of(ctx);
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    existing == null ? 'New category' : 'Rename category',
                    style: hub.text.heading,
                  ),
                  const SizedBox(height: HubSpace.md),
                  HubTextField(
                    controller: name,
                    label: 'Name',
                    maxLength: 24,
                    autofocus: true,
                  ),
                  if (existing == null) ...[
                    const SizedBox(height: HubSpace.md),
                    Text('Picture kids will see', style: hub.text.label),
                    const SizedBox(height: HubSpace.xs),
                    Wrap(
                      spacing: HubSpace.xs,
                      runSpacing: HubSpace.xs,
                      children: [
                        for (final n in categoryIconChoices)
                          IconCircleButton(
                            icon: iconFromName(n)!,
                            semanticLabel: n
                                .replaceAll('_rounded', '')
                                .replaceAll('_', ' '),
                            variant: n == icon
                                ? CircleVariant.accent
                                : CircleVariant.control,
                            onPressed: () => setSheet(() => icon = n),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: HubSpace.lg),
                  PillButton(
                    label: 'Save',
                    expand: true,
                    onPressed: () =>
                        Navigator.of(ctx).pop(name.text.trim().isNotEmpty),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (saved != true || !context.mounted) return;
    try {
      final svc = ref.read(contentServiceProvider);
      if (existing == null) {
        await svc.createCategory(name.text.trim(), iconName: icon);
      } else {
        await svc.renameCategory(existing.id, name.text.trim());
      }
    } on PremiumRequiredException {
      if (context.mounted) context.push(Routes.paywall);
    } catch (e) {
      if (context.mounted) showHubToast(context, friendlyError(e), alert: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriesProvider);
    final library =
        ref.watch(libraryProvider).valueOrNull ?? const <VideoItem>[];
    final canCustom = ref
        .watch(featureGateProvider)
        .allows(PremiumFeature.customCategories);
    return HubThemeScope(
      variant: HubVariant.parent,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          return HubScaffold(
            header: HubHeader(
              title: 'Categories',
              subtitle: 'Kids find videos by these pictures',
              onBack: () =>
                  context.canPop() ? context.pop() : context.go(Routes.parent),
            ),
            body: AsyncView<List<CategoryInfo>>(
              value: cats,
              onRetry: () => ref.invalidate(categoriesProvider),
              data: (list) => ListView(
                padding: EdgeInsets.fromLTRB(
                  hub.edge,
                  0,
                  hub.edge,
                  HubSpace.xl,
                ),
                children: [
                  BentoCard(
                    child: Column(
                      children: [
                        for (final c in list)
                          HubListRow(
                            icon: categoryIconFor(c),
                            title: c.name,
                            subtitle: c.isFavorites
                                ? '${library.where((v) => v.isFavorite).length} favourites'
                                : '${library.where((v) => v.categoryId == c.id).length} videos${c.isDefault ? ' · built in' : ''}',
                            trailing: c.isDefault
                                ? null
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Rename ${c.name}',
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 20,
                                        ),
                                        onPressed: () =>
                                            _edit(context, ref, existing: c),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete ${c.name}',
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 20,
                                          color: hub.alertInk,
                                        ),
                                        onPressed: () async {
                                          final ok = await showHubConfirm(
                                            context,
                                            title: 'Delete "${c.name}"?',
                                            message:
                                                'Its videos stay in the library and move to Educational.',
                                            confirmLabel: 'Delete',
                                            destructive: true,
                                          );
                                          if (ok) {
                                            await ref
                                                .read(contentServiceProvider)
                                                .deleteCategory(c.id);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: hub.gap),
                  BentoCard(
                    icon: Icons.add_rounded,
                    title: 'Your own categories',
                    chip: canCustom
                        ? null
                        : const StatusChip(
                            label: 'Premium',
                            tone: ChipTone.data,
                          ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Make groups like "Bedtime" or "Songs" with their own picture.',
                          style: hub.text.label,
                        ),
                        const SizedBox(height: HubSpace.md),
                        PillButton(
                          key: const Key('categories-add'),
                          label: canCustom ? 'New category' : 'See Premium',
                          icon: canCustom
                              ? Icons.add_rounded
                              : Icons.workspace_premium_outlined,
                          variant: canCustom
                              ? PillVariant.primary
                              : PillVariant.secondary,
                          onPressed: canCustom
                              ? () => _edit(context, ref)
                              : () => context.push(Routes.paywall),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
