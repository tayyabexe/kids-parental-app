import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'backgrounds.dart';
import 'buttons.dart';

/// Screen frame for every theme: themed background, safe area, optional
/// header and bottom bar. Replaces the stock Scaffold + AppBar look.
class HubScaffold extends StatelessWidget {
  const HubScaffold({
    super.key,
    required this.body,
    this.header,
    this.bottom,
    this.glowAlignment,
    this.safeTop = true,
    this.resizeToAvoidBottomInset = true,
  });

  final Widget body;
  final Widget? header;
  final Widget? bottom;
  final Alignment? glowAlignment;
  final bool safeTop;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: HubBackground(
        glowAlignment: glowAlignment,
        child: SafeArea(
          top: safeTop,
          bottom: bottom == null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?header,
              Expanded(child: body),
            ],
          ),
        ),
      ),
      bottomNavigationBar: bottom == null
          ? null
          : SafeArea(top: false, child: bottom!),
    );
  }
}

/// Large page title with one quiet line of facts under it, round back
/// button and round actions (FleetX / ZTRUCT header).
class HubHeader extends StatelessWidget {
  const HubHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.actions = const [],
    this.titleKey,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final Key? titleKey;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        hub.edge,
        HubSpace.sm,
        hub.edge,
        HubSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBack != null || actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: HubSpace.md),
              child: Row(
                children: [
                  if (onBack != null)
                    IconCircleButton(
                      icon: Icons.arrow_back_rounded,
                      semanticLabel: 'Back',
                      variant: hub.isParent
                          ? CircleVariant.light
                          : CircleVariant.glass,
                      onPressed: onBack,
                    ),
                  const Spacer(),
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: HubSpace.xs),
                    actions[i],
                  ],
                ],
              ),
            ),
          Semantics(
            header: true,
            child: Text(title, key: titleKey, style: hub.text.title),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: HubSpace.xxs),
            Text(subtitle!, style: hub.text.label),
          ],
        ],
      ),
    );
  }
}

/// Section title with an optional trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.padding,
  });

  final String title;
  final Widget? action;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Padding(
      padding:
          padding ??
          EdgeInsets.fromLTRB(hub.edge, HubSpace.lg, hub.edge, HubSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: hub.text.heading),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Two children side by side with the bento gap; stacks vertically when the
/// screen is narrow or the text is scaled up a lot.
class BentoRow extends StatelessWidget {
  const BentoRow({super.key, required this.children, this.flex});

  final List<Widget> children;
  final List<int>? flex;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return LayoutBuilder(
      builder: (context, box) {
        final stack = box.maxWidth < 300 || scale > 1.5;
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: hub.gap),
                children[i],
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(width: hub.gap),
                Expanded(flex: flex?[i] ?? 1, child: children[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}
