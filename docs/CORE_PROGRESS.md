# Core progress log (Agent 2)

## 2026-12-26: Step 1, service contract
- Added `lib/core/services/` (interfaces, models, Riverpod providers), in-memory fakes in `lib/core/services/fakes/`, `lib/core/native/native_bridge.dart` (Dart side of the Kotlin bridge) and `docs/SERVICE_CONTRACT.md`.
- PIN: 4 to 6 digits, PBKDF2-HMAC-SHA256 (120k iterations, own SHA-256 so it runs fast; checked against RFC 7914 vectors), legacy hash upgrade, cooldown with monotonic clock, onboarding flag, parent session with auto re-lock, `appEntryProvider` for the router.
- All non-auth providers are still backed by fakes. Real implementations follow.
- For Agent 1: import `package:kids_cartoon_hub/core/services/services.dart`. The current `pin_gate_dialog.dart` calls `parentSecurityServiceProvider.verifyPin` directly; switch it to `authNotifierProvider.notifier.verifyPin` so the parent session unlocks.

## 2026-12-26: DB v2, content and downloads (real)
- Schema v2 + migration (SchemaVerifier test + data test). Drift data class for ChildProfiles is `ChildProfileRow` (avoids clash with the domain `ChildProfile`).
- Real `SettingsServiceImpl`, `ContentServiceImpl` (URL checks with HEAD then ranged GET, YouTube detection incl. redirects to YouTube without contacting it, duplicate by URL and SHA-256, free-space check, import from phone, thumbnails, delete, integrity scan) and `DownloadServiceImpl` over `background_downloader` (retries 5 with backoff, pause/resume, foreground dataSync, progress + "Cartoon downloaded successfully. Ready to watch!" notifications).
- Storage moved to internal app storage (`getApplicationSupportDirectory`).
- Untested on device: real background_downloader behaviour, notifications, Kotlin thumbnail/duration (bridge not written yet; until then thumbnails are absent and duration 0 in the real app).

## 2026-12-26: Kotlin bridge, playback, catalog, session, kiosk (real)
- Kotlin: `MainActivity`, `VolumeController`, `KioskController`, `AudioFocusController`, `MediaTools`. Type-checked with kotlinc 2.3.20 against android-all API 36 + Flutter embedding (`android/scripts/typecheck_kotlin.sh`). Not run on a device.
- Manifest: INTERNET, POST_NOTIFICATIONS, FOREGROUND_SERVICE(+_DATA_SYNC, justified: long downloads in foreground mode), RUN_USER_INITIATED_JOBS. No storage/phone permissions. Backups off. Cleartext allowed for http links.
- Session timer: monotonic + boot count, carries used time across reboot (power-off time not charged), clock changes ignored, expiry persisted, schedule/bedtime enforced.
- For Agent 1: the player must call `kiosk.requestAudioFocus()` before play and pause on `audioFocusChanges()` loss events; save progress every ~5 s with `watchedDelta`.

## 2026-12-26: Billing, profiles, reports (real); all providers real
- `BillingServiceImpl` over `StoreGateway` (`InAppPurchaseGateway`): products `premium_monthly`, `premium_yearly` (subscriptions), `premium_lifetime` (one-time). Purchases acknowledged (completePurchase) so Play does not refund them. Offline entitlement cache in secure storage; Play's owned list is definitive when reachable. No server verification (documented risk).
- `ProfilesServiceImpl`, `ReportsServiceImpl` (real watch events + sessions).
- Every production provider is real now; fakes are only for tests/gallery via `fakeServiceOverrides()`.
- Play Console: create the two subscriptions (with one base plan each) and the one-time product with exactly those ids; add license testers; upload to an internal test track to test purchases.
