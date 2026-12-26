# Implementation prompt: Kids Cartoon Hub

Paste this into a coding agent (Claude Code or similar) opened in this repo to continue the build.

---

Continue building **Kids Cartoon Hub**, a parent-controlled, offline-first Android app for children. The goal is a complete, working, monetized app ready for Google Play. Read `STATUS.md` first: it says exactly what exists and what does not.

## Read before writing code
1. `STATUS.md`: current state, gaps, decisions.
2. `.planning/PROJECT.md`, `.planning/REQUIREMENTS.md`, `.planning/ROADMAP.md`: the product, every requirement ID, every phase's success criteria.
3. `design/modern-ui-2026/DESIGN.md` and `tokens.css`. The CSS gives values only; the app is Flutter.
4. Open and look at **every image** in `design/modern-ui-2026/screenshots/`, `reel-fleetx/` and `reel-cargix/`. Study A1 and A4 most. Ignore mouse pointers, slide arrows, monitor frames and tilt.
5. All of `lib/` and `test/`.

## Design rule (applies to every screen)
**Every screen must follow the aesthetics in `design/modern-ui-2026`, adapted to a 2026 mobile app for children and their parents.** Take the style, never the source artwork, logos or text. No screen ships in default Material styling.

| Area | Theme from the reference | How to adapt it |
|---|---|---|
| Parent Dashboard, settings, downloads, analytics | **Theme A** (ZTRUCT bento) | Canvas `#D8D8D8`, white cards, 28px radius, 10px gaps, no borders or shadows, cobalt `#1442BC` accent, at most one cobalt and one black card per screen, orange `#EB6B20` only where the parent must act (failed download, timer ending, storage low). Standard card: icon in circle, title, status chip, small label, big value, optional round arrow button. Varied small charts (segmented bar, thin progress, half gauge), real data only. |
| Kids Dashboard and player | **Theme C** (gradient poster) made playful | Soft vertical gradients (`#4F6BD9` to `#22388D`, or `#99ABF7` to `#F1EEFF`) with one bright accent (yellow `#FEF165` or purple `#B465DB`). One focal object per screen, very large rounded cards (28px+), big thumbnails, minimal text, large icons. Touch targets at least 64dp. Readable by a non-reader: icons and pictures carry meaning. |
| Onboarding, PIN setup, paywall | **Theme B** (dark glow) or C headlines | Background `#080810`, one static violet `#3828B0` glow, light large headline with one accent phrase, lots of empty space. No animated glow. |

Never mix themes on one screen.

Type: **Urbanist** for headlines and big numbers (400 at 26px and above, 500 below), **Inter** for body, labels and buttons. Bundle both as font assets in the app; never fetch fonts at runtime (the app is offline-first). Hierarchy from size, not bold, except in the kids area where 600+ is allowed for readability.

Put every colour, radius, spacing and font size in theme tokens under `lib/core/theme/`. No hard-coded values in screens. Replace the current `parent_theme.dart` and `kids_theme.dart`.

Quality bar: text contrast 4.5:1 (use the darker `--ink-muted` `#5F6066` on grey), touch targets 48dp (64dp in kids area), works at 200% text size, styled loading/empty/error/success states on every screen, respects reduced motion, smooth 60fps animations.

## Build order
1. **Finish Phase 1.** Verify plan 01-03 against its plan file, fix gaps, write `01-03-SUMMARY.md`. Add first-launch routing: onboarding, PIN setup, Parent Dashboard. Add `go_router` (or equivalent) with the parent area behind the PIN gate.
2. **Design system.** New tokens, both themes, bundled fonts, shared components (bento card, stat tile, status chip, pill button, icon circle button, segmented bar, progress card, kids video card, empty/error states). Add a hidden component gallery screen for review.
3. **Phase 2, downloads.** Add URL screen with validation and HEAD check (size, type, reachability), YouTube detection with a clear explanation, `DownloadTasks` table, WorkManager download in Kotlin through the platform channel (or `background_downloader`), progress notification, completion notification, retry with backoff, duplicate and free-space checks, metadata editing, thumbnail generation, delete cleans file and row.
4. **Phase 3, player.** Media3/ExoPlayer through a platform view or `video_player` backed by ExoPlayer; landscape fullscreen; big child controls (play/pause, plus/minus 10s, exit) that auto-hide; resume from saved position; optional autoplay next; no share or open-with. Native `AudioManager` volume ceiling that also clamps hardware volume keys while in Kids Mode.
5. **Phase 5, session and restrictions.** Session setup (duration, max volume) before entering Kids Mode; timer based on `SystemClock.elapsedRealtime()` persisted across restarts; immersive sticky mode, back interception, PIN exit; optional Lock Task / Device Owner detection; never block calls; pause on incoming call; "Screen Time Over" screen unlocked only by PIN.
6. **Phase 4, kids dashboard.** Featured row, Continue Watching with progress, category browsing, favourites, recommendation ordering from `LocalRuleRecommendationEngine`. Zero settings, links or URL fields reachable from here.
7. **Monetization** (see below).
8. **Release.** App icon, splash, signed release build config, Play Store listing text, privacy policy text, Families policy checklist.

After each step: `flutter analyze`, `flutter test`, add tests for new logic, update `STATUS.md` and `.planning/STATE.md`, commit with a clear message.

## Monetization
Kids apps on Google Play must follow the **Families policy** and COPPA. So:
- **No ads** anywhere in the app. No analytics or tracking SDKs.
- **Freemium with Premium unlock** through Google Play Billing (`in_app_purchase`): monthly, yearly and lifetime products.
- Free tier: a limited number of saved videos (for example 10) and one session preset.
- Premium: unlimited videos, multiple child profiles, daily schedules and bedtime lock, custom categories, watch-history reports for parents.
- Purchase screens live **only in the Parent Dashboard, behind the PIN gate**. Children never see prices or upgrade prompts.
- Restore purchases, offline entitlement caching, graceful handling when Play services are missing.

## Hard limits
- **Do not download YouTube videos**, and do not add `yt-dlp`, extractors or scraping. It breaks YouTube's Terms of Service and gets the app removed from Play. Keep the CONT-03 behaviour: detect and explain. Direct media URLs and phone-file import are fine.
- Stay offline-first: no backend, no cloud accounts for core features.
- Store the PIN only as a salted hash in secure storage.
- No broad storage permissions; app-private storage only.
- Never discard uncommitted work; commit in small steps.

## Done means
A release APK where a parent can: set a PIN, add a direct video link, watch it download with notifications, edit and categorise it, set a timer and volume ceiling, hand the phone to a child who browses a playful dashboard and watches offline, and the timer ends the session behind the PIN. Premium purchase works in a Play test track. Every screen matches the design reference.
