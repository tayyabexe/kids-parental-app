import 'dart:async';
import 'dart:math' as math;

import '../../../features/recommendations/domain/catalog_ranker.dart';
import '../billing_service.dart';
import '../catalog_service.dart';
import '../content_service.dart';
import '../download_service.dart';
import '../impl/url_rules.dart';
import '../kiosk_service.dart';
import '../models/billing.dart';
import '../models/child_profile.dart';
import '../models/download_item.dart';
import '../models/errors.dart';
import '../models/kids_catalog.dart';
import '../models/kiosk.dart';
import '../models/parent_settings.dart';
import '../models/reports.dart';
import '../models/session_state.dart';
import '../models/storage_stats.dart';
import '../models/url_check_result.dart';
import '../models/video_item.dart';
import '../playback_service.dart';
import '../profiles_service.dart';
import '../reports_service.dart';
import '../session_service.dart';
import '../settings_service.dart';
import 'fake_backend.dart';

// ---------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------

class FakeSettingsService implements SettingsService {
  FakeSettingsService(this.b);
  final FakeBackend b;

  @override
  Stream<ParentSettings> watch() => b.settings.stream;

  @override
  Future<ParentSettings> get() async => b.settings.value;

  @override
  Future<ParentSettings> update(
      ParentSettings Function(ParentSettings) update) async {
    final next = update(b.settings.value);
    if (!b.isPremium) {
      if (next.schedule.enabled) {
        throw const PremiumRequiredException(PremiumFeature.schedules);
      }
      if (next.sessionPresetsMinutes.length > FreeTierLimits.maxSessionPresets) {
        throw const PremiumRequiredException(PremiumFeature.sessionPresets);
      }
    }
    if (next.maxVolumePercent < 0 || next.maxVolumePercent > 100) {
      throw const ValidationException('Volume must be between 0 and 100.');
    }
    b.settings.value = next;
    return next;
  }
}

// ---------------------------------------------------------------------------
// Content
// ---------------------------------------------------------------------------

/// Fake content service. Link behaviour (no network):
/// * YouTube links -> [UrlCheckYouTube]
/// * host containing `offline` / `unreachable` -> [UrlCheckUnreachable]
/// * known video extension (.mp4, .webm, ...) -> [UrlCheckDirectMedia]
///   (URL containing `huge` -> [UrlCheckInsufficientStorage])
/// * anything else -> [UrlCheckNotVideo]
/// URLs containing `fail` download to 40% and then fail.
class FakeContentService implements ContentService {
  FakeContentService(this.b, this.downloads);
  final FakeBackend b;
  final FakeDownloadService downloads;

  int? get _limit => b.isPremium ? null : FreeTierLimits.maxVideos;

  @override
  Stream<List<VideoItem>> watchLibrary() => b.videos.stream.map((m) =>
      m.values.toList()..sort((a, c) => c.createdAt.compareTo(a.createdAt)));

  @override
  Stream<VideoItem?> watchVideo(String videoId) =>
      b.videos.stream.map((m) => m[videoId]);

  @override
  Future<VideoItem?> getVideo(String videoId) async => b.videos.value[videoId];

  @override
  Stream<List<CategoryInfo>> watchCategories() => b.categories.stream;

