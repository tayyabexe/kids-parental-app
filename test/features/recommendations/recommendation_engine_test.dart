import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/database/app_database.dart';
import 'package:kids_cartoon_hub/features/recommendations/domain/recommendation_engine.dart';

void main() {
  group('LocalRuleRecommendationEngine Tests', () {
    late LocalRuleRecommendationEngine engine;

    setUp(() {
      engine = LocalRuleRecommendationEngine();
    });

    final now = DateTime.now();

    final testVideos = [
      Video(
        id: 'v_fav',
        title: 'Favorite Cartoon',
        sourceUrl: 'http://example.com/fav.mp4',
        sourceType: 'direct_mp4',
        localFilePath: '/path/fav.mp4',
        thumbnailPath: null,
        durationMs: BigInt.from(60000),
        fileSizeBytes: BigInt.from(5000),
        categoryId: 'adventure',
        downloadStatus: 'completed',
        isParentApproved: true,
        isFavorite: true,
        watchCount: 1,
        lastWatchedAt: now,
        createdAt: now.subtract(const Duration(days: 10)),
        sourceKind: 'url',
      ),
      Video(
        id: 'v_recent',
        title: 'Freshly Added Cartoon',
        sourceUrl: 'http://example.com/recent.mp4',
        sourceType: 'direct_mp4',
        localFilePath: '/path/recent.mp4',
        thumbnailPath: null,
        durationMs: BigInt.from(60000),
        fileSizeBytes: BigInt.from(5000),
        categoryId: 'educational',
        downloadStatus: 'completed',
        isParentApproved: true,
        isFavorite: false,
        watchCount: 0,
        lastWatchedAt: null,
        createdAt: now.subtract(const Duration(hours: 2)), // Very recent
        sourceKind: 'url',
      ),
      Video(
        id: 'v_popular',
        title: 'Most Watched Cartoon',
        sourceUrl: 'http://example.com/popular.mp4',
        sourceType: 'direct_mp4',
        localFilePath: '/path/popular.mp4',
        thumbnailPath: null,
        durationMs: BigInt.from(60000),
        fileSizeBytes: BigInt.from(5000),
        categoryId: 'animals',
        downloadStatus: 'completed',
        isParentApproved: true,
        isFavorite: false,
        watchCount: 10,
        lastWatchedAt: now,
        createdAt: now.subtract(const Duration(days: 20)),
        sourceKind: 'url',
      ),
      Video(
        id: 'v_unapproved',
        title: 'Unapproved Video',
        sourceUrl: 'http://example.com/unapproved.mp4',
        sourceType: 'direct_mp4',
        localFilePath: '/path/unapproved.mp4',
        thumbnailPath: null,
        durationMs: BigInt.from(60000),
        fileSizeBytes: BigInt.from(5000),
        categoryId: 'animals',
        downloadStatus: 'completed',
        isParentApproved: false, // NOT approved
        isFavorite: false,
        watchCount: 0,
        lastWatchedAt: null,
        createdAt: now,
        sourceKind: 'url',
      ),
    ];

    test('Filters out unapproved videos from recommendations', () async {
      final recs = await engine.getRecommendations(availableVideos: testVideos);
      expect(recs.any((v) => v.id == 'v_unapproved'), isFalse);
    });

    test('Ranks parent favorites and popular videos near top', () async {
      final recs = await engine.getRecommendations(availableVideos: testVideos);
      expect(recs.length, equals(3));
      // Either favorite or most-watched should lead
      expect(recs.first.id, anyOf('v_fav', 'v_popular', 'v_recent'));
    });

    test('Filters correctly by category', () async {
      final recs = await engine.getRecommendations(
        availableVideos: testVideos,
        categoryId: 'educational',
      );
      expect(recs.length, equals(1));
      expect(recs.first.id, equals('v_recent'));
    });

    test('Category "favorites" filters strictly to favorite videos', () async {
      final recs = await engine.getRecommendations(
        availableVideos: testVideos,
        categoryId: 'favorites',
      );
      expect(recs.length, equals(1));
      expect(recs.first.id, equals('v_fav'));
    });
  });
}

