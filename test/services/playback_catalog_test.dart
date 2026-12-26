import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/database/app_database.dart';
import 'package:kids_cartoon_hub/core/services/impl/catalog_service_impl.dart';
import 'package:kids_cartoon_hub/core/services/impl/playback_service_impl.dart';
import 'package:kids_cartoon_hub/features/recommendations/domain/catalog_ranker.dart';
import 'package:kids_cartoon_hub/core/services/models/video_item.dart';

void main() {
  late AppDatabase db;
  late PlaybackServiceImpl playback;
  late CatalogServiceImpl catalog;
  var profile = 'default';
  final now = DateTime(2026, 12, 26, 12);

  Future<void> addVideo(String id, String cat,
      {bool fav = false,
      String status = 'completed',
      bool approved = true,
      int ageDays = 30,
      int watchCount = 0,
      String? path}) =>
      db.videoDao.insertVideo(VideosCompanion.insert(
        id: id,
        title: 'Title $id',
        sourceUrl: 'https://e.com/$id.mp4',
        sourceType: 'direct_mp4',
        categoryId: cat,
        downloadStatus: status,
        isParentApproved: Value(approved),
        isFavorite: Value(fav),
        watchCount: Value(watchCount),
        localFilePath: Value(path ?? '/v/$id.mp4'),
        durationMs: Value(BigInt.from(100000)),
        createdAt: Value(now.subtract(Duration(days: ageDays))),
      ));

  setUp(() {
    profile = 'default';
    db = AppDatabase(NativeDatabase.memory());
    playback = PlaybackServiceImpl(db, () async => profile, clock: () => now);
    catalog = CatalogServiceImpl(db, () => Stream.value(profile), clock: () => now);
  });
  tearDown(() => db.close());

  test('resume position, per profile, finished restarts at 0', () async {
    await addVideo('a', 'animals');
    expect(await playback.resumePositionMs('a'), 0);
    await playback.saveProgress('a', positionMs: 40000, durationMs: 100000,
        watchedDelta: const Duration(seconds: 5));
    expect(await playback.resumePositionMs('a'), 40000);
    profile = 'kid2';
    expect(await playback.resumePositionMs('a'), 0);
    profile = 'default';
    await playback.saveProgress('a', positionMs: 97000, durationMs: 100000);
    expect(await playback.resumePositionMs('a'), 0);
    await playback.markCompleted('a', durationMs: 100000);
    expect(await playback.resumePositionMs('a'), 0);
    final v = await db.videoDao.getVideoById('a');
    expect(v!.watchCount, 1);
    final events = await db.select(db.watchEvents).get();
    expect(events.where((e) => e.watchedMs == 5000), hasLength(1));
    expect(events.where((e) => e.completed), hasLength(1));
    final m = await db.select(db.recommendationMetrics).getSingle();
    expect(m.viewFrequency, 1);
    expect(m.completionPercentage, 1.0);
  });

  test('ignores impossible watch chunks', () async {
    await addVideo('a', 'animals');
    await playback.saveProgress('a', positionMs: 1, durationMs: 100000,
        watchedDelta: const Duration(hours: 3));
    expect(await db.select(db.watchEvents).get(), isEmpty);
  });

  test('next in category prefers unfinished, ranked videos', () async {
    await addVideo('a', 'animals');
    await addVideo('b', 'animals', fav: true);
    await addVideo('c', 'animals', watchCount: 2);
    await addVideo('d', 'comedy');
    await addVideo('e', 'animals', status: 'downloading', path: null);
    await playback.markCompleted('b', durationMs: 100000);
    final next = await playback.nextInCategory('a');
    expect(next!.id, 'c');
    expect(await playback.nextInCategory('d'), isNull);
  });

  test('catalog only shows playable videos, ranked, with shelves', () async {
    await addVideo('new', 'adventure', ageDays: 0);
    await addVideo('fav', 'animals', fav: true);
    await addVideo('old', 'animals');
    await addVideo('hidden', 'animals', approved: false);
    await addVideo('dl', 'comedy', status: 'downloading');
    await addVideo('gone', 'comedy', status: 'missing');
    final c = await catalog.watchCatalog().first;
    expect(c.all.map((v) => v.id).toSet(), {'new', 'fav', 'old'});
    expect(c.all.map((v) => v.id), ['fav', 'new', 'old']); // fav 35, new 31, old 10
    expect(c.favorites.single.id, 'fav');
    expect(c.shelves.map((s) => s.category.id), ['animals', 'adventure']);
    expect(c.featured.map((v) => v.id), containsAll(['new', 'fav']));
    expect(c.featured.map((v) => v.id), isNot(contains('old')));
  });

  test('continue watching and live updates', () async {
    await addVideo('a', 'animals');
    await addVideo('b', 'animals');
    final updates = <List<String>>[];
    final sub = catalog.watchCatalog().listen(
        (c) => updates.add(c.continueWatching.map((v) => v.id).toList()));
    await pumpEventQueue();
    await playback.saveProgress('b', positionMs: 30000, durationMs: 100000);
    await pumpEventQueue();
    expect(updates.last, ['b']);
    final c = await catalog.watchCatalog().first;
    expect(c.continueWatching.single.progressFraction, closeTo(0.3, 0.001));
    await sub.cancel();
  });

  test('category frequency boosts the most watched category (RECO-02)', () async {
    await addVideo('a', 'animals');
    await addVideo('c', 'comedy');
    for (var i = 0; i < 3; i++) {
      await playback.markCompleted('c', durationMs: 100000);
    }
    await db.customStatement("UPDATE videos SET watch_count = 0");
    final c = await catalog.watchCatalog().first;
    expect(c.all.first.id, 'c');
    final cats = await catalog.watchCategory(CategoryInfo.favoritesCategoryId).first;
    expect(cats, isEmpty);
  });

  test('CatalogRanker ordering rules', () {
    VideoItem v(String id, {bool fav = false, int watched = 0, int age = 30, String cat = 'x'}) =>
        VideoItem(id: id, title: id, categoryId: cat, sourceKind: VideoSourceKind.url,
            status: VideoStatus.ready, createdAt: now.subtract(Duration(days: age)),
            isFavorite: fav, watchCount: watched, localFilePath: '/p');
    const r = CatalogRanker();
    final ranked = r.rank([v('plain'), v('fav', fav: true), v('popular', watched: 3), v('fresh', age: 0)], now: now);
    expect(ranked.map((e) => e.id), ['fav', 'fresh', 'popular', 'plain']);
    final byCat = r.rank([v('a', cat: 'a'), v('b', cat: 'b')], now: now, categoryFrequency: {'b': 4, 'a': 1});
    expect(byCat.first.id, 'b');
  });
}
