import 'package:drift/drift.dart';

import '../../../features/recommendations/domain/catalog_ranker.dart';
import '../../database/app_database.dart';
import '../../database/daos/video_dao.dart';
import '../models/video_item.dart';
import '../playback_service.dart';
import 'mappers.dart';

/// Resolves the child profile whose progress is being recorded.
typedef ProfileResolver = Future<String> Function();

/// [PlaybackService] on Drift: per-profile progress (DATA-03), watch events
/// for reports, recommendation metrics and autoplay-next (PLAY-04).
class PlaybackServiceImpl implements PlaybackService {
  PlaybackServiceImpl(this._db, this._profile,
      {this._ranker = const CatalogRanker(), DateTime Function()? clock})
      : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final ProfileResolver _profile;
  final CatalogRanker _ranker;
  final DateTime Function() _now;

  /// Progress above this counts as finished (restart from 0 next time).
  static const double finishedFraction = 0.95;

  Future<PlaybackHistoryData?> _history(String profileId, String videoId) =>
      (_db.select(_db.playbackHistory)
            ..where((h) => h.id.equals(VideoDao.historyId(profileId, videoId))))
          .getSingleOrNull();

  @override
  Future<int> resumePositionMs(String videoId) async {
    final h = await _history(await _profile(), videoId);
    if (h == null || h.completed) return 0;
    final pos = h.positionMs.toInt();
    final dur = h.durationMs.toInt();
    if (dur > 0 && pos / dur > finishedFraction) return 0;
    return pos < 0 ? 0 : pos;
  }

  @override
  Future<void> saveProgress(String videoId,
      {required int positionMs,
      required int durationMs,
      Duration watchedDelta = Duration.zero}) async {
    final video = await _db.videoDao.getVideoById(videoId);
    if (video == null) return;
    final profileId = await _profile();
    final now = _now();
    final pos = positionMs < 0 ? 0 : positionMs;
    await _db.transaction(() async {
      await _db.into(_db.playbackHistory).insertOnConflictUpdate(
            PlaybackHistoryCompanion.insert(
              id: VideoDao.historyId(profileId, videoId),
              videoId: videoId,
              profileId: Value(profileId),
              positionMs: Value(BigInt.from(pos)),
              durationMs: Value(BigInt.from(durationMs > 0 ? durationMs : 0)),
              completed: const Value(false),
              updatedAt: Value(now),
            ),
          );
      await (_db.update(_db.videos)..where((v) => v.id.equals(videoId))).write(
        VideosCompanion(
          lastWatchedAt: Value(now),
          durationMs: video.durationMs.toInt() <= 0 && durationMs > 0
              ? Value(BigInt.from(durationMs))
              : const Value.absent(),
        ),
      );
      final ms = watchedDelta.inMilliseconds;
      // Ignore impossible chunks (e.g. a paused clock jump).
      if (ms > 0 && ms <= 10 * 60 * 1000) {
        await _db.into(_db.watchEvents).insert(WatchEventsCompanion.insert(
              videoId: videoId,
              profileId: profileId,
              categoryId: video.categoryId,
              videoTitle: video.title,
              watchedAt: now,
              watchedMs: ms,
            ));
      }
      if (durationMs > 0) {
        await _upsertMetrics(videoId,
            completion: (pos / durationMs).clamp(0.0, 1.0), addView: false);
      }
    });
  }

  @override
  Future<void> markCompleted(String videoId, {required int durationMs}) async {
    final video = await _db.videoDao.getVideoById(videoId);
    if (video == null) return;
    final profileId = await _profile();
    final now = _now();
    await _db.transaction(() async {
      await _db.into(_db.playbackHistory).insertOnConflictUpdate(
            PlaybackHistoryCompanion.insert(
              id: VideoDao.historyId(profileId, videoId),
              videoId: videoId,
              profileId: Value(profileId),
              positionMs: Value(BigInt.from(durationMs)),
              durationMs: Value(BigInt.from(durationMs)),
              completed: const Value(true),
              updatedAt: Value(now),
            ),
          );
      await (_db.update(_db.videos)..where((v) => v.id.equals(videoId))).write(
        VideosCompanion(
          watchCount: Value(video.watchCount + 1),
          lastWatchedAt: Value(now),
        ),
      );
      await _db.into(_db.watchEvents).insert(WatchEventsCompanion.insert(
            videoId: videoId,
            profileId: profileId,
            categoryId: video.categoryId,
            videoTitle: video.title,
            watchedAt: now,
            watchedMs: 0,
            completed: const Value(true),
          ));
      await _upsertMetrics(videoId, completion: 1.0, addView: true);
    });
  }

  Future<void> _upsertMetrics(String videoId,
      {required double completion, required bool addView}) async {
    final m = await (_db.select(_db.recommendationMetrics)
          ..where((r) => r.videoId.equals(videoId)))
        .getSingleOrNull();
    await _db.into(_db.recommendationMetrics).insertOnConflictUpdate(
          RecommendationMetricsCompanion(
            videoId: Value(videoId),
            completionPercentage: Value(completion),
            viewFrequency: Value((m?.viewFrequency ?? 0) + (addView ? 1 : 0)),
          ),
        );
  }

  @override
  Future<VideoItem?> nextInCategory(String videoId) async {
    final current = await _db.videoDao.getVideoById(videoId);
    if (current == null) return null;
    final rows = await (_db.select(_db.videos)
          ..where((v) =>
              v.categoryId.equals(current.categoryId) &
              v.id.equals(videoId).not() &
              v.isParentApproved.equals(true) &
              v.downloadStatus.equals(VideoDbStatus.ready) &
              v.localFilePath.isNotNull()))
        .get();
    if (rows.isEmpty) return null;
    final profileId = await _profile();
    final histories = {
      for (final h in await (_db.select(_db.playbackHistory)
            ..where((h) => h.profileId.equals(profileId)))
          .get())
        h.videoId: h
    };
    final items = rows.map((r) => videoFromRow(r, history: histories[r.id]));
    final ranked = _ranker.rank(items, now: _now());
    // Prefer something not finished yet.
    return ranked.firstWhere(
        (v) => !(histories[v.id]?.completed ?? false),
        orElse: () => ranked.first);
  }
}
