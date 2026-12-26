// Theme C: kids area and player (playful gradient posters). See
// design/modern-ui-2026 screenshots C1-C3.
//
// Soft vertical gradient #4F6BD9 -> #22388D with one bright accent (yellow
// #FEF165), very large rounded cards, big thumbnails, minimal text, large
// icons, touch targets of at least 64dp. The calm "bloom" variant
// (#99ABF7 -> #F1EEFF, purple #B465DB) is used for the end-of-session and
// bedtime screens.
import 'package:kids_cartoon_hub/ui/material.dart';

import 'base_theme.dart';
import 'hub_theme.dart';
import 'tokens.dart';

abstract final class KidsTheme {
  static const Color primaryColor = HubPalette.posterAccent;

  static HubText _text(Color ink, Color muted) => HubText(
    display: HubType.urbanist(
      HubTypeSize.kidsDisplay,
      ink,
      weight: FontWeight.w700,
    ),
    title: HubType.urbanist(
      HubTypeSize.kidsTitle,
      ink,
      weight: FontWeight.w700,
    ),
    heading: HubType.urbanist(
      HubTypeSize.kidsTitle,
      ink,
      weight: FontWeight.w700,
    ),
    metric: HubType.urbanist(HubTypeSize.metric, ink, weight: FontWeight.w700),
    metricSmall: HubType.urbanist(
      HubTypeSize.metricSmall,
      ink,
      weight: FontWeight.w700,
    ),
    cardTitle: HubType.urbanist(
      HubTypeSize.kidsCard,
      ink,
      weight: FontWeight.w700,
    ),
    body: HubType.inter(HubTypeSize.kidsLabel, ink, weight: FontWeight.w600),
    bodyMuted: HubType.inter(
      HubTypeSize.kidsLabel,
      muted,
      weight: FontWeight.w600,
    ),
    label: HubType.inter(HubTypeSize.kidsLabel, muted, weight: FontWeight.w600),
    micro: HubType.inter(HubTypeSize.label, muted, weight: FontWeight.w600),
    button: HubType.inter(
      HubTypeSize.kidsCard,
      ink,
      weight: FontWeight.w700,
      height: 1.2,
    ),
  );

  /// Blue poster with yellow accent: kids dashboard, categories, player.
  static final HubTheme tokens = HubTheme(
    variant: HubVariant.kids,
    canvas: HubPalette.posterBottom,
    surface: HubPalette.white.withValues(alpha: 0.14),
    surfaceAlt: HubPalette.white.withValues(alpha: 0.2),
    surfaceDark: HubPalette.posterDeep,
    onSurfaceDark: HubPalette.white,
    onSurfaceDarkMuted: const Color(0xFFD9E0FF),
    ink: HubPalette.white,
    inkMuted: HubPalette.white,
    accent: HubPalette.posterAccent,
    onAccent: HubPalette.posterDeep,
    accentSoft: HubPalette.posterAccent.withValues(alpha: 0.22),
    onAccentSoft: HubPalette.posterAccent,
    data: HubPalette.posterAccent,
    dataInk: HubPalette.posterDeep,
    alert: HubPalette.posterAccent,
    alertSoft: HubPalette.white.withValues(alpha: 0.16),
    alertInk: HubPalette.posterAccent,
    ok: HubPalette.posterAccent,
    okSoft: HubPalette.white.withValues(alpha: 0.16),
    okInk: HubPalette.white,
    track: HubPalette.white.withValues(alpha: 0.28),
    line: HubPalette.white.withValues(alpha: 0.18),
    scrim: HubPalette.posterDeep.withValues(alpha: 0.7),
    backgroundGradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [HubPalette.posterTop, HubPalette.posterBottom],
    ),
    cardRadius: HubRadius.cardKids,
    innerRadius: HubRadius.card,
    gap: HubSpace.md,
    edge: HubSpace.lg,
    minTouch: HubTouch.kids,
    iconSize: 36,
    text: _text(HubPalette.white, HubPalette.white),
  );

  /// Calm lavender poster with purple accent: "Screen time is over", bedtime.
  static final HubTheme bloomTokens = HubTheme(
    variant: HubVariant.kids,
    canvas: HubPalette.bloomMid,
    surface: HubPalette.white.withValues(alpha: 0.7),
    surfaceAlt: HubPalette.white.withValues(alpha: 0.85),
    surfaceDark: HubPalette.posterInk,
    onSurfaceDark: HubPalette.white,
    onSurfaceDarkMuted: const Color(0xFFE6E6E6),
    ink: HubPalette.posterInk,
    inkMuted: const Color(0xFF3E3E52),
    accent: HubPalette.bloomAccent,
    onAccent: HubPalette.white,
    accentSoft: HubPalette.bloomAccent.withValues(alpha: 0.16),
    onAccentSoft: HubPalette.bloomAccentInk,
    data: HubPalette.bloomAccent,
    dataInk: HubPalette.bloomAccentInk,
    alert: HubPalette.bloomAccent,
    alertSoft: HubPalette.white,
    alertInk: HubPalette.bloomAccentInk,
    ok: HubPalette.bloomAccent,
    okSoft: HubPalette.white,
    okInk: HubPalette.bloomAccentInk,
    track: HubPalette.bloomEdge.withValues(alpha: 0.4),
    line: HubPalette.bloomEdge.withValues(alpha: 0.4),
    scrim: HubPalette.posterInk.withValues(alpha: 0.5),
    backgroundGradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [HubPalette.bloomEdge, HubPalette.bloomMid, HubPalette.bloomEdge],
      stops: [0, 0.55, 1],
    ),
    cardRadius: HubRadius.cardKids,
    innerRadius: HubRadius.card,
    gap: HubSpace.md,
    edge: HubSpace.lg,
    minTouch: HubTouch.kids,
    iconSize: 36,
    text: _text(HubPalette.posterInk, const Color(0xFF3E3E52)),
  );

  static final ThemeData themeData = buildHubThemeData(tokens, Brightness.dark);
  static final ThemeData bloomThemeData = buildHubThemeData(
    bloomTokens,
    Brightness.light,
  );
}
