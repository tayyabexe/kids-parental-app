import 'dart:async';

import '../models/billing.dart';
import '../models/child_profile.dart';
import '../models/download_item.dart';
import '../models/parent_settings.dart';
import '../models/session_state.dart';
import '../models/video_item.dart';
import 'fake_value.dart';

/// One recorded chunk of watch time (feeds fake reports).
class FakeWatchEvent {
  FakeWatchEvent({
    required this.videoId,
    required this.profileId,
    required this.at,
    required this.watchedMs,
    this.completed = false,
  });
  final String videoId;
  final String profileId;
  final DateTime at;
  final int watchedMs;
  final bool completed;
}

/// Shared in-memory state behind every fake service, so adding a video in
/// the fake content service shows up in fake downloads, catalog and stats.
class FakeBackend {
  FakeBackend({
    this.downloadTick = const Duration(milliseconds: 200),
    this.fakeFileBytes = 48 * 1024 * 1024,
    this.storeAvailable = true,
    bool premium = false,
    this.freeBytes = 24 * 1024 * 1024 * 1024,
    this.totalBytes = 64 * 1024 * 1024 * 1024,
  }) : entitlement = FakeValue(premium
            ? Entitlement(
                isPremium: true,
                productId: ProductIds.lifetime,
                purchasedAt: DateTime(2026, 1, 1),
                lastVerifiedAt: DateTime(2026, 1, 1))
            : Entitlement.free);

  /// A backend with a handful of ready videos, history and a profile.
  factory FakeBackend.seeded({bool premium = false}) {
    final b = FakeBackend(premium: premium);
    final now = DateTime.now();
    final samples = [
      ('Counting with Penguins', 'educational', true, 3),
      ('Jungle Friends', 'animals', false, 5),
      ('Space Rocket Race', 'adventure', true, 1),
      ('Silly Socks Song', 'comedy', false, 0),
      ('Alphabet Train', 'educational', false, 2),
      ('Ocean Explorers', 'adventure', false, 0),
    ];
    for (var i = 0; i < samples.length; i++) {
      final (title, cat, fav, watched) = samples[i];
      final id = 'demo_$i';
      b.videos.value = {
        ...b.videos.value,
        id: VideoItem(
          id: id,
          title: title,
          categoryId: cat,
          sourceKind: VideoSourceKind.url,
          status: VideoStatus.ready,
          createdAt: now.subtract(Duration(days: i * 2)),
          sourceUrl: 'https://example.com/$id.mp4',
          localFilePath: '/fake/videos/$id.mp4',
          mimeType: 'video/mp4',
          durationMs: (4 + i) * 60 * 1000,
          sizeBytes: (30 + i * 10) * 1024 * 1024,
          isFavorite: fav,
          watchCount: watched,
          lastWatchedAt: watched > 0 ? now.subtract(Duration(hours: i)) : null,
          lastPositionMs: i == 1 ? 2 * 60 * 1000 : (i == 4 ? 60 * 1000 : 0),
        ),
      };
      for (var d = 0; d < watched; d++) {
        b.watchEvents.add(FakeWatchEvent(
          videoId: id,
          profileId: ParentSettings.defaultProfileId,
          at: now.subtract(Duration(days: d, hours: i)),
          watchedMs: (3 + i) * 60 * 1000,
          completed: true,
        ));
      }
    }
    b.sessionsStarted = 4;
    return b;
  }

  final Duration downloadTick;
  final int fakeFileBytes;
  bool storeAvailable;
  int freeBytes;
  int totalBytes;

  final FakeValue<Map<String, VideoItem>> videos = FakeValue({});
  final FakeValue<List<CategoryInfo>> categories = FakeValue(const [
    CategoryInfo(id: 'educational', name: 'Educational', iconName: 'school_rounded', sortOrder: 1, isDefault: true),
    CategoryInfo(id: 'animals', name: 'Animals', iconName: 'pets_rounded', sortOrder: 2, isDefault: true),
    CategoryInfo(id: 'adventure', name: 'Adventure', iconName: 'explore_rounded', sortOrder: 3, isDefault: true),
    CategoryInfo(id: 'comedy', name: 'Comedy', iconName: 'sentiment_very_satisfied_rounded', sortOrder: 4, isDefault: true),
    CategoryInfo(id: 'favorites', name: 'Favorites', iconName: 'favorite_rounded', sortOrder: 5, isDefault: true),
  ]);
  final FakeValue<Map<String, DownloadItem>> downloads = FakeValue({});
  final FakeValue<ParentSettings> settings = FakeValue(const ParentSettings());
  final FakeValue<List<ChildProfile>> profiles = FakeValue([
    ChildProfile(
      id: ParentSettings.defaultProfileId,
      name: 'My child',
      avatarKey: 'fox',
      createdAt: DateTime(2026, 1, 1),
      isDefault: true,
    ),
  ]);
  final FakeValue<Entitlement> entitlement;
  final FakeValue<SessionState> session = FakeValue(const SessionInactive());
  final FakeValue<double> mediaVolume = FakeValue(0.6);
  final StreamController<void> watchTick = StreamController<void>.broadcast();
  final List<FakeWatchEvent> watchEvents = [];
  int sessionsStarted = 0;

  final Map<String, Timer> _timers = {};
  int _idCounter = 0;

  String newId(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}';

  bool get isPremium => entitlement.value.isPremium;

  void putVideo(VideoItem v) => videos.value = {...videos.value, v.id: v};
  void removeVideo(String id) =>
      videos.value = Map.of(videos.value)..remove(id);
  void putDownload(DownloadItem d) =>
      downloads.value = {...downloads.value, d.taskId: d};

  void setTimer(String key, Timer t) {
    _timers.remove(key)?.cancel();
    _timers[key] = t;
  }

  void cancelTimer(String key) => _timers.remove(key)?.cancel();

  /// Cancels every timer. Called when the provider scope is disposed.
  void dispose() {
    for (final t in _timers.values) {
      t.cancel();
    }
    _timers.clear();
  }
}
