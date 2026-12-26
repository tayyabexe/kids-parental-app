import 'dart:async';

import 'package:drift/drift.dart';

import '../../../features/recommendations/domain/catalog_ranker.dart';
import '../../database/app_database.dart';
import '../catalog_service.dart';
import '../models/kids_catalog.dart';
import '../models/video_item.dart';
import 'mappers.dart';
import 'stream_utils.dart';

/// [CatalogService] on Drift. Only approved, fully downloaded videos with a
/// file path reach the kids area (CONT-05); missing files are flagged by the
/// startup scan and drop out automatically.
class CatalogServiceImpl implements CatalogService {
  CatalogServiceImpl(this._db, this._activeProfile,
      {this._ranker = const CatalogRanker(), DateTime Function()? clock})
      : _now = clock ?? DateTime.now;

  final AppDatabase _db;

  /// Emits the active profile id (from settings).
  final Stream<String> Function() _activeProfile;
  final CatalogRanker _ranker;
  final DateTime Function() _now;

  Stream<void> _changes() async* {
    yield null;
    yield* _db.tableUpdates(TableUpdateQuery.onAllTables([
      _db.videos,
      _db.playbackHistory,
      _db.categories,
      _db.watchEvents,
    ]));
  }

  Stream<String> _profile(String? profileId) =>
      profileId != null ? Stream.value(profileId) : _activeProfile().distinct();

  /// Builds the catalog for [profileId] from the current tables.
  Future<KidsCatalog> build(String profileId) async {
    final rows = await (_db.select(_db.videos)
          ..where((v) =>
              v.isParentApproved.equals(true) &
              v.downloadStatus.equals(VideoDbStatus.ready) &
              v.localFilePath.isNotNull()))
        .get();
    final histories = {
      for (final h in await (_db.select(_db.playbackHistory)
            ..where((h) => h.profileId.equals(profileId)))
          .get())
        h.videoId: h
    };
    final playable = [
      for (final r in rows) videoFromRow(r, history: histories[r.id])
    ];

    // RECO-02 rule 4: categories this child watches most.
    final count = _db.watchEvents.id.count();
    final freqRows = await (_db.selectOnly(_db.watchEvents)
          ..addColumns([_db.watchEvents.categoryId, count])
          ..where(_db.watchEvents.profileId.equals(profileId))
          ..groupBy([_db.watchEvents.categoryId]))
        .get();
    final freq = {
      for (final r in freqRows)
        r.read(_db.watchEvents.categoryId)!: r.read(count) ?? 0
    };

    final now = _now();
    final ranked = _ranker.rank(playable, now: now, categoryFrequency: freq);
    final categories = (await _db.categoryDao.getAllCategories())
        .map(categoryFromRow)
        .toList();
    final shelves = <CategoryShelf>[
      for (final c in categories)
        if (!c.isFavorites)
          if (ranked.where((v) => v.categoryId == c.id).toList()
              case final vids when vids.isNotEmpty)
            CategoryShelf(category: c, videos: vids),
    ];
    return KidsCatalog(
      profileId: profileId,
      featured: _ranker.featured(ranked, now: now),
      continueWatching: _ranker.continueWatching(playable),
      shelves: shelves,
      favorites: ranked.where((v) => v.isFavorite).toList(),
      all: ranked,
    );
  }

  @override
  Stream<KidsCatalog> watchCatalog({String? profileId}) =>
      _profile(profileId).switchMap(
          (id) => _changes().asyncMap((_) => build(id)));

  @override
  Stream<List<VideoItem>> watchCategory(String categoryId,
          {String? profileId}) =>
      watchCatalog(profileId: profileId).map((c) =>
          categoryId == CategoryInfo.favoritesCategoryId
              ? c.favorites
              : c.all.where((v) => v.categoryId == categoryId).toList());
}
