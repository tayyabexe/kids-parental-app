// Riverpod providers for every core service. See docs/SERVICE_CONTRACT.md.
//
// Screens watch the *state* providers (e.g. `libraryProvider`,
// `sessionStateProvider`) and call methods on the *service* providers
// (e.g. `ref.read(contentServiceProvider).addFromUrl(...)`).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../native/native_bridge.dart';
import 'billing_service.dart';
import 'catalog_service.dart';
import 'content_service.dart';
import 'download_service.dart';
import 'fakes/fake_backend.dart';
import 'fakes/fake_services.dart';
import 'kiosk_service.dart';
import 'models/billing.dart';
import 'models/child_profile.dart';
import 'models/download_item.dart';
import 'models/errors.dart';
import 'models/kids_catalog.dart';
import 'models/kiosk.dart';
import 'models/parent_settings.dart';
import 'models/reports.dart';
import 'models/session_state.dart';
import 'models/storage_stats.dart';
import 'models/video_item.dart';
import 'playback_service.dart';
import 'profiles_service.dart';
import 'reports_service.dart';
import 'session_service.dart';
import 'settings_service.dart';

// ---------------------------------------------------------------------------
// Platform
// ---------------------------------------------------------------------------

/// Kotlin bridge. Override with `FakeNativeBridge` in tests.
final nativeBridgeProvider =
    Provider<NativeBridge>((ref) => MethodChannelNativeBridge());

/// Shared state for the in-memory fakes. Only used while a real
/// implementation is not wired yet, and by `fakeServiceOverrides()`.
final fakeBackendProvider = Provider<FakeBackend>((ref) {
  final b = FakeBackend();
  ref.onDispose(b.dispose);
  return b;
});

// ---------------------------------------------------------------------------
// Service providers (call methods on these)
// ---------------------------------------------------------------------------

final settingsServiceProvider = Provider<SettingsService>(
    (ref) => FakeSettingsService(ref.watch(fakeBackendProvider)));

final downloadServiceProvider = Provider<DownloadService>(
    (ref) => FakeDownloadService(ref.watch(fakeBackendProvider)));

final contentServiceProvider = Provider<ContentService>((ref) {
  final b = ref.watch(fakeBackendProvider);
  final d = ref.watch(downloadServiceProvider);
  return FakeContentService(
      b, d is FakeDownloadService ? d : FakeDownloadService(b));
});

final playbackServiceProvider = Provider<PlaybackService>(
    (ref) => FakePlaybackService(ref.watch(fakeBackendProvider)));

final catalogServiceProvider = Provider<CatalogService>(
    (ref) => FakeCatalogService(ref.watch(fakeBackendProvider)));

final kioskServiceProvider = Provider<KioskService>(
    (ref) => FakeKioskService(ref.watch(fakeBackendProvider)));

final sessionServiceProvider = Provider<SessionService>((ref) {
  final b = ref.watch(fakeBackendProvider);
  final k = ref.watch(kioskServiceProvider);
  return FakeSessionService(b, k is FakeKioskService ? k : FakeKioskService(b));
});

final billingServiceProvider = Provider<BillingService>(
    (ref) => FakeBillingService(ref.watch(fakeBackendProvider)));

final reportsServiceProvider = Provider<ReportsService>(
    (ref) => FakeReportsService(ref.watch(fakeBackendProvider)));

final profilesServiceProvider = Provider<ProfilesService>(
    (ref) => FakeProfilesService(ref.watch(fakeBackendProvider)));

// ---------------------------------------------------------------------------
// State providers (watch these in screens)
// ---------------------------------------------------------------------------

/// Current parent settings.
final parentSettingsProvider = StreamProvider<ParentSettings>(
    (ref) => ref.watch(settingsServiceProvider).watch());

/// Parent library: every video, newest first.
final libraryProvider = StreamProvider<List<VideoItem>>(
    (ref) => ref.watch(contentServiceProvider).watchLibrary());

/// One video (null when deleted).
final videoProvider = StreamProvider.family<VideoItem?, String>(
    (ref, id) => ref.watch(contentServiceProvider).watchVideo(id));

/// Categories in sort order (includes the virtual "favorites").
final categoriesProvider = StreamProvider<List<CategoryInfo>>(
    (ref) => ref.watch(contentServiceProvider).watchCategories());

/// Storage numbers for the dashboard.
final storageStatsProvider = StreamProvider<StorageStats>(
    (ref) => ref.watch(contentServiceProvider).watchStorageStats());

