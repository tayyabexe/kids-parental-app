import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/theme/glow_theme.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/kids_theme.dart';
import 'package:kids_cartoon_hub/core/theme/parent_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

double _lum(Color c) {
  double lin(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
}

double contrast(Color a, Color b) {
  final la = _lum(a), lb = _lum(b);
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('Design tokens (design/modern-ui-2026)', () {
    test('Theme A uses the reference palette', () {
      final t = ParentTheme.tokens;
      expect(t.variant, HubVariant.parent);
      expect(t.canvas, const Color(0xFFD8D8D8));
      expect(t.surface, const Color(0xFFFFFFFF));
      expect(t.accent, const Color(0xFF1442BC));
      expect(t.alert, const Color(0xFFEB6B20));
      expect(t.data, const Color(0xFFA2CCD0));
      expect(t.cardRadius, 28);
      expect(t.gap, 10);
      expect(t.backgroundGradient, isNull);
    });

    test('Theme B is night with violet glow tokens', () {
      final t = GlowTheme.tokens;
      expect(t.canvas, HubPalette.night);
      expect(HubPalette.glowViolet, const Color(0xFF3828B0));
      expect(GlowTheme.accentPhrase, const Color(0xFF868FBA));
    });

    test('Theme C uses poster gradient and large kids targets', () {
      final t = KidsTheme.tokens;
      final g = t.backgroundGradient as LinearGradient;
      expect(g.colors, [const Color(0xFF4F6BD9), const Color(0xFF22388D)]);
      expect(t.accent, const Color(0xFFFEF165));
      expect(t.minTouch, greaterThanOrEqualTo(64));
      expect(t.cardRadius, greaterThanOrEqualTo(28));
      expect(KidsTheme.bloomTokens.accent, const Color(0xFFB465DB));
    });

    test('parent touch targets are at least 48dp', () {
      expect(ParentTheme.tokens.minTouch, greaterThanOrEqualTo(48));
      expect(GlowTheme.tokens.minTouch, greaterThanOrEqualTo(48));
    });

    test('headlines use Urbanist, body uses Inter', () {
      for (final t in [ParentTheme.tokens, GlowTheme.tokens, KidsTheme.tokens]) {
        expect(t.text.display.fontFamily, HubFonts.urbanist);
        expect(t.text.metric.fontFamily, HubFonts.urbanist);
        expect(t.text.body.fontFamily, HubFonts.inter);
        expect(t.text.button.fontFamily, HubFonts.inter);
      }
      // Parent hierarchy from size, not bold: 400 at >= 26px.
      expect(ParentTheme.tokens.text.display.fontWeight, FontWeight.w400);
      expect(ParentTheme.tokens.text.heading.fontWeight, FontWeight.w500);
    });

    test('text colours meet 4.5:1 contrast', () {
      final a = ParentTheme.tokens;
      expect(contrast(a.inkMuted, a.canvas), greaterThanOrEqualTo(4.5));
      expect(contrast(a.inkMuted, a.surface), greaterThanOrEqualTo(4.5));
      expect(contrast(a.onAccent, a.accent), greaterThanOrEqualTo(4.5));
      expect(contrast(a.alertInk, a.alertSoft), greaterThanOrEqualTo(4.5));
      final b = GlowTheme.tokens;
      expect(contrast(b.inkMuted, b.canvas), greaterThanOrEqualTo(4.5));
      expect(contrast(b.onAccent, b.accent), greaterThanOrEqualTo(4.5));
      final c = KidsTheme.tokens;
      expect(contrast(c.ink, HubPalette.posterTop), greaterThanOrEqualTo(4.5));
      expect(contrast(c.onAccent, c.accent), greaterThanOrEqualTo(4.5));
      final bloom = KidsTheme.bloomTokens;
      expect(contrast(bloom.ink, HubPalette.bloomMid), greaterThanOrEqualTo(4.5));
    });

    test('ThemeData carries the HubTheme extension for each variant', () {
      for (final v in HubVariant.values) {
        final data = themeDataFor(v);
        expect(data.extension<HubTheme>()?.variant, v);
      }
      expect(themeDataFor(HubVariant.kids, calm: true).extension<HubTheme>(),
          same(KidsTheme.bloomTokens));
    });
  });
}
