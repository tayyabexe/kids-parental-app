import 'package:flutter/foundation.dart';

/// Where a video came from.
enum VideoSourceKind {
  /// Downloaded from a direct media link the parent pasted.
  url,

  /// Copied from a file the parent picked on the phone.
  device,
}

/// The library state of a video, derived from its download and file state.
enum VideoStatus {
  /// Waiting in the download queue.
  queued,

  /// Bytes are arriving (or the download is paused).
  downloading,

  /// File is on disk and playable. Only `ready && isApproved` videos reach
  /// the Kids area (CONT-05).
  ready,

  /// Download failed or was cancelled; can be retried or deleted.
  failed,

  /// The row says ready but the file is gone or empty (DATA-04 scan).
  missing,
}

/// A category shown in the parent library and as a kids shelf.
@immutable
class CategoryInfo {
  const CategoryInfo({
    required this.id,
    required this.name,
    required this.iconName,
    required this.sortOrder,
    required this.isDefault,
  });

  final String id;
  final String name;

  /// Material Symbols rounded icon name, e.g. `pets_rounded`. Screens map it
  /// to an IconData; unknown names fall back to a generic icon.
  final String iconName;
  final int sortOrder;

  /// Default categories cannot be renamed or deleted. Custom ones are Premium.
  final bool isDefault;

  /// The virtual "favorites" category: lists videos with `isFavorite`.
  bool get isFavorites => id == favoritesCategoryId;

  static const String favoritesCategoryId = 'favorites';

  @override
  bool operator ==(Object other) =>
      other is CategoryInfo &&
      other.id == id &&
      other.name == name &&
      other.iconName == iconName &&
      other.sortOrder == sortOrder &&
      other.isDefault == isDefault;

  @override
  int get hashCode => Object.hash(id, name, iconName, sortOrder, isDefault);
}

/// One video, as both parent and kids screens see it.
@immutable
class VideoItem {
  const VideoItem({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.sourceKind,
    required this.status,
    required this.createdAt,
    this.sourceUrl,
    this.localFilePath,
    this.thumbnailPath,
    this.mimeType,
    this.durationMs = 0,
    this.sizeBytes = 0,
    this.isFavorite = false,
    this.isApproved = true,
    this.watchCount = 0,
    this.lastWatchedAt,
    this.lastPositionMs = 0,
    this.errorMessage,
  });

  final String id;
  final String title;
  final String categoryId;
  final VideoSourceKind sourceKind;
  final VideoStatus status;
  final DateTime createdAt;

  /// The original link (url videos) or the picked file's name (device).
  final String? sourceUrl;

  /// Absolute path in app-private storage. Null until the file exists.
  final String? localFilePath;

  /// Absolute path of the JPEG thumbnail, or null (show a placeholder).
  final String? thumbnailPath;
  final String? mimeType;
  final int durationMs;
  final int sizeBytes;
  final bool isFavorite;
  final bool isApproved;
  final int watchCount;
  final DateTime? lastWatchedAt;

  /// Last saved playback position for the active child profile.
  final int lastPositionMs;
  final String? errorMessage;

  bool get isPlayable =>
      status == VideoStatus.ready && isApproved && localFilePath != null;

  /// 0..1 watch progress, 0 when the duration is unknown.
  double get progressFraction =>
      durationMs <= 0 ? 0 : (lastPositionMs / durationMs).clamp(0.0, 1.0);

  VideoItem copyWith({
    String? title,
    String? categoryId,
    VideoStatus? status,
    String? localFilePath,
    String? thumbnailPath,
    String? mimeType,
    int? durationMs,
    int? sizeBytes,
    bool? isFavorite,
    bool? isApproved,
    int? watchCount,
    DateTime? lastWatchedAt,
    int? lastPositionMs,
    String? errorMessage,
    bool clearThumbnail = false,
    bool clearError = false,
  }) {
    return VideoItem(
      id: id,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      sourceKind: sourceKind,
      status: status ?? this.status,
      createdAt: createdAt,
      sourceUrl: sourceUrl,
      localFilePath: localFilePath ?? this.localFilePath,
      thumbnailPath:
          clearThumbnail ? null : (thumbnailPath ?? this.thumbnailPath),
      mimeType: mimeType ?? this.mimeType,
      durationMs: durationMs ?? this.durationMs,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      isFavorite: isFavorite ?? this.isFavorite,
      isApproved: isApproved ?? this.isApproved,
      watchCount: watchCount ?? this.watchCount,
      lastWatchedAt: lastWatchedAt ?? this.lastWatchedAt,
      lastPositionMs: lastPositionMs ?? this.lastPositionMs,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is VideoItem &&
      other.id == id &&
      other.title == title &&
      other.categoryId == categoryId &&
      other.status == status &&
      other.localFilePath == localFilePath &&
      other.thumbnailPath == thumbnailPath &&
      other.durationMs == durationMs &&
      other.sizeBytes == sizeBytes &&
      other.isFavorite == isFavorite &&
      other.isApproved == isApproved &&
      other.watchCount == watchCount &&
      other.lastWatchedAt == lastWatchedAt &&
      other.lastPositionMs == lastPositionMs &&
      other.errorMessage == errorMessage;

  @override
  int get hashCode => Object.hash(id, title, categoryId, status, localFilePath,
      thumbnailPath, durationMs, sizeBytes, isFavorite, isApproved, watchCount,
      lastWatchedAt, lastPositionMs, errorMessage);

  @override
  String toString() => 'VideoItem($id, "$title", $status)';
}

/// Fields a parent may change on a video (CONT-04). Null = leave unchanged.
@immutable
class VideoMetadataUpdate {
  const VideoMetadataUpdate({
    this.title,
    this.categoryId,
    this.isFavorite,
    this.isApproved,
  });
  final String? title;
  final String? categoryId;
  final bool? isFavorite;
  final bool? isApproved;
}
