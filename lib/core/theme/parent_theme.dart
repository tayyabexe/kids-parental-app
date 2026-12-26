// Theme A: parent area (grey bento, cobalt). See design/modern-ui-2026,
// screenshots A1-A8 and reel-fleetx.
//
// Canvas #D8D8D8, white cards, 28px radius, 10px gaps, no borders or shadows,
// cobalt #1442BC as the one accent, orange #EB6B20 only where the parent must
// act, pale teal #A2CCD0 for data, muted ink #5F6066 for readable small text.
import 'package:kids_cartoon_hub/ui/material.dart';

import 'base_theme.dart';
import 'hub_theme.dart';
import 'tokens.dart';

abstract final class ParentTheme {
  static const Color primaryColor = HubPalette.cobalt;

  static final HubTheme tokens = HubTheme(
    variant: HubVariant.parent,
    canvas: HubPalette.canvas,
    surface: HubPalette.card,
    surfaceAlt: HubPalette.control,
    surfaceDark: HubPalette.cardDark,
    onSurfaceDark: HubPalette.white,
    onSurfaceDarkMuted: const Color(0xFFB4B5BC),
    ink: HubPalette.ink,
    inkMuted: HubPalette.inkMuted,
    accent: HubPalette.cobalt,
    onAccent: HubPalette.white,
    accentSoft: HubPalette.cobaltSoft,
    onAccentSoft: HubPalette.cobalt,
    data: HubPalette.teal,
    dataInk: HubPalette.tealInk,
    alert: HubPalette.alert,
    alertSoft: HubPalette.alertSoft,
    alertInk: HubPalette.alertInk,
    ok: HubPalette.okDot,
    okSoft: HubPalette.okSoft,
    okInk: HubPalette.okInk,
    track: HubPalette.track,
    line: HubPalette.track,
    scrim: HubPalette.ink.withValues(alpha: 0.32),
    backgroundGradient: null,
    cardRadius: HubRadius.card,
    innerRadius: HubRadius.inner,
    gap: HubSpace.bentoGap,
    edge: HubSpace.screenEdge,
    minTouch: HubTouch.parent,
    iconSize: 22,
    text: HubText(
      display: HubType.urbanist(HubTypeSize.display, HubPalette.ink),
      title: HubType.urbanist(HubTypeSize.title, HubPalette.ink),
      heading: HubType.urbanist(HubTypeSize.heading, HubPalette.ink),
      metric: HubType.urbanist(HubTypeSize.metric, HubPalette.ink),
      metricSmall: HubType.urbanist(
        HubTypeSize.metricSmall,
        HubPalette.ink,
        weight: FontWeight.w400,
      ),
      cardTitle: HubType.inter(HubTypeSize.cardTitle, HubPalette.ink),
      body: HubType.inter(HubTypeSize.body, HubPalette.ink),
      bodyMuted: HubType.inter(HubTypeSize.body, HubPalette.inkMuted),
      label: HubType.inter(HubTypeSize.label, HubPalette.inkMuted),
      micro: HubType.inter(HubTypeSize.micro, HubPalette.inkMuted),
      button: HubType.inter(
        HubTypeSize.button,
        HubPalette.ink,
        weight: FontWeight.w500,
        height: 1.2,
      ),
    ),
  );

  static final ThemeData themeData = buildHubThemeData(
    tokens,
    Brightness.light,
  );
}
