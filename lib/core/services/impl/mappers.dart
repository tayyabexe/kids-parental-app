import '../../database/app_database.dart';
import '../models/download_item.dart';
import '../models/video_item.dart';

/// Values stored in `videos.download_status`. v1 used `completed` for a
/// finished download, kept for compatibility.
abstract final class VideoDbStatus {
  static const String queued = 'queued';
  static const String downloading = 'downloading';
  static const String ready = 'completed';
  static const String failed = 'failed';
  static const String missing = 'missing';

  static VideoStatus toStatus(String s) => switch (s) {
        queued => VideoStatus.queued,
        downloading || 'paused' => VideoStatus.downloading,
        ready => VideoStatus.ready,
        missing => VideoStatus.missing,
        _ => VideoStatus.failed,
      };

  static String fromStatus(VideoStatus s) => switch (s) {
        VideoStatus.queued => queued,
        VideoStatus.downloading => downloading,
        VideoStatus.ready => ready,
        VideoStatus.failed => failed,
        VideoStatus.missing => missing,
      };
}

VideoItem videoFromRow(Video v, {PlaybackHistoryData? history}) => VideoItem(
      id: v.id,
      title: v.title,
      categoryId: v.categoryId,
      sourceKind:
          v.sourceKind == 'device' ? VideoSourceKind.device : VideoSourceKind.url,
      status: VideoDbStatus.toStatus(v.downloadStatus),
      createdAt: v.createdAt,
      sourceUrl: v.sourceUrl,
      localFilePath: v.localFilePath,
      thumbnailPath: v.thumbnailPath,
      mimeType: v.mimeType,
      durationMs: v.durationMs.toInt() > 0
          ? v.durationMs.toInt()
          : (history?.durationMs.toInt() ?? 0),
      sizeBytes: v.fileSizeBytes.toInt(),
      isFavorite: v.isFavorite,
      isApproved: v.isParentApproved,
      watchCount: v.watchCount,
      lastWatchedAt: history?.updatedAt ?? v.lastWatchedAt,
      lastPositionMs: history?.positionMs.toInt() ?? 0,
      errorMessage: v.errorMessage,
    );

CategoryInfo categoryFromRow(Category c) => CategoryInfo(
      id: c.id,
      name: c.name,
      iconName: c.iconName,
      sortOrder: c.sortOrder,
      isDefault: c.isDefault,
    );

DownloadItem downloadFromRow(DownloadTask t, {String? title}) => DownloadItem(
      taskId: t.id,
      videoId: t.videoId,
      title: title ?? '',
      url: t.url,
      status: DownloadStatus.fromName(t.status),
      createdAt: t.createdAt,
      updatedAt: t.updatedAt,
      bytesReceived: t.bytesReceived,
      totalBytes: t.totalBytes,
      attempts: t.attempts,
      errorMessage: t.errorMessage,
    );
