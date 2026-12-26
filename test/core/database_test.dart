import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' as drift;
import 'package:kids_cartoon_hub/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Drift Database & DAO Tests', () {
    test('onCreate seeds 5 default categories and default ParentSettings', () async {
      final categories = await db.categoryDao.getAllCategories();
      expect(categories.length, equals(5));

      final names = categories.map((c) => c.name).toList();
      expect(names, containsAll(['Educational', 'Animals', 'Adventure', 'Comedy', 'Favorites']));

      final settings = await (db.select(db.parentSettingsTable)).getSingle();
      expect(settings.sessionDurationMinutes, equals(60));
      expect(settings.maxVolumePercent, equals(50));
      expect(settings.level2KioskEnabled, equals(false));
    });

    test('VideoDao inserts, retrieves, and filters videos by category and favorite', () async {
      await db.videoDao.insertVideo(
        VideosCompanion.insert(
          id: 'v1',
          title: 'Learning ABCs',
          sourceUrl: 'https://example.com/abc.mp4',
          sourceType: 'direct_mp4',
          categoryId: 'educational',
          downloadStatus: 'completed',
          isParentApproved: const drift.Value(true),
          isFavorite: const drift.Value(true),
        ),
      );

      await db.videoDao.insertVideo(
        VideosCompanion.insert(
          id: 'v2',
          title: 'Funny Animals',
          sourceUrl: 'https://example.com/animals.mp4',
          sourceType: 'direct_mp4',
          categoryId: 'animals',
          downloadStatus: 'completed',
          isParentApproved: const drift.Value(true),
          isFavorite: const drift.Value(false),
        ),
      );

      final allVideos = await db.videoDao.getAllVideos();
      expect(allVideos.length, equals(2));

      final eduVideos = await db.videoDao.getVideosByCategory('educational');
      expect(eduVideos.length, equals(1));
      expect(eduVideos.first.id, equals('v1'));

      final favVideos = await db.videoDao.getVideosByCategory('favorites');
      expect(favVideos.length, equals(1));
      expect(favVideos.first.id, equals('v1'));
    });

    test('VideoDao recordWatchProgress updates watch count, history, and metrics', () async {
      await db.videoDao.insertVideo(
        VideosCompanion.insert(
          id: 'v_progress',
          title: 'Jungle Adventure',
          sourceUrl: 'https://example.com/jungle.mp4',
          sourceType: 'direct_mp4',
          categoryId: 'adventure',
          downloadStatus: 'completed',
        ),
      );

      // Record partial watch (50%)
      await db.videoDao.recordWatchProgress(
        videoId: 'v_progress',
        positionMs: 30000,
        durationMs: 60000,
        completed: false,
      );

      final continueWatching = await db.videoDao.getContinueWatchingHistory();
      expect(continueWatching.length, equals(1));
      expect(continueWatching.first.videoId, equals('v_progress'));
      expect(continueWatching.first.positionMs, equals(BigInt.from(30000)));

      // Record completed watch
      await db.videoDao.recordWatchProgress(
        videoId: 'v_progress',
        positionMs: 60000,
        durationMs: 60000,
        completed: true,
      );

      final video = await db.videoDao.getVideoById('v_progress');
      expect(video!.watchCount, equals(1));

      // After completion, it shouldn't show in continue watching (completed == false filter)
      final continueWatchingAfter = await db.videoDao.getContinueWatchingHistory();
      expect(continueWatchingAfter.isEmpty, isTrue);
    });

    test('VideoDao deleteVideo removes video and cascades history and metrics', () async {
      await db.videoDao.insertVideo(
        VideosCompanion.insert(
          id: 'v_delete',
          title: 'To Be Deleted',
          sourceUrl: 'https://example.com/delete.mp4',
          sourceType: 'direct_mp4',
          categoryId: 'comedy',
          downloadStatus: 'completed',
        ),
      );

      await db.videoDao.recordWatchProgress(
        videoId: 'v_delete',
        positionMs: 15000,
        durationMs: 30000,
        completed: false,
      );

      await db.videoDao.deleteVideo('v_delete');

      expect(await db.videoDao.getVideoById('v_delete'), isNull);
      final history = await db.videoDao.getContinueWatchingHistory();
      expect(history.any((h) => h.videoId == 'v_delete'), isFalse);
    });
  });
}

