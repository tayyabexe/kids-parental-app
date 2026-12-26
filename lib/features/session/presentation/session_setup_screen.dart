import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/format.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

const sessionDurationChoices = [15, 30, 45, 60, 90, 120];

/// Session setup before Kids Mode (SESS-01, VOLM-01, REST-01/02), Theme A.
class SessionSetupScreen extends ConsumerStatefulWidget {
  const SessionSetupScreen({super.key});

  @override
  ConsumerState<SessionSetupScreen> createState() => _SessionSetupScreenState();
}

class _SessionSetupScreenState extends ConsumerState<SessionSetupScreen> {
  int? _minutes;
  double? _volume;
  bool? _autoplay;
  String? _profileId;
  bool _starting = false;

  Future<void> _custom(int current) async {
    var value = current.toDouble().clamp(5, 240);
    final picked = await showHubSheet<int>(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final hub = HubTheme.of(ctx);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Custom length', style: hub.text.heading),
                const SizedBox(height: HubSpace.md),
                Center(
                  child: Text(
                    formatDuration(Duration(minutes: value.round())),
                    style: hub.text.metric,
                  ),
                ),
                Slider(
                  value: value.toDouble(),
                  min: 5,
                  max: 240,
                  divisions: 47,
                  label: formatDuration(Duration(minutes: value.round())),
                  onChanged: (v) => setSheet(() => value = v),
                ),
                const SizedBox(height: HubSpace.md),
                PillButton(
                  label: 'Use this length',
                  expand: true,
                  onPressed: () => Navigator.of(ctx).pop(value.round()),
                ),
              ],
            );
          },
        );
      },
    );
    if (picked != null) setState(() => _minutes = picked);
  }

  Future<void> _start(ParentSettings s) async {
    final minutes = _minutes ?? s.defaultSessionMinutes;
    final volume = (_volume ?? s.maxVolumePercent.toDouble()).round();
    final autoplay = _autoplay ?? s.autoplayNext;
    setState(() => _starting = true);
    try {
      await ref
          .read(settingsServiceProvider)
          .update(
            (x) => x.copyWith(
              defaultSessionMinutes: minutes,
              maxVolumePercent: volume,
              autoplayNext: autoplay,
            ),
          );
      if (_profileId != null) {
        await ref.read(profilesServiceProvider).setActive(_profileId!);
      }
      final result = await ref
          .read(sessionServiceProvider)
          .start(
            SessionConfig(
              duration: Duration(minutes: minutes),
              maxVolumePercent: volume,
              profileId: _profileId,
            ),
          );
      if (!mounted) return;
      if (result is SessionActive) context.go(Routes.kids);
    } catch (e) {
      if (mounted) showHubToast(context, friendlyError(e), alert: true);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(parentSettingsProvider);
    final catalog = ref.watch(kidsCatalogProvider).valueOrNull;
    return HubThemeScope(
      variant: HubVariant.parent,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          return HubScaffold(
            header: HubHeader(
              title: 'Kids Mode',
              subtitle: 'Set the rules, then hand over the phone',
              onBack: () =>
                  context.canPop() ? context.pop() : context.go(Routes.parent),
            ),
            bottom: settings.valueOrNull == null
                ? null
                : Padding(
                    padding: EdgeInsets.fromLTRB(
                      hub.edge,
                      HubSpace.xs,
                      hub.edge,
                      HubSpace.md,
                    ),
                    child: PillButton(
                      key: const Key('session-start'),
                      label: catalog != null && catalog.isEmpty
                          ? 'Add videos first'
                          : 'Start Kids Mode',
                      icon: Icons.play_arrow_rounded,
                      large: true,
                      expand: true,
                      loading: _starting,
                      onPressed: _starting
                          ? null
                          : catalog != null && catalog.isEmpty
                          ? () => context.push(Routes.addVideo)
                          : () => _start(settings.requireValue),
                    ),
                  ),
            body: AsyncView<ParentSettings>(
              value: settings,
              onRetry: () => ref.invalidate(parentSettingsProvider),
              data: (s) {
                final minutes = _minutes ?? s.defaultSessionMinutes;
                final volume = _volume ?? s.maxVolumePercent.toDouble();
                final autoplay = _autoplay ?? s.autoplayNext;
                final isCustom = !sessionDurationChoices.contains(minutes);
                final outside =
                    s.schedule.enabled && !s.schedule.allows(DateTime.now());
                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    hub.edge,
                    0,
                    hub.edge,
                    HubSpace.xl,
                  ),
                  children: [
                    if (outside) ...[
                      HubBanner(
                        alert: true,
                        icon: Icons.bedtime_outlined,
                        title: 'Outside watching hours',
                        message:
                            'Your schedule allows Kids Mode ${formatMinuteOfDay(s.schedule.startMinute)} to ${formatMinuteOfDay(s.schedule.endMinute)}. Change it in Settings to start now.',
                      ),
                      SizedBox(height: hub.gap),
                    ],
                    if (catalog != null && catalog.isEmpty) ...[
                      const HubBanner(
                        icon: Icons.video_library_outlined,
                        title: 'No videos ready yet',
                        message:
                            'Kids Mode shows only downloaded, approved videos. Add one first.',
                      ),
                      SizedBox(height: hub.gap),
                    ],
                    BentoCard(
                      icon: Icons.timer_outlined,
                      title: 'Session length',
                      chip: StatusChip(
                        label: formatDuration(Duration(minutes: minutes)),
                        tone: ChipTone.info,
                      ),
                      child: FilterPills<int>(
                        wrap: true,
                        options: [
                          for (final m in sessionDurationChoices)
                            PillOption(m, formatMinutesShort(m)),
                          PillOption(
                            -1,
                            isCustom
                                ? 'Custom ${formatMinutesShort(minutes)}'
                                : 'Custom',
                            icon: Icons.tune_rounded,
                          ),
                        ],
                        selected: isCustom ? -1 : minutes,
                        onSelected: (m) => m == -1
                            ? _custom(minutes)
                            : setState(() => _minutes = m),
                      ),
                    ),
                    SizedBox(height: hub.gap),
                    _VolumeCard(
                      value: volume,
                      onChanged: (v) => setState(() => _volume = v),
                    ),
                    SizedBox(height: hub.gap),
                    BentoCard(
                      child: HubToggleRow(
                        icon: Icons.playlist_play_rounded,
                        title: 'Play the next video',
                        subtitle:
                            'Off means each video ends calmly. Many families find stopping easier this way.',
                        value: autoplay,
                        onChanged: (v) => setState(() => _autoplay = v),
                      ),
                    ),
                    SizedBox(height: hub.gap),
                    const _ProfilePicker(),
                    _KioskCard(settings: s),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _VolumeCard extends StatelessWidget {
  const _VolumeCard({required this.value, required this.onChanged});
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final (word, icon) = value <= 0
        ? ('Muted', Icons.volume_off_rounded)
        : value < 35
        ? ('Quiet', Icons.volume_mute_rounded)
        : value < 70
        ? ('Medium', Icons.volume_down_rounded)
        : ('Loud', Icons.volume_up_rounded);
    return BentoCard(
      icon: Icons.hearing_outlined,
      title: 'Loudest volume',
      chip: StatusChip(
        label: word,
        tone: value >= 70 ? ChipTone.alert : ChipTone.neutral,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 28, color: hub.ink),
              const SizedBox(width: HubSpace.sm),
              Text('${value.round()}', style: hub.text.metric),
              Flexible(
                child: Text(' % of the phone volume', style: hub.text.label),
              ),
            ],
          ),
          const SizedBox(height: HubSpace.sm),
          TickBar(
            value: value / 100,
            alertTicks: value >= 70 ? ((value - 70) / 100 * 28).round() : 0,
            semanticLabel: 'Volume preview',
          ),
          Slider(
            value: value,
            min: 0,
            max: 100,
            divisions: 20,
            label: '${value.round()}%',
            semanticFormatterCallback: (v) => '${v.round()} percent',
            onChanged: onChanged,
          ),
          Text(
            'The phone cannot go louder than this in Kids Mode, even with the volume buttons. Your child can still turn it down.',
            style: hub.text.micro,
          ),
        ],
      ),
    );
  }
}

class _ProfilePicker extends ConsumerWidget {
  const _ProfilePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles =
        ref.watch(profilesProvider).valueOrNull ?? const <ChildProfile>[];
    if (profiles.length < 2) return const SizedBox.shrink();
    final active = ref.watch(activeProfileProvider).valueOrNull;
    final hub = HubTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: hub.gap),
      child: BentoCard(
        icon: Icons.face_outlined,
        title: 'Who is watching?',
        child: FilterPills<String>(
          wrap: true,
          options: [for (final p in profiles) PillOption(p.id, p.name)],
          selected: active?.id,
          onSelected: (id) => ref.read(profilesServiceProvider).setActive(id),
        ),
      ),
    );
  }
}

