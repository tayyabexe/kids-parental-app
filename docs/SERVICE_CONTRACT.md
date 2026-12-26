# Service contract (Core ↔ UI)

Owner: Agent 2 (Core). Consumers: every screen (Agent 1).
Import everything from one file:

```dart
import 'package:kids_cartoon_hub/core/services/services.dart';
```

Rules:

- Screens **watch state providers** (`StreamProvider` / `Provider`) and **call methods on service providers** with `ref.read(xServiceProvider)`.
- Screens never touch Drift, `dart:io`, `MethodChannel`, `in_app_purchase` or `background_downloader` directly.
- All models are immutable plain Dart classes (`lib/core/services/models/`). They never expose Drift types.
- Every thrown error is a `ServiceException` subtype with a parent-friendly `message` (see Errors).
- This contract only grows. Changes are listed in the Changelog at the bottom.
- Until a real implementation lands, a provider is backed by the in-memory fake (same behaviour as in tests). The status column says which.

## 1. Startup and routing

| Provider | Type | Use |
|---|---|---|
| `appBootstrapProvider` | `FutureProvider<void>` | Watch once in the app shell/splash. Restores the session, reconnects downloads, runs the storage scan, loads billing. Never throws. |
| `appEntryProvider` | `Provider<AsyncValue<AppEntry>>` | Router `redirect` input. `AsyncLoading` = show splash. |
| `parentUnlockedProvider` | `Provider<bool>` | Guard for every `/parent/**` route (`requireParent`). |
| `parentSessionProvider` | `NotifierProvider<ParentSessionNotifier, ParentSession>` | `.notifier.lock()` for a "Lock" button. `unlock()` is called by `AuthNotifier`, not by screens. |
| `onboardingCompleteProvider` | `AsyncNotifierProvider<OnboardingNotifier, bool>` | `.notifier.complete()` at the end of onboarding. |

`AppEntry` values and where to route:

| Value | Route to |
|---|---|
| `onboarding` | Onboarding (Theme B) |
| `pinSetup` | PIN setup (mandatory, AUTH-01) |
| `kidsMode` | Kids area only; block every parent route |
| `sessionExpired` | "Screen Time Over" (PIN to extend or end) |
| `home` | Welcome / parent entry; parent routes still need `parentUnlockedProvider` |

Parent auto re-lock: after more than 5 minutes in the background, and whenever a Kids Mode session starts.

Suggested router wiring (go_router):

```dart
redirect: (context, state) {
  final entry = ref.read(appEntryProvider);
  if (entry.isLoading) return '/splash';
  switch (entry.requireValue) {
    case AppEntry.onboarding: return '/onboarding';
    case AppEntry.pinSetup: return '/pin/setup';
    case AppEntry.kidsMode: return state.matchedLocation.startsWith('/kids') ? null : '/kids';
    case AppEntry.sessionExpired: return '/kids/time-over';
    case AppEntry.home:
      if (state.matchedLocation.startsWith('/parent') && !ref.read(parentUnlockedProvider)) {
        return '/pin?next=${Uri.encodeComponent(state.uri.toString())}';
      }
      return null;
  }
},
refreshListenable: // a Listenable that fires on appEntryProvider + parentUnlockedProvider changes
```

## 2. Parent PIN (AUTH-01..05)

| Provider | Type |
|---|---|
| `authNotifierProvider` | `AsyncNotifierProvider<AuthNotifier, AuthState>` |
| `parentSecurityServiceProvider` | `Provider<ParentSecurityService>` |

`AuthNotifier` methods (use these from PIN screens):

| Method | Effect |
|---|---|
| `Future<void> setupPin({required String pin, String hint = ''})` | 4 to 6 digits. Stores PBKDF2 hash. Unlocks the parent area. State becomes `authenticated`. Invalid PIN puts the state in `AsyncError(ArgumentError)`. |
| `Future<bool> verifyPin(String pin)` | `true` = correct, parent area unlocked. On `false` read the new state: `unauthenticated` with `failedAttempts`, `showHint` (after 3), `attemptsBeforeLockout`, `errorMessage`; or `lockedOut` with `remainingLockoutSeconds`. |
| `Future<void> refreshLockout()` | Call every second while `lockedOut` to update the countdown and leave lockout when it ends. |
| `Future<bool> changePin({currentPin, newPin, newHint})` | AUTH-05. |
| `void signOut()` | Locks the parent area. |
| `Future<String?> getPinHint()` | Null when no hint. |

