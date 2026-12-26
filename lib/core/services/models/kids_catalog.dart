import 'package:flutter/foundation.dart';

import 'video_item.dart';

/// One row on the Kids Dashboard.
@immutable
class CategoryShelf {
  const CategoryShelf({required this.category, required this.videos});
  final CategoryInfo category;

  /// Ranked by the recommendation engine.
  final List<VideoItem> videos;
}

/// Everything the Kids Dashboard shows (KIDS-02..04, RECO-02). Only
/// playable (approved, downloaded, file present) videos are included.
@immutable
class KidsCatalog {
  const KidsCatalog({
    required this.profileId,
    required this.featured,
    required this.continueWatching,
    required this.shelves,
    required this.favorites,
    required this.all,
  });

  static const KidsCatalog empty = KidsCatalog(
    profileId: '',
    featured: [],
    continueWatching: [],
    shelves: [],
    favorites: [],
    all: [],
  );

  final String profileId;

  /// Up to 5: newest downloads and parent favourites, ranked.
  final List<VideoItem> featured;

  /// Partly watched (5%..95%), most recent first. Use
  /// `VideoItem.progressFraction` for the bar.
  final List<VideoItem> continueWatching;

  /// Non-empty categories, in category sort order (favorites excluded).
  final List<CategoryShelf> shelves;
  final List<VideoItem> favorites;

  /// Every playable video, ranked.
  final List<VideoItem> all;

  bool get isEmpty => all.isEmpty;
}
