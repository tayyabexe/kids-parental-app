import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables.dart';

part 'video_dao.g.dart';

@DriftAccessor(tables: [Videos, PlaybackHistory, RecommendationMetrics])
class VideoDao extends DatabaseAccessor<AppDatabase> with _$VideoDaoMixin {
  VideoDao(super.db);

  Future<List<Video>> getAllVideos() => select(videos).get();

  Stream<List<Video>> watchAllVideos() => select(videos).watch();

  Future<List<Video>> getApprovedDownloadedVideos() =>
      (select(videos)
            ..where((v) =>
                v.isParentApproved.equals(true) &
                v.downloadStatus.equals('completed')))
          .get();

  Stream<List<Video>> watchApprovedDownloadedVideos() =>
      (select(videos)
            ..where((v) =>
                v.isParentApproved.equals(true) &
                v.downloadStatus.equals('completed')))
          .watch();

  Future<List<Video>> getVideosByCategory(String categoryId) {
    if (categoryId == 'favorites') {
      return (select(videos)
            ..where((v) =>
                v.isParentApproved.equals(true) &
                v.downloadStatus.equals('completed') &
                v.isFavorite.equals(true)))
          .get();
    }
    return (select(videos)
          ..where((v) =>
              v.isParentApproved.equals(true) &
              v.downloadStatus.equals('completed') &
              v.categoryId.equals(categoryId)))
        .get();
  }

  Future<Video?> getVideoById(String id) =>
      (select(videos)..where((v) => v.id.equals(id))).getSingleOrNull();

  Future<Video?> getVideoBySourceUrl(String sourceUrl) =>
      (select(videos)..where((v) => v.sourceUrl.equals(sourceUrl))).getSingleOrNull();

  Future<int> insertVideo(VideosCompanion video) => into(videos).insert(video);

  Future<bool> updateVideo(Video video) => update(videos).replace(video);

  Future<int> deleteVideo(String id) async {
    await (delete(playbackHistory)..where((p) => p.videoId.equals(id))).go();
    await (delete(attachedDatabase.downloadTasks)
          ..where((t) => t.videoId.equals(id)))
        .go();
    await (delete(recommendationMetrics)..where((r) => r.videoId.equals(id))).go();
    return (delete(videos)..where((v) => v.id.equals(id))).go();
  }

  Future<void> updateDownloadStatus(String id, String status, {String? localFilePath, String? thumbnailPath, int? fileSize}) async {
    final companion = VideosCompanion(
      downloadStatus: Value(status),
      localFilePath: localFilePath != null ? Value(localFilePath) : const Value.absent(),
      thumbnailPath: thumbnailPath != null ? Value(thumbnailPath) : const Value.absent(),
      fileSizeBytes: fileSize != null ? Value(BigInt.from(fileSize)) : const Value.absent(),
    );
    await (update(videos)..where((v) => v.id.equals(id))).write(companion);
  }

  Future<void> recordWatchProgress({
    required String videoId,
    required int positionMs,
    required int durationMs,
    required bool completed,
    String profileId = 'default',
  }) async {
    // 1. Update Video table metrics
    final video = await getVideoById(videoId);
    if (video != null) {
      final newWatchCount = completed ? video.watchCount + 1 : video.watchCount;
      await (update(videos)..where((v) => v.id.equals(videoId))).write(
        VideosCompanion(
          watchCount: Value(newWatchCount),
          lastWatchedAt: Value(DateTime.now()),
        ),
      );
    }

    // 2. Upsert PlaybackHistory
    final historyEntry = PlaybackHistoryCompanion(
      id: Value(historyId(profileId, videoId)),
      videoId: Value(videoId),
      profileId: Value(profileId),
      positionMs: Value(BigInt.from(positionMs)),
      durationMs: Value(BigInt.from(durationMs)),
      completed: Value(completed),
      updatedAt: Value(DateTime.now()),
    );
    await into(playbackHistory).insertOnConflictUpdate(historyEntry);

    // 3. Upsert RecommendationMetrics
    final completionPct = durationMs > 0 ? (positionMs / durationMs).clamp(0.0, 1.0) : 0.0;
    final currentMetric = await (select(recommendationMetrics)..where((r) => r.videoId.equals(videoId))).getSingleOrNull();
    final newFrequency = (currentMetric?.viewFrequency ?? 0) + 1;

    final metricCompanion = RecommendationMetricsCompanion(
      videoId: Value(videoId),
      completionPercentage: Value(completionPct),
      viewFrequency: Value(newFrequency),
    );
    await into(recommendationMetrics).insertOnConflictUpdate(metricCompanion);
  }

  /// Row id of a profile's progress for a video.
  static String historyId(String profileId, String videoId) =>
      '$profileId::$videoId';

  Future<List<PlaybackHistoryData>> getContinueWatchingHistory(
          {String profileId = 'default'}) =>
      (select(playbackHistory)
            ..where((p) =>
                p.completed.equals(false) & p.profileId.equals(profileId))
            ..orderBy([(p) => OrderingTerm.desc(p.updatedAt)]))
          .get();
}

