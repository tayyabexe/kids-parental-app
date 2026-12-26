import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'bento_card.dart';
import 'charts.dart';
import 'tone.dart';

/// ZTRUCT "structural progress" card: title, big percentage, dashed bar,
/// small label with an "08/12" style fraction.
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.title,
    required this.value,
    required this.label,
    this.done,
    this.total,
    this.onArrow,
    this.icon,
    this.tone = BentoTone.light,
    this.visual,
  });

  final String title;
  final double value;
  final String label;
  final int? done;
  final int? total;
  final VoidCallback? onArrow;
  final IconData? icon;
  final BentoTone tone;

  /// Optional picture above the number (like the wireframe in the reference).
  final Widget? visual;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final pct = (value.clamp(0.0, 1.0) * 100);
    return BentoCard(
      tone: tone,
      title: title,
      icon: icon,
      onArrow: onArrow,
      arrowLabel: title,
      child: Builder(
        builder: (context) {
          final c = BentoToneScope.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (visual != null) ...[
                visual!,
                const SizedBox(height: HubSpace.sm),
              ],
              Text(
                '${pct.toStringAsFixed(pct == pct.roundToDouble() ? 0 : 1)}%',
                style: hub.text.metric.copyWith(color: c.fg),
              ),
              const SizedBox(height: HubSpace.xs),
              SegmentedBar(
                value: value,
                segments: total ?? 10,
                semanticLabel: title,
              ),
              const SizedBox(height: HubSpace.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: hub.text.label.copyWith(color: c.fgMuted),
                    ),
                  ),
                  if (done != null && total != null)
                    Text(
                      '${done.toString().padLeft(2, '0')}/${total.toString().padLeft(2, '0')}',
                      style: hub.text.label.copyWith(color: c.fgMuted),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
