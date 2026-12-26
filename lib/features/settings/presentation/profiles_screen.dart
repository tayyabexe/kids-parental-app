import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// Avatar keys (shared with Core) and the picture each one shows.
const avatarIcons = <String, IconData>{
  'fox': Icons.pets_rounded,
  'bear': Icons.cruelty_free_rounded,
  'owl': Icons.flutter_dash_rounded,
  'cat': Icons.emoji_nature_rounded,
  'bunny': Icons.eco_rounded,
  'panda': Icons.face_rounded,
};

IconData avatarIcon(String key) => avatarIcons[key] ?? Icons.face_rounded;

/// Child profiles (Premium for more than one), Theme A.
class ProfilesScreen extends ConsumerWidget {
  const ProfilesScreen({super.key});

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, {
    ChildProfile? existing,
  }) async {
    final name = TextEditingController(text: existing?.name ?? '');
    var avatar = existing?.avatarKey ?? avatarIcons.keys.first;
    final ok = await showHubSheet<bool>(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final hub = HubTheme.of(ctx);
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    existing == null ? 'New profile' : 'Edit profile',
                    style: hub.text.heading,
                  ),
                  const SizedBox(height: HubSpace.md),
                  HubTextField(
                    controller: name,
                    label: 'First name or nickname',
                    maxLength: 20,
                    autofocus: true,
                  ),
                  const SizedBox(height: HubSpace.md),
                  Text('Picture', style: hub.text.label),
                  const SizedBox(height: HubSpace.xs),
                  Wrap(
                    spacing: HubSpace.xs,
                    runSpacing: HubSpace.xs,
                    children: [
                      for (final e in avatarIcons.entries)
                        IconCircleButton(
                          icon: e.value,
                          semanticLabel: e.key,
                          size: 56,
                          variant: e.key == avatar
                              ? CircleVariant.accent
                              : CircleVariant.control,
                          onPressed: () => setSheet(() => avatar = e.key),
                        ),
                    ],
                  ),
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
    if (ok != true || !context.mounted) return;
    try {
      final svc = ref.read(profilesServiceProvider);
      if (existing == null) {
        await svc.create(name: name.text.trim(), avatarKey: avatar);
      } else {
        await svc.update(
          existing.id,
          name: name.text.trim(),
          avatarKey: avatar,
        );
      }
    } on PremiumRequiredException {
      if (context.mounted) context.push(Routes.paywall);
    } catch (e) {
      if (context.mounted) showHubToast(context, friendlyError(e), alert: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);
    final active = ref.watch(activeProfileProvider).valueOrNull;
    final canAdd = ref
        .watch(featureGateProvider)
        .allows(PremiumFeature.childProfiles);
    return HubThemeScope(
      variant: HubVariant.parent,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          return HubScaffold(
            header: HubHeader(
              title: 'Child profiles',
              subtitle: 'Separate favourites and history',
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(Routes.settings),
            ),
            body: AsyncView<List<ChildProfile>>(
              value: profiles,
              onRetry: () => ref.invalidate(profilesProvider),
              data: (list) => ListView(
                padding: EdgeInsets.fromLTRB(
                  hub.edge,
                  0,
                  hub.edge,
                  HubSpace.xl,
                ),
                children: [
                  for (final p in list) ...[
                    BentoCard(
                      child: HubListRow(
                        icon: avatarIcon(p.avatarKey),
                        title: p.name,
                        subtitle: p.id == active?.id
                            ? 'Watching now'
                            : (p.isDefault ? 'Main profile' : null),
                        onTap: () =>
                            ref.read(profilesServiceProvider).setActive(p.id),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (p.id == active?.id)
                              const StatusChip(
                                label: 'Active',
                                tone: ChipTone.ok,
                              ),
                            IconButton(
                              tooltip: 'Edit ${p.name}',
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => _edit(context, ref, existing: p),
                            ),
                            if (!p.isDefault)
                              IconButton(
                                tooltip: 'Delete ${p.name}',
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: hub.alertInk,
                                ),
                                onPressed: () async {
                                  final ok = await showHubConfirm(
                                    context,
                                    title: 'Delete ${p.name}?',
                                    message:
                                        'Their favourites and watch history on this phone are removed.',
                                    confirmLabel: 'Delete',
                                    destructive: true,
                                  );
                                  if (ok) {
                                    await ref
                                        .read(profilesServiceProvider)
                                        .delete(p.id);
                                  }
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: hub.gap),
                  ],
                  BentoCard(
                    icon: Icons.person_add_alt_outlined,
                    title: 'Add a child',
                    chip: canAdd
                        ? null
                        : const StatusChip(
                            label: 'Premium',
                            tone: ChipTone.data,
                          ),
                    child: PillButton(
                      key: const Key('profiles-add'),
                      label: canAdd ? 'New profile' : 'See Premium',
                      variant: canAdd
                          ? PillVariant.primary
                          : PillVariant.secondary,
                      onPressed: canAdd
                          ? () => _edit(context, ref)
                          : () => context.push(Routes.paywall),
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
