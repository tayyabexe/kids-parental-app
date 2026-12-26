import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'tone.dart';

enum ChipTone { neutral, ok, info, alert, data }

/// Small pill with a coloured dot and a word. Colour never carries the
/// meaning alone: the label always names the state.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.tone = ChipTone.neutral,
    this.showDot = true,
  });

  final String label;
  final ChipTone tone;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final card = BentoToneScope.maybeOf(context);
    final onLightCard = card == null || card.bg == hub.surface;

    Color bg;
    Color fg;
    Color dot;
    switch (tone) {
      case ChipTone.neutral:
        bg = card?.chipBg ?? hub.surfaceAlt;
        fg = card?.chipFg ?? hub.ink;
        dot = card?.fgMuted ?? hub.inkMuted;
      case ChipTone.ok:
        bg = onLightCard ? hub.okSoft : (card.chipBg);
        fg = onLightCard ? hub.okInk : card.chipFg;
        dot = hub.ok;
      case ChipTone.info:
        bg = onLightCard ? hub.accentSoft : card.chipBg;
        fg = onLightCard ? hub.onAccentSoft : card.chipFg;
        dot = onLightCard ? hub.accent : card.chipFg;
      case ChipTone.alert:
        bg = hub.alertSoft;
        fg = hub.alertInk;
        dot = hub.alert;
      case ChipTone.data:
        bg = onLightCard ? hub.data.withValues(alpha: 0.35) : card.chipBg;
        fg = onLightCard ? hub.dataInk : card.chipFg;
        dot = onLightCard ? hub.dataInk : card.chipFg;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: hub.isKids ? HubSpace.sm : 10,
        vertical: hub.isKids ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(HubRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: hub.text.micro.copyWith(
                color: fg,
                fontSize: hub.isKids ? HubTypeSize.label : 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
