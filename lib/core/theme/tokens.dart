// Raw design tokens for Kids Cartoon Hub.
//
// Values come from design/modern-ui-2026/tokens.css and DESIGN.md. Screens
// never read this file directly: they read the semantic [HubTheme] extension
// (lib/core/theme/hub_theme.dart), which maps these raw values per theme.
//
// Theme A = parent area (grey bento, cobalt)
// Theme B = onboarding, PIN, paywall (dark violet glow)
// Theme C = kids area and player (playful gradient posters)
import 'package:kids_cartoon_hub/ui/material.dart';

/// Every colour used anywhere in the app.
abstract final class HubPalette {
  // Theme A: soft-grey bento dashboard.
  static const canvas = Color(0xFFD8D8D8);
  static const card = Color(0xFFFFFFFF);
  static const cardDark = Color(0xFF000000);
  static const control = Color(0xFFE8E8E8);
  static const cobalt = Color(0xFF1442BC);
  static const cobaltSoft = Color(0xFFE9EBF6);
  static const teal = Color(0xFFA2CCD0);
  static const tealInk = Color(0xFF2F6A70);
  static const alert = Color(0xFFEB6B20);
  static const alertSoft = Color(0xFFFCEFE7);
  static const alertInk = Color(0xFFA8430A);
  static const ink = Color(0xFF111111);
  // tokens.css gives #5F6066; that is 4.46:1 on the #D8D8D8 canvas, so the
  // app uses a hair darker value to clear 4.5:1 on grey as well as white.
  static const inkMuted = Color(0xFF5C5D63);
  static const track = Color(0xFFE4E4E6);
  static const okDot = Color(0xFF2E9E6A);
  static const okSoft = Color(0xFFE5F3EC);
  static const okInk = Color(0xFF1D6B46);

  // Theme B: dark glow.
  static const night = Color(0xFF080810);
  static const nightRaised = Color(0xFF13131F);
  static const nightLine = Color(0xFF2A2A3D);
  static const glowViolet = Color(0xFF3828B0);
  static const glowLilac = Color(0xFF868FBA);
  static const glowLight = Color(0xFFF8F8F8);
  static const nightMuted = Color(0xFFA9ABC2);
  static const nightAlert = Color(0xFFFFB08A);

  // Theme C: gradient poster.
  static const posterTop = Color(0xFF4F6BD9);
  static const posterBottom = Color(0xFF22388D);
  static const posterAccent = Color(0xFFFEF165);
  static const posterDeep = Color(0xFF16245E);
  static const bloomEdge = Color(0xFF99ABF7);
  static const bloomMid = Color(0xFFF1EEFF);
  static const bloomAccent = Color(0xFFB465DB);
  static const bloomAccentInk = Color(0xFF7A2FA3);
  static const posterInk = Color(0xFF303030);
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
}

/// Spacing scale (tokens.css --space-*), plus the bento gap.
abstract final class HubSpace {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 64;
  static const double bentoGap = 10;
  static const double screenEdge = 16;
}

/// Corner radii.
abstract final class HubRadius {
  static const double card = 28;
  static const double cardKids = 32;
  static const double inner = 20;
  static const double field = 22;
  static const double pill = 999;
}

/// Minimum touch targets.
abstract final class HubTouch {
  static const double parent = 48;
  static const double kids = 64;
  static const double kidsHero = 88;
}

/// Motion tokens. `ease` is cubic-bezier(.2,.8,.2,1) from tokens.css.
abstract final class HubMotion {
  static const Curve ease = Cubic(0.2, 0.8, 0.2, 1);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration controlsAutoHide = Duration(seconds: 3);

  /// Returns [d], or zero when the platform asks for reduced motion.
  static Duration of(BuildContext context, Duration d) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false ? Duration.zero : d;
}

/// Font families (bundled under assets/fonts, never fetched).
abstract final class HubFonts {
  static const urbanist = 'Urbanist';
  static const inter = 'Inter';
}

/// Type sizes (logical px).
abstract final class HubTypeSize {
  static const double display = 40;
  static const double title = 30;
  static const double metric = 32;
  static const double metricSmall = 24;
  static const double heading = 20;
  static const double cardTitle = 15;
  static const double body = 15;
  static const double label = 13;
  static const double micro = 11;
  static const double button = 15;

  // Kids area.
  static const double kidsDisplay = 34;
  static const double kidsTitle = 24;
  static const double kidsCard = 18;
  static const double kidsLabel = 16;
}