  @override
  Future<UrlCheckResult> checkUrl(String rawUrl) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final parsed = UrlRules.parse(rawUrl);
    if (parsed.uri == null) return UrlCheckInvalid(reason: parsed.error!);
    final uri = parsed.uri!;
    if (UrlRules.isYouTube(uri)) {
      return const UrlCheckYouTube(
          explanation: UrlCheckYouTube.defaultExplanation);
    }
    if (uri.host.contains('offline') || uri.host.contains('unreachable')) {
      return const UrlCheckUnreachable(
          reason: 'The website could not be reached. Check the link and your internet connection.');
    }
    final dup = b.videos.value.values
        .where((v) => v.sourceUrl == uri.toString())
        .firstOrNull;
    if (dup != null) {
      return UrlCheckDuplicate(existingVideoId: dup.id, existingTitle: dup.title);
    }
    final limit = _limit;
    if (limit != null && b.videos.value.length >= limit) {
      return UrlCheckLimitReached(limit: limit);
    }
    final ext = UrlRules.extensionOf(uri);
    if (ext == null || !UrlRules.videoExtensions.containsKey(ext)) {
      return const UrlCheckNotVideo(mimeType: 'text/html');
    }
    if (uri.toString().contains('huge')) {
      return UrlCheckInsufficientStorage(
          neededBytes: b.freeBytes * 2, freeBytes: b.freeBytes);
    }
    return UrlCheckDirectMedia(
      url: uri.toString(),
      mimeType: UrlRules.videoExtensions[ext]!,
      sizeBytes: b.fakeFileBytes,
      freeBytes: b.freeBytes,
      suggestedTitle: UrlRules.suggestTitle(uri),
      extension: ext,
    );
  }

  @override
  Future<VideoItem> addFromUrl(UrlCheckDirectMedia checked,
      {String? title, String categoryId = 'educational'}) async {
    final limit = _limit;
    if (limit != null && b.videos.value.length >= limit) {
      throw FreeLimitReachedException(limit);
    }
    final id = b.newId('vid');
    final video = VideoItem(
      id: id,
      title: (title == null || title.trim().isEmpty)
          ? checked.suggestedTitle
          : title.trim(),
      categoryId: categoryId,
      sourceKind: VideoSourceKind.url,
      status: VideoStatus.queued,
      createdAt: DateTime.now(),
      sourceUrl: checked.url,
      mimeType: checked.mimeType,
      sizeBytes: checked.sizeBytes ?? 0,
    );
    b.putVideo(video);
    downloads.start(video, totalBytes: checked.sizeBytes);
    return video;
  }

  @override
  Future<List<VideoItem>> importFromDevice(
      {String categoryId = 'educational', bool allowMultiple = true}) async {
    final limit = _limit;
    if (limit != null && b.videos.value.length >= limit) {
      throw FreeLimitReachedException(limit);
    }
    final id = b.newId('dev');
    final v = VideoItem(
      id: id,
      title: 'Video from phone',
      categoryId: categoryId,
      sourceKind: VideoSourceKind.device,
      status: VideoStatus.ready,
      createdAt: DateTime.now(),
      sourceUrl: 'VID_2026.mp4',
      localFilePath: '/fake/videos/$id.mp4',
      mimeType: 'video/mp4',
      durationMs: 3 * 60 * 1000,
      sizeBytes: 25 * 1024 * 1024,
    );
    b.putVideo(v);
    return [v];
  }

  @override
  Future<VideoItem> updateMetadata(
      String videoId, VideoMetadataUpdate update) async {
    final v = b.videos.value[videoId];
    if (v == null) throw const NotFoundException('Video');
    if (update.title != null && update.title!.trim().isEmpty) {
      throw const ValidationException('Give the video a name.');
    }
    if (update.categoryId != null &&
        !b.categories.value.any((c) => c.id == update.categoryId)) {
      throw const ValidationException('Pick a category.');
    }
    final next = v.copyWith(
      title: update.title?.trim(),
      categoryId: update.categoryId,
      isFavorite: update.isFavorite,
      isApproved: update.isApproved,
    );
    b.putVideo(next);
    return next;
  }

  @override
  Future<VideoItem> pickThumbnail(String videoId) async {
    final v = b.videos.value[videoId];
    if (v == null) throw const NotFoundException('Video');
    final next = v.copyWith(thumbnailPath: '/fake/thumbnails/${videoId}_picked.jpg');
    b.putVideo(next);
    return next;
  }

  @override
  Future<VideoItem> regenerateThumbnail(String videoId,
      {double atFraction = 0.1}) async {
    final v = b.videos.value[videoId];
    if (v == null) throw const NotFoundException('Video');
    final next = v.copyWith(
        thumbnailPath:
            '/fake/thumbnails/${videoId}_${(atFraction * 100).round()}.jpg');
    b.putVideo(next);
    return next;
  }

  @override
  Future<void> deleteVideo(String videoId) async {
    for (final d in b.downloads.value.values.where((d) => d.videoId == videoId)) {
      b.cancelTimer(d.taskId);
    }
    b.downloads.value = Map.of(b.downloads.value)
      ..removeWhere((_, d) => d.videoId == videoId);
    b.removeVideo(videoId);
  }

  @override
  Future<IntegrityReport> runIntegrityScan() async => IntegrityReport(
      checked: b.videos.value.length,
      missingVideoIds: b.videos.value.values
          .where((v) => v.status == VideoStatus.missing)
          .map((v) => v.id)
          .toList(),
      orphanFilesDeleted: 0);

  @override
  Future<VideoQuota> quota() async =>
      VideoQuota(used: b.videos.value.length, limit: _limit);

  @override
  Stream<StorageStats> watchStorageStats() => b.videos.stream.map((m) {
        final used = m.values.fold<int>(0, (a, v) => a + v.sizeBytes);
        return StorageStats(
          usedBytes: used,
          freeBytes: b.freeBytes,
          totalBytes: b.totalBytes,
          videoCount: m.length,
        );
      });

  @override
  Future<CategoryInfo> createCategory(String name,
      {String iconName = 'star_rounded'}) async {
    if (!b.isPremium) {
      throw const PremiumRequiredException(PremiumFeature.customCategories);
    }
    if (name.trim().isEmpty) {
      throw const ValidationException('Give the category a name.');
    }
    final c = CategoryInfo(
      id: b.newId('cat'),
      name: name.trim(),
      iconName: iconName,
      sortOrder: b.categories.value.length + 1,
      isDefault: false,
    );
    b.categories.value = [...b.categories.value, c];
    return c;
  }

  @override
  Future<void> renameCategory(String categoryId, String name) async {
    if (!b.isPremium) {
      throw const PremiumRequiredException(PremiumFeature.customCategories);
    }
    b.categories.value = [
      for (final c in b.categories.value)
        if (c.id == categoryId && !c.isDefault)
          CategoryInfo(
              id: c.id,
              name: name.trim(),
              iconName: c.iconName,
              sortOrder: c.sortOrder,
              isDefault: false)
        else
          c,
    ];
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    if (!b.isPremium) {
      throw const PremiumRequiredException(PremiumFeature.customCategories);
    }
    b.categories.value = b.categories.value
        .where((c) => c.id != categoryId || c.isDefault)
        .toList();
    for (final v in b.videos.value.values.where((v) => v.categoryId == categoryId)) {
      b.putVideo(v.copyWith(categoryId: 'educational'));
    }
  }
}

