import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// Discreet grown-up exit: a small, faint lock that only reacts to a long
/// press, then opens the PIN screen (SESS-04). Children are never taught
/// long-press anywhere else in the app.
class ParentExitCorner extends StatelessWidget {
  const ParentExitCorner({super.key});

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Semantics(
      button: true,
      label: 'Grown-ups: press and hold to leave Kids Mode',
      excludeSemantics: true,
      child: GestureDetector(
        key: const Key('kids-parent-exit'),
        behavior: HitTestBehavior.opaque,
        onLongPress: () {
          HapticFeedback.mediumImpact();
          context.push(Routes.kidsExit);
        },
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: hub.ink.withValues(alpha: 0.35),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ambient remaining-time ring bound to the session (no numbers for kids).
class SessionTimeRing extends ConsumerWidget {
  const SessionTimeRing({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(sessionStateProvider).valueOrNull;
    if (s is! SessionActive) return SizedBox(width: size, height: size);
    return KidsTimeRing(
      fraction: 1 - s.fractionUsed,
      size: size,
      semanticLabel: 'Time left to watch',
    );
  }
}

/// Theme C frame for kids screens: poster background, back interception,
/// discreet parent exit and the time ring.
class KidsFrame extends StatelessWidget {
  const KidsFrame({
    super.key,
    required this.child,
    this.isRoot = false,
    this.leading,
    this.showRing = true,
  });

  final Widget child;

  /// At the kids home, back does nothing (stays in Kids Mode).
  final bool isRoot;
  final Widget? leading;
  final bool showRing;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isRoot,
      child: HubThemeScope(
        variant: HubVariant.kids,
        child: Builder(
          builder: (context) {
            final hub = HubTheme.of(context);
            return HubScaffold(
              header: Padding(
                padding: EdgeInsets.fromLTRB(
                  HubSpace.xs,
                  HubSpace.xs,
                  hub.edge,
                  0,
                ),
                child: Row(
                  children: [
                    const ParentExitCorner(),
                    if (leading != null) ...[
                      const SizedBox(width: HubSpace.xs),
                      leading!,
                    ],
                    const Spacer(),
                    if (showRing) const SessionTimeRing(),
                  ],
                ),
              ),
              body: child,
            );
          },
        ),
      ),
    );
  }
}
