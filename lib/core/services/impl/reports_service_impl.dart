import 'dart:async';

import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../models/reports.dart';
import '../reports_service.dart';

/// Real [ReportsService]: aggregates WatchEvents and KidsSessions (real
/// local data only).
class ReportsServiceImpl implements ReportsService {
  ReportsServiceImpl(this._db, {DateTime Function()? clock})
      : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  Stream<T> _live<T>(Future<T> Function() build) async* {
    yield await build();
    yield* _db
        .tableUpdates(TableUpdateQuery.onAllTables(
            [_db.watchEvents, _db.kidsSessions, _db.videos, _db.categories]))
        .asyncMap((_) => build());
  }

  static DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

  Future<WatchReport> build({int days = 7, String? profileId}) async {
    final n = days.clamp(1, 366);
    final now = _now();
    final from = _day(now).subtract(Duration(days: n - 1));
    final q = _db.select(_db.watchEvents)
      ..where((e) => e.watchedAt.isBiggerOrEqualValue(from));
    if (profileId != null) q.where((e) => e.profileId.equals(profileId));
    final events = await q.get();

    final perDay = <DateTime, int>{};
    final perCat = <String, int>{};
    final perVideo = <String, ({int ms, int plays, String title})>{};
    var total = 0;
    for (final e in events) {
      final d = _day(e.watchedAt);
      perDay[d] = (perDay[d] ?? 0) + e.watchedMs;
      perCat[e.categoryId] = (perCat[e.categoryId] ?? 0) + e.watchedMs;
      final pv = perVideo[e.videoId];
      perVideo[e.videoId] = (
        ms: (pv?.ms ?? 0) + e.watchedMs,
        plays: (pv?.plays ?? 0) + (e.completed ? 1 : 0),
        title: e.videoTitle,
      );
      total += e.watchedMs;
    }

    final catNames = {
      for (final c in await _db.categoryDao.getAllCategories()) c.id: c.name
    };
    final videos = {
      for (final v in await (_db.select(_db.videos)
            ..where((v) => v.id.isIn(perVideo.keys)))
          .get())
        v.id: v
    };

    final sq = _db.select(_db.kidsSessions)
      ..where((s) => s.startedAt.isBiggerOrEqualValue(from));
    if (profileId != null) sq.where((s) => s.profileId.equals(profileId));
    final sessions = (await sq.get()).length;

    final byCategory = perCat.entries
        .where((e) => e.value > 0)
        .map((e) => CategoryWatch(
            categoryId: e.key,
            categoryName: catNames[e.key] ?? 'Other',
            watchedMs: e.value))
        .toList()
      ..sort((a, b) => b.watchedMs.compareTo(a.watchedMs));
    final top = perVideo.entries
        .map((e) => VideoWatch(
              videoId: e.key,
              title: videos[e.key]?.title ?? e.value.title,
              watchedMs: e.value.ms,
              plays: e.value.plays,
              thumbnailPath: videos[e.key]?.thumbnailPath,
            ))
        .toList()
      ..sort((a, b) {
        final c = b.watchedMs.compareTo(a.watchedMs);
        return c != 0 ? c : b.plays.compareTo(a.plays);
      });

    return WatchReport(
      from: from,
      to: now,
      days: [
        for (var i = 0; i < n; i++)
          DailyWatch(
              day: DateTime(from.year, from.month, from.day + i),
              watchedMs: perDay[DateTime(from.year, from.month, from.day + i)] ?? 0),
      ],
      byCategory: byCategory,
      topVideos: top.take(10).toList(),
      totalWatchedMs: total,
      sessionCount: sessions,
    );
  }

  @override
  Stream<WatchReport> watchReport({int days = 7, String? profileId}) =>
      _live(() => build(days: days, profileId: profileId));

  @override
  Stream<Duration> watchTodayTotal({String? profileId}) => _live(() async {
        final r = await build(days: 1, profileId: profileId);
        return Duration(milliseconds: r.totalWatchedMs);
      });
}
