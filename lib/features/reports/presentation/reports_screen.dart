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

import '../../settings/presentation/premium_gate.dart';

const _weekday = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

/// Watch reports (Premium), Theme A. Real local data only.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final allowed = ref
        .watch(featureGateProvider)
        .allows(PremiumFeature.reports);
    return HubThemeScope(
      variant: HubVariant.parent,
      child: Builder(
        builder: (context) {
          return HubScaffold(
            header: HubHeader(
              title: 'Reports',
              subtitle: 'What was watched, from this phone only',
              onBack: () =>
                  context.canPop() ? context.pop() : context.go(Routes.parent),
            ),
            body: !allowed
                ? const PremiumUpsell(
                    icon: Icons.insights_outlined,
                    title: 'Reports are part of Premium',
                    message:
                        'See watch time by day, by category and by video. Today\'s total stays on the free dashboard.',
                  )
                : Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilterPills<int>(
                          options: const [
                            PillOption(7, '7 days'),
                            PillOption(14, '14 days'),
                            PillOption(30, '30 days'),
                          ],
                          selected: _days,
                          onSelected: (d) => setState(() => _days = d),
                        ),
                      ),
                      const SizedBox(height: HubSpace.sm),
                      Expanded(
                        child: AsyncView<WatchReport>(
                          value: ref.watch(watchReportProvider(_days)),
                          onRetry: () =>
                              ref.invalidate(watchReportProvider(_days)),
                          data: (r) => r.isEmpty
                              ? const Center(
                                  child: HubEmptyState(
                                    icon: Icons.insights_outlined,
                                    title: 'Nothing watched yet',
                                    message:
                                        'Reports fill in after the first Kids Mode session.',
                                  ),
                                )
                              : _ReportBody(report: r, days: _days),
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  const _ReportBody({required this.report, required this.days});
  final WatchReport report;
  final int days;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final total = Duration(milliseconds: report.totalWatchedMs);
    final avg = Duration(
      milliseconds:
          report.totalWatchedMs ~/
          (report.days.isEmpty ? 1 : report.days.length),
    );
    final maxDay = report.days.fold<int>(
      0,
      (m, d) => d.watchedMs > m ? d.watchedMs : m,
    );
    final shownDays = report.days.length > 14
        ? report.days.sublist(report.days.length - 14)
        : report.days;
    final catTotal = report.byCategory.fold<int>(0, (a, c) => a + c.watchedMs);
    return ListView(
      padding: EdgeInsets.fromLTRB(hub.edge, 0, hub.edge, HubSpace.xl),
      children: [
        BentoRow(
          children: [
            BentoCard(
              icon: Icons.schedule_rounded,
              child: LabelValue(
                label: 'Total watched',
                value: formatDuration(total),
              ),
            ),
            BentoCard(
              icon: Icons.play_circle_outline_rounded,
              child: LabelValue(
                label: 'Sessions',
                value: '${report.sessionCount}',
              ),
            ),
          ],
        ),
        SizedBox(height: hub.gap),
        BentoCard(
          icon: Icons.bar_chart_rounded,
          title: 'By day',
          chip: StatusChip(
            label: 'About ${formatDuration(avg)} a day',
            tone: ChipTone.data,
          ),
          child: MiniBarChart(
            height: 140,
            semanticLabel: 'Minutes watched per day',
            bars: [
              for (final d in shownDays)
                MiniBar(
                  days <= 7 ? _weekday[d.day.weekday - 1] : '${d.day.day}',
                  d.watchedMs / 60000,
                  highlight: d.watchedMs == maxDay && maxDay > 0,
                ),
            ],
          ),
        ),
        SizedBox(height: hub.gap),
        BentoCard(
          icon: Icons.category_outlined,
          title: 'By category',
          child: Column(
            children: [
              for (final c in report.byCategory) ...[
                Row(
                  children: [
                    Expanded(child: Text(c.categoryName, style: hub.text.body)),
                    Text(
                      formatDuration(Duration(milliseconds: c.watchedMs)),
                      style: hub.text.label,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ThinProgressBar(
                  value: catTotal == 0 ? 0 : c.watchedMs / catTotal,
                  color: c == report.byCategory.first ? hub.accent : hub.data,
                  semanticLabel: c.categoryName,
                ),
                const SizedBox(height: HubSpace.md),
              ],
            ],
          ),
        ),
        SizedBox(height: hub.gap),
        BentoCard(
          icon: Icons.star_outline_rounded,
          title: 'Most watched',
          child: Column(
            children: [
              for (final v in report.topVideos.take(5))
                Padding(
                  padding: const EdgeInsets.only(bottom: HubSpace.sm),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 64,
                        height: 44,
                        child: VideoThumbnail(
                          seed: v.videoId,
                          path: v.thumbnailPath,
                          radius: 12,
                        ),
                      ),
                      const SizedBox(width: HubSpace.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              v.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: hub.text.cardTitle,
                            ),
                            Text(
                              '${v.plays} ${v.plays == 1 ? 'play' : 'plays'}',
                              style: hub.text.micro,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatDuration(Duration(milliseconds: v.watchedMs)),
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
  }
}
