import 'models/kids_catalog.dart';
import 'models/video_item.dart';

/// The Kids Dashboard data (KIDS-02..05, RECO-02, CONT-05).
abstract interface class CatalogService {
  /// Ranked catalog for [profileId] (null = active profile). Re-emits when
  /// videos, progress or favourites change.
  Stream<KidsCatalog> watchCatalog({String? profileId});

  /// Ranked playable videos in one category (`favorites` works too).
  Stream<List<VideoItem>> watchCategory(String categoryId, {String? profileId});
}
