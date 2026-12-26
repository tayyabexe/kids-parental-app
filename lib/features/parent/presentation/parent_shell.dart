import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

class _Tab {
  const _Tab(this.path, this.icon, this.activeIcon, this.label);
  final String path;
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

const _tabs = [
  _Tab(
    Routes.parent,
    Icons.space_dashboard_outlined,
    Icons.space_dashboard_rounded,
    'Dashboard',
  ),
  _Tab(
    Routes.library,
    Icons.video_library_outlined,
    Icons.video_library_rounded,
    'Library',
  ),
  _Tab(
    Routes.downloads,
    Icons.download_outlined,
    Icons.download_rounded,
    'Downloads',
  ),
  _Tab(
    Routes.settings,
    Icons.settings_outlined,
    Icons.settings_rounded,
    'Settings',
  ),
];

/// Theme A frame for the four main parent tabs, with a floating bar of
/// separate round buttons (active one black, like the reference rail).
class ParentShell extends ConsumerWidget {
  const ParentShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeDownloadsProvider).valueOrNull?.length ?? 0;
    return HubThemeScope(
      variant: HubVariant.parent,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          return Scaffold(
            backgroundColor: hub.canvas,
            body: child,
            extendBody: true,
            bottomNavigationBar: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  hub.edge,
                  0,
                  hub.edge,
                  HubSpace.sm,
                ),
                child: Center(
                  heightFactor: 1,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: hub.surface,
                      borderRadius: BorderRadius.circular(HubRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final t in _tabs)
                          _TabButton(
                            tab: t,
                            selected: location == t.path,
                            badge: t.path == Routes.downloads && active > 0
                                ? '$active'
                                : null,
                            onTap: () => context.go(t.path),
                          ),
                        const SizedBox(width: 6),
                        _AddButton(onTap: () => context.push(Routes.addVideo)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final _Tab tab;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: badge == null ? tab.label : '${tab.label}, $badge active',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: selected ? hub.surfaceDark : Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 52,
              height: 52,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    selected ? tab.activeIcon : tab.icon,
                    size: 22,
                    color: selected ? hub.onSurfaceDark : hub.ink,
                  ),
                  if (badge != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: hub.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Semantics(
      button: true,
      label: 'Add video',
      excludeSemantics: true,
      child: Material(
        color: hub.accent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('shell-add-video'),
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(Icons.add_rounded, color: hub.onAccent, size: 26),
          ),
        ),
      ),
    );
  }
}

/// Bottom padding so scrolling content clears the floating bar.
const double kParentBarClearance = 96;
