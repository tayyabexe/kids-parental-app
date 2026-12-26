import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// Card tones in Theme A. A screen has at most one [accent] and one [dark]
/// card; everything else is [light].
enum BentoTone { light, accent, dark }

/// Colours for content sitting on a card of a given tone. Components inside a
/// card (chips, arrows, charts, labels) read this so they stay legible on the
/// cobalt and black cards.
@immutable
class ToneColors {
  const ToneColors({
    required this.bg,
    required this.fg,
    required this.fgMuted,
    required this.iconBg,
    required this.arrowBg,
    required this.arrowFg,
    required this.track,
    required this.fill,
    required this.pillPrimaryBg,
    required this.pillPrimaryFg,
    required this.chipBg,
    required this.chipFg,
  });

  final Color bg;
  final Color fg;
  final Color fgMuted;
  final Color iconBg;
  final Color arrowBg;
  final Color arrowFg;
  final Color track;
  final Color fill;
  final Color pillPrimaryBg;
  final Color pillPrimaryFg;
  final Color chipBg;
  final Color chipFg;

  static ToneColors resolve(HubTheme hub, BentoTone tone) {
    switch (tone) {
      case BentoTone.light:
        return ToneColors(
          bg: hub.surface,
          fg: hub.ink,
          fgMuted: hub.inkMuted,
          iconBg: hub.surfaceAlt,
          arrowBg: hub.isParent ? hub.surfaceDark : hub.accent,
          arrowFg: hub.isParent ? hub.onSurfaceDark : hub.onAccent,
          track: hub.track,
          fill: hub.accent,
          pillPrimaryBg: hub.accent,
          pillPrimaryFg: hub.onAccent,
          chipBg: hub.surfaceAlt,
          chipFg: hub.ink,
        );
      case BentoTone.accent:
        return ToneColors(
          bg: hub.accent,
          fg: hub.onAccent,
          fgMuted: hub.onAccent.withValues(alpha: 0.82),
          iconBg: hub.onAccent.withValues(alpha: 0.16),
          arrowBg: hub.onAccent.withValues(alpha: 0.18),
          arrowFg: hub.onAccent,
          track: hub.onAccent.withValues(alpha: 0.28),
          fill: hub.onAccent,
          pillPrimaryBg: hub.onAccent,
          pillPrimaryFg: hub.accent,
          chipBg: hub.onAccent,
          chipFg: hub.accent,
        );
      case BentoTone.dark:
        return ToneColors(
          bg: hub.surfaceDark,
          fg: hub.onSurfaceDark,
          fgMuted: hub.onSurfaceDarkMuted,
          iconBg: hub.onSurfaceDark.withValues(alpha: 0.14),
          arrowBg: hub.onSurfaceDark.withValues(alpha: 0.16),
          arrowFg: hub.onSurfaceDark,
          track: hub.onSurfaceDark.withValues(alpha: 0.24),
          fill: hub.onSurfaceDark,
          pillPrimaryBg: hub.onSurfaceDark,
          pillPrimaryFg: hub.surfaceDark,
          chipBg: hub.onSurfaceDark.withValues(alpha: 0.16),
          chipFg: hub.onSurfaceDark,
        );
    }
  }
}

class BentoToneScope extends InheritedWidget {
  const BentoToneScope({super.key, required this.colors, required super.child});

  final ToneColors colors;

  static ToneColors? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BentoToneScope>()?.colors;

  static ToneColors of(BuildContext context) =>
      maybeOf(context) ??
      ToneColors.resolve(HubTheme.of(context), BentoTone.light);

  @override
  bool updateShouldNotify(BentoToneScope old) => old.colors != colors;
}
