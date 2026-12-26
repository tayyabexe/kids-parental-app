import 'package:flutter/foundation.dart';

/// DOWN-02 lifecycle states. Stored as these names in the DownloadTasks table.
enum DownloadStatus {
  queued,
  downloading,
  paused,
  completed,
  failed,
  cancelled;

  bool get isActive =>
      this == queued || this == downloading || this == paused;
  bool get isFinal => this == completed || this == failed || this == cancelled;

  static DownloadStatus fromName(String name) => DownloadStatus.values
      .firstWhere((s) => s.name == name, orElse: () => DownloadStatus.failed);
}

/// One row of the download queue, as the Downloads screen shows it.
@immutable
class DownloadItem {
  const DownloadItem({
    required this.taskId,
    required this.videoId,
    required this.title,
    required this.url,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.bytesReceived = 0,
    this.totalBytes,
    this.attempts = 0,
    this.errorMessage,
    this.bytesPerSecond,
  });

  final String taskId;
  final String videoId;
  final String title;
  final String url;
  final DownloadStatus status;
  final int bytesReceived;

  /// Null while the server has not said how big the file is.
  final int? totalBytes;

  /// Number of tries so far (1 = first try). Retries use backoff (DOWN-03).
  final int attempts;

  /// Plain-language reason for `failed`, e.g. "No internet connection".
  final String? errorMessage;

  /// Current speed while downloading, if known.
  final double? bytesPerSecond;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 0..1, or null when the total size is unknown (show an indeterminate bar).
  double? get progress {
    if (status == DownloadStatus.completed) return 1;
    final total = totalBytes;
    if (total == null || total <= 0) return null;
    return (bytesReceived / total).clamp(0.0, 1.0);
  }

  bool get canPause => status == DownloadStatus.downloading;
  bool get canResume => status == DownloadStatus.paused;
  bool get canRetry =>
      status == DownloadStatus.failed || status == DownloadStatus.cancelled;
  bool get canCancel => status.isActive;

  DownloadItem copyWith({
    DownloadStatus? status,
    int? bytesReceived,
    int? totalBytes,
    int? attempts,
    String? errorMessage,
    double? bytesPerSecond,
    DateTime? updatedAt,
    bool clearError = false,
  }) =>
      DownloadItem(
        taskId: taskId,
        videoId: videoId,
        title: title,
        url: url,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: updatedAt ?? DateTime.now(),
        bytesReceived: bytesReceived ?? this.bytesReceived,
        totalBytes: totalBytes ?? this.totalBytes,
        attempts: attempts ?? this.attempts,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        bytesPerSecond: bytesPerSecond ?? this.bytesPerSecond,
      );

  @override
  bool operator ==(Object other) =>
      other is DownloadItem &&
      other.taskId == taskId &&
      other.status == status &&
      other.bytesReceived == bytesReceived &&
      other.totalBytes == totalBytes &&
      other.attempts == attempts &&
      other.errorMessage == errorMessage &&
      other.title == title;

  @override
  int get hashCode => Object.hash(
      taskId, status, bytesReceived, totalBytes, attempts, errorMessage, title);

  @override
  String toString() =>
      'DownloadItem($taskId, $status, $bytesReceived/$totalBytes)';
}
