import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../auth/presentation/widgets/glow_frame.dart';

/// Neutral start screen on later launches (Theme B). Kids Mode only exists
/// while a parent-started session runs, so the only door here is the parent
/// area, which asks for the PIN.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPage(
      crossAxisAlignment: CrossAxisAlignment.start,
      bottom: PillButton(
        key: const Key('welcome-parent'),
        label: 'Open parent area',
        icon: Icons.lock_outline_rounded,
        large: true,
        expand: true,
        onPressed: () => context.go(Routes.parent),
      ),
      children: [
        const AppMark(size: 56),
        const SizedBox(height: HubSpace.xl),
        const AccentHeadline(lead: 'Cartoons, ready ', accent: 'when you are.'),
        const SizedBox(height: HubSpace.md),
        Builder(
          builder: (context) {
            final hub = HubTheme.of(context);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hand the phone over once you have started Kids Mode from the parent area.',
                  style: hub.text.bodyMuted,
                ),
                const SizedBox(height: HubSpace.xl),
                Container(
                  padding: const EdgeInsets.all(HubSpace.md),
                  decoration: BoxDecoration(
                    color: hub.surface,
                    borderRadius: hub.cardBorderRadius,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: hub.surfaceAlt,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.child_care_rounded,
                          color: hub.inkMuted,
                        ),
                      ),
                      const SizedBox(width: HubSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Kids Mode is off', style: hub.text.cardTitle),
                            Text(
                              'Start a session with a timer and volume limit.',
                              style: hub.text.label,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