`AuthStatus`: `unconfigured`, `unauthenticated`, `lockedOut`, `authenticated`. While a check runs the state is `AsyncLoading` **with the previous value kept** (`valueOrNull` still works).

To exit Kids Mode or extend a session, verify with `authNotifierProvider.notifier.verifyPin(pin)` then call `sessionServiceProvider.end()` / `.extend()`.

Rules implemented: PIN 4 to 6 digits (`ParentSecurityService.isValidPin`). PBKDF2-HMAC-SHA256, 120,000 iterations, 16-byte random salt, stored as `pbkdf2-sha256$iter$salt$hash` in Keystore-backed `flutter_secure_storage` (verification runs off the UI thread, about 0.2 to 1 s). Legacy salted SHA-256 hashes are upgraded on the next correct entry. Cooldown: 5 wrong tries = 30 s, doubling for each further wrong try, capped at 15 min; within one boot the countdown uses `elapsedRealtime`, so moving the clock does not shorten it.

## 3. Settings

| Provider | Type |
|---|---|
| `parentSettingsProvider` | `StreamProvider<ParentSettings>` |
| `settingsServiceProvider` | `Provider<SettingsService>` |

`ParentSettings`: `defaultSessionMinutes`, `maxVolumePercent` (0..100), `autoplayNext`, `kioskLevel` (`standard` / `lockTask`), `sessionPresetsMinutes` (free: 1 preset), `schedule` (`KidsSchedule`: `enabled`, `startMinute`, `endMinute` = bedtime, `days` ISO weekdays; `allows(DateTime)`), `activeProfileId`, `keepScreenOn`.

Update: `ref.read(settingsServiceProvider).update((s) => s.copyWith(maxVolumePercent: 40))`. Throws `PremiumRequiredException(schedules | sessionPresets)` on the free tier, `ValidationException` for out-of-range values.

## 4. Library and adding videos (CONT-01..05, DATA-04)

| Provider | Type | Use |
|---|---|---|
| `contentServiceProvider` | `Provider<ContentService>` | Actions |
| `libraryProvider` | `StreamProvider<List<VideoItem>>` | Parent library, newest first, every status |
| `videoProvider(id)` | `StreamProvider.family<VideoItem?, String>` | Edit screen; `null` after delete |
| `categoriesProvider` | `StreamProvider<List<CategoryInfo>>` | Pickers and shelves (includes virtual `favorites`) |
| `storageStatsProvider` | `StreamProvider<StorageStats>` | Dashboard storage card (`isLow` → orange) |
| `videoQuotaProvider` | `FutureProvider<VideoQuota>` | "7 of 10 videos" on free tier; `limit == null` = Premium |

Add-from-URL flow:

1. `final r = await content.checkUrl(text);` never throws. Switch exhaustively over the sealed `UrlCheckResult`:
   - `UrlCheckDirectMedia` (url, mimeType, sizeBytes?, freeBytes?, suggestedTitle, extension) → show details + Save.
   - `UrlCheckYouTube` (explanation) → show the explanation; offer "Import from phone". Never saved.
   - `UrlCheckNotVideo`, `UrlCheckUnreachable(reason, statusCode?)`, `UrlCheckInvalid(reason)`, `UrlCheckTooLarge`, `UrlCheckInsufficientStorage(neededBytes, freeBytes)`, `UrlCheckDuplicate(existingVideoId, existingTitle?)`, `UrlCheckLimitReached(limit)` (free tier full → upsell, parent area only).
2. `await content.addFromUrl(result, title: ..., categoryId: ...)` → `VideoItem` with status `queued`; download starts in background.

Other actions:

| Method | Notes |
|---|---|
| `importFromDevice({categoryId, allowMultiple})` | System picker, no storage permission. Returns imported videos (empty = cancelled). Throws `FreeLimitReachedException`. |
| `updateMetadata(id, VideoMetadataUpdate(title:, categoryId:, isFavorite:, isApproved:))` | CONT-04/05. |
| `pickThumbnail(id)` / `regenerateThumbnail(id, atFraction: 0.1)` | Thumbnail choose / regenerate. |
| `deleteVideo(id)` | Cancels download, deletes file, thumbnail and rows. |
| `runIntegrityScan()` | Already run by `appBootstrapProvider`. |
| `createCategory(name, iconName:)`, `renameCategory`, `deleteCategory` | Premium; default categories are fixed. |

