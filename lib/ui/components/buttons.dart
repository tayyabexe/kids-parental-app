import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'tone.dart';

enum PillVariant {
  /// Filled with the theme accent (cobalt / light / yellow).
  primary,

  /// Quiet grey pill.
  secondary,

  /// Only where the parent must act: dark orange text on soft orange.
  alert,

  /// Black pill (Theme A) / violet pill (Theme B).
  dark,

  /// Text only.
  ghost,
}

/// Rounded pill button. Never the stock Material button look.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = PillVariant.primary,
    this.expand = false,
    this.loading = false,
    this.semanticsLabel,
    this.large = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PillVariant variant;
  final bool expand;
  final bool loading;
  final String? semanticsLabel;

  /// Bigger hero size (onboarding CTA, Start Kids Mode).
  final bool large;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final tone = BentoToneScope.maybeOf(context);
    final enabled = onPressed != null && !loading;

    late Color bg;
    late Color fg;
    switch (variant) {
      case PillVariant.primary:
        bg = tone?.pillPrimaryBg ?? hub.accent;
        fg = tone?.pillPrimaryFg ?? hub.onAccent;
      case PillVariant.secondary:
        bg = tone?.iconBg ?? hub.surfaceAlt;
        fg = tone?.fg ?? hub.ink;
      case PillVariant.alert:
        bg = hub.alertSoft;
        fg = hub.alertInk;
      case PillVariant.dark:
        bg = hub.surfaceDark;
        fg = hub.onSurfaceDark;
      case PillVariant.ghost:
        bg = Colors.transparent;
        fg = tone?.fg ?? hub.ink;
    }
    if (!enabled) {
      bg = variant == PillVariant.ghost ? bg : hub.track;
      fg = hub.inkMuted;
    }

    final height = hub.isKids
        ? (large ? HubTouch.kidsHero : HubTouch.kids)
        : (large ? 60.0 : 52.0);
    final textStyle = hub.text.button.copyWith(
      color: fg,
      fontSize: large ? hub.text.button.fontSize! + 2 : null,
    );

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        else if (icon != null)
          Icon(icon, size: hub.isKids ? 30 : 20, color: fg),
        if (loading || icon != null) const SizedBox(width: HubSpace.xs),
        Flexible(
          child: Text(
            label,
            style: textStyle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height, minWidth: height),
        child: Material(
          color: bg,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: hub.isKids ? HubSpace.xl : HubSpace.lg,
                vertical: HubSpace.sm,
              ),
              child: Center(
                widthFactor: expand ? null : 1,
                heightFactor: 1,
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum CircleVariant { light, control, dark, accent, glass }

/// Round icon button (header actions, card arrows, player controls).
class IconCircleButton extends StatelessWidget {
  const IconCircleButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.onLongPress,
    this.variant = CircleVariant.control,
    this.size,
    this.iconSize,
    this.badge,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final CircleVariant variant;
  final double? size;
  final double? iconSize;

  /// Small count badge (e.g. active downloads).
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final tone = BentoToneScope.maybeOf(context);
    final s = size ?? hub.minTouch;

    late Color bg;
    late Color fg;
    switch (variant) {
      case CircleVariant.light:
        bg = hub.surface;
        fg = hub.ink;
      case CircleVariant.control:
        bg = tone?.iconBg ?? hub.surfaceAlt;
        fg = tone?.fg ?? hub.ink;
      case CircleVariant.dark:
        bg = tone?.arrowBg ?? hub.surfaceDark;
        fg = tone?.arrowFg ?? hub.onSurfaceDark;
      case CircleVariant.accent:
        bg = hub.accent;
        fg = hub.onAccent;
      case CircleVariant.glass:
        bg = hub.ink.withValues(alpha: hub.isKids ? 0.18 : 0.12);
        fg = hub.ink;
    }

    final button = Material(
      color: bg,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        onLongPress: onLongPress,
        child: SizedBox(
          width: s,
          height: s,
          child: Icon(icon, size: iconSize ?? s * 0.46, color: fg),
        ),
      ),
    );

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Tooltip(
        message: semanticLabel,
        excludeFromSemantics: true,
        child: badge == null
            ? button
            : Stack(
                clipBehavior: Clip.none,
                children: [
                  button,
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: hub.accent,
                        borderRadius: BorderRadius.circular(HubRadius.pill),
                      ),
                      child: Text(
                        badge!,
                        style: hub.text.micro.copyWith(color: hub.onAccent),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
