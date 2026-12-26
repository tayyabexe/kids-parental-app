import 'models/video_item.dart';

/// Playback progress and autoplay (DATA-03, PLAY-04). Scoped to the active
/// child profile.
abstract interface class PlaybackService {
  /// Position to resume from, in ms. 0 when never watched or when it was
  /// finished (>95%).
  Future<int> resumePositionMs(String videoId);

  /// Call every ~5 s while playing and on pause / exit. [watchedDelta] is
  /// real watch time since the last call (feeds the reports).
  Future<void> saveProgress(
    String videoId, {
    required int positionMs,
    required int durationMs,
    Duration watchedDelta = Duration.zero,
  });

  /// Call when the video reaches the end. Increments watch count.
  Future<void> markCompleted(String videoId, {required int durationMs});

  /// The next playable video in the same category (ranked), or null.
  /// Only call when `ParentSettings.autoplayNext` is on.
  Future<VideoItem?> nextInCategory(String videoId);
}
