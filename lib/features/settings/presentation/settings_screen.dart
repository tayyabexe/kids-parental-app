import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../parent/presentation/parent_shell.dart';

const appVersionLabel = 'Version 1.0.0';

/// Parent settings (Theme A). Long-press the version text to open the
/// hidden component gallery.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = HubTheme.of(context);
    final settings = ref.watch(parentSettingsProvider);
    final premium = ref.watch(isPremiumProvider);
    final billing = ref.watch(billingStateProvider).valueOrNull;
    StatusChip? premiumChip() => premium
        ? null
        : const StatusChip(label: 'Premium', tone: ChipTone.data);

    return HubScaffold(
      header: const HubHeader(
        title: 'Settings',
        subtitle: 'Everything here stays on this phone',
      ),
      body: AsyncView<ParentSettings>(
        value: settings,
        onRetry: () => ref.invalidate(parentSettingsProvider),
        data: (s) => ListView(
          padding: EdgeInsets.fromLTRB(
            hub.edge,
            0,
            hub.edge,
            kParentBarClearance,
          ),
          children: [
            BentoCard(
              icon: Icons.lock_outline_rounded,
              title: 'Parent PIN',
              child: Column(
                children: [
                  HubListRow(
                    icon: Icons.password_rounded,
                    title: 'Change PIN',
                    chevron: true,
                    onTap: () => context.push(Routes.changePin),
                  ),
                  HubListRow(
                    icon: Icons.logout_rounded,
                    title: 'Lock parent area now',
                    subtitle: 'It also locks after 5 minutes away',
                    onTap: () {
                      ref.read(parentSessionProvider.notifier).lock();
                      context.go(Routes.home);
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: hub.gap),
            BentoCard(
              icon: Icons.child_care_rounded,
              title: 'Kids Mode',
              child: Column(
                children: [
                  HubToggleRow(
                    icon: Icons.playlist_play_rounded,
                    title: 'Play the next video',
                    subtitle: 'Default for new sessions',
                    value: s.autoplayNext,
                    onChanged: (v) => ref
                        .read(settingsServiceProvider)
                        .update((x) => x.copyWith(autoplayNext: v)),
                  ),
                  HubToggleRow(
                    icon: Icons.light_mode_outlined,
                    title: 'Keep the screen on',
                    subtitle: 'While a video plays',
                    value: s.keepScreenOn,
                    onChanged: (v) => ref
                        .read(settingsServiceProvider)
                        .update((x) => x.copyWith(keepScreenOn: v)),
                  ),
                  HubListRow(
                    icon: Icons.tune_rounded,
                    title: 'Session and volume',
                    chevron: true,
                    onTap: () => context.push(Routes.session),
                  ),
                  HubListRow(
                    icon: Icons.bedtime_outlined,
                    title: 'Schedule and bedtime',
                    subtitle: s.schedule.enabled ? 'On' : 'Off',
                    trailing: premiumChip(),
                    chevron: true,
                    onTap: () => context.push(Routes.schedule),
                  ),
                  HubListRow(
                    icon: Icons.face_outlined,
                    title: 'Child profiles',
                    trailing: premiumChip(),
                    chevron: true,
                    onTap: () => context.push(Routes.profiles),
                  ),
                ],
              ),
            ),
            SizedBox(height: hub.gap),
            BentoCard(
              icon: Icons.video_library_outlined,
              title: 'Library',
              child: Column(
                children: [
                  HubListRow(
                    icon: Icons.category_outlined,
                    title: 'Categories',
                    chevron: true,
                    onTap: () => context.push(Routes.categories),
                  ),
                  HubListRow(
                    icon: Icons.insights_outlined,
                    title: 'Watch reports',
                    trailing: premiumChip(),
                    chevron: true,
                    onTap: () => context.push(Routes.reports),
                  ),
                ],
              ),
            ),
            SizedBox(height: hub.gap),
            BentoCard(
              icon: Icons.workspace_premium_outlined,
              title: 'Premium',
              chip: StatusChip(
                label: premium ? 'Active' : 'Free plan',
                tone: premium ? ChipTone.ok : ChipTone.neutral,
              ),
              child: Column(
                children: [
                  HubListRow(
                    icon: Icons.star_outline_rounded,
                    title: premium ? 'Your plan' : 'See Premium',
                    chevron: true,
                    onTap: () => context.push(Routes.paywall),
                  ),
                  HubListRow(
                    icon: Icons.restore_rounded,
                    title: 'Restore purchases',
                    subtitle: billing != null && !billing.storeAvailable
                        ? 'Google Play is not available right now'
                        : 'Bought Premium before? Get it back here',
                    onTap: billing != null && !billing.storeAvailable
                        ? null
                        : () async {
                            await ref.read(billingServiceProvider).restore();
                            if (context.mounted) {
                              showHubToast(
                                context,
                                'Checking Google Play for your purchases',
                              );
                            }
                          },
                  ),
                ],
              ),
            ),
            SizedBox(height: hub.gap),
            BentoCard(
              icon: Icons.info_outline_rounded,
              title: 'About',
              child: Column(
                children: [
                  HubListRow(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy',
                    subtitle: 'No ads, no tracking, offline',
                    chevron: true,
                    onTap: () => context.push(Routes.privacy),
                  ),
                  HubListRow(
                    key: const Key('settings-version'),
                    icon: Icons.smart_display_outlined,
                    title: 'Kids Cartoon Hub',
                    subtitle: appVersionLabel,
                    onLongPress: () => context.push(Routes.gallery),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