// ---------------------------------------------------------------------------
// Downloads
// ---------------------------------------------------------------------------

class FakeDownloadService implements DownloadService {
  FakeDownloadService(this.b);
  final FakeBackend b;

  List<DownloadItem> _sorted(Map<String, DownloadItem> m) =>
      m.values.toList()..sort((a, c) => c.createdAt.compareTo(a.createdAt));

  @override
  Stream<List<DownloadItem>> watchAll() => b.downloads.stream.map(_sorted);

  @override
  Stream<List<DownloadItem>> watchActive() => b.downloads.stream
      .map((m) => _sorted(m).where((d) => d.status.isActive).toList());

  @override
  Stream<DownloadItem?> watchForVideo(String videoId) =>
      b.downloads.stream.map((m) {
        final list = _sorted(m).where((d) => d.videoId == videoId);
        return list.isEmpty ? null : list.first;
      });

  /// Starts a fake download for [video] (used by FakeContentService).
  void start(VideoItem video, {int? totalBytes}) {
    final now = DateTime.now();
    final item = DownloadItem(
      taskId: b.newId('task'),
      videoId: video.id,
      title: video.title,
      url: video.sourceUrl ?? '',
      status: DownloadStatus.queued,
      createdAt: now,
      updatedAt: now,
      totalBytes: totalBytes ?? b.fakeFileBytes,
      attempts: 1,
    );
    b.putDownload(item);
    _run(item.taskId);
  }

