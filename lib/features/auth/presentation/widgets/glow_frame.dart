import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// Shared Theme B page: night background with one glow, optional back
/// button, scrollable centred column so it works at 200% text size.
class GlowPage extends StatelessWidget {
  const GlowPage({
    super.key,
    required this.children,
    this.onBack,
    this.backLabel = 'Back',
    this.glowAlignment,
    this.bottom,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.centerVertically = true,
  });

  /// Long pages (paywall) start at the top instead of being centred.
  final bool centerVertically;

  final List<Widget> children;
  final VoidCallback? onBack;
  final String backLabel;
  final Alignment? glowAlignment;
  final Widget? bottom;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return HubThemeScope(
      variant: HubVariant.glow,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          return HubScaffold(
            glowAlignment: glowAlignment,
            header: onBack == null
                ? null
                : Padding(
                    padding: EdgeInsets.fromLTRB(
                      hub.edge,
                      HubSpace.sm,
                      hub.edge,
                      0,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: IconCircleButton(
                        icon: Icons.arrow_back_rounded,
                        semanticLabel: backLabel,
                        variant: CircleVariant.glass,
                        onPressed: onBack,
                      ),
                    ),
                  ),
            bottom: bottom == null
                ? null
                : Padding(
                    padding: EdgeInsets.fromLTRB(
                      hub.edge,
                      HubSpace.xs,
                      hub.edge,
                      HubSpace.md,
                    ),
                    child: bottom,
                  ),
            body: LayoutBuilder(
              builder: (context, box) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: hub.edge,
                    vertical: HubSpace.lg,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (box.maxHeight - HubSpace.lg * 2).clamp(0, double.infinity),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: crossAxisAlignment,
                          children: children,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Small step indicator (pills) for multi-step Theme B flows.
class StepDots extends StatelessWidget {
  const StepDots({super.key, required this.step, required this.count});
  final int step;
  final int count;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Semantics(
      label: 'Step ${step + 1} of $count',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(count, (i) {
          final active = i == step;
          return AnimatedContainer(
            duration: HubMotion.of(context, HubMotion.fast),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: active ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i <= step ? hub.ink : hub.track,
              borderRadius: BorderRadius.circular(HubRadius.pill),
            ),
          );
        }),
      ),
    );
  }
}
