import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// Hidden review screen showing every design-system component in one theme
/// at a time (themes are never mixed on one screen). Reached from Settings by
/// long-pressing the version text.
class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({
    super.key,
    this.initial = HubVariant.parent,
    this.onClose,
  });

  final HubVariant initial;
  final VoidCallback? onClose;

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  late HubVariant _variant = widget.initial;

  @override
  Widget build(BuildContext context) {
    return HubThemeScope(
      variant: _variant,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          return HubScaffold(
            header: HubHeader(
              title: 'Components',
              subtitle: switch (_variant) {
                HubVariant.parent => 'Theme A, parent area',
                HubVariant.glow => 'Theme B, onboarding, PIN, paywall',
                HubVariant.kids => 'Theme C, kids area and player',
              },
              onBack: widget.onClose ?? () => Navigator.of(context).maybePop(),
            ),
            body: ListView(
              padding: EdgeInsets.only(bottom: HubSpace.xl),
              children: [
                FilterPills<HubVariant>(
                  options: const [
                    PillOption(HubVariant.parent, 'Parent'),
                    PillOption(HubVariant.glow, 'Glow'),
                    PillOption(HubVariant.kids, 'Kids'),
                  ],
                  selected: _variant,
                  onSelected: (v) => setState(() => _variant = v),
                ),
                Padding(
                  padding: EdgeInsets.all(hub.edge),
                  child: switch (_variant) {
                    HubVariant.parent => const _ParentSamples(),
                    HubVariant.glow => const _GlowSamples(),
                    HubVariant.kids => const _KidsSamples(),
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ParentSamples extends StatelessWidget {
  const _ParentSamples();

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final gap = SizedBox(height: hub.gap);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BentoRow(
          children: [
            StatTile(
              icon: Icons.video_library_outlined,
              label: 'Ready',
              value: '12',
              onTap: () {},
            ),
            StatTile(
              icon: Icons.download_outlined,
              label: 'Downloading',
              value: '2',
              onTap: () {},
            ),
          ],
        ),
        gap,
        BentoCard(
          icon: Icons.sd_storage_outlined,
          title: 'Storage',
          chip: const StatusChip(label: 'Healthy', tone: ChipTone.ok),
          onArrow: () {},
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LabelValue(label: 'Videos use', value: '3.4', unit: 'GB'),
              const SizedBox(height: HubSpace.sm),
              StackedBar(
                total: 32,
                parts: [BarPart(3.4, hub.accent), BarPart(18, hub.data)],
              ),
            ],
          ),
        ),
        gap,
        BentoRow(
          children: [
            const ProgressCard(
              title: 'Library goal',
              value: 0.68,
              label: 'Videos saved',
              done: 8,
              total: 12,
            ),
            BentoCard(
              tone: BentoTone.dark,
              icon: Icons.timer_outlined,
              title: 'Session',
              chip: const StatusChip(label: 'Preset'),
              child: const LabelValue(
                label: 'Length',
                value: '45',
                unit: 'min',
              ),
            ),
          ],
        ),
        gap,
        BentoCard(
          tone: BentoTone.accent,
          icon: Icons.today_outlined,
          title: 'Watched today',
          chip: const StatusChip(label: 'On track', tone: ChipTone.info),
          onArrow: () {},
          child: const Center(
            child: HalfGauge(
              value: 0.62,
              centerValue: '28',
              centerUnit: ' min',
              caption: 'of 45 min',
            ),
          ),
        ),
        gap,
        BentoCard(
          icon: Icons.insights_outlined,
          title: 'Charts',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ThinProgressBar(value: 0.72),
              const SizedBox(height: HubSpace.md),
              const TickBar(value: 0.9, alertTicks: 4),
              const SizedBox(height: HubSpace.md),
              MiniBarChart(
                height: 90,
                bars: const [
                  MiniBar('M', 20),
                  MiniBar('T', 35),
                  MiniBar('W', 15),
                  MiniBar('T', 42),
                  MiniBar('F', 30),
                  MiniBar('S', 55, highlight: true),
                  MiniBar('S', 10),
                ],
              ),
            ],
          ),
        ),
        gap,
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusChip(label: 'Ready', tone: ChipTone.ok),
            StatusChip(label: 'Queued'),
            StatusChip(label: 'Downloading', tone: ChipTone.info),
            StatusChip(label: 'Failed', tone: ChipTone.alert),
            StatusChip(label: 'Premium', tone: ChipTone.data),
          ],
        ),
        gap,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            PillButton(
              label: 'Primary',
              icon: Icons.add_rounded,
              onPressed: () {},
            ),
            PillButton(
              label: 'Secondary',
              variant: PillVariant.secondary,
              onPressed: () {},
            ),
            PillButton(
              label: 'Retry',
              variant: PillVariant.alert,
              icon: Icons.refresh_rounded,
              onPressed: () {},
            ),
            PillButton(
              label: 'Dark',
              variant: PillVariant.dark,
              onPressed: () {},
            ),
            const PillButton(label: 'Disabled', onPressed: null),
          ],
        ),
        gap,
        Row(
          children: [
            IconCircleButton(
              icon: Icons.search_rounded,
              semanticLabel: 'Search',
              variant: CircleVariant.light,
              onPressed: () {},
            ),
            const SizedBox(width: 8),
            IconCircleButton(
              icon: Icons.tune_rounded,
              semanticLabel: 'Filters',
              variant: CircleVariant.light,
              onPressed: () {},
            ),
            const SizedBox(width: 8),
            IconCircleButton(
              icon: Icons.add_rounded,
              semanticLabel: 'Add',
              variant: CircleVariant.accent,
              onPressed: () {},
            ),
          ],
        ),
        gap,
        HubTextField(
          controller: TextEditingController(),
          label: 'Video link',
          hint: 'https://example.com/cartoon.mp4',
          helper: 'Direct links to MP4 or WebM files',
        ),
        gap,
        const HubBanner(
          alert: true,
          title: 'Storage almost full',
          message: 'Free up space to keep downloading.',
          icon: Icons.warning_amber_rounded,
        ),
        gap,
        BentoCard(
          child: HubToggleRow(
            title: 'Autoplay next',
            subtitle: 'Off by default',
            value: false,
            onChanged: (_) {},
          ),
        ),
        gap,
        const BentoCard(
          child: HubEmptyState(
            icon: Icons.video_library_outlined,
            title: 'No videos yet',
            message: 'Add a direct video link to get started.',
            compact: true,
          ),
        ),
        gap,
        BentoCard(
          child: HubErrorState(
            message: 'The server did not answer.',
            onRetry: () {},
            compact: true,
          ),
        ),
        gap,
        const BentoCard(
          child: HubSuccessState(
            title: 'Saved',
            message: 'Ready to watch.',
            compact: true,
          ),
        ),
      ],
    );
  }
}