  void _run(String taskId) {
    b.setTimer(
      taskId,
      Timer.periodic(b.downloadTick, (t) {
        final d = b.downloads.value[taskId];
        if (d == null) {
          t.cancel();
          return;
        }
        final total = d.totalBytes ?? b.fakeFileBytes;
        final step = math.max(1, total ~/ 10);
        final next = math.min(total, d.bytesReceived + step);
        final failing = d.url.contains('fail') && next >= total * 0.4;
        if (failing) {
          t.cancel();
          b.putDownload(d.copyWith(
              status: DownloadStatus.failed,
              bytesReceived: next,
              errorMessage: 'The website stopped sending the video.'));
          _setVideo(d.videoId, VideoStatus.failed,
              error: 'The website stopped sending the video.');
          return;
        }
        if (next >= total) {
          t.cancel();
          b.putDownload(d.copyWith(
              status: DownloadStatus.completed, bytesReceived: total));
          final v = b.videos.value[d.videoId];
          if (v != null) {
            b.putVideo(v.copyWith(
              status: VideoStatus.ready,
              localFilePath: '/fake/videos/${v.id}.mp4',
              thumbnailPath: '/fake/thumbnails/${v.id}.jpg',
              durationMs: 5 * 60 * 1000,
              sizeBytes: total,
              clearError: true,
            ));
          }
          return;
        }
        b.putDownload(d.copyWith(
            status: DownloadStatus.downloading,
            bytesReceived: next,
            bytesPerSecond: step / (b.downloadTick.inMilliseconds / 1000)));
        _setVideo(d.videoId, VideoStatus.downloading);
      }),
    );
  }

  void _setVideo(String id, VideoStatus s, {String? error}) {
    final v = b.videos.value[id];
    if (v != null && v.status != s) {
      b.putVideo(v.copyWith(status: s, errorMessage: error));
    }
  }

  DownloadItem _get(String taskId) {
    final d = b.downloads.value[taskId];
    if (d == null) throw const NotFoundException('Download');
    return d;
  }

  @override
  Future<void> pause(String taskId) async {
    final d = _get(taskId);
    if (!d.status.isActive) return;
    b.cancelTimer(taskId);
    b.putDownload(d.copyWith(status: DownloadStatus.paused));
  }

  @override
  Future<void> resume(String taskId) async {
    final d = _get(taskId);
    if (d.status != DownloadStatus.paused) return;
    b.putDownload(d.copyWith(status: DownloadStatus.downloading));
    _run(taskId);
  }

  @override
  Future<void> cancel(String taskId) async {
    final d = _get(taskId);
    if (!d.status.isActive) return;
    b.cancelTimer(taskId);
    b.putDownload(d.copyWith(
        status: DownloadStatus.cancelled, errorMessage: 'Cancelled'));
    _setVideo(d.videoId, VideoStatus.failed, error: 'Download cancelled');
  }

  @override
  Future<void> retry(String taskId) async {
    final d = _get(taskId);
    if (!d.canRetry) return;
    b.putDownload(d.copyWith(
        status: DownloadStatus.queued,
        bytesReceived: 0,
        attempts: d.attempts + 1,
        clearError: true));
    _setVideo(d.videoId, VideoStatus.queued);
    _run(taskId);
  }

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> ensureNotificationPermission() async => true;
}

// ---------------------------------------------------------------------------
// Playback + catalog
// ---------------------------------------------------------------------------

class FakePlaybackService implements PlaybackService {
  FakePlaybackService(this.b);
  final FakeBackend b;
  final CatalogRanker _ranker = const CatalogRanker();

  @override
  Future<int> resumePositionMs(String videoId) async {
    final v = b.videos.value[videoId];
    if (v == null || v.progressFraction > 0.95) return 0;
    return v.lastPositionMs;
  }

