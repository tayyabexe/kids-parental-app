import '../../../core/database/app_database.dart';
import 'recommendation_model.dart';

abstract class RecommendationEngine {
  /// Ranks approved, downloaded videos for the child.
  Future<List<Video>> getRecommendations({
    required List<Video> availableVideos,
    int limit = 10,
    String? categoryId,
  });

  /// Evaluates recommendation scores with explanation reasons.
  Future<List<RecommendationScore>> rankVideos({
    required List<Video> availableVideos,
  });
}

class LocalRuleRecommendationEngine implements RecommendationEngine {
  @override
  Future<List<Video>> getRecommendations({
    required List<Video> availableVideos,
    int limit = 10,
    String? categoryId,
  }) async {
    var candidateVideos = availableVideos.where((v) => v.isParentApproved && v.downloadStatus == 'completed').toList();

    if (categoryId != null && categoryId.isNotEmpty && categoryId != 'all') {
      if (categoryId == 'favorites') {
        candidateVideos = candidateVideos.where((v) => v.isFavorite).toList();
      } else {
        candidateVideos = candidateVideos.where((v) => v.categoryId == categoryId).toList();
      }
    }

    final scored = await rankVideos(availableVideos: candidateVideos);

    // Sort descending by score
    candidateVideos.sort((a, b) {
      final scoreA = scored.firstWhere((s) => s.videoId == a.id, orElse: () => RecommendationScore(videoId: a.id, score: 0.0, reason: '')).score;
      final scoreB = scored.firstWhere((s) => s.videoId == b.id, orElse: () => RecommendationScore(videoId: b.id, score: 0.0, reason: '')).score;
      return scoreB.compareTo(scoreA);
    });

    return candidateVideos.take(limit).toList();
  }

  @override
  Future<List<RecommendationScore>> rankVideos({
    required List<Video> availableVideos,
  }) async {
    final now = DateTime.now();

    return availableVideos.map((video) {
      double score = 10.0; // Base score
      final reasons = <String>[];

      // 1. Favorites boost
      if (video.isFavorite) {
        score += 25.0;
        reasons.add('Parent favorite (+25)');
      }

      // 2. High watch count boost
      if (video.watchCount > 0) {
        final watchBonus = (video.watchCount * 5.0).clamp(0.0, 30.0);
        score += watchBonus;
        reasons.add('Watched ${video.watchCount} times (+${watchBonus.toInt()})');
      }

      // 3. Recency boost (added within the last 7 days)
      final ageInDays = now.difference(video.createdAt).inDays;
      if (ageInDays <= 7) {
        final recencyBonus = (7 - ageInDays) * 3.0;
        score += recencyBonus;
        reasons.add('Recently downloaded (+${recencyBonus.toInt()})');
      }

      return RecommendationScore(
        videoId: video.id,
        score: score,
        reason: reasons.join(', '),
      );
    }).toList();
  }
}

