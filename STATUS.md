# Kids Cartoon Hub: Project Status

Last updated: 2026-12-27

A parent-controlled, offline-first Android app. A parent adds video links (or imports videos from the phone) in a PIN-locked Parent area. The app downloads each video into app-private storage. Children watch only those approved videos in a separate Kids area, with a session timer and a volume ceiling. Premium is unlocked with Google Play Billing, only inside the parent area.

Stack: Flutter 3.50 (Dart 3.14) + Kotlin platform channels, Riverpod 2, go_router, Drift (SQLite), flutter_secure_storage, background_downloader (WorkManager), video_player (ExoPlayer), in_app_purchase. Android only, API 26+, target 36.

## Overall progress

| Phase | What it delivers | Status |
|---|---|---|
| 1. Foundation, database, parent security | Routing, two themes, Drift v2, storage, PIN | **Done** |
| 2. Downloads and content management | Add URL, HEAD check, YouTube explanation, WorkManager downloads, notifications, metadata, import from phone | **Done** (code + tests; device check pending) |
| 3. Player and volume cap | ExoPlayer player, child controls, resume, AudioManager ceiling, volume keys | **Done** (device check pending) |
| 4. Kids dashboard | Featured hero, Continue Watching, categories, favourites, recommendation ordering | **Done** |
| 5. Session timer and kiosk | elapsedRealtime + boot-count timer, immersive lock, PIN exit, Lock Task detection, Screen Time Over | **Done** (device check pending) |
| Modern UI restyle | design/modern-ui-2026 on every screen (Themes A, B, C) | **Done**, see docs/screenshots |
| Monetization | Free tier + Premium (monthly, yearly, lifetime) via Play Billing | **Done** in code; needs Play Console products and a test-track check |
| Release | Icon, splash, signed build config, listing, privacy policy, Families checklist | **Done**: release APK and AAB build (debug-signed until you add your key); see docs/RELEASE.md |

All 197 unit, widget and flow tests pass. `flutter analyze` reports no errors or warnings.

## What works now

**Parent (Theme A: grey bento, cobalt accent)**
- Dashboard: Kids Mode card, ready and downloading counts, today's watch time gauge, storage bar, free-plan usage, Premium card, categories.
- Library with search and category filters; video detail (title, category, favourite, approval, thumbnail choose or regenerate, delete that removes file and rows).
- Add video: http/https check, HEAD request with ranged-GET fallback (size, type, reachability, suggested title), free-space and duplicate checks (URL and SHA-256), YouTube/Shorts detection with a clear explanation, import from phone through the system picker (no storage permission).
- Downloads: background WorkManager jobs with progress and "Cartoon downloaded successfully. Ready to watch!" notifications, 5 retries with backoff, pause, resume, cancel, retry.
- Session setup: 15m to 2h or custom, max volume with preview, autoplay-next (off by default), Level 1 / Level 2 kiosk detection, battery-settings tip for Infinix/Tecno.
- Settings: change PIN, profiles and schedules (Premium), restore purchases, privacy text, hidden component gallery (long-press the version row).
- Reports (Premium): watch time by day, category and video from real data.

**Onboarding, PIN and paywall (Theme B: dark violet glow)**
- Three calm onboarding pages, then mandatory PIN setup (4 to 6 digits, confirm, optional hint).
- PIN stored only as a PBKDF2-HMAC-SHA256 hash (120k iterations, random salt) in secure storage; old hashes upgrade on the next correct PIN; 30 s cooldown after 5 wrong tries, doubling, capped at 15 min.
- Paywall inside the parent area only: store prices, billing period, renewal text, Restore, "Not now", store-unavailable state. No dark patterns.

**Kids (Theme C: playful gradient posters)**
- Hero featured card, category bubbles, Keep watching with progress, Favourites, More cartoons. No settings, links, prices or URL fields.
- Landscape player with huge auto-hiding controls (play/pause, minus and plus 10 s, home), a child volume slider mapped to the parent ceiling, resume, optional autoplay next, pause on audio-focus loss (calls are never blocked).
- A soft time ring instead of a countdown; friendly "Screen time is over" and "Sleep time" screens that only the parent PIN unlocks. Parent exit: long-press the faint lock corner, then PIN.

**Native (Kotlin)**: volume ceiling that clamps any change and the hardware keys, immersive sticky mode re-applied on focus, Lock Task when a device policy allows it, audio focus events, elapsedRealtime and boot count, free space, thumbnail and duration via MediaMetadataRetriever.

## Not verified yet (needs a real phone)

Background download behaviour on Infinix/Tecno, notifications, ExoPlayer playback, volume clamping and immersive mode on OEM skins, Lock Task, thumbnail generation, and real purchases (need a Play internal test track). docs/RELEASE.md section 7 lists the test pass.

## Known limits and risks

- Purchases are not checked by a server (the app is offline by design), so a rooted phone could fake Premium.
- The bedtime schedule uses the phone's clock, so changing the time could get around it. The session timer itself is not affected.
- Level 2 (Lock Task) only works if a separate device-management app allows it; the app does not make itself a device admin.

## YouTube links

The app does **not** download YouTube videos (CONT-03): it breaks YouTube's Terms of Service and gets apps removed from Play. YouTube and Shorts links are detected and explained. Direct video links and videos already on the phone are supported.

## Your steps before release

1. Create an upload key and `android/key.properties` (docs/RELEASE.md section 2). Never commit them.
2. In Play Console create `premium_monthly`, `premium_yearly` (subscriptions) and `premium_lifetime` (one-time), add license testers, upload to an internal test track, test purchases.
3. Fill in Target audience (Families), Data safety (no data collected), the foreground-service declaration, and host the privacy policy.
4. Run the device test pass.

## Where things are

```
lib/app/                 router (PIN-gated parent area, kids shell), app shell
lib/core/theme/          tokens and Themes A, B, C
lib/ui/components/       design system components
lib/core/services/       service interfaces, real implementations (impl/), test fakes (fakes/)
lib/core/database/       Drift schema v2 and migration
lib/core/native/         Dart side of the Kotlin bridge
lib/features/*/presentation/  screens
android/app/src/main/kotlin/  MainActivity, VolumeController, KioskController, AudioFocusController, MediaTools
docs/SERVICE_CONTRACT.md interfaces and providers
docs/UX_RESEARCH.md      kids-app, parental-dashboard and Families policy research
docs/RELEASE.md          build, signing, Play Console, listing, privacy policy, Families checklist
docs/screenshots/        renders of every screen (also at 200% text size)
```

Regenerate screenshots: `flutter test test/ui --dart-define=SCREENSHOTS=true`. Regenerate launcher icons: `flutter test test/ui/app_icon_test.dart --dart-define=ICONS=true`.