class _KioskCard extends ConsumerWidget {
  const _KioskCard({required this.settings});
  final ParentSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = HubTheme.of(context);
    final caps = ref.watch(kioskCapabilitiesProvider);
    return BentoCard(
      icon: Icons.shield_outlined,
      title: 'Lock level',
      chip: StatusChip(
        label: settings.kioskLevel == KioskLevel.lockTask
            ? 'Level 2'
            : 'Level 1',
        tone: ChipTone.info,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Level 1 works on every phone', style: hub.text.cardTitle),
          const SizedBox(height: 4),
          for (final line in const [
            'Full screen, with the status and navigation bars hidden',
            'The back button stays inside Kids Mode',
            'Leaving needs your PIN; calls still come through and pause the video',
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_rounded, size: 16, color: hub.okInk),
                  const SizedBox(width: 6),
                  Expanded(child: Text(line, style: hub.text.label)),
                ],
              ),
            ),
          Text(
            'On a shared phone the Home and Recents buttons can still leave the app. Level 2 blocks them.',
            style: hub.text.micro,
          ),
          const SizedBox(height: HubSpace.md),
          caps.when(
            loading: () =>
                const SizedBox(height: 24, child: LinearProgressIndicator()),
            error: (_, _) => Text(
              'Could not check this phone for Level 2.',
              style: hub.text.label,
            ),
            data: (c) {
              if (!c.canLockTask) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HubListRow(
                      icon: Icons.lock_person_outlined,
                      title: 'Level 2 (pinned app)',
                      subtitle:
                          'Not set up on this phone. It needs a dedicated device set up as Device Owner, so Level 1 is used.',
                    ),
                    if (c.isAggressiveBatteryVendor)
                      HubBanner(
                        icon: Icons.battery_alert_outlined,
                        title: 'Tip for this phone',
                        message:
                            'Some phones close apps to save battery. Set Kids Cartoon Hub to "No restrictions" in battery settings so the timer and downloads keep running.',
                        action: PillButton(
                          label: 'Open battery settings',
                          variant: PillVariant.secondary,
                          onPressed: () => ref
                              .read(kioskServiceProvider)
                              .openBatterySettings(),
                        ),
                      ),
                  ],
                );
              }
              return HubToggleRow(
                icon: Icons.lock_person_outlined,
                title: 'Level 2 (pinned app)',
                subtitle:
                    'Available on this phone. Blocks Home, Recents and notifications until you enter your PIN.',
                value: settings.kioskLevel == KioskLevel.lockTask,
                onChanged: (v) => ref
                    .read(settingsServiceProvider)
                    .update(
                      (s) => s.copyWith(
                        kioskLevel: v
                            ? KioskLevel.lockTask
                            : KioskLevel.standard,
                      ),
                    ),
              );
            },
          ),
        ],
      ),
    );
  }
}
