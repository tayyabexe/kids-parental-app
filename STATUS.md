# Kids Cartoon Hub: Project Status

Last updated: 2026-12-26

A parent-controlled, offline-first Android app. A parent adds video links in a PIN-locked Parent Dashboard. The app downloads each video into app-private storage. Children watch only those approved videos in a separate Kids Dashboard, with a session timer and a volume ceiling.

Stack: Flutter (Dart) + Kotlin platform channels, Riverpod, Drift (SQLite), flutter_secure_storage. Android only, API 26+.

## Overall progress

| Phase | What it delivers | Status |
|---|---|---|
| 1. Foundation, local database, parent security | Project setup, two themes, Drift database, file storage, PIN system | **About 90% done.** Code and tests written; PIN screens not yet connected to app navigation |
| 2. Background downloads and content management | Add URL, validate it, WorkManager download, notifications, edit metadata | **Not started** |
| 3. Native video player and volume cap | Media3/ExoPlayer player, child controls, resume, AudioManager cap | **Not started** |
| 4. Kids dashboard | Featured row, Continue Watching, categories, recommendations UI | **Not started** (recommendation engine logic exists) |
| 5. Session timer and kiosk mode | Tamper-resistant timer, immersive lock, Screen Time Over screen | **Not started** |
| New: modern UI restyle | Apply `design/modern-ui-2026` to every screen | **Not started** |
| New: monetization | Free tier plus Premium unlock through Google Play Billing | **Not started** |

Roughly **20% of the full app** is built: the data and security foundations exist, but there is no user-facing flow yet. Launching the app today shows a placeholder "theme tracer" screen with a button that switches between the Parent and Kids themes.

## Phase 1 in detail

### Plan 01-01: scaffolding and dual themes (committed, `77f2990`)
- Flutter project `kids_cartoon_hub`, Android package `com.kidscartoon.hub.kids_cartoon_hub`, `minSdk 26`.
- Manifest permissions: `INTERNET`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_DATA_SYNC`, `POST_NOTIFICATIONS`.
- `MainActivity.kt` registers the platform channel `com.kidscartoon.hub/native` (stub only, no native methods yet).
- `lib/core/theme/`: `parent_theme.dart` (Material 3 slate/indigo), `kids_theme.dart` (amber/teal, 56dp touch targets), `theme_provider.dart` (Riverpod switch). **These themes predate the design reference and must be replaced.**

### Plan 01-02: database, storage, recommendations (written, committed in this push)
- `lib/core/database/tables.dart`: tables `Videos`, `Categories`, `PlaybackHistory`, `ParentSettings`, `RecommendationMetrics`.
- `app_database.dart` seeds 5 categories: educational, animals, adventure, comedy, favorites.
- DAOs: `CategoryDao`, `VideoDao` (CRUD, watch progress, cascading delete). Generated `.g.dart` files are present.
- `lib/core/storage/storage_service.dart`: `/videos/`, `/thumbnails/`, `/cache/` under app-private external storage; free-space check; delete; missing/corrupt file scan.
- `lib/features/recommendations/domain/`: `RecommendationEngine` interface and `LocalRuleRecommendationEngine` (ranks by favourite, watch count, recency; filters unapproved).
- Gap against requirements: there is **no `DownloadTasks` table** yet (required by DATA-01 and DOWN-02). Add it in Phase 2.

### Plan 01-03: parent PIN security (written, not yet verified against the plan; committed in this push)
- `lib/features/auth/data/parent_security_service.dart`: salted hash of the PIN in flutter_secure_storage, attempt counting and cooldown.
- `lib/features/auth/presentation/auth_notifier.dart`: Riverpod state for setup, verify, change, lockout.
- Screens and widgets: `pin_setup_screen.dart`, `pin_change_screen.dart`, `masked_keypad.dart`, `pin_gate_dialog.dart`.
- Tests: `parent_security_test.dart`, `auth_notifier_test.dart`, `pin_gate_widget_test.dart`.
- Missing: no `01-03-SUMMARY.md`; screens are not reachable from `main.dart`; first-launch routing (setup PIN, then dashboard) does not exist.

### Tests and analysis
- Test files: database, storage, theme, recommendation engine, parent security, auth notifier, PIN gate widget, smoke widget test.
- The 01-02 summary records 16/16 tests passing on 2026-11-09. A fresh run at the time of this push: see the "Verification at push" note at the bottom.

## Requirements coverage

| Area | IDs | Status |
|---|---|---|
| Parent auth | AUTH-01 to AUTH-05 | Logic and screens written; not wired into navigation |
| Content ingestion | CONT-01 to CONT-05 | Not started |
| Downloads | DOWN-01 to DOWN-05 | Not started |
| Database and storage | DATA-01 to DATA-04 | Done except `DownloadTasks` table |
| Playback | PLAY-01 to PLAY-05 | Not started |
| Volume cap | VOLM-01 to VOLM-03 | Not started |
| Kids dashboard | KIDS-01 to KIDS-05 | Not started |
| Recommendations | RECO-01 to RECO-03 | Engine done (RECO-01, RECO-03); UI ranking (RECO-02) not started |
| Session timer | SESS-01 to SESS-04 | Not started |
| Restrictions | REST-01 to REST-04 | Not started |

Full text of every requirement: `.planning/REQUIREMENTS.md`. Phase goals and success criteria: `.planning/ROADMAP.md`.

## Important product decision: YouTube links

The original idea was to paste a YouTube link and have the video downloaded automatically. The project deliberately **does not** do this (CONT-03): downloading YouTube videos breaks YouTube's Terms of Service, and Google Play removes apps that do it. A monetized app on the Play Store cannot ship it.

What the app does instead:
- Downloads any **direct** video file link (MP4, WebM, and similar) the parent is allowed to use.
- Detects YouTube and Shorts links and explains clearly to the parent why they cannot be saved.
- Possible later additions: import videos already on the phone (parent picks files), and allowlisted sources with download rights.

## Where things are in the repo

```
.planning/            Project brief, requirements, roadmap, state, phase plans
design/modern-ui-2026/  UI design reference (DESIGN.md, tokens.css, screenshots)
docs/IMPLEMENTATION_PROMPT.md  Instructions for continuing the build
lib/core/             database, storage, theme
lib/features/auth/    PIN security
lib/features/recommendations/  ranking engine
test/                 unit and widget tests
android/              native Android project (Kotlin MainActivity)
```

## Next steps

See `docs/IMPLEMENTATION_PROMPT.md`. In order:
1. Finish Phase 1: verify 01-03, wire first-launch routing, write the summary.
2. Replace both themes with the design-reference tokens and shared components.
3. Phases 2, 3, 5 (core functionality), then Phase 4 (kids dashboard UI).
4. Monetization (Premium through Google Play Billing, behind the parent gate).
5. Release build, store listing, Play Families policy checklist.

## Verification at push (2026-12-26)
A fresh `flutter analyze` / `flutter test` run did not complete on this machine: the `flutter` command stalled before producing output, so it was stopped. The last recorded result is 16/16 tests passing (2026-11-09, from the 01-02 summary), which predates the 01-03 auth tests. Re-run both before starting new work.