  @override
  Future<void> saveProgress(String videoId,
      {required int positionMs,
      required int durationMs,
      Duration watchedDelta = Duration.zero}) async {
    final v = b.videos.value[videoId];
    if (v == null) return;
    b.putVideo(v.copyWith(
      lastPositionMs: positionMs,
      durationMs: durationMs > 0 ? durationMs : v.durationMs,
      lastWatchedAt: DateTime.now(),
    ));
    if (watchedDelta > Duration.zero) {
      b.watchEvents.add(FakeWatchEvent(
          videoId: videoId,
          profileId: b.settings.value.activeProfileId,
          at: DateTime.now(),
          watchedMs: watchedDelta.inMilliseconds));
      b.watchTick.add(null);
    }
  }

  @override
  Future<void> markCompleted(String videoId, {required int durationMs}) async {
    final v = b.videos.value[videoId];
    if (v == null) return;
    b.putVideo(v.copyWith(
      lastPositionMs: durationMs,
      durationMs: durationMs > 0 ? durationMs : v.durationMs,
      watchCount: v.watchCount + 1,
      lastWatchedAt: DateTime.now(),
    ));
  }

  @override
  Future<VideoItem?> nextInCategory(String videoId) async {
    final current = b.videos.value[videoId];
    if (current == null) return null;
    final same = b.videos.value.values
        .where((v) =>
            v.isPlayable && v.categoryId == current.categoryId && v.id != videoId)
        .toList();
    final ranked = _ranker.rank(same);
    return ranked.isEmpty ? null : ranked.first;
  }
}

class FakeCatalogService implements CatalogService {
  FakeCatalogService(this.b);
  final FakeBackend b;
  final CatalogRanker _ranker = const CatalogRanker();

  KidsCatalog _build(Map<String, VideoItem> m) {
    final playable = m.values.where((v) => v.isPlayable).toList();
    final freq = <String, int>{};
    for (final v in playable) {
      freq[v.categoryId] = (freq[v.categoryId] ?? 0) + v.watchCount;
    }
    final ranked = _ranker.rank(playable, categoryFrequency: freq);
    final shelves = <CategoryShelf>[];
    for (final c in [...b.categories.value]
      ..sort((a, c) => a.sortOrder.compareTo(c.sortOrder))) {
      if (c.isFavorites) continue;
      final vids = ranked.where((v) => v.categoryId == c.id).toList();
      if (vids.isNotEmpty) shelves.add(CategoryShelf(category: c, videos: vids));
    }
    return KidsCatalog(
      profileId: b.settings.value.activeProfileId,
      featured: _ranker.featured(ranked),
      continueWatching: _ranker.continueWatching(playable),
      shelves: shelves,
      favorites: ranked.where((v) => v.isFavorite).toList(),
      all: ranked,
    );
  }

  @override
  Stream<KidsCatalog> watchCatalog({String? profileId}) =>
      b.videos.stream.map(_build);

  @override
  Stream<List<VideoItem>> watchCategory(String categoryId,
          {String? profileId}) =>
      b.videos.stream.map((m) {
        final cat = _build(m);
        if (categoryId == CategoryInfo.favoritesCategoryId) return cat.favorites;
        return cat.all.where((v) => v.categoryId == categoryId).toList();
      });
}

// ---------------------------------------------------------------------------
// Session + kiosk
// ---------------------------------------------------------------------------

class FakeSessionService implements SessionService {
  FakeSessionService(this.b, this.kiosk);
  final FakeBackend b;
  final FakeKioskService kiosk;
  final Stopwatch _watch = Stopwatch();
  Duration _total = Duration.zero;
  int _maxVolume = 100;
  String _profile = ParentSettings.defaultProfileId;
  DateTime _startedAt = DateTime.now();

  @override
  SessionState get current => b.session.value;

  @override
  Stream<SessionState> watch() => b.session.stream;