/// Free-tier quota; recomputed when the library or premium status changes.
final videoQuotaProvider = FutureProvider<VideoQuota>((ref) {
  ref.watch(libraryProvider);
  ref.watch(isPremiumProvider);
  return ref.watch(contentServiceProvider).quota();
});

/// Every download task, newest first.
final downloadsProvider = StreamProvider<List<DownloadItem>>(
    (ref) => ref.watch(downloadServiceProvider).watchAll());

/// Queued / downloading / paused tasks (dashboard "downloading" card).
final activeDownloadsProvider = StreamProvider<List<DownloadItem>>(
    (ref) => ref.watch(downloadServiceProvider).watchActive());

/// Latest download task for a video.
final downloadForVideoProvider = StreamProvider.family<DownloadItem?, String>(
    (ref, videoId) =>
        ref.watch(downloadServiceProvider).watchForVideo(videoId));

/// Kids Dashboard data for the active profile.
final kidsCatalogProvider = StreamProvider<KidsCatalog>(
    (ref) => ref.watch(catalogServiceProvider).watchCatalog());

/// Ranked playable videos in a category (`favorites` works).
final categoryVideosProvider =
    StreamProvider.family<List<VideoItem>, String>((ref, categoryId) =>
        ref.watch(catalogServiceProvider).watchCategory(categoryId));

/// Kids Mode session. See `SessionState` for router rules.
final sessionStateProvider = StreamProvider<SessionState>(
    (ref) => ref.watch(sessionServiceProvider).watch());

/// What the phone allows for locking (shown on session setup / settings).
final kioskCapabilitiesProvider = FutureProvider<KioskCapabilities>(
    (ref) => ref.watch(kioskServiceProvider).capabilities());

/// Player volume slider position 0..1 (already mapped through the ceiling).
final childVolumeProvider = StreamProvider<double>(
    (ref) => ref.watch(kioskServiceProvider).watchChildVolume());

/// Paywall state (products, prices, purchase flow, entitlement).
final billingStateProvider = StreamProvider<BillingState>(
    (ref) => ref.watch(billingServiceProvider).watch());

/// Convenience: true when Premium is active (cached offline).
final isPremiumProvider = Provider<bool>(
    (ref) => ref.watch(billingStateProvider).valueOrNull?.isPremium ?? false);

/// Answers "may the parent use this feature?" (UI gating only; services
/// enforce the same rules and throw `PremiumRequiredException`).
final featureGateProvider =
    Provider<FeatureGate>((ref) => FeatureGate(ref.watch(isPremiumProvider)));

/// Watch report for the last N days (Premium screen), all profiles.
final watchReportProvider = StreamProvider.family<WatchReport, int>(
    (ref, days) => ref.watch(reportsServiceProvider).watchReport(days: days));

/// Today's watch time (free dashboard tile), all profiles.
final todayWatchTimeProvider = StreamProvider<Duration>(
    (ref) => ref.watch(reportsServiceProvider).watchTodayTotal());

/// All child profiles, default first.
final profilesProvider = StreamProvider<List<ChildProfile>>(
    (ref) => ref.watch(profilesServiceProvider).watchProfiles());

/// The profile Kids Mode uses.
final activeProfileProvider = StreamProvider<ChildProfile>(
    (ref) => ref.watch(profilesServiceProvider).watchActive());

/// Run once at startup (watch it in the app shell / splash). Restores the
/// session, reconnects downloads, scans storage and loads billing. Errors
/// in one step do not stop the others.
final appBootstrapProvider = FutureProvider<void>((ref) async {
  Future<void> safe(Future<void> Function() f) async {
    try {
      await f();
    } catch (_) {/* reported by each service; never block startup */}
  }

  await safe(() async => ref.read(sessionServiceProvider).restore());
  await safe(() => ref.read(downloadServiceProvider).initialize());
  await safe(() async => ref.read(contentServiceProvider).runIntegrityScan());
  await safe(() => ref.read(billingServiceProvider).initialize());
});

/// Free vs Premium rules for the UI.
class FeatureGate {
  const FeatureGate(this.isPremium);
  final bool isPremium;

  bool allows(PremiumFeature f) => isPremium;

  int get maxVideos => isPremium ? 1 << 30 : FreeTierLimits.maxVideos;
  int get maxSessionPresets => isPremium
      ? FreeTierLimits.premiumMaxSessionPresets
      : FreeTierLimits.maxSessionPresets;
  int get maxChildProfiles => isPremium
      ? FreeTierLimits.premiumMaxChildProfiles
      : FreeTierLimits.maxChildProfiles;
}
