# UI progress (Agent 1: UX + UI)

## Done
- docs/UX_RESEARCH.md: research and per-theme rules.
- Design system: lib/core/theme (tokens, `HubTheme` extension, Theme A/B/C ThemeData, `HubThemeScope`), lib/ui/components (bento cards, charts, pills, chips, PIN keypad, kids cards, state views, sheets, app mark).
- App shell: lib/app (go_router with contract-driven redirect, parent shell with floating bar, calm page transitions that respect reduced motion).
- Screens (all against docs/SERVICE_CONTRACT.md providers only):
  - Theme B: splash, onboarding (3 pages), PIN setup (4 to 6 digits + confirm + hint), PIN gate (cooldown countdown, hint), welcome, change PIN, kids exit (PIN, then end / add time), paywall (store prices, renewal text, restore, unavailable and active states).
  - Theme A: dashboard, library (search, filters, list/grid), add video (live validation, check result per `UrlCheckResult`, YouTube explanation, import from phone, free-limit upsell), downloads (pause/resume/retry/cancel, failed in soft orange), video detail/edit, categories, session setup (durations + custom, volume with preview, autoplay, kiosk level 1/2 detection, battery tip), settings (gallery on long-press of the version row), profiles, schedule, privacy, reports.
  - Theme C: kids home (hero, categories, keep watching, favourites), category, player (landscape, auto-hiding controls, volume slider via kiosk, resume, autoplay next, focus loss pause), time over and sleep-time variants.
- Tests: test/ui (gallery, every screen incl. 200% text), test/features/auth/pin_gate_widget_test.dart, test/widget_test.dart. Screenshots: `flutter test test/ui --dart-define=SCREENSHOTS=true` writes docs/screenshots/*.png.

- Launcher icon (adaptive + legacy, drawn from `AppMarkPainter` by `flutter test test/ui/app_icon_test.dart --dart-define=ICONS=true`) and a night-coloured splash (Android 12+ too).
- test/app: redirect rules unit test and an end-to-end flow (onboarding, PIN, dashboard, session, kids, PIN exit) through the real router.
- Uses `ensureNotificationPermission()` on the first save of a link and `openBatterySettings()` in the session battery tip.

## Open
- Nothing blocking in the UI layer. Device checks (real ExoPlayer, immersive mode, volume keys) need a phone.

## Needs from Core
1. `ParentSessionNotifier` locks on every `SessionActive` tick (sessionStateProvider re-emits each second). After a correct PIN on the kids exit screen the parent area is re-locked before `end()` lands, so "End Kids Mode" may ask for the PIN again. Please lock only on the transition into `SessionActive`.
2. `ParentSettings.autoplayNext` defaults to `true`; the UX research (docs/UX_RESEARCH.md, S5) recommends `false` by default.