  void _tick() {
    final remaining = _total - _watch.elapsed;
    if (!b.settings.value.schedule.allows(DateTime.now())) {
      _expire(SessionExpiredReason.outsideSchedule);
      return;
    }
    if (remaining <= Duration.zero) {
      _expire(SessionExpiredReason.timeUp);
      return;
    }
    b.session.value = SessionActive(
      total: _total,
      remaining: Duration(seconds: (remaining.inMilliseconds / 1000).ceil()),
      maxVolumePercent: _maxVolume,
      profileId: _profile,
      startedAt: _startedAt,
    );
  }

  void _expire(SessionExpiredReason reason) {
    _watch.stop();
    b.cancelTimer('session');
    b.session.value =
        SessionExpired(reason: reason, total: _total, profileId: _profile);
  }

  void _startTicker() {
    b.setTimer('session',
        Timer.periodic(const Duration(seconds: 1), (_) => _tick()));
  }

  @override
  Future<SessionState> start(SessionConfig config) async {
    if (config.duration < const Duration(minutes: 1) ||
        config.duration > const Duration(hours: 12)) {
      throw const ValidationException('Pick between 1 minute and 12 hours.');
    }
    _total = config.duration;
    _maxVolume = config.maxVolumePercent;
    _profile = config.profileId ?? b.settings.value.activeProfileId;
    _startedAt = DateTime.now();
    b.sessionsStarted++;
    if (!b.settings.value.schedule.allows(DateTime.now())) {
      _expire(SessionExpiredReason.outsideSchedule);
      return current;
    }
    kiosk.ceiling = config.maxVolumePercent;
    _watch
      ..reset()
      ..start();
    _tick();
    _startTicker();
    return current;
  }

  @override
  Future<SessionState> extend(Duration extra) async {
    if (current is SessionInactive) return current;
    _total += extra;
    if (!_watch.isRunning) _watch.start();
    _tick();
    _startTicker();
    return current;
  }

  @override
  Future<void> end() async {
    _watch
      ..stop()
      ..reset();
    b.cancelTimer('session');
    kiosk.ceiling = null;
    b.session.value = const SessionInactive();
  }

  @override
  Future<SessionState> restore() async => current;
}

class FakeKioskService implements KioskService {
  FakeKioskService(this.b, {this.caps = const KioskCapabilities(sdkInt: 35, manufacturer: 'infinix')});
  final FakeBackend b;
  final KioskCapabilities caps;
  final StreamController<AudioFocusChange> _focus =
      StreamController<AudioFocusChange>.broadcast();

  /// Volume ceiling percent while a session runs, else null.
  int? ceiling;

  double get _ceil => (ceiling ?? 100) / 100.0;

  /// Test hook: pretend Android changed audio focus (e.g. a phone call).
  void simulateFocus(AudioFocusChange c) => _focus.add(c);

  @override
  Future<KioskCapabilities> capabilities() async => caps;

  @override
  Future<double> mediaVolume() async => b.mediaVolume.value;

  @override
  Future<double> childVolume() async =>
      _ceil <= 0 ? 0 : (b.mediaVolume.value / _ceil).clamp(0.0, 1.0);

  @override
  Future<void> setChildVolume(double sliderValue) async =>
      b.mediaVolume.value = sliderValue.clamp(0.0, 1.0) * _ceil;

  @override
  Stream<double> watchChildVolume() => b.mediaVolume.stream
      .map((v) => _ceil <= 0 ? 0.0 : (v / _ceil).clamp(0.0, 1.0));

  @override
  Future<bool> requestAudioFocus() async => true;

  @override
  Future<void> abandonAudioFocus() async {}

  @override
  Stream<AudioFocusChange> audioFocusChanges() => _focus.stream;

  @override
  Future<bool> openBatterySettings() async => true;
}

// ---------------------------------------------------------------------------
// Billing
// ---------------------------------------------------------------------------

