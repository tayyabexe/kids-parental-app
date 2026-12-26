import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'glow_theme.dart';
import 'hub_theme.dart';
import 'kids_theme.dart';
import 'parent_theme.dart';

/// ThemeData for each of the three design-reference themes.
ThemeData themeDataFor(HubVariant variant, {bool calm = false}) {
  switch (variant) {
    case HubVariant.parent:
      return ParentTheme.themeData;
    case HubVariant.glow:
      return GlowTheme.themeData;
    case HubVariant.kids:
      return calm ? KidsTheme.bloomThemeData : KidsTheme.themeData;
  }
}

/// Riverpod access to the theme for a variant (handy in tests and overrides).
final hubThemeDataProvider = Provider.family<ThemeData, HubVariant>(
  (ref, v) => themeDataFor(v),
);

/// Applies one of the three themes to a subtree. Every route wraps its screen
/// in exactly one scope, so themes are never mixed on one screen.
class HubThemeScope extends StatelessWidget {
  const HubThemeScope({
    super.key,
    required this.variant,
    required this.child,
    this.calm = false,
  });

  final HubVariant variant;

  /// Kids only: use the calm lavender "bloom" poster instead of the blue one.
  final bool calm;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = themeDataFor(variant, calm: calm);
    final hub = data.extension<HubTheme>()!;
    final lightIcons = data.brightness == Brightness.dark;
    return Theme(
      data: data,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value:
            (lightIcons
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark)
                .copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: hub.canvas,
                ),
        child: DefaultTextStyle(
          style: hub.text.body,
          child: IconTheme(
            data: IconThemeData(color: hub.ink, size: hub.iconSize),
            child: child,
          ),
        ),
      ),
    );
  }
}
