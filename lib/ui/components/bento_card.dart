import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'status_chip.dart';
import 'tone.dart';

/// The standard Theme A card: icon in a circle, title, optional status chip,
/// optional round arrow button, then any body (small label + big value,
/// chart, list). White, 28px radius, no border, no shadow.
class BentoCard extends StatelessWidget {
  const BentoCard({
    super.key,
    this.icon,
    this.title,
    this.chip,
    this.onTap,
    this.onArrow,
    this.arrowLabel,
    this.tone = BentoTone.light,
    this.padding,
    this.child,
    this.semanticLabel,
    this.subtleArrow = false,
  });

  /// Light grey arrow instead of the solid black one (stat tiles, where
  /// several sit side by side).
  final bool subtleArrow;

  final IconData? icon;
  final String? title;
  final StatusChip? chip;
  final VoidCallback? onTap;

  /// Shows the round arrow button top-right when set.
  final VoidCallback? onArrow;
  final String? arrowLabel;
  final BentoTone tone;
  final EdgeInsets? padding;
  final Widget? child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final colors = ToneColors.resolve(hub, tone);
    final hasHeader = icon != null || title != null || onArrow != null;

    final body = Padding(
      padding: padding ?? const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasHeader)
            BentoHeader(
              icon: icon,
              title: title,
              chip: chip,
              onArrow: onArrow,
              arrowLabel: arrowLabel ?? title ?? 'Open',
              subtleArrow: subtleArrow,
            ),
          if (hasHeader && child != null) const SizedBox(height: HubSpace.md),
          ?child,
        ],
      ),
    );

    return BentoToneScope(
      colors: colors,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: colors.fg),
        child: IconTheme.merge(
          data: IconThemeData(color: colors.fg),
          child: Semantics(
            container: true,
            label: semanticLabel,
            button: onTap != null,
            child: Material(
              color: colors.bg,
              borderRadius: hub.cardBorderRadius,
              clipBehavior: Clip.antiAlias,
              child: onTap == null ? body : InkWell(onTap: onTap, child: body),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header row used inside a [BentoCard] (also usable on its own).
class BentoHeader extends StatelessWidget {
  const BentoHeader({
    super.key,
    this.icon,
    this.title,
    this.chip,
    this.onArrow,
    this.arrowLabel = 'Open',
    this.subtleArrow = false,
  });

  final IconData? icon;
  final String? title;
  final StatusChip? chip;
  final VoidCallback? onArrow;
  final String arrowLabel;
  final bool subtleArrow;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final c = BentoToneScope.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (icon != null) ...[
          IconBadge(icon: icon!),
          const SizedBox(width: HubSpace.sm),
        ],
        if (title != null)
          Expanded(
            child: Wrap(
              spacing: HubSpace.xs,
              runSpacing: HubSpace.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(title!, style: hub.text.cardTitle.copyWith(color: c.fg)),
                ?chip,
              ],
            ),
          )
        else
          const Spacer(),
        if (onArrow != null) ...[
          const SizedBox(width: HubSpace.xs),
          ArrowButton(
            onPressed: onArrow!,
            semanticLabel: arrowLabel,
            subtle: subtleArrow,
          ),
        ],
      ],
    );
  }
}

/// Thin line icon inside a circle.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, this.size = 40, this.color});

  final IconData icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = BentoToneScope.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: c.iconBg, shape: BoxShape.circle),
        child: Icon(icon, size: size * 0.5, color: color ?? c.fg),
      ),
    );
  }
}

/// The round arrow button in a card's top-right corner (black on white cards,
/// translucent on cobalt/black cards).
class ArrowButton extends StatelessWidget {
  const ArrowButton({
    super.key,
    required this.onPressed,
    required this.semanticLabel,
    this.icon = Icons.north_east_rounded,
    this.subtle = false,
  });

  final VoidCallback onPressed;
  final String semanticLabel;
  final IconData icon;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final c = BentoToneScope.of(context);
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: subtle ? c.iconBg : c.arrowBg,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: hub.minTouch,
            height: hub.minTouch,
            child: Icon(icon, size: 20, color: subtle ? c.fg : c.arrowFg),
          ),
        ),
      ),
    );
  }
}

/// Small grey label above a big value.
class LabelValue extends StatelessWidget {
  const LabelValue({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.small = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? unit;
  final bool small;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final c = BentoToneScope.of(context);
    final valueStyle = (small ? hub.text.metricSmall : hub.text.metric)
        .copyWith(color: valueColor ?? c.fg);
    return Semantics(
      label: '$label: $value${unit == null ? '' : ' $unit'}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: hub.text.label.copyWith(color: c.fgMuted)),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: value, style: valueStyle),
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: hub.text.label.copyWith(color: c.fgMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// FleetX-style stat tile: icon top-left, open arrow top-right, label, number.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.unit,
    this.onTap,
    this.tone = BentoTone.light,
    this.footer,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? unit;
  final VoidCallback? onTap;
  final BentoTone tone;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      tone: tone,
      icon: icon,
      onTap: onTap,
      onArrow: onTap,
      arrowLabel: label,
      subtleArrow: true,
      semanticLabel: '$label $value${unit == null ? '' : ' $unit'}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LabelValue(label: label, value: value, unit: unit),
          if (footer != null) ...[const SizedBox(height: HubSpace.sm), footer!],
        ],
      ),
    );
  }
}