class FakeBillingService implements BillingService {
  FakeBillingService(this.b)
      : _state = BillingState(
            loading: false,
            storeAvailable: b.storeAvailable,
            products: b.storeAvailable ? _products : const [],
            entitlement: b.entitlement.value) {
    b.entitlement.stream.listen((e) => _emit(_state.copyWith(entitlement: e)));
  }

  final FakeBackend b;
  BillingState _state;
  final StreamController<BillingState> _c =
      StreamController<BillingState>.broadcast();

  static const List<StoreProduct> _products = [
    StoreProduct(id: ProductIds.monthly, title: 'Premium monthly', description: 'All Premium features, billed monthly', price: r'$2.99', period: ProductPeriod.monthly, rawPrice: 2.99, currencyCode: 'USD'),
    StoreProduct(id: ProductIds.yearly, title: 'Premium yearly', description: 'All Premium features, billed yearly', price: r'$19.99', period: ProductPeriod.yearly, rawPrice: 19.99, currencyCode: 'USD'),
    StoreProduct(id: ProductIds.lifetime, title: 'Premium forever', description: 'Pay once, keep Premium', price: r'$39.99', period: ProductPeriod.lifetime, rawPrice: 39.99, currencyCode: 'USD'),
  ];

  void _emit(BillingState s) {
    _state = s;
    _c.add(s);
  }

  @override
  BillingState get current => _state;

  @override
  Stream<BillingState> watch() async* {
    yield _state;
    yield* _c.stream;
  }

  @override
  Future<void> initialize() async =>
      _emit(_state.copyWith(loading: false, storeAvailable: b.storeAvailable));

  @override
  Future<void> buy(String productId) async {
    if (!b.storeAvailable) throw const BillingUnavailableException();
    _emit(_state.copyWith(
        flow: PurchaseFlowStatus.purchasing,
        activeProductId: productId,
        clearError: true));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();
    b.entitlement.value = Entitlement(
      isPremium: true,
      productId: productId,
      purchasedAt: now,
      lastVerifiedAt: now,
      expiresAt: productId == ProductIds.lifetime
          ? null
          : now.add(productId == ProductIds.yearly
              ? const Duration(days: 365)
              : const Duration(days: 31)),
    );
    _emit(_state.copyWith(
        flow: PurchaseFlowStatus.purchased,
        entitlement: b.entitlement.value,
        clearActive: true));
  }

  @override
  Future<void> restore() async {
    if (!b.storeAvailable) throw const BillingUnavailableException();
    _emit(_state.copyWith(flow: PurchaseFlowStatus.idle));
  }
}

// ---------------------------------------------------------------------------
// Reports + profiles
// ---------------------------------------------------------------------------

class FakeReportsService implements ReportsService {
  FakeReportsService(this.b);
  final FakeBackend b;

  Stream<T> _live<T>(T Function() build) async* {
    yield build();
    yield* b.watchTick.stream.map((_) => build());
  }

  @override
  Stream<WatchReport> watchReport({int days = 7, String? profileId}) =>
      _live(() {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final from = today.subtract(Duration(days: days - 1));
        final events = b.watchEvents.where((e) =>
            !e.at.isBefore(from) &&
            (profileId == null || e.profileId == profileId));
        final perDay = <DateTime, int>{};
        final perCat = <String, int>{};
        final perVideo = <String, (int, int)>{};
        var total = 0;
        for (final e in events) {
          final d = DateTime(e.at.year, e.at.month, e.at.day);
          perDay[d] = (perDay[d] ?? 0) + e.watchedMs;
          final v = b.videos.value[e.videoId];
          final cat = v?.categoryId ?? 'educational';
          perCat[cat] = (perCat[cat] ?? 0) + e.watchedMs;
          final pv = perVideo[e.videoId] ?? (0, 0);
          perVideo[e.videoId] = (pv.$1 + e.watchedMs, pv.$2 + (e.completed ? 1 : 0));
          total += e.watchedMs;
        }
        final catNames = {for (final c in b.categories.value) c.id: c.name};
        return WatchReport(
          from: from,
          to: now,
          days: [
            for (var i = 0; i < days; i++)
              DailyWatch(
                  day: from.add(Duration(days: i)),
                  watchedMs: perDay[from.add(Duration(days: i))] ?? 0),
          ],
          byCategory: (perCat.entries
                  .map((e) => CategoryWatch(
                      categoryId: e.key,
                      categoryName: catNames[e.key] ?? e.key,
                      watchedMs: e.value))
                  .toList()
                ..sort((a, c) => c.watchedMs.compareTo(a.watchedMs))),
          topVideos: (perVideo.entries
                  .map((e) => VideoWatch(
                      videoId: e.key,
                      title: b.videos.value[e.key]?.title ?? 'Deleted video',
                      watchedMs: e.value.$1,
                      plays: e.value.$2,
                      thumbnailPath: b.videos.value[e.key]?.thumbnailPath))
                  .toList()
                ..sort((a, c) => c.watchedMs.compareTo(a.watchedMs)))
              .take(10)
              .toList(),
          totalWatchedMs: total,
          sessionCount: b.sessionsStarted,
        );
      });

