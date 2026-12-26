import '../../../core/services/models/video_item.dart';

/// RECO-02 rule-based ranking over [VideoItem]s:
/// 1. recently downloaded, 2. most watched / completed, 3. parent
/// favourites, 4. categories the child watches most often.
class CatalogRanker {
  const CatalogRanker();

  /// Score for one video. [categoryFrequency] maps category id -> number of
  /// plays in that category for the active profile.
  double score(
    VideoItem v, {
    required DateTime now,
    Map<String, int> categoryFrequency = const {},
  }) {
    var s = 10.0;
    if (v.isFavorite) s += 25;
    if (v.watchCount > 0) s += (v.watchCount * 5.0).clamp(0, 30);
    final ageDays = now.difference(v.createdAt).inHours / 24.0;
    if (ageDays <= 7) s += (7 - ageDays).clamp(0, 7) * 3;
    if (categoryFrequency.isNotEmpty) {
      final maxFreq = categoryFrequency.values.fold<int>(0, (a, b) => a > b ? a : b);
      final f = categoryFrequency[v.categoryId] ?? 0;
      if (maxFreq > 0) s += 20.0 * f / maxFreq;
    }
    return s;
  }

  /// Sorted best first; ties broken by newest, then title.
  List<VideoItem> rank(
    Iterable<VideoItem> videos, {
    DateTime? now,
    Map<String, int> categoryFrequency = const {},
  }) {
    final t = now ?? DateTime.now();
    final scored = videos
        .map((v) => (v, score(v, now: t, categoryFrequency: categoryFrequency)))
        .toList()
      ..sort((a, b) {
        final c = b.$2.compareTo(a.$2);
        if (c != 0) return c;
        final d = b.$1.createdAt.compareTo(a.$1.createdAt);
        if (d != 0) return d;
        return a.$1.title.compareTo(b.$1.title);
      });
    return [for (final e in scored) e.$1];
  }

  /// Builds the featured row: newest downloads and favourites first.
  List<VideoItem> featured(List<VideoItem> ranked, {DateTime? now, int limit = 5}) {
    final t = now ?? DateTime.now();
    final fresh = ranked
        .where((v) => v.isFavorite || t.difference(v.createdAt).inDays <= 7)
        .toList();
    final pool = fresh.isNotEmpty ? fresh : ranked;
    return pool.take(limit).toList();
  }

  /// Partly watched (5%..95%), most recently watched first.
  List<VideoItem> continueWatching(Iterable<VideoItem> videos, {int limit = 10}) {
    final list = videos
        .where((v) =>
            v.durationMs > 0 &&
            v.progressFraction >= 0.05 &&
            v.progressFraction <= 0.95 &&
            v.lastWatchedAt != null)
        .toList()
      ..sort((a, b) => b.lastWatchedAt!.compareTo(a.lastWatchedAt!));
    return list.take(limit).toList();
  }
}
