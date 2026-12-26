// Semantic theme extension shared by the three themes.
//
// Components and screens read colours, radii, spacing and text styles only
// from [HubTheme.of]. The same component (a pill button, a state view) then
// renders correctly in whichever theme surrounds it, and no screen hard-codes
// a colour or a size.
import 'package:kids_cartoon_hub/ui/material.dart';

import 'tokens.dart';

/// Which of the three design-reference themes a subtree uses.
enum HubVariant {
  /// Theme A: parent area, grey bento with cobalt.
  parent,

  /// Theme B: onboarding, PIN, paywall, dark violet glow.
  glow,

  /// Theme C: kids area and player, playful gradient posters.
  kids,
}

/// Text styles for one theme. Hierarchy comes from size, not weight
/// (the kids area may use 600+ for readability).
@immutable
class HubText {
  const HubText({
    required this.display,
    required this.title,
    required this.heading,
    required this.metric,
    required this.metricSmall,
    required this.cardTitle,
    required this.body,
    required this.bodyMuted,
    required this.label,
    required this.micro,
    required this.button,
  });

  /// Large hero headline (Urbanist).
  final TextStyle display;

  /// Screen title (Urbanist).
  final TextStyle title;

  /// Section heading (Urbanist).
  final TextStyle heading;

  /// Big number on a card (Urbanist).
  final TextStyle metric;

  /// Medium number (Urbanist).
  final TextStyle metricSmall;

  /// Card title (Inter).
  final TextStyle cardTitle;

  /// Body copy (Inter).
  final TextStyle body;

  /// Secondary body copy in the muted ink (Inter).
  final TextStyle bodyMuted;

  /// Small label (Inter, muted).
  final TextStyle label;

  /// Tiny caption (Inter, muted).
  final TextStyle micro;

  /// Button label (Inter).
  final TextStyle button;
}

@immutable
class HubTheme extends ThemeExtension<HubTheme> {
  const HubTheme({
    required this.variant,
    required this.canvas,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceDark,
    required this.onSurfaceDark,
    required this.onSurfaceDarkMuted,
    required this.ink,
    required this.inkMuted,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.data,
    required this.dataInk,
    required this.alert,
    required this.alertSoft,
    required this.alertInk,
    required this.ok,
    required this.okSoft,
    required this.okInk,
    required this.track,
    required this.line,
    required this.scrim,
    required this.backgroundGradient,
    required this.cardRadius,
    required this.innerRadius,
    required this.gap,
    required this.edge,
    required this.minTouch,
    required this.iconSize,
    required this.text,
  });

  final HubVariant variant;

  /// Page colour behind cards (A: grey canvas, B: night, C: poster bottom).
  final Color canvas;

  /// Card colour.
  final Color surface;

  /// Pills, icon buttons, inner panels.
  final Color surfaceAlt;

  /// The one dark card per screen.
  final Color surfaceDark;
  final Color onSurfaceDark;
  final Color onSurfaceDarkMuted;

  /// Main text colour on [surface].
  final Color ink;

  /// Secondary text colour on [surface]/[canvas] (contrast >= 4.5:1).
  final Color inkMuted;

  /// The single accent (A: cobalt, B: light, C: poster yellow).
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color onAccentSoft;

  /// Data colour for charts (A: pale teal).
  final Color data;
  final Color dataInk;

  /// "Needs action" colours. Text goes in [alertInk] on [alertSoft].
  final Color alert;
  final Color alertSoft;
  final Color alertInk;

  /// Positive state colours (dot, soft background, ink).
  final Color ok;
  final Color okSoft;
  final Color okInk;

  /// Empty part of bars and gauges.
  final Color track;

  /// Hairline separators (used sparingly; the style has no borders).
  final Color line;

  /// Modal barrier colour.
  final Color scrim;

  /// Background gradient for B and C (null for A's flat canvas).
  final Gradient? backgroundGradient;

  final double cardRadius;
  final double innerRadius;

  /// Gap between bento cards.
  final double gap;

  /// Horizontal screen padding.
  final double edge;

  /// Minimum touch target (48 parent, 64 kids).
  final double minTouch;

  /// Default icon size.
  final double iconSize;

  final HubText text;

  bool get isKids => variant == HubVariant.kids;
  bool get isGlow => variant == HubVariant.glow;
  bool get isParent => variant == HubVariant.parent;

  BorderRadius get cardBorderRadius => BorderRadius.circular(cardRadius);
  BorderRadius get innerBorderRadius => BorderRadius.circular(innerRadius);

  static HubTheme of(BuildContext context) {
    final ext = Theme.of(context).extension<HubTheme>();
    assert(ext != null, 'HubTheme missing: wrap the subtree in HubThemeScope');
    return ext!;
  }

  static HubTheme? maybeOf(BuildContext context) =>
      Theme.of(context).extension<HubTheme>();

  @override
  HubTheme copyWith({HubText? text, double? minTouch}) => HubTheme(
    variant: variant,
    canvas: canvas,
    surface: surface,
    surfaceAlt: surfaceAlt,
    surfaceDark: surfaceDark,
    onSurfaceDark: onSurfaceDark,
    onSurfaceDarkMuted: onSurfaceDarkMuted,
    ink: ink,
    inkMuted: inkMuted,
    accent: accent,
    onAccent: onAccent,
    accentSoft: accentSoft,
    onAccentSoft: onAccentSoft,
    data: data,
    dataInk: dataInk,
    alert: alert,
    alertSoft: alertSoft,
    alertInk: alertInk,
    ok: ok,
    okSoft: okSoft,
    okInk: okInk,
    track: track,
    line: line,
    scrim: scrim,
    backgroundGradient: backgroundGradient,
    cardRadius: cardRadius,
    innerRadius: innerRadius,
    gap: gap,
    edge: edge,
    minTouch: minTouch ?? this.minTouch,
    iconSize: iconSize,
    text: text ?? this.text,
  );

  @override
  HubTheme lerp(covariant HubTheme? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Helpers to build text styles consistently.
abstract final class HubType {
  static TextStyle urbanist(double size, Color color, {FontWeight? weight}) =>
      TextStyle(
        fontFamily: HubFonts.urbanist,
        fontSize: size,
        // Urbanist 400 at 26px and above, 500 below (DESIGN.md).
        fontWeight: weight ?? (size >= 26 ? FontWeight.w400 : FontWeight.w500),
        height: 1.12,
        letterSpacing: size >= 26 ? -0.02 * size : -0.1,
        color: color,
      );

  static TextStyle inter(
    double size,
    Color color, {
    FontWeight weight = FontWeight.w400,
    double height = 1.35,
  }) => TextStyle(
    fontFamily: HubFonts.inter,
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: size <= 13 ? 0.1 : -0.1,
    color: color,
  );
}