  @override
  Stream<Duration> watchTodayTotal({String? profileId}) => _live(() {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final ms = b.watchEvents
            .where((e) =>
                !e.at.isBefore(today) &&
                (profileId == null || e.profileId == profileId))
            .fold<int>(0, (a, e) => a + e.watchedMs);
        return Duration(milliseconds: ms);
      });
}

class FakeProfilesService implements ProfilesService {
  FakeProfilesService(this.b);
  final FakeBackend b;

  @override
  Stream<List<ChildProfile>> watchProfiles() => b.profiles.stream;

  @override
  Stream<ChildProfile> watchActive() => b.settings.stream.map((s) =>
      b.profiles.value.firstWhere((p) => p.id == s.activeProfileId,
          orElse: () => b.profiles.value.first));

  @override
  Future<ChildProfile> create(
      {required String name, String avatarKey = 'fox'}) async {
    final max = b.isPremium
        ? FreeTierLimits.premiumMaxChildProfiles
        : FreeTierLimits.maxChildProfiles;
    if (b.profiles.value.length >= max) {
      if (!b.isPremium) {
        throw const PremiumRequiredException(PremiumFeature.childProfiles);
      }
      throw ValidationException('You can have up to $max profiles.');
    }
    if (name.trim().isEmpty) throw const ValidationException('Add a name.');
    final p = ChildProfile(
        id: b.newId('child'),
        name: name.trim(),
        avatarKey: avatarKey,
        createdAt: DateTime.now());
    b.profiles.value = [...b.profiles.value, p];
    return p;
  }

  @override
  Future<ChildProfile> update(String id, {String? name, String? avatarKey}) async {
    final p = b.profiles.value.firstWhere((p) => p.id == id,
        orElse: () => throw const NotFoundException('Profile'));
    if (name != null && name.trim().isEmpty) {
      throw const ValidationException('Add a name.');
    }
    final next = ChildProfile(
        id: p.id,
        name: name?.trim() ?? p.name,
        avatarKey: avatarKey ?? p.avatarKey,
        createdAt: p.createdAt,
        isDefault: p.isDefault);
    b.profiles.value = [for (final x in b.profiles.value) x.id == id ? next : x];
    return next;
  }

  @override
  Future<void> delete(String id) async {
    final p = b.profiles.value.where((p) => p.id == id).firstOrNull;
    if (p == null || p.isDefault) return;
    b.profiles.value = b.profiles.value.where((x) => x.id != id).toList();
    if (b.settings.value.activeProfileId == id) {
      b.settings.value = b.settings.value
          .copyWith(activeProfileId: ParentSettings.defaultProfileId);
    }
  }

  @override
  Future<void> setActive(String id) async {
    if (!b.profiles.value.any((p) => p.id == id)) {
      throw const NotFoundException('Profile');
    }
    b.settings.value = b.settings.value.copyWith(activeProfileId: id);
  }
}
