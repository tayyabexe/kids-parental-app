import 'models/storage_stats.dart';
import 'models/url_check_result.dart';
import 'models/video_item.dart';

/// Result of the startup scan (DATA-04).
class IntegrityReport {
  const IntegrityReport({
    required this.checked,
    required this.missingVideoIds,
    required this.orphanFilesDeleted,
  });
  final int checked;

  /// Videos now marked [VideoStatus.missing].
  final List<String> missingVideoIds;

  /// Files on disk with no database row that were removed.
  final int orphanFilesDeleted;
}

/// How many more videos may be saved on the current tier.
class VideoQuota {
  const VideoQuota({required this.used, required this.limit});
  final int used;

  /// Null = unlimited (Premium).
  final int? limit;
  bool get canAdd => limit == null || used < limit!;
  int? get remaining => limit == null ? null : (limit! - used).clamp(0, limit!);
}

/// Library management for the parent area (CONT-01..05, DATA-04).
abstract interface class ContentService {
  /// All videos (any status), newest first. Parent library screen.
  Stream<List<VideoItem>> watchLibrary();

  /// One video, or null when deleted.
  Stream<VideoItem?> watchVideo(String videoId);

  Future<VideoItem?> getVideo(String videoId);

  /// Categories in sort order, including the virtual "favorites".
  Stream<List<CategoryInfo>> watchCategories();

  /// Validates [rawUrl] and probes it over the network (HEAD, falling back
  /// to a 1-byte ranged GET). Never throws; every outcome is a
  /// [UrlCheckResult]. Typical time: under 10 s (timeout 15 s).
  Future<UrlCheckResult> checkUrl(String rawUrl);

  /// Saves a checked link: creates the video row (status queued) and starts
  /// the background download. Returns the new video.
  ///
  /// Throws `FreeLimitReachedException`, `InsufficientStorageException`.
  Future<VideoItem> addFromUrl(
    UrlCheckDirectMedia checked, {
    String? title,
    String categoryId = 'educational',
  });

  /// Opens the system file picker (videos only, no storage permission),
  /// copies each picked file into app-private storage, reads its duration
  /// and makes a thumbnail. Returns the imported videos (empty if the parent
  /// cancelled). Throws `FreeLimitReachedException` if the pick would exceed
  /// the free tier (nothing is imported in that case).
  Future<List<VideoItem>> importFromDevice({
    String categoryId = 'educational',
    bool allowMultiple = true,
  });

  /// Title, category, favourite, approval (CONT-04/05).
  /// Throws `ValidationException` for an empty title or unknown category.
  Future<VideoItem> updateMetadata(String videoId, VideoMetadataUpdate update);

  /// Picks an image with the system picker and uses it as the thumbnail.
  /// Returns the updated video (unchanged if the parent cancelled).
  Future<VideoItem> pickThumbnail(String videoId);

  /// Grabs a new frame from the video file. [atFraction] 0..1 of duration.
  Future<VideoItem> regenerateThumbnail(String videoId, {double atFraction = 0.1});

  /// Cancels any download, deletes the file, thumbnail and all rows
  /// (history, metrics, task). DATA-04.
  Future<void> deleteVideo(String videoId);

  /// Startup scan: marks videos whose file is gone as missing, restores ones
  /// whose file came back, removes orphan files. Safe to call repeatedly.
  Future<IntegrityReport> runIntegrityScan();

  /// Current tier's video quota.
  Future<VideoQuota> quota();

  /// Live storage numbers for the dashboard.
  Stream<StorageStats> watchStorageStats();

  /// Premium: adds a custom category. Throws `PremiumRequiredException`.
  Future<CategoryInfo> createCategory(String name, {String iconName = 'star_rounded'});

  /// Premium: renames a custom category. Default ones are not renamable.
  Future<void> renameCategory(String categoryId, String name);

  /// Premium: deletes a custom category; its videos move to Educational.
  Future<void> deleteCategory(String categoryId);
}