class _GlowSamples extends StatelessWidget {
  const _GlowSamples();

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            style: hub.text.display,
            children: [
              const TextSpan(text: 'Cartoons, '),
              TextSpan(
                text: 'your way.',
                style: TextStyle(color: hub.data),
              ),
            ],
          ),
        ),
        const SizedBox(height: HubSpace.md),
        Text(
          'Light headline, one accent phrase, lots of space.',
          style: hub.text.bodyMuted,
        ),
        const SizedBox(height: HubSpace.xl),
        const Center(child: PinDots(length: 4, filled: 2)),
        const SizedBox(height: HubSpace.lg),
        PinKeypad(onKeyTap: (_) {}),
        const SizedBox(height: HubSpace.xl),
        PillButton(
          label: 'Continue',
          expand: true,
          large: true,
          onPressed: () {},
        ),
        const SizedBox(height: HubSpace.sm),
        PillButton(
          label: 'Not now',
          variant: PillVariant.ghost,
          expand: true,
          onPressed: () {},
        ),
        const SizedBox(height: HubSpace.lg),
        HubTextField(
          controller: TextEditingController(),
          label: 'Field',
          hint: 'Placeholder',
        ),
        const SizedBox(height: HubSpace.lg),
        const HubErrorState(
          message: 'Store unavailable right now.',
          compact: true,
        ),
      ],
    );
  }
}

class _KidsSamples extends StatelessWidget {
  const _KidsSamples();

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KidsHeroPoster(
          id: 'hero',
          title: 'Ocean Friends',
          categoryKey: 'animals',
          onPlay: () {},
        ),
        const SizedBox(height: HubSpace.lg),
        SizedBox(
          height: 120,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final c in const [
                'animals',
                'educational',
                'adventure',
                'comedy',
                'favorites',
              ])
                KidsCategoryBubble(
                  label: c,
                  icon: categoryIcon(c),
                  selected: c == 'animals',
                  onTap: () {},
                ),
            ],
          ),
        ),
        const SizedBox(height: HubSpace.lg),
        SizedBox(
          height: 200,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              KidsVideoCard(
                id: 'a',
                title: 'Space Trip',
                categoryKey: 'space',
                progress: 0.4,
                onTap: () {},
              ),
              const SizedBox(width: HubSpace.md),
              KidsVideoCard(
                id: 'b',
                title: 'Funny Farm',
                categoryKey: 'comedy',
                favourite: true,
                onTap: () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: HubSpace.lg),
        Row(
          children: [
            KidsRoundButton(
              icon: Icons.replay_10_rounded,
              semanticLabel: 'Back 10 seconds',
              onPressed: () {},
            ),
            const SizedBox(width: HubSpace.md),
            KidsRoundButton(
              icon: Icons.play_arrow_rounded,
              semanticLabel: 'Play',
              accent: true,
              size: HubTouch.kidsHero,
              onPressed: () {},
            ),
            const SizedBox(width: HubSpace.md),
            const KidsTimeRing(fraction: 0.6, size: 64),
          ],
        ),
        const SizedBox(height: HubSpace.lg),
        Text('Big and friendly', style: hub.text.display),
        const HubEmptyState(
          icon: Icons.tv_rounded,
          title: 'No cartoons yet',
          compact: true,
        ),
      ],
    );
  }
}
