// Builds a Flutter ThemeData from a [HubTheme] so that any stock widget that
// still appears (text selection, sliders, switches, scrollbars, dialogs)
// inherits the design reference instead of default Material styling.
import 'package:kids_cartoon_hub/ui/material.dart';

import 'hub_theme.dart';
import 'tokens.dart';

ThemeData buildHubThemeData(HubTheme hub, Brightness brightness) {
  final t = hub.text;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: hub.accent,
    onPrimary: hub.onAccent,
    primaryContainer: hub.accentSoft,
    onPrimaryContainer: hub.onAccentSoft,
    secondary: hub.data,
    onSecondary: hub.dataInk,
    tertiary: hub.surfaceDark,
    onTertiary: hub.onSurfaceDark,
    error: hub.alert,
    onError: hub.onSurfaceDark,
    errorContainer: hub.alertSoft,
    onErrorContainer: hub.alertInk,
    surface: hub.surface,
    onSurface: hub.ink,
    onSurfaceVariant: hub.inkMuted,
    surfaceContainerHighest: hub.surfaceAlt,
    outline: hub.line,
    outlineVariant: hub.track,
    shadow: HubPalette.black,
    scrim: hub.scrim,
  );

  final textTheme = TextTheme(
    displayLarge: t.display,
    displayMedium: t.display,
    displaySmall: t.title,
    headlineLarge: t.title,
    headlineMedium: t.title,
    headlineSmall: t.heading,
    titleLarge: t.heading,
    titleMedium: t.cardTitle,
    titleSmall: t.cardTitle,
    bodyLarge: t.body,
    bodyMedium: t.body,
    bodySmall: t.label,
    labelLarge: t.button,
    labelMedium: t.label,
    labelSmall: t.micro,
  );

  final pill = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(HubRadius.pill),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: HubFonts.inter,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    scaffoldBackgroundColor: hub.canvas,
    canvasColor: hub.canvas,
    splashFactory: InkRipple.splashFactory,
    splashColor: hub.ink.withValues(alpha: 0.06),
    highlightColor: hub.ink.withValues(alpha: 0.04),
    hoverColor: hub.ink.withValues(alpha: 0.03),
    focusColor: hub.accent.withValues(alpha: 0.16),
    iconTheme: IconThemeData(color: hub.ink, size: hub.iconSize),
    dividerTheme: DividerThemeData(color: hub.line, thickness: 1, space: 1),
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: hub.accent,
      selectionColor: hub.accent.withValues(alpha: 0.24),
      selectionHandleColor: hub.accent,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: hub.accent,
      linearTrackColor: hub.track,
      circularTrackColor: hub.track,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: hub.accent,
      inactiveTrackColor: hub.track,
      thumbColor: hub.accent,
      overlayColor: hub.accent.withValues(alpha: 0.12),
      trackHeight: hub.isKids ? 14 : 6,
      thumbShape: RoundSliderThumbShape(
        enabledThumbRadius: hub.isKids ? 18 : 11,
        elevation: 0,
        pressedElevation: 0,
      ),
      tickMarkShape: SliderTickMarkShape.noTickMark,
      showValueIndicator: ShowValueIndicator.onDrag,
      valueIndicatorColor: hub.surfaceDark,
      valueIndicatorTextStyle: t.label.copyWith(color: hub.onSurfaceDark),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? hub.onAccent : hub.surface,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? hub.accent : hub.track,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? hub.accent : hub.surfaceAlt,
      ),
      checkColor: WidgetStatePropertyAll(hub.onAccent),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: hub.surfaceAlt,
      hintStyle: t.body.copyWith(color: hub.inkMuted),
      labelStyle: t.label,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: HubSpace.lg,
        vertical: HubSpace.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HubRadius.field),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HubRadius.field),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HubRadius.field),
        borderSide: BorderSide(color: hub.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HubRadius.field),
        borderSide: BorderSide(color: hub.alert, width: 1.5),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: hub.ink,
        textStyle: t.button,
        shape: pill,
        minimumSize: Size(hub.minTouch, hub.minTouch),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: hub.accent,
        foregroundColor: hub.onAccent,
        textStyle: t.button,
        shape: pill,
        elevation: 0,
        minimumSize: Size(hub.minTouch, hub.minTouch),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: hub.accent,
        foregroundColor: hub.onAccent,
        textStyle: t.button,
        shape: pill,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: Size(hub.minTouch, hub.minTouch),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: hub.isGlow ? hub.surface : hub.surface,
      modalBackgroundColor: hub.surface,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(hub.cardRadius),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: hub.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: hub.cardBorderRadius),
      titleTextStyle: t.heading.copyWith(color: hub.ink),
      contentTextStyle: t.body.copyWith(color: hub.ink),
      barrierColor: hub.scrim,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: hub.surfaceDark,
      contentTextStyle: t.body.copyWith(color: hub.onSurfaceDark),
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HubRadius.inner),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: hub.surfaceDark,
        borderRadius: BorderRadius.circular(HubRadius.pill),
      ),
      textStyle: t.label.copyWith(color: hub.onSurfaceDark),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(hub.inkMuted.withValues(alpha: 0.4)),
      radius: const Radius.circular(HubRadius.pill),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    extensions: [hub],
  );
}
