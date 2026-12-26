// Theme B: onboarding, PIN and paywall (dark violet glow). See
// design/modern-ui-2026 screenshots B1-B3.
//
// Night #080810, ONE static violet #3828B0 glow, lilac #868FBA for the accent
// phrase, light large headline, lots of empty space. No animated glow.
import 'package:kids_cartoon_hub/ui/material.dart';

import 'base_theme.dart';
import 'hub_theme.dart';
import 'tokens.dart';

abstract final class GlowTheme {
  static final HubTheme tokens = HubTheme(
    variant: HubVariant.glow,
    canvas: HubPalette.night,
    surface: HubPalette.nightRaised,
    surfaceAlt: const Color(0xFF1C1C2B),
    surfaceDark: HubPalette.glowViolet,
    onSurfaceDark: HubPalette.white,
    onSurfaceDarkMuted: const Color(0xFFD5D2F2),
    ink: HubPalette.glowLight,
    inkMuted: HubPalette.nightMuted,
    accent: HubPalette.glowLight,
    onAccent: HubPalette.night,
    accentSoft: HubPalette.glowViolet,
    onAccentSoft: HubPalette.white,
    data: HubPalette.glowLilac,
    dataInk: HubPalette.glowLilac,
    alert: HubPalette.nightAlert,
    alertSoft: const Color(0xFF2A1810),
    alertInk: HubPalette.nightAlert,
    ok: const Color(0xFF8FE3B8),
    okSoft: const Color(0xFF10261C),
    okInk: const Color(0xFF8FE3B8),
    track: HubPalette.nightLine,
    line: HubPalette.nightLine,
    scrim: HubPalette.black.withValues(alpha: 0.6),
    backgroundGradient: null,
    cardRadius: HubRadius.card,
    innerRadius: HubRadius.inner,
    gap: HubSpace.bentoGap,
    edge: HubSpace.lg,
    minTouch: HubTouch.parent,
    iconSize: 22,
    text: HubText(
      display: HubType.urbanist(
        HubTypeSize.display,
        HubPalette.glowLight,
        weight: FontWeight.w300,
      ),
      title: HubType.urbanist(
        HubTypeSize.title,
        HubPalette.glowLight,
        weight: FontWeight.w300,
      ),
      heading: HubType.urbanist(HubTypeSize.heading, HubPalette.glowLight),
      metric: HubType.urbanist(HubTypeSize.metric, HubPalette.glowLight),
      metricSmall: HubType.urbanist(
        HubTypeSize.metricSmall,
        HubPalette.glowLight,
        weight: FontWeight.w400,
      ),
      cardTitle: HubType.inter(HubTypeSize.cardTitle, HubPalette.glowLight),
      body: HubType.inter(HubTypeSize.body, HubPalette.glowLight),
      bodyMuted: HubType.inter(HubTypeSize.body, HubPalette.nightMuted),
      label: HubType.inter(HubTypeSize.label, HubPalette.nightMuted),
      micro: HubType.inter(HubTypeSize.micro, HubPalette.nightMuted),
      button: HubType.inter(
        HubTypeSize.button,
        HubPalette.glowLight,
        weight: FontWeight.w500,
        height: 1.2,
      ),
    ),
  );

  /// Colour of the one accent phrase in a headline.
  static const Color accentPhrase = HubPalette.glowLilac;

  static final ThemeData themeData = buildHubThemeData(tokens, Brightness.dark);
}
