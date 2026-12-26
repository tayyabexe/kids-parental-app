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

import 'premium_gate.dart';

const _days = [
  (1, 'Mon'),
  (2, 'Tue'),
  (3, 'Wed'),
  (4, 'Thu'),
  (5, 'Fri'),
  (6, 'Sat'),
  (7, 'Sun'),
];

/// Daily schedule and bedtime lock (Premium), Theme A.
class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    KidsSchedule next,
  ) async {
    try {
      await ref
          .read(settingsServiceProvider)
          .update((s) => s.copyWith(schedule: next));
    } on PremiumRequiredException {
      if (context.mounted) context.push(Routes.paywall);
    } catch (e) {
      if (context.mounted) showHubToast(context, friendlyError(e), alert: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref
        .watch(featureGateProvider)
        .allows(PremiumFeature.schedules);
    final settings = ref.watch(parentSettingsProvider);
    return HubThemeScope(
      variant: HubVariant.parent,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          return HubScaffold(
            header: HubHeader(
              title: 'Schedule',
              subtitle: 'When Kids Mode may open',
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(Routes.settings),
            ),
            body: !allowed
                ? const PremiumUpsell(
                    icon: Icons.bedtime_outlined,
                    title: 'Schedules are part of Premium',
                    message:
                        'Choose the hours and days Kids Mode can open. Outside them, kids see a calm "sleep time" screen.',
                  )
                : AsyncView<ParentSettings>(
                    value: settings,
                    onRetry: () => ref.invalidate(parentSettingsProvider),
                    data: (s) {
                      final sch = s.schedule;
                      KidsSchedule copy({
                        bool? enabled,
                        int? start,
                        int? end,
                        Set<int>? days,
                      }) => KidsSchedule(
                        enabled: enabled ?? sch.enabled,
                        startMinute: start ?? sch.startMinute,
                        endMinute: end ?? sch.endMinute,
                        days: days ?? sch.days,
                      );
                      return ListView(
                        padding: EdgeInsets.fromLTRB(
                          hub.edge,
                          0,
                          hub.edge,
                          HubSpace.xl,
                        ),
                        children: [
                          BentoCard(
                            child: HubToggleRow(
                              icon: Icons.schedule_rounded,
                              title: 'Use a schedule',
                              subtitle:
                                  'Sessions end at bedtime even if time is left',
                              value: sch.enabled,
                              onChanged: (v) =>
                                  _save(context, ref, copy(enabled: v)),
                            ),
                          ),
                          SizedBox(height: hub.gap),
                          BentoRow(
                            children: [
                              _TimeCard(
                                icon: Icons.wb_sunny_outlined,
                                label: 'Opens at',
                                minute: sch.startMinute,
                                enabled: sch.enabled,
                                onChanged: (m) =>
                                    _save(context, ref, copy(start: m)),
                              ),
                              _TimeCard(
                                icon: Icons.bedtime_outlined,
                                label: 'Bedtime',
                                minute: sch.endMinute,
                                enabled: sch.enabled,
                                onChanged: (m) =>
                                    _save(context, ref, copy(end: m)),
                              ),
                            ],
                          ),
                          SizedBox(height: hub.gap),
                          BentoCard(
                            icon: Icons.calendar_month_outlined,
                            title: 'Days',
                            child: Wrap(
                              spacing: HubSpace.xs,
                              runSpacing: HubSpace.xs,
                              children: [
                                for (final (d, name) in _days)
                                  FilterPills<int>(
                                    wrap: true,
                                    options: [PillOption(d, name)],
                                    selected: sch.days.contains(d) ? d : null,
                                    onSelected: (_) {
                                      final next = {...sch.days};
                                      next.contains(d)
                                          ? next.remove(d)
                                          : next.add(d);
                                      if (next.isNotEmpty) {
                                        _save(context, ref, copy(days: next));
                                      }
                                    },
                                  ),
                              ],
                            ),
                          ),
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

class _TimeCard extends StatelessWidget {
  const _TimeCard({
    required this.icon,
    required this.label,
    required this.minute,
    required this.enabled,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final int minute;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    int step(int delta) => (minute + delta) % (24 * 60) < 0
        ? (minute + delta) % (24 * 60) + 24 * 60
        : (minute + delta) % (24 * 60);
    return BentoCard(
      icon: icon,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LabelValue(label: label, value: formatMinuteOfDay(minute)),
          const SizedBox(height: HubSpace.sm),
          Row(
            children: [
              IconCircleButton(
                icon: Icons.remove_rounded,
                semanticLabel: '$label 30 minutes earlier',
                onPressed: enabled ? () => onChanged(step(-30)) : null,
              ),
              const SizedBox(width: HubSpace.xs),
              IconCircleButton(
                icon: Icons.add_rounded,
                semanticLabel: '$label 30 minutes later',
                onPressed: enabled ? () => onChanged(step(30)) : null,
              ),
            ],
          ),
          if (!enabled)
            Text('Turn the schedule on to change', style: hub.text.micro),
        ],
      ),
    );
  }
}
