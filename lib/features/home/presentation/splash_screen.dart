import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../auth/presentation/widgets/glow_frame.dart';

/// Shown while the app restores its state (Theme B, calm, no animation).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPage(
      glowAlignment: const Alignment(0, 1.3),
      children: [
        const AppMark(size: 88),
        const SizedBox(height: HubSpace.lg),
        Builder(
          builder: (context) {
            final hub = HubTheme.of(context);
            return Text('Kids Cartoon Hub', style: hub.text.heading);
          },
        ),
        const SizedBox(height: HubSpace.xl),
        const SizedBox(height: 32, child: HubLoadingState(label: 'Starting')),
      ],
    );
  }
}
