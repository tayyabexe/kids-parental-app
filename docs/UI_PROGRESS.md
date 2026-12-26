# UI progress (Agent 1: UX + UI)

## Done
- docs/UX_RESEARCH.md: research and per-theme rules.
- Design tokens: lib/core/theme/tokens.dart, semantic `HubTheme` extension (hub_theme.dart), ThemeData builder (base_theme.dart), Theme A `ParentTheme`, Theme B `GlowTheme`, Theme C `KidsTheme` (+ calm bloom variant), `HubThemeScope` (theme_provider.dart).
- Components (lib/ui/components/, barrel `components.dart`): backgrounds (canvas, glow, poster), HubScaffold/HubHeader/SectionHeader/BentoRow, BentoCard/BentoHeader/IconBadge/ArrowButton/LabelValue/StatTile, StatusChip, PillButton, IconCircleButton, charts (SegmentedBar, StackedBar, ThinProgressBar, HalfGauge, TickBar, MiniBarChart), ProgressCard, HubTextField, FilterPills, HubListRow, HubToggleRow, state views (empty/error/success/loading/banner), sheets and dialogs, PinKeypad/PinDots, VideoThumbnail/ThumbnailArt, kids (KidsVideoCard, KidsHeroPoster, KidsCategoryBubble, KidsRoundButton, KidsTimeRing, KidsProgressStrip, categoryIcon).
- Component gallery: lib/features/gallery/presentation/component_gallery_screen.dart.
- Test harness test/ui/harness.dart (font loading, phone size, PNG capture with `--dart-define=SCREENSHOTS=true`).

## Open
- Router + app shell, every screen (waiting on docs/SERVICE_CONTRACT.md).
- Screenshots for every screen, 200% text pass, launcher icon, splash.

## Needs from Core
- (none yet)