`VideoItem`: `id`, `title`, `categoryId`, `sourceKind` (`url` / `device`), `status` (`queued`, `downloading`, `ready`, `failed`, `missing`), `createdAt`, `sourceUrl`, `localFilePath`, `thumbnailPath` (null → placeholder art), `mimeType`, `durationMs`, `sizeBytes`, `isFavorite`, `isApproved`, `watchCount`, `lastWatchedAt`, `lastPositionMs`, `errorMessage`; getters `isPlayable`, `progressFraction`.

`CategoryInfo`: `id`, `name`, `iconName` (Material rounded icon name such as `pets_rounded`; map to `IconData`, fall back to a generic icon), `sortOrder`, `isDefault`, `isFavorites`.

## 5. Downloads (DOWN-01..05)

| Provider | Type |
|---|---|
| `downloadServiceProvider` | `Provider<DownloadService>` |
| `downloadsProvider` | `StreamProvider<List<DownloadItem>>` (all, newest first) |
| `activeDownloadsProvider` | `StreamProvider<List<DownloadItem>>` (queued / downloading / paused) |
| `downloadForVideoProvider(videoId)` | `StreamProvider.family<DownloadItem?, String>` |

Actions: `pause(taskId)`, `resume(taskId)`, `cancel(taskId)` (video row stays as `failed`), `retry(taskId)`. Use the item's `canPause`, `canResume`, `canRetry`, `canCancel` to show buttons.

`DownloadItem`: `taskId`, `videoId`, `title`, `url`, `status` (`DownloadStatus.queued|downloading|paused|completed|failed|cancelled`), `bytesReceived`, `totalBytes?`, `progress` (0..1 or null = indeterminate), `attempts`, `errorMessage`, `bytesPerSecond?`, `createdAt`, `updatedAt`. Progress updates arrive about twice a second. Android shows its own progress and completion notifications ("Cartoon downloaded successfully. Ready to watch!"). Ask for the notification permission (Android 13+) from a parent screen with an explanation first with `ref.read(downloadServiceProvider).ensureNotificationPermission()`.

## 6. Kids catalog (KIDS-02..05, RECO-02)

| Provider | Type |
|---|---|
| `kidsCatalogProvider` | `StreamProvider<KidsCatalog>` |
| `categoryVideosProvider(categoryId)` | `StreamProvider.family<List<VideoItem>, String>` (`favorites` works) |
| `catalogServiceProvider` | `Provider<CatalogService>` |

`KidsCatalog`: `featured` (≤5), `continueWatching` (5–95% watched, recent first; use `progressFraction`), `shelves` (`CategoryShelf(category, videos)`), `favorites`, `all`, `isEmpty`. Only playable videos (approved, downloaded, file present). Scoped to the active profile.

## 7. Player (PLAY-01..05, VOLM-03, REST-04)

The player screen uses `video_player` (ExoPlayer on Android) with `VideoPlayerController.file(File(video.localFilePath!))`.

| Call | When |
|---|---|
| `await playback.resumePositionMs(id)` | Before play; seek to it. |
| `playback.saveProgress(id, positionMs:, durationMs:, watchedDelta:)` | Every ~5 s while playing, on pause, on exit. `watchedDelta` = real time watched since last call. |
| `playback.markCompleted(id, durationMs:)` | On end. |
| `await playback.nextInCategory(id)` | On end, only if `parentSettingsProvider.autoplayNext`. |
| `kiosk.requestAudioFocus()` | Before playing; `false` = do not start. |
| `kiosk.audioFocusChanges()` | Pause on `loss` / `lossTransient` (incoming call). Optional resume on `gain` if paused by focus. |
| `kiosk.abandonAudioFocus()` | On exit. |
| `childVolumeProvider` + `kiosk.setChildVolume(0..1)` | Child slider; 1.0 = parent ceiling (VOLM-03). |

