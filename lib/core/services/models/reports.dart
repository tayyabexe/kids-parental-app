import 'package:flutter/foundation.dart';

@immutable
class DailyWatch {
  const DailyWatch({required this.day, required this.watchedMs});

  /// Local midnight of the day.
  final DateTime day;
  final int watchedMs;
}

@immutable
class CategoryWatch {
  const CategoryWatch({
    required this.categoryId,
    required this.categoryName,
    required this.watchedMs,
  });
  final String categoryId;
  final String categoryName;
  final int watchedMs;
}

@immutable
class VideoWatch {
  const VideoWatch({
    required this.videoId,
    required this.title,
    required this.watchedMs,
    required this.plays,
    this.thumbnailPath,
  });
  final String videoId;
  final String title;
  final int watchedMs;
  final int plays;
  final String? thumbnailPath;
}

/// Watch-history report (Premium). Built only from real local data.
@immutable
class WatchReport {
  const WatchReport({
    required this.from,
    required this.to,
    required this.days,
    required this.byCategory,
    required this.topVideos,
    required this.totalWatchedMs,
    required this.sessionCount,
  });

  final DateTime from;
  final DateTime to;

  /// One entry per day in range, oldest first, zero-filled.
  final List<DailyWatch> days;

  /// Sorted by watched time, largest first.
  final List<CategoryWatch> byCategory;

  /// Up to 10 videos, most watched first.
  final List<VideoWatch> topVideos;
  final int totalWatchedMs;

  /// Kids Mode sessions started in the range.
  final int sessionCount;

  bool get isEmpty => totalWatchedMs == 0;
}