Also watch `sessionStateProvider`: when it becomes `SessionExpired`, pause immediately and leave the player (SESS-03).

## 8. Session and kiosk (SESS-01..04, REST-01..04, VOLM-01/02)

| Provider | Type |
|---|---|
| `sessionStateProvider` | `StreamProvider<SessionState>` |
| `sessionServiceProvider` | `Provider<SessionService>` |
| `kioskCapabilitiesProvider` | `FutureProvider<KioskCapabilities>` |
| `kioskServiceProvider` | `Provider<KioskService>` |

`SessionState` (sealed): `SessionInactive`; `SessionActive(total, remaining, maxVolumePercent, profileId, startedAt)` with `elapsed`, `fractionUsed`, `isEnding` (last 2 min); `SessionExpired(reason: timeUp | outsideSchedule, total, profileId)`. Active state re-emits every second.

| Method | Notes |
|---|---|
| `start(SessionConfig(duration:, maxVolumePercent:, profileId:))` | After PIN. Applies volume ceiling and immersive mode (lock task if `kioskLevel == lockTask` and permitted). Duration 1 min to 12 h. Outside the schedule returns `SessionExpired(outsideSchedule)`. |
| `extend(Duration)` | After PIN, from "Screen Time Over" or the parent exit sheet. |
| `end()` | After PIN. Releases all restrictions. SESS-04. |

Back button / gesture: block it in Flutter with `PopScope(canPop: false)` on every kids route; the parent exit is a discreet long-press control that opens the PIN gate. Calls are never blocked.

`kiosk.openBatterySettings()` opens Android's battery-optimisation list (parent area only) for the REST-03 tip.

`KioskCapabilities`: `isDeviceOwner`, `isLockTaskPermitted`, `canLockTask`, `sdkInt`, `manufacturer`, `isAggressiveBatteryVendor` (show a tip about battery settings on Infinix / Tecno etc., REST-03).

## 9. Premium and billing

| Provider | Type |
|---|---|
| `billingStateProvider` | `StreamProvider<BillingState>` |
| `isPremiumProvider` | `Provider<bool>` |
| `featureGateProvider` | `Provider<FeatureGate>` (`allows(PremiumFeature)`, `maxVideos`, `maxSessionPresets`, `maxChildProfiles`) |
| `billingServiceProvider` | `Provider<BillingService>` |

`BillingState`: `storeAvailable` (false → calm "Google Play isn't available" message; app stays fully usable on free tier), `loading`, `products` (`StoreProduct(id, title, description, price, period, rawPrice?, currencyCode?)`, sorted monthly, yearly, lifetime), `entitlement` (`Entitlement(isPremium, productId, purchasedAt, lastVerifiedAt, expiresAt)`), `flow` (`idle | purchasing | pending | purchased | error | canceled`), `activeProductId`, `errorMessage`.

Actions: `buy(productId)` (outcome arrives on the stream), `restore()`, `initialize()` ("Try again"). Product ids: `ProductIds.monthly` (`premium_monthly`), `ProductIds.yearly` (`premium_yearly`), `ProductIds.lifetime` (`premium_lifetime`). **Paywall and every buy/restore call live only inside the PIN-protected parent area. Kids routes must never show prices or upgrade prompts.**

Free tier (`FreeTierLimits`): 10 videos, 1 session preset, 1 child profile, default categories only, no reports, no schedules. `PremiumFeature`: `unlimitedVideos`, `childProfiles`, `schedules`, `customCategories`, `reports`, `sessionPresets`.

## 10. Reports, profiles

| Provider | Type |
|---|---|
| `watchReportProvider(days)` | `StreamProvider.family<WatchReport, int>` (Premium screen) |
| `todayWatchTimeProvider` | `StreamProvider<Duration>` (free dashboard tile) |
| `profilesProvider` | `StreamProvider<List<ChildProfile>>` |
| `activeProfileProvider` | `StreamProvider<ChildProfile>` |
| `profilesServiceProvider` | `create(name:, avatarKey:)`, `update`, `delete`, `setActive` |

`WatchReport`: `from`, `to`, `days` (`DailyWatch(day, watchedMs)`, zero-filled, oldest first), `byCategory` (`CategoryWatch`), `topVideos` (`VideoWatch(videoId, title, watchedMs, plays, thumbnailPath)`), `totalWatchedMs`, `sessionCount`, `isEmpty`. Real local data only; show the empty state when `isEmpty`.

`ChildProfile`: `id`, `name`, `avatarKey` (UI-defined keys, e.g. `fox`, `bear`, `owl`, `cat`, `bunny`, `panda`), `createdAt`, `isDefault`. The default profile always exists.

## 11. Errors

`ServiceException` (sealed) → `PremiumRequiredException(feature)`, `FreeLimitReachedException(limit)`, `InsufficientStorageException(neededBytes, freeBytes)`, `NotFoundException`, `ValidationException`, `BillingUnavailableException`, `StorageOperationException`. Show `e.message`.

## 12. Tests and fakes

```dart
final backend = FakeBackend.seeded(premium: false); // or FakeBackend()
await tester.pumpWidget(ProviderScope(
  overrides: fakeServiceOverrides(backend: backend),
  child: const MyScreen(),
));
```

Files: `lib/core/services/fakes/` (`fake_backend.dart`, `fake_services.dart`, `fake_overrides.dart`, `fake_native_bridge.dart`, `in_memory_secure_storage.dart`). Fake behaviour: links ending in a video extension are direct media (48 MB); YouTube links are detected; hosts containing `offline` are unreachable; URLs containing `huge` need more space than free; URLs containing `fail` fail at 40%. Downloads tick every 200 ms. Session counts down every second. `buy()` succeeds after 300 ms. `FakeKioskService.simulateFocus(AudioFocusChange.lossTransient)` simulates a call. Fakes use timers: in widget tests call `backend.dispose()` or end the session / let downloads finish before the test ends.

## 13. Implementation status

| Area | Provider backing |
|---|---|
| PIN, parent session, onboarding, app entry | Real |
| Settings, content (library, add from URL, import, edit, delete, scan), downloads | Real |
| Playback, catalog, session, kiosk | Real |
| Billing, reports, profiles | Real |

Every production provider is real. **Widget tests must use `fakeServiceOverrides()`**: the real providers open SQLite, secure storage, Play Billing and the method channel.

Device seams that can be overridden: `nativeBridgeProvider`, `appDatabaseProvider`, `secureStorageProvider`, `storageServiceProvider`, `downloadEngineProvider`, `storeGatewayProvider`, `parentSecurityServiceProvider`.

Billing risk (documented on purpose): the app is offline and has no server, so purchases are trusted as Google Play reports them on the device (no server-side receipt check). A cached subscription keeps working offline for one period plus 3 days after Play last confirmed it; whenever Play answers, its list of owned products wins (refunds and cancellations then remove Premium). A rooted phone could fake purchases; that risk is accepted for an offline kids app.

## Changelog

- 2026-12-26: v1 of the contract.
- 2026-12-26: `DownloadService.ensureNotificationPermission()` added (call from a parent screen, after explaining why, before the first download).
- 2026-12-26: Settings, content and downloads now real (Drift + background_downloader). New providers `storageServiceProvider`, `appDatabaseProvider`, `downloadEngineProvider` (override points for tests). Videos and thumbnails now live in internal app storage (`filesDir`), not `getExternalFilesDir`. `VideoItem.thumbnailPath` changes to a new file name on every regenerate/pick, so `Image.file` never shows a stale cached picture.
- 2026-12-26: `KioskService.openBatterySettings()` added (REST-03 tip on Infinix/Tecno). Playback, catalog, session and kiosk now real. `SessionConfig.profileId`, when given, also becomes the active profile in settings. A `SessionExpired` state keeps immersive mode and the volume ceiling on until `end()`; `extend()` from expired resumes with exactly the extra time. Lock task (Level 2) starts only when `ParentSettings.kioskLevel == lockTask` and a device policy (an MDM / DPC) allows lock task for this app; this app is not a device admin itself, so on personal phones `canLockTask` is false and Level 1 applies.
- 2026-12-26: Billing (Play Billing via `in_app_purchase`), profiles and reports now real. New override points `storeGatewayProvider`, `secureStorageProvider`. `services.dart` also exports `PinHasher`, `SecurityClock`, `WallSecurityClock`. Premium lapses switch off schedules and extra presets/profiles without deleting them.
